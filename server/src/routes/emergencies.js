import { Router } from 'express';
import { getDb, uuidv4, incrementRevision } from '../db/init.js';
import { authMiddleware, assertDoctorOwnsPatient } from '../middleware/auth.js';

const router = Router();

router.post('/', authMiddleware(['patient']), (req, res) => {
  const { id, notes } = req.body;
  const eventId = id || uuidv4();
  const db = getDb();

  const existing = db.prepare('SELECT id FROM emergency_events WHERE id = ?').get(eventId);
  if (existing) return res.json({ event: { id: eventId, sync_status: 'synced' } });

  const now = new Date().toISOString();
  db.prepare(`
    INSERT INTO emergency_events (id, patient_id, triggered_at, status, notes, created_at, updated_at)
    VALUES (?, ?, ?, 'pending', ?, ?, ?)
  `).run(eventId, req.user.sub, now, notes || null, now, now);
  incrementRevision('emergency', eventId, 'create', { id: eventId, patient_id: req.user.sub, priority: 'high' });
  res.status(201).json({ event: { id: eventId, status: 'pending', triggered_at: now } });
});

router.get('/', authMiddleware(['doctor']), (req, res) => {
  const events = getDb().prepare(`
    SELECT e.*, p.name as patient_name FROM emergency_events e
    JOIN patients p ON p.id = e.patient_id
    WHERE p.doctor_id = ?
    ORDER BY e.triggered_at DESC LIMIT 50
  `).all(req.user.sub);
  res.json({ events });
});

router.get('/patient', authMiddleware(['patient']), (req, res) => {
  const events = getDb().prepare(`
    SELECT * FROM emergency_events WHERE patient_id = ? ORDER BY triggered_at DESC LIMIT 10
  `).all(req.user.sub);
  res.json({ events });
});

router.patch('/:id/acknowledge', authMiddleware(['doctor']), (req, res) => {
  const event = getDb().prepare(`
    SELECT e.* FROM emergency_events e
    JOIN patients p ON p.id = e.patient_id
    WHERE e.id = ? AND p.doctor_id = ?
  `).get(req.params.id, req.user.sub);

  if (!event) return res.status(404).json({ error: 'not_found' });

  const now = new Date().toISOString();
  getDb().prepare(`
    UPDATE emergency_events SET status = 'acknowledged', acknowledged_at = ?, acknowledged_by = ?, updated_at = ?
    WHERE id = ?
  `).run(now, req.user.sub, now, req.params.id);
  incrementRevision('emergency', req.params.id, 'update', { id: req.params.id, status: 'acknowledged' });
  res.json({ success: true });
});

export default router;
