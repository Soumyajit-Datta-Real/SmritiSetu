import { Router } from 'express';
import { getDb, uuidv4 } from '../db/init.js';
import { authMiddleware } from '../middleware/auth.js';
import { requirePatientAccess } from '../middleware/access.js';

const router = Router();

router.get('/', authMiddleware(['doctor', 'caretaker', 'patient']), (req, res) => {
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId || !requirePatientAccess(req, res, patientId)) return;
  const notes = getDb().prepare(`
    SELECT * FROM care_notes WHERE patient_id = ? ORDER BY created_at DESC LIMIT 50
  `).all(patientId);
  res.json({ notes });
});

router.post('/', authMiddleware(['caretaker', 'doctor']), (req, res) => {
  const { patient_id, kind, body } = req.body;
  if (!patient_id || !kind || !body) {
    return res.status(400).json({ error: 'validation', message: 'patient_id, kind, and body required' });
  }
  if (!requirePatientAccess(req, res, patient_id)) return;
  const now = new Date().toISOString();
  const id = uuidv4();
  getDb().prepare(`
    INSERT INTO care_notes (id, patient_id, author_role, author_id, kind, body, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `).run(id, patient_id, req.user.role, req.user.sub, kind, body, now);
  res.status(201).json({ note: { id, kind, body, created_at: now, author_role: req.user.role } });
});

export default router;
