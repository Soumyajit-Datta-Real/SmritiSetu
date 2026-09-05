import { Router } from 'express';
import { getDb, uuidv4, bcrypt } from '../db/init.js';
import { signDoctorToken, signCaretakerToken, signPatientToken, authMiddleware } from '../middleware/auth.js';

const router = Router();

router.post('/register', (req, res) => {
  const { email, password, name, phone, role } = req.body;
  if (!email || !password || !name) {
    return res.status(400).json({ error: 'validation', message: 'Email, password, and name are required' });
  }
  const accountRole = role === 'caretaker' ? 'caretaker' : 'doctor';
  const table = accountRole === 'caretaker' ? 'caretakers' : 'doctors';
  const db = getDb();
  const existing = db.prepare(`SELECT id FROM ${table} WHERE email = ?`).get(email);
  if (existing) {
    return res.status(409).json({ error: 'exists', message: 'Account already exists' });
  }
  const now = new Date().toISOString();
  const id = uuidv4();
  const hash = bcrypt.hashSync(password, 10);
  db.prepare(`
    INSERT INTO ${table} (id, email, phone, password_hash, name, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `).run(id, email, phone || null, hash, name, now, now);

  const user = { id, email, name, phone: phone || null, role: accountRole };
  const token = accountRole === 'caretaker' ? signCaretakerToken(user) : signDoctorToken(user);
  res.status(201).json({ token, role: accountRole, user });
});

router.post('/login', (req, res) => {
  const { email, phone, password, role } = req.body;
  if (!password || (!email && !phone)) {
    return res.status(400).json({ error: 'validation', message: 'Email or phone and password required' });
  }
  const db = getDb();

  if (role === 'caretaker') {
    const caretaker = email
      ? db.prepare('SELECT * FROM caretakers WHERE email = ?').get(email)
      : db.prepare('SELECT * FROM caretakers WHERE phone = ?').get(phone);
    if (!caretaker || !bcrypt.compareSync(password, caretaker.password_hash)) {
      return res.status(401).json({ error: 'invalid_credentials', message: 'Invalid credentials' });
    }
    const token = signCaretakerToken(caretaker);
    return res.json({
      token,
      role: 'caretaker',
      user: { id: caretaker.id, email: caretaker.email, name: caretaker.name, phone: caretaker.phone, language: caretaker.language },
    });
  }

  const doctor = email
    ? db.prepare('SELECT * FROM doctors WHERE email = ?').get(email)
    : db.prepare('SELECT * FROM doctors WHERE phone = ?').get(phone);
  if (!doctor || !bcrypt.compareSync(password, doctor.password_hash)) {
    return res.status(401).json({ error: 'invalid_credentials', message: 'Invalid credentials' });
  }
  const token = signDoctorToken(doctor);
  res.json({
    token,
    role: 'doctor',
    doctor: { id: doctor.id, email: doctor.email, name: doctor.name, phone: doctor.phone, language: doctor.language },
    user: { id: doctor.id, email: doctor.email, name: doctor.name, phone: doctor.phone, language: doctor.language },
  });
});

router.post('/pair', (req, res) => {
  const { pairing_code, device_id } = req.body;
  if (!pairing_code || !device_id) {
    return res.status(400).json({ error: 'validation', message: 'Pairing code and device ID required' });
  }
  const db = getDb();
  const patient = db.prepare(`
    SELECT p.*, d.name as doctor_name, d.phone as doctor_phone FROM patients p
    JOIN doctors d ON d.id = p.doctor_id
    WHERE p.pairing_code = ?
  `).get(pairing_code.toUpperCase());

  if (!patient) {
    return res.status(404).json({ error: 'invalid_code', message: 'Invalid pairing code' });
  }
  if (patient.pairing_code_expires_at && new Date(patient.pairing_code_expires_at) < new Date()) {
    return res.status(410).json({ error: 'expired', message: 'Pairing code has expired' });
  }

  const now = new Date().toISOString();
  db.prepare(`
    UPDATE patients SET is_paired = 1, paired_at = COALESCE(paired_at, ?), updated_at = ? WHERE id = ?
  `).run(now, now, patient.id);

  const sessionId = uuidv4();
  const token = signPatientToken(patient, device_id);
  const tokenHash = bcrypt.hashSync(token, 10);
  const expiresAt = new Date(Date.now() + 365 * 24 * 60 * 60 * 1000).toISOString();
  db.prepare(`
    INSERT INTO patient_sessions (id, patient_id, device_id, token_hash, created_at, expires_at)
    VALUES (?, ?, ?, ?, ?, ?)
  `).run(sessionId, patient.id, device_id, tokenHash, now, expiresAt);

  res.json({
    token,
    role: 'patient',
    patient: {
      id: patient.id,
      name: patient.name,
      language: patient.language,
      doctor_name: patient.doctor_name,
      doctor_phone: patient.doctor_phone,
    },
  });
});

router.get('/me', authMiddleware(['doctor', 'patient', 'caretaker']), (req, res) => {
  const db = getDb();
  if (req.user.role === 'doctor') {
    const doctor = db.prepare('SELECT id, email, name, phone, language FROM doctors WHERE id = ?').get(req.user.sub);
    return res.json({ role: 'doctor', user: doctor });
  }
  if (req.user.role === 'caretaker') {
    const caretaker = db.prepare('SELECT id, email, name, phone, language FROM caretakers WHERE id = ?').get(req.user.sub);
    return res.json({ role: 'caretaker', user: caretaker });
  }
  const patient = db.prepare(`
    SELECT p.id, p.name, p.language, d.name as doctor_name, d.phone as doctor_phone FROM patients p
    JOIN doctors d ON d.id = p.doctor_id WHERE p.id = ?
  `).get(req.user.sub);
  res.json({ role: 'patient', user: patient });
});

export default router;
