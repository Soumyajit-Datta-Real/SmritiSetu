import { getDb } from '../db/init.js';

const DIMENSIONS = ['memory', 'attention', 'reaction', 'pattern', 'visual', 'language', 'executive'];

function mean(nums) {
  if (!nums.length) return null;
  return nums.reduce((a, b) => a + b, 0) / nums.length;
}

export function buildPatientReport(patientId) {
  const db = getDb();
  const patient = db.prepare('SELECT id, name, paired_at, created_at FROM patients WHERE id = ?').get(patientId);
  const pairedAt = new Date(patient?.paired_at || patient?.created_at || Date.now());
  const baselineEnd = new Date(pairedAt.getTime() + 14 * 24 * 60 * 60 * 1000);
  const reports = {};

  for (const dim of DIMENSIONS) {
    const results = db.prepare(`
      SELECT gr.score, gr.timestamp FROM game_results gr
      JOIN game_definitions gd ON gd.id = gr.game_id
      WHERE gr.patient_id = ? AND gd.category = ?
      ORDER BY gr.timestamp ASC
    `).all(patientId, dim);

    if (results.length < 3) {
      reports[dim] = { status: 'insufficient_data', sessions: results.length, weeks: [], baseline: null, recent: null, deviation_pct: null };
      continue;
    }

    const baselineScores = results.filter((r) => new Date(r.timestamp) <= baselineEnd).map((r) => r.score);
    const recentCutoff = Date.now() - 7 * 24 * 60 * 60 * 1000;
    const recentScores = results.filter((r) => new Date(r.timestamp).getTime() >= recentCutoff).map((r) => r.score);
    const baseline = mean(baselineScores.length ? baselineScores : results.slice(0, Math.min(6, results.length)).map((r) => r.score));
    const recent = mean(recentScores.length ? recentScores : results.slice(-4).map((r) => r.score));
    const deviationPct = baseline ? Math.round(((recent - baseline) / baseline) * 1000) / 10 : null;

    const weeks = {};
    const now = Date.now();
    for (const r of results) {
      const weekNum = Math.min(3, Math.floor((now - new Date(r.timestamp).getTime()) / (7 * 24 * 60 * 60 * 1000)));
      if (!weeks[weekNum]) weeks[weekNum] = [];
      weeks[weekNum].push(r.score);
    }
    reports[dim] = {
      status: 'available',
      sessions: results.length,
      baseline: baseline != null ? Math.round(baseline) : null,
      recent: recent != null ? Math.round(recent) : null,
      deviation_pct: deviationPct,
      flag: deviationPct != null && deviationPct <= -15,
      weeks: Object.entries(weeks)
        .sort(([a], [b]) => b - a)
        .slice(0, 4)
        .map(([week, scores]) => ({
          week: 4 - parseInt(week, 10),
          score: Math.round(mean(scores)),
        })),
    };
  }

  const adherence = db.prepare(`
    SELECT
      SUM(CASE WHEN status = 'taken' THEN 1 ELSE 0 END) as taken,
      SUM(CASE WHEN status = 'missed' THEN 1 ELSE 0 END) as missed,
      SUM(CASE WHEN status = 'skipped' THEN 1 ELSE 0 END) as skipped,
      COUNT(*) as total
    FROM medication_logs WHERE patient_id = ? AND date(scheduled_time) >= date('now', '-28 days')
  `).get(patientId);

  const missedDays = db.prepare(`
    SELECT COUNT(*) as count FROM (
      SELECT ritual_date FROM ritual_sessions WHERE patient_id = ? AND ritual_date >= date('now', '-14 days')
    )
  `).get(patientId);

  const ritualLast14 = db.prepare(`
    SELECT COUNT(DISTINCT ritual_date) as count FROM ritual_sessions
    WHERE patient_id = ? AND ritual_date >= date('now', '-14 days') AND greeting_done = 1
  `).get(patientId).count;

  reports.activity_adherence = adherence?.total > 0
    ? { status: 'available', rate: Math.round((adherence.taken / adherence.total) * 100), ...adherence }
    : { status: 'insufficient_data' };

  reports.ritual = {
    status: ritualLast14 >= 3 ? 'available' : 'insufficient_data',
    days_completed_14: ritualLast14,
    missed_days_signal: 14 - ritualLast14,
  };

  const duskNotes = db.prepare(`
    SELECT COUNT(*) as count FROM care_notes
    WHERE patient_id = ? AND kind = 'dusk' AND created_at >= datetime('now', '-14 days')
  `).get(patientId).count;

  reports.family_signals = { dusk_notes_14: duskNotes, sessions_logged: missedDays.count };

  const flagged = DIMENSIONS.filter((d) => reports[d].flag);
  return {
    patient_id: patientId,
    patient_name: patient?.name,
    baseline_window_days: 14,
    flagged_dimensions: flagged,
    reports,
  };
}
