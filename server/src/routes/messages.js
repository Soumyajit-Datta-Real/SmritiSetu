import { Router } from 'express';
import { getDb, uuidv4, incrementRevision } from '../db/init.js';
import { authMiddleware, assertDoctorOwnsPatient } from '../middleware/auth.js';

const router = Router();

router.get('/', authMiddleware(['doctor', 'patient']), (req, res) => {
  const patientId = req.user.role === 'patient' ? req.user.sub : req.query.patient_id;
  if (!patientId) return res.status(400).json({ error: 'validation' });

  if (req.user.role === 'doctor') {
    try { assertDoctorOwnsPatient(req.user.sub, patientId); } catch {
      return res.status(403).json({ error: 'forbidden' });
    }
  }

  const messages = getDb().prepare(`
    SELECT * FROM messages WHERE patient_id = ? ORDER BY created_at DESC LIMIT 50
  `).all(patientId);
  res.json({ messages: messages.reverse() });
});

router.post('/', authMiddleware(['doctor', 'patient']), (req, res) => {
  const { patient_id, content, message_type } = req.body;
  const patientId = req.user.role === 'patient' ? req.user.sub : patient_id;

  if (!content || !patientId) {
    return res.status(400).json({ error: 'validation', message: 'Content required' });
  }

  if (req.user.role === 'doctor') {
    try { assertDoctorOwnsPatient(req.user.sub, patientId); } catch {
      return res.status(403).json({ error: 'forbidden' });
    }
  }

  const now = new Date().toISOString();
  const id = uuidv4();
  getDb().prepare(`
    INSERT INTO messages (id, patient_id, sender_role, sender_id, content, message_type, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(id, patientId, req.user.role, req.user.sub, content, message_type || 'message', now, now);
  incrementRevision('message', id, 'create', { id, patient_id: patientId, content });
  res.status(201).json({ message: { id, content, sender_role: req.user.role, created_at: now } });
});

router.patch('/:id/read', authMiddleware(['doctor', 'patient']), (req, res) => {
  const msg = getDb().prepare('SELECT * FROM messages WHERE id = ?').get(req.params.id);
  if (!msg) return res.status(404).json({ error: 'not_found' });

  if (req.user.role === 'patient' && msg.patient_id !== req.user.sub) {
    return res.status(403).json({ error: 'forbidden' });
  }
  if (req.user.role === 'doctor') {
    try { assertDoctorOwnsPatient(req.user.sub, msg.patient_id); } catch {
      return res.status(403).json({ error: 'forbidden' });
    }
  }

  getDb().prepare('UPDATE messages SET is_read = 1, updated_at = ? WHERE id = ?')
    .run(new Date().toISOString(), req.params.id);
  res.json({ success: true });
});

export default router;
