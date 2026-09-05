import { getDb } from '../db/init.js';

export function canAccessPatient(user, patientId) {
  const db = getDb();
  if (!user || !patientId) return false;
  if (user.role === 'patient') return user.sub === patientId;
  if (user.role === 'doctor') {
    return Boolean(db.prepare('SELECT id FROM patients WHERE id = ? AND doctor_id = ?').get(patientId, user.sub));
  }
  if (user.role === 'caretaker') {
    return Boolean(
      db.prepare('SELECT id FROM family_memberships WHERE patient_id = ? AND caretaker_id = ?').get(patientId, user.sub),
    );
  }
  return false;
}

export function requirePatientAccess(req, res, patientId) {
  if (!canAccessPatient(req.user, patientId)) {
    res.status(403).json({ error: 'forbidden', message: 'No access to this patient' });
    return false;
  }
  return true;
}

export function listAccessiblePatientIds(user) {
  const db = getDb();
  if (user.role === 'patient') return [user.sub];
  if (user.role === 'doctor') {
    return db.prepare('SELECT id FROM patients WHERE doctor_id = ?').all(user.sub).map((p) => p.id);
  }
  if (user.role === 'caretaker') {
    return db.prepare('SELECT patient_id as id FROM family_memberships WHERE caretaker_id = ?').all(user.sub).map((p) => p.id);
  }
  return [];
}
