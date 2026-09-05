import { Router } from 'express';
import { getDb } from '../db/init.js';
import { authMiddleware } from '../middleware/auth.js';
import { buildPatientReport } from '../lib/reports.js';

const router = Router();
router.use(authMiddleware(['doctor']));

router.get('/', (req, res) => {
  const db = getDb();
  const doctorId = req.user.sub;

  const totalPatients = db.prepare('SELECT COUNT(*) as count FROM patients WHERE doctor_id = ?').get(doctorId).count;

  const pendingEmergencies = db.prepare(`
    SELECT COUNT(*) as count FROM emergency_events e
    JOIN patients p ON p.id = e.patient_id
    WHERE p.doctor_id = ? AND e.status = 'pending'
  `).get(doctorId).count;

  const recentUpdates = db.prepare(`
    SELECT 'game' as type, gr.timestamp as time, p.name as patient_name, gd.name_key as detail, gd.category
    FROM game_results gr JOIN patients p ON p.id = gr.patient_id JOIN game_definitions gd ON gd.id = gr.game_id
    WHERE p.doctor_id = ? ORDER BY gr.timestamp DESC LIMIT 8
  `).all(doctorId);

  const recentMessages = db.prepare(`
    SELECT m.*, p.name as patient_name FROM messages m
    JOIN patients p ON p.id = m.patient_id
    WHERE p.doctor_id = ? AND m.sender_role != 'doctor'
    ORDER BY m.created_at DESC LIMIT 5
  `).all(doctorId);

  const medicationOverview = db.prepare(`
    SELECT
      SUM(CASE WHEN ml.status = 'taken' THEN 1 ELSE 0 END) as taken,
      SUM(CASE WHEN ml.status = 'skipped' THEN 1 ELSE 0 END) as skipped,
      SUM(CASE WHEN ml.status = 'missed' THEN 1 ELSE 0 END) as missed
    FROM medication_logs ml
    JOIN patients p ON p.id = ml.patient_id
    WHERE p.doctor_id = ? AND date(ml.scheduled_time) >= date('now', '-7 days')
  `).get(doctorId);

  const duskNotes = db.prepare(`
    SELECT COUNT(*) as count FROM care_notes n
    JOIN patients p ON p.id = n.patient_id
    WHERE p.doctor_id = ? AND n.kind = 'dusk' AND n.created_at >= datetime('now', '-7 days')
  `).get(doctorId).count;

  const patients = db.prepare('SELECT id, name FROM patients WHERE doctor_id = ?').all(doctorId);
  const patientsNeedingAttention = [];
  for (const p of patients) {
    const report = buildPatientReport(p.id);
    const pending = db.prepare(`SELECT COUNT(*) as c FROM emergency_events WHERE patient_id = ? AND status = 'pending'`).get(p.id).c;
    if (pending || report.flagged_dimensions.length || report.reports.ritual.missed_days_signal >= 5) {
      patientsNeedingAttention.push({
        id: p.id,
        name: p.name,
        pending_emergency: pending > 0,
        flagged: report.flagged_dimensions,
        missed_ritual_days: report.reports.ritual.missed_days_signal,
      });
    }
  }

  const pendingAssignments = db.prepare(`
    SELECT COUNT(*) as count FROM game_assignments ga
    JOIN patients p ON p.id = ga.patient_id
    WHERE p.doctor_id = ? AND ga.is_active = 1
  `).get(doctorId).count;

  res.json({
    total_patients: totalPatients,
    pending_emergencies: pendingEmergencies,
    patients_needing_attention: patientsNeedingAttention,
    recent_updates: recentUpdates,
    recent_messages: recentMessages,
    pending_activities: pendingAssignments,
    dusk_notes_7: duskNotes,
    medication_overview: medicationOverview || { taken: 0, skipped: 0, missed: 0 },
    sync_status: { server_revision: parseInt(db.prepare("SELECT value FROM server_state WHERE key = 'current_revision'").get()?.value || '0', 10) },
  });
});

router.get('/reports/:patientId', (req, res) => {
  const patient = getDb().prepare('SELECT id FROM patients WHERE id = ? AND doctor_id = ?').get(req.params.patientId, req.user.sub);
  if (!patient) return res.status(404).json({ error: 'not_found' });
  res.json(buildPatientReport(req.params.patientId));
});

export default router;
