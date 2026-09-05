import { Router } from 'express';
import zlib from 'zlib';
import { promisify } from 'util';
import { getDb, getCurrentRevision, incrementRevision } from '../db/init.js';
import { authMiddleware, assertDoctorOwnsPatient } from '../middleware/auth.js';

const gzip = promisify(zlib.gzip);
const gunzip = promisify(zlib.gunzip);
const router = Router();

router.use(authMiddleware(['doctor', 'patient']));

router.get('/status', (req, res) => {
  res.json({
    server_revision: getCurrentRevision(),
    server_time: new Date().toISOString(),
  });
});

router.post('/push', async (req, res) => {
  const { last_server_revision, uploads, compressed } = req.body;
  let uploadItems = uploads || [];

  if (compressed && typeof uploads === 'string') {
    try {
      const buf = Buffer.from(uploads, 'base64');
      const decompressed = await gunzip(buf);
      uploadItems = JSON.parse(decompressed.toString());
    } catch {
      return res.status(400).json({ error: 'invalid_payload' });
    }
  }

  const db = getDb();
  const results = { synced: [], failed: [] };
  const patientId = req.user.role === 'patient' ? req.user.sub : null;

  for (const item of uploadItems) {
    try {
      await processUpload(db, item, req.user, patientId);
      results.synced.push(item.id);
    } catch (e) {
      results.failed.push({ id: item.id, error: e.message });
    }
  }

  const sinceRevision = last_server_revision || 0;
  const downloads = getDeltaChanges(db, req.user, sinceRevision);

  res.json({
    server_revision: getCurrentRevision(),
    synced: results.synced,
    failed: results.failed,
    downloads,
  });
});

router.get('/pull', (req, res) => {
  const sinceRevision = parseInt(req.query.since || '0', 10);
  const downloads = getDeltaChanges(getDb(), req.user, sinceRevision);
  res.json({
    server_revision: getCurrentRevision(),
    downloads,
  });
});

function getDeltaChanges(db, user, sinceRevision) {
  const changes = db.prepare(`
    SELECT entity_type, entity_id, operation, payload, revision, created_at
    FROM sync_revisions WHERE revision > ? ORDER BY revision ASC LIMIT 500
  `).all(sinceRevision);

  if (user.role === 'doctor') {
    const patientIds = db.prepare('SELECT id FROM patients WHERE doctor_id = ?').all(user.sub).map(p => p.id);
    return changes.filter(c => {
      const payload = JSON.parse(c.payload);
      return payload.doctor_id === user.sub ||
        patientIds.includes(payload.patient_id) ||
        ['game_definition'].includes(c.entity_type);
    }).map(c => ({ ...c, payload: JSON.parse(c.payload) }));
  }

  return changes.filter(c => {
    const payload = JSON.parse(c.payload);
    return payload.patient_id === user.sub || c.entity_type === 'game_definition';
  }).map(c => ({ ...c, payload: JSON.parse(c.payload) }));
}

async function processUpload(db, item, user, patientId) {
  const { entity_type, data } = item;
  const now = new Date().toISOString();

  switch (entity_type) {
    case 'game_result': {
      if (user.role !== 'patient') throw new Error('Forbidden');
      const existing = db.prepare('SELECT id FROM game_results WHERE id = ?').get(data.id);
      if (existing) return;
      db.prepare(`
        INSERT INTO game_results (id, patient_id, game_id, assignment_id, timestamp, duration_ms, score, accuracy, errors, attempts, difficulty, completion_status, game_version, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `).run(data.id, user.sub, data.game_id, data.assignment_id, data.timestamp, data.duration_ms, data.score, data.accuracy, data.errors, data.attempts, data.difficulty, data.completion_status, data.game_version, now, now);
      incrementRevision('game_result', data.id, 'create', { ...data, patient_id: user.sub });
      break;
    }
    case 'medication_log': {
      if (user.role !== 'patient') throw new Error('Forbidden');
      const existing = db.prepare('SELECT id FROM medication_logs WHERE id = ?').get(data.id);
      if (existing) return;
      db.prepare(`
        INSERT INTO medication_logs (id, medication_id, patient_id, status, scheduled_time, logged_at, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      `).run(data.id, data.medication_id, user.sub, data.status, data.scheduled_time, data.logged_at, now, now);
      incrementRevision('medication_log', data.id, 'create', { ...data, patient_id: user.sub });
      break;
    }
    case 'message': {
      const pid = user.role === 'patient' ? user.sub : data.patient_id;
      if (user.role === 'doctor') assertDoctorOwnsPatient(user.sub, pid);
      const existing = db.prepare('SELECT id FROM messages WHERE id = ?').get(data.id);
      if (existing) return;
      db.prepare(`
        INSERT INTO messages (id, patient_id, sender_role, sender_id, content, message_type, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      `).run(data.id, pid, data.sender_role, data.sender_id, data.content, data.message_type || 'message', data.created_at || now, now);
      incrementRevision('message', data.id, 'create', { ...data, patient_id: pid });
      break;
    }
    case 'emergency': {
      if (user.role !== 'patient') throw new Error('Forbidden');
      const existing = db.prepare('SELECT id FROM emergency_events WHERE id = ?').get(data.id);
      if (existing) return;
      db.prepare(`
        INSERT INTO emergency_events (id, patient_id, triggered_at, status, notes, created_at, updated_at)
        VALUES (?, ?, ?, 'pending', ?, ?, ?)
      `).run(data.id, user.sub, data.triggered_at, data.notes, now, now);
      incrementRevision('emergency', data.id, 'create', { id: data.id, patient_id: user.sub, priority: 'high' });
      break;
    }
    default:
      throw new Error(`Unknown entity type: ${entity_type}`);
  }
}

export default router;
