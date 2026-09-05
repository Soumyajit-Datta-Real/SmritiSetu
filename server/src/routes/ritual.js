import { Router } from 'express';
import { getDb, uuidv4 } from '../db/init.js';
import { authMiddleware } from '../middleware/auth.js';
import { requirePatientAccess } from '../middleware/access.js';

const router = Router();
const GAMES = [
  'memory-cards',
  'attention-find',
  'reaction-tap',
  'pattern-sequence',
  'visual-match',
  'language-category',
  'executive-sort',
];

function todayDate() {
  return new Date().toISOString().slice(0, 10);
}

function greetingFor(name) {
  const hour = new Date().getHours();
  if (hour < 12) return `Good morning, ${name}`;
  if (hour < 17) return `Good afternoon, ${name}`;
  return `Good evening, ${name}`;
}

router.get('/today', authMiddleware(['patient', 'caretaker', 'doctor']), (req, res) => {
  const db = getDb();
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId) return res.status(400).json({ error: 'validation' });
  if (!requirePatientAccess(req, res, patientId)) return;

  const patient = db.prepare(`
    SELECT p.*, d.name as doctor_name, d.phone as doctor_phone
    FROM patients p JOIN doctors d ON d.id = p.doctor_id WHERE p.id = ?
  `).get(patientId);

  const ritualDate = todayDate();
  let ritual = db.prepare('SELECT * FROM ritual_sessions WHERE patient_id = ? AND ritual_date = ?').get(patientId, ritualDate);
  if (!ritual) {
    const now = new Date().toISOString();
    const id = uuidv4();
    db.prepare(`
      INSERT INTO ritual_sessions (id, patient_id, ritual_date, greeting_done, created_at, updated_at)
      VALUES (?, ?, ?, 1, ?, ?)
    `).run(id, patientId, ritualDate, now, now);
    ritual = db.prepare('SELECT * FROM ritual_sessions WHERE id = ?').get(id);
  } else if (!ritual.greeting_done) {
    db.prepare('UPDATE ritual_sessions SET greeting_done = 1, updated_at = ? WHERE id = ?').run(new Date().toISOString(), ritual.id);
    ritual.greeting_done = 1;
  }

  const cues = db.prepare('SELECT * FROM identity_cues WHERE patient_id = ? AND is_active = 1').all(patientId);
  const dayIndex = Math.floor(Date.now() / 86400000);
  const cue = cues.length ? cues[dayIndex % cues.length] : null;

  const assignments = db.prepare(`
    SELECT ga.*, gd.name_key, gd.category, gd.description_key, gd.version
    FROM game_assignments ga JOIN game_definitions gd ON gd.id = ga.game_id
    WHERE ga.patient_id = ? AND ga.is_active = 1
  `).all(patientId);
  const rotation = assignments.length
    ? assignments[dayIndex % assignments.length]
    : { game_id: GAMES[dayIndex % GAMES.length], difficulty: 1, category: null, name_key: null };

  const todayResults = db.prepare(`
    SELECT * FROM game_results WHERE patient_id = ? AND date(timestamp) = date('now')
  `).all(patientId);
  const instrumentDone = todayResults.some((r) => r.game_id === rotation.game_id);

  const medications = db.prepare(`
    SELECT * FROM medications WHERE patient_id = ? AND is_active = 1 ORDER BY time_of_day
  `).all(patientId);
  const logs = db.prepare(`
    SELECT * FROM medication_logs WHERE patient_id = ? AND date(scheduled_time) = date('now')
  `).all(patientId);

  res.json({
    patient: {
      id: patient.id,
      name: patient.name,
      language: patient.language,
      doctor_name: patient.doctor_name,
      doctor_phone: patient.doctor_phone,
    },
    greeting: greetingFor(patient.name),
    ritual,
    cue: cue
      ? {
          id: cue.id,
          prompt: cue.prompt,
          kind: cue.kind,
          options: JSON.parse(cue.options_json),
        }
      : null,
    instrument: {
      game_id: rotation.game_id,
      assignment_id: rotation.id || null,
      difficulty: rotation.difficulty || 1,
      category: rotation.category,
      name_key: rotation.name_key,
      completed: instrumentDone,
    },
    medications: medications.map((m) => ({
      ...m,
      today_status: logs.find((l) => l.medication_id === m.id)?.status || 'pending',
    })),
  });
});

router.post('/cue', authMiddleware(['patient', 'caretaker']), (req, res) => {
  const db = getDb();
  const patientId = req.user.role === 'patient' ? req.user.sub : req.body.patient_id;
  const { cue_id, selected } = req.body;
  if (!patientId || !cue_id) return res.status(400).json({ error: 'validation' });
  if (!requirePatientAccess(req, res, patientId)) return;

  const cue = db.prepare('SELECT * FROM identity_cues WHERE id = ? AND patient_id = ?').get(cue_id, patientId);
  if (!cue) return res.status(404).json({ error: 'not_found' });
  const correct = selected === cue.correct_label;
  const ritualDate = todayDate();
  const now = new Date().toISOString();
  db.prepare(`
    UPDATE ritual_sessions SET cue_attempted = 1, cue_correct = ?, updated_at = ?
    WHERE patient_id = ? AND ritual_date = ?
  `).run(correct ? 1 : 0, now, patientId, ritualDate);
  res.json({ correct, correct_label: cue.correct_label });
});

router.post('/cues', authMiddleware(['doctor', 'caretaker']), (req, res) => {
  const { patient_id, prompt, correct_label, options, kind } = req.body;
  if (!patient_id || !prompt || !correct_label || !Array.isArray(options) || options.length < 2) {
    return res.status(400).json({ error: 'validation', message: 'Cue needs a prompt, answer, and options' });
  }
  if (!requirePatientAccess(req, res, patient_id)) return;
  const now = new Date().toISOString();
  const id = uuidv4();
  getDb().prepare(`
    INSERT INTO identity_cues (id, patient_id, prompt, correct_label, options_json, kind, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `).run(id, patient_id, prompt, correct_label, JSON.stringify(options), kind || 'person', now);
  res.status(201).json({ cue: { id, prompt, correct_label, options } });
});

export default router;
