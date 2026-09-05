import { Router } from 'express';
import { getDb, uuidv4, incrementRevision } from '../db/init.js';
import { authMiddleware, assertDoctorOwnsPatient } from '../middleware/auth.js';
import { requirePatientAccess } from '../middleware/access.js';

const router = Router();

router.get('/definitions', authMiddleware(['doctor', 'patient', 'caretaker']), (req, res) => {
  const games = getDb().prepare('SELECT * FROM game_definitions ORDER BY category').all();
  res.json({ games });
});

router.get('/assignments', authMiddleware(['doctor', 'patient', 'caretaker']), (req, res) => {
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId) return res.status(400).json({ error: 'validation', message: 'patient_id required' });
  if (!requirePatientAccess(req, res, patientId)) return;

  const assignments = getDb().prepare(`
    SELECT ga.*, gd.name_key, gd.category, gd.description_key, gd.version
    FROM game_assignments ga
    JOIN game_definitions gd ON gd.id = ga.game_id
    WHERE ga.patient_id = ? AND ga.is_active = 1
  `).all(patientId);
  res.json({ assignments });
});

router.post('/assignments', authMiddleware(['doctor']), (req, res) => {
  const { patient_id, game_id, scheduled_date, frequency, difficulty } = req.body;
  if (!patient_id || !game_id) {
    return res.status(400).json({ error: 'validation', message: 'patient_id and game_id required' });
  }
  try {
    assertDoctorOwnsPatient(req.user.sub, patient_id);
    const now = new Date().toISOString();
    const id = uuidv4();
    getDb().prepare(`
      INSERT INTO game_assignments (id, patient_id, doctor_id, game_id, scheduled_date, frequency, difficulty, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).run(id, patient_id, req.user.sub, game_id, scheduled_date || null, frequency || 'daily', difficulty || 1, now, now);
    const def = getDb().prepare('SELECT name_key, category FROM game_definitions WHERE id = ?').get(game_id);
    incrementRevision('game_assignment', id, 'create', {
      id, patient_id, game_id, doctor_id: req.user.sub, difficulty: difficulty || 1,
      name_key: def?.name_key, category: def?.category,
    });
    res.status(201).json({ assignment: { id, patient_id, game_id } });
  } catch {
    res.status(403).json({ error: 'forbidden' });
  }
});

router.post('/results', authMiddleware(['patient', 'caretaker']), (req, res) => {
  const {
    id, game_id, assignment_id, timestamp, duration_ms, score, accuracy,
    errors, attempts, difficulty, completion_status, game_version, patient_id,
  } = req.body;

  if (!game_id || score === undefined || !completion_status) {
    return res.status(400).json({ error: 'validation', message: 'Required fields missing' });
  }

  const patientId = req.user.role === 'patient' ? req.user.sub : patient_id;
  if (!patientId || !requirePatientAccess(req, res, patientId)) return;

  const resultId = id || uuidv4();
  const now = new Date().toISOString();
  const db = getDb();

  const existing = db.prepare('SELECT id FROM game_results WHERE id = ?').get(resultId);
  if (existing) {
    return res.json({ result: { id: resultId, sync_status: 'synced' } });
  }

  db.prepare(`
    INSERT INTO game_results (id, patient_id, game_id, assignment_id, timestamp, duration_ms, score, accuracy, errors, attempts, difficulty, completion_status, game_version, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    resultId, patientId, game_id, assignment_id || null,
    timestamp || now, duration_ms || 0, score, accuracy ?? null,
    errors || 0, attempts || 1, difficulty || 1, completion_status, game_version || '1.0.0', now, now
  );
  db.prepare(`
    UPDATE ritual_sessions SET game_result_id = ?, updated_at = ? WHERE patient_id = ? AND ritual_date = date('now')
  `).run(resultId, now, patientId);
  incrementRevision('game_result', resultId, 'create', { id: resultId, patient_id: patientId, game_id, score });
  res.status(201).json({ result: { id: resultId, sync_status: 'synced' } });
});

router.get('/results', authMiddleware(['doctor', 'patient', 'caretaker']), (req, res) => {
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId || !requirePatientAccess(req, res, patientId)) return;

  const results = getDb().prepare(`
    SELECT gr.*, gd.category, gd.name_key FROM game_results gr
    JOIN game_definitions gd ON gd.id = gr.game_id
    WHERE gr.patient_id = ? ORDER BY gr.timestamp DESC LIMIT 100
  `).all(patientId);
  res.json({ results });
});

export default router;
