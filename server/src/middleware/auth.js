import jwt from 'jsonwebtoken';
import { getDb } from '../db/init.js';

const JWT_SECRET = process.env.JWT_SECRET || 'smriti-setu-dev-secret-change-in-production';
const JWT_EXPIRY = '30d';

export function signDoctorToken(doctor) {
  return jwt.sign({ sub: doctor.id, role: 'doctor', email: doctor.email }, JWT_SECRET, { expiresIn: JWT_EXPIRY });
}

export function signCaretakerToken(caretaker) {
  return jwt.sign({ sub: caretaker.id, role: 'caretaker', email: caretaker.email }, JWT_SECRET, { expiresIn: JWT_EXPIRY });
}

export function signPatientToken(patient, deviceId) {
  return jwt.sign({ sub: patient.id, role: 'patient', deviceId }, JWT_SECRET, { expiresIn: '365d' });
}

export function verifyToken(token) {
  try {
    return jwt.verify(token, JWT_SECRET);
  } catch {
    return null;
  }
}

export function authMiddleware(roles = []) {
  return (req, res, next) => {
    const header = req.headers.authorization;
    if (!header?.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'unauthorized', message: 'Authentication required' });
    }
    const payload = verifyToken(header.slice(7));
    if (!payload) {
      return res.status(401).json({ error: 'invalid_token', message: 'Invalid or expired token' });
    }
    if (roles.length && !roles.includes(payload.role)) {
      return res.status(403).json({ error: 'forbidden', message: 'Insufficient permissions' });
    }
    req.user = payload;
    next();
  };
}

export function assertDoctorOwnsPatient(doctorId, patientId) {
  const patient = getDb().prepare('SELECT id FROM patients WHERE id = ? AND doctor_id = ?').get(patientId, doctorId);
  if (!patient) throw new Error('Patient not found or access denied');
  return patient;
}

export function assertPatientAccess(patientId, userId) {
  if (patientId !== userId) throw new Error('Access denied');
}
