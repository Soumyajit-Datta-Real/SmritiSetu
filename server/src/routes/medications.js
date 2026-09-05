import { Router } from 'express';
import { getDb, uuidv4, incrementRevision } from '../db/init.js';
import { authMiddleware, assertDoctorOwnsPatient, assertPatientAccess } from '../middleware/auth.js';

const router = Router();

router.get('/', authMiddleware(['doctor', 'patient']), (req, res) => {
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId) return res.status(400).json({ error: 'validation' });

  if (req.user.role === 'doctor') {
    try { assertDoctorOwnsPatient(req.user.sub, patientId); } catch {
      return res.status(403).json({ error: 'forbidden' });
    }
  }

  const medications = getDb().prepare(`
    SELECT * FROM medications WHERE patient_id = ? AND is_active = 1 ORDER BY time_of_day
  `).all(patientId);
  res.json({ medications });
});

router.post('/', authMiddleware(['doctor']), (req, res) => {
  const { patient_id, name, dosage, time_of_day, frequency, start_date, end_date } = req.body;
  if (!patient_id || !name || !dosage || !time_of_day || !frequency || !start_date) {
    return res.status(400).json({ error: 'validation', message: 'Required fields missing' });
  }
  try {
    assertDoctorOwnsPatient(req.user.sub, patient_id);
    const now = new Date().toISOString();
    const id = uuidv4();
    getDb().prepare(`
      INSERT INTO medications (id, patient_id, doctor_id, name, dosage, time_of_day, frequency, start_date, end_date, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).run(id, patient_id, req.user.sub, name, dosage, time_of_day, frequency, start_date, end_date || null, now, now);
    incrementRevision('medication', id, 'create', {
      id, patient_id, doctor_id: req.user.sub, name, dosage, time_of_day, frequency, start_date, end_date: end_date || null,
    });
    res.status(201).json({ medication: { id, name } });
  } catch {
    res.status(403).json({ error: 'forbidden' });
  }
});

router.post('/logs', authMiddleware(['patient']), (req, res) => {
  const { id, medication_id, status, scheduled_time, logged_at } = req.body;
  if (!medication_id || !status || !scheduled_time) {
    return res.status(400).json({ error: 'validation' });
  }

  const db = getDb();
  const med = db.prepare('SELECT id FROM medications WHERE id = ? AND patient_id = ?').get(medication_id, req.user.sub);
  if (!med) return res.status(403).json({ error: 'forbidden' });

  const logId = id || uuidv4();
  const existing = db.prepare('SELECT id FROM medication_logs WHERE id = ?').get(logId);
  if (existing) return res.json({ log: { id: logId, sync_status: 'synced' } });

  const now = new Date().toISOString();
  db.prepare(`
    INSERT INTO medication_logs (id, medication_id, patient_id, status, scheduled_time, logged_at, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(logId, medication_id, req.user.sub, status, scheduled_time, logged_at || now, now, now);
  incrementRevision('medication_log', logId, 'create', { id: logId, medication_id, status });
  res.status(201).json({ log: { id: logId, sync_status: 'synced' } });
});

router.get('/logs', authMiddleware(['doctor', 'patient']), (req, res) => {
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId) return res.status(400).json({ error: 'validation' });

  if (req.user.role === 'doctor') {
    try { assertDoctorOwnsPatient(req.user.sub, patientId); } catch {
      return res.status(403).json({ error: 'forbidden' });
    }
  }

  const logs = getDb().prepare(`
    SELECT ml.*, m.name as medication_name FROM medication_logs ml
    JOIN medications m ON m.id = ml.medication_id
    WHERE ml.patient_id = ? ORDER BY ml.logged_at DESC LIMIT 50
  `).all(patientId);
  res.json({ logs });
});

export default router;
