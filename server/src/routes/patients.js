import { Router } from 'express';
import { getDb, uuidv4, generatePairingCode, incrementRevision } from '../db/init.js';
import { authMiddleware, assertDoctorOwnsPatient } from '../middleware/auth.js';

const router = Router();

router.use(authMiddleware(['doctor']));

router.get('/', (req, res) => {
  const patients = getDb().prepare(`
    SELECT id, name, language, date_of_birth, notes, is_paired, pairing_code, pairing_code_expires_at, relationship_label, created_at, updated_at
    FROM patients WHERE doctor_id = ? ORDER BY name
  `).all(req.user.sub);
  res.json({ patients });
});

router.post('/', (req, res) => {
  const { name, language, date_of_birth, notes, relationship_label } = req.body;
  if (!name) return res.status(400).json({ error: 'validation', message: 'Name is required' });

  const db = getDb();
  const now = new Date().toISOString();
  const id = uuidv4();
  const pairingCode = generatePairingCode();
  const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString();

  db.prepare(`
    INSERT INTO patients (id, doctor_id, name, pairing_code, pairing_code_expires_at, language, date_of_birth, notes, relationship_label, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(id, req.user.sub, name, pairingCode, expiresAt, language || 'en', date_of_birth || null, notes || null, relationship_label || null, now, now);

  incrementRevision('patient', id, 'create', { id, name });
  res.status(201).json({ patient: { id, name, pairing_code: pairingCode, pairing_code_expires_at: expiresAt } });
});

router.get('/:id', (req, res) => {
  try {
    assertDoctorOwnsPatient(req.user.sub, req.params.id);
    const patient = getDb().prepare(`
      SELECT id, name, language, date_of_birth, notes, is_paired, created_at, updated_at
      FROM patients WHERE id = ?
    `).get(req.params.id);
    res.json({ patient });
  } catch {
    res.status(404).json({ error: 'not_found' });
  }
});

router.post('/:id/regenerate-code', (req, res) => {
  try {
    assertDoctorOwnsPatient(req.user.sub, req.params.id);
    const pairingCode = generatePairingCode();
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString();
    const now = new Date().toISOString();
    getDb().prepare(`
      UPDATE patients SET pairing_code = ?, pairing_code_expires_at = ?, is_paired = 0, updated_at = ? WHERE id = ?
    `).run(pairingCode, expiresAt, now, req.params.id);
    res.json({ pairing_code: pairingCode, pairing_code_expires_at: expiresAt });
  } catch {
    res.status(404).json({ error: 'not_found' });
  }
});

router.get('/:id/dashboard', (req, res) => {
  try {
    assertDoctorOwnsPatient(req.user.sub, req.params.id);
    const db = getDb();
    const patientId = req.params.id;

    const recentGames = db.prepare(`
      SELECT gr.*, gd.category, gd.name_key FROM game_results gr
      JOIN game_definitions gd ON gd.id = gr.game_id
      WHERE gr.patient_id = ? ORDER BY gr.timestamp DESC LIMIT 10
    `).all(patientId);

    const medications = db.prepare(`
      SELECT * FROM medications WHERE patient_id = ? AND is_active = 1
    `).all(patientId);

    const todayLogs = db.prepare(`
      SELECT ml.*, m.name FROM medication_logs ml
      JOIN medications m ON m.id = ml.medication_id
      WHERE ml.patient_id = ? AND date(ml.scheduled_time) = date('now')
    `).all(patientId);

    const assignments = db.prepare(`
      SELECT ga.*, gd.name_key, gd.category FROM game_assignments ga
      JOIN game_definitions gd ON gd.id = ga.game_id
      WHERE ga.patient_id = ? AND ga.is_active = 1
    `).all(patientId);

    const emergencies = db.prepare(`
      SELECT * FROM emergency_events WHERE patient_id = ? ORDER BY triggered_at DESC LIMIT 5
    `).all(patientId);

    res.json({ recentGames, medications, todayLogs, assignments, emergencies });
  } catch {
    res.status(404).json({ error: 'not_found' });
  }
});

export default router;
