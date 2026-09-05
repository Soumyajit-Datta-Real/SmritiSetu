import { Router } from 'express';
import { getDb, uuidv4, generatePairingCode } from '../db/init.js';
import { authMiddleware } from '../middleware/auth.js';
import { requirePatientAccess, listAccessiblePatientIds } from '../middleware/access.js';
import { buildPatientReport } from '../lib/reports.js';

const router = Router();

router.get('/patients', authMiddleware(['doctor', 'caretaker']), (req, res) => {
  const db = getDb();
  if (req.user.role === 'doctor') {
    const patients = db.prepare(`
      SELECT p.id, p.name, p.language, p.date_of_birth, p.notes, p.is_paired, p.relationship_label, p.created_at,
        (SELECT COUNT(*) FROM family_memberships fm WHERE fm.patient_id = p.id) as family_count
      FROM patients p WHERE p.doctor_id = ? ORDER BY p.name
    `).all(req.user.sub);
    return res.json({ patients });
  }
  const patients = db.prepare(`
    SELECT p.id, p.name, p.language, p.date_of_birth, p.notes, p.is_paired, p.relationship_label, p.created_at,
      fm.relation, fm.is_primary,
      d.name as doctor_name, d.phone as doctor_phone
    FROM family_memberships fm
    JOIN patients p ON p.id = fm.patient_id
    JOIN doctors d ON d.id = p.doctor_id
    WHERE fm.caretaker_id = ?
    ORDER BY p.name
  `).all(req.user.sub);
  res.json({ patients });
});

router.post('/invites', authMiddleware(['doctor']), (req, res) => {
  const { patient_id, name, email } = req.body;
  if (!patient_id) return res.status(400).json({ error: 'validation', message: 'patient_id required' });
  const owned = getDb().prepare('SELECT id FROM patients WHERE id = ? AND doctor_id = ?').get(patient_id, req.user.sub);
  if (!owned) return res.status(403).json({ error: 'forbidden' });

  const now = new Date().toISOString();
  const code = generatePairingCode();
  const id = uuidv4();
  const expiresAt = new Date(Date.now() + 14 * 24 * 60 * 60 * 1000).toISOString();
  getDb().prepare(`
    INSERT INTO family_invites (id, patient_id, invited_by_doctor_id, name, email, code, expires_at, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(id, patient_id, req.user.sub, name || null, email || null, code, expiresAt, now);
  res.status(201).json({ invite: { id, code, expires_at: expiresAt, name, email } });
});

router.get('/invites', authMiddleware(['doctor']), (req, res) => {
  const patientId = req.query.patient_id;
  if (!patientId) return res.status(400).json({ error: 'validation' });
  const owned = getDb().prepare('SELECT id FROM patients WHERE id = ? AND doctor_id = ?').get(patientId, req.user.sub);
  if (!owned) return res.status(403).json({ error: 'forbidden' });
  const invites = getDb().prepare(`
    SELECT id, name, email, code, expires_at, used_at, created_at FROM family_invites
    WHERE patient_id = ? ORDER BY created_at DESC
  `).all(patientId);
  res.json({ invites });
});

router.post('/join', authMiddleware(['caretaker']), (req, res) => {
  const { code, relation } = req.body;
  if (!code) return res.status(400).json({ error: 'validation', message: 'Invite code required' });
  const db = getDb();
  const invite = db.prepare('SELECT * FROM family_invites WHERE code = ?').get(String(code).toUpperCase());
  if (!invite) return res.status(404).json({ error: 'invalid_code', message: 'Invalid family invite' });
  if (invite.used_at) return res.status(409).json({ error: 'used', message: 'Invite already used' });
  if (new Date(invite.expires_at) < new Date()) return res.status(410).json({ error: 'expired', message: 'Invite expired' });

  const existing = db.prepare('SELECT id FROM family_memberships WHERE caretaker_id = ? AND patient_id = ?')
    .get(req.user.sub, invite.patient_id);
  const now = new Date().toISOString();
  if (!existing) {
    db.prepare(`
      INSERT INTO family_memberships (id, caretaker_id, patient_id, relation, is_primary, created_at)
      VALUES (?, ?, ?, ?, 0, ?)
    `).run(uuidv4(), req.user.sub, invite.patient_id, relation || 'Family', now);
  }
  db.prepare('UPDATE family_invites SET used_at = ? WHERE id = ?').run(now, invite.id);
  const patient = db.prepare('SELECT id, name FROM patients WHERE id = ?').get(invite.patient_id);
  res.json({ patient });
});

router.get('/members', authMiddleware(['doctor', 'caretaker']), (req, res) => {
  const patientId = req.query.patient_id;
  if (!patientId || !requirePatientAccess(req, res, patientId)) return;
  const members = getDb().prepare(`
    SELECT fm.id, fm.relation, fm.is_primary, fm.created_at, c.id as caretaker_id, c.name, c.email, c.phone
    FROM family_memberships fm JOIN caretakers c ON c.id = fm.caretaker_id
    WHERE fm.patient_id = ? ORDER BY fm.is_primary DESC, c.name
  `).all(patientId);
  res.json({ members });
});

router.get('/digest', authMiddleware(['caretaker', 'doctor']), (req, res) => {
  const ids = listAccessiblePatientIds(req.user);
  if (!ids.length) return res.json({ pending_emergencies: [], missed_meds: 0, patients: [] });
  const db = getDb();
  const placeholders = ids.map(() => '?').join(',');
  const pending = db.prepare(`
    SELECT e.*, p.name as patient_name FROM emergency_events e
    JOIN patients p ON p.id = e.patient_id
    WHERE e.patient_id IN (${placeholders}) AND e.status = 'pending'
    ORDER BY e.triggered_at DESC
  `).all(...ids);
  const missed = db.prepare(`
    SELECT COUNT(*) as count FROM medication_logs
    WHERE patient_id IN (${placeholders}) AND status = 'missed' AND date(scheduled_time) >= date('now', '-7 days')
  `).get(...ids).count;
  res.json({ pending_emergencies: pending, missed_meds: missed });
});

router.get('/reports', authMiddleware(['doctor', 'caretaker']), (req, res) => {
  const patientId = req.query.patient_id;
  if (!patientId || !requirePatientAccess(req, res, patientId)) return;
  res.json(buildPatientReport(patientId));
});

export default router;
