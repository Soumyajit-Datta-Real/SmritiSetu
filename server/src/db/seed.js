import { getDb, initDatabase, uuidv4, bcrypt, generatePairingCode } from './init.js';

const DEMO_DOCTOR_ID = 'demo-doctor-meera';
const DEMO_CARETAKER_ID = 'demo-caretaker-priya';
const DEMO_PATIENT_ID = 'demo-patient-ananda';

function isoDaysAgo(days, hour = 9, minute = 0) {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() - days);
  d.setUTCHours(hour, minute, 0, 0);
  return d.toISOString();
}

function dateDaysAgo(days) {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() - days);
  return d.toISOString().slice(0, 10);
}

export function seedDemoIfNeeded() {
  const db = getDb();
  const existing = db.prepare('SELECT id FROM doctors WHERE id = ?').get(DEMO_DOCTOR_ID);
  if (existing) return { seeded: false };

  const now = new Date().toISOString();
  const passwordHash = bcrypt.hashSync('demo123', 10);

  db.prepare(`
    INSERT INTO doctors (id, email, phone, password_hash, name, language, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(DEMO_DOCTOR_ID, 'meera@smritisetu.demo', '+919876543210', passwordHash, 'Dr. Meera Krishnan', 'en', isoDaysAgo(40), now);

  db.prepare(`
    INSERT INTO caretakers (id, email, phone, password_hash, name, language, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(DEMO_CARETAKER_ID, 'priya@smritisetu.demo', '+919811122233', passwordHash, 'Priya Sen', 'en', isoDaysAgo(30), now);

  const pairingCode = 'BRIDGE';
  const pairingExpires = new Date(Date.now() + 365 * 24 * 60 * 60 * 1000).toISOString();

  db.prepare(`
    INSERT INTO patients (id, doctor_id, name, pairing_code, pairing_code_expires_at, is_paired, paired_at, language, date_of_birth, notes, relationship_label, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    DEMO_PATIENT_ID,
    DEMO_DOCTOR_ID,
    'Ananda Sen',
    pairingCode,
    pairingExpires,
    isoDaysAgo(21),
    'en',
    '1948-03-12',
    'Retired schoolteacher. Prefers Bengali at home. Evening confusion reported by family.',
    'Father',
    isoDaysAgo(21),
    now,
  );

  db.prepare(`
    INSERT INTO family_memberships (id, caretaker_id, patient_id, relation, is_primary, created_at)
    VALUES (?, ?, ?, ?, 1, ?)
  `).run(uuidv4(), DEMO_CARETAKER_ID, DEMO_PATIENT_ID, 'Daughter', isoDaysAgo(20));

  const inviteCode = generatePairingCode();
  db.prepare(`
    INSERT INTO family_invites (id, patient_id, invited_by_doctor_id, name, email, code, expires_at, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    uuidv4(),
    DEMO_PATIENT_ID,
    DEMO_DOCTOR_ID,
    'Another family member',
    null,
    inviteCode,
    new Date(Date.now() + 14 * 24 * 60 * 60 * 1000).toISOString(),
    now,
  );

  const cues = [
    {
      prompt: 'Who is this person to Ananda?',
      correct: 'Priya, his daughter',
      options: ['Priya, his daughter', 'The neighbour', 'His doctor', 'A shopkeeper'],
      kind: 'person',
    },
    {
      prompt: 'What belongs in the kitchen?',
      correct: 'Steel tiffin box',
      options: ['Steel tiffin box', 'Stethoscope', 'Cricket bat', 'Postage stamp'],
      kind: 'object',
    },
    {
      prompt: 'Which is used to make chai?',
      correct: 'Kettle',
      options: ['Kettle', 'Umbrella', 'Radio', 'Slippers'],
      kind: 'object',
    },
  ];
  for (const cue of cues) {
    db.prepare(`
      INSERT INTO identity_cues (id, patient_id, prompt, correct_label, options_json, kind, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `).run(uuidv4(), DEMO_PATIENT_ID, cue.prompt, cue.correct, JSON.stringify(cue.options), cue.kind, now);
  }

  const medMorning = uuidv4();
  const medEvening = uuidv4();
  db.prepare(`
    INSERT INTO medications (id, patient_id, doctor_id, name, dosage, time_of_day, frequency, start_date, is_active, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, 'daily', ?, 1, ?, ?)
  `).run(medMorning, DEMO_PATIENT_ID, DEMO_DOCTOR_ID, 'Donepezil', '5 mg', '08:00', dateDaysAgo(21), isoDaysAgo(21), now);
  db.prepare(`
    INSERT INTO medications (id, patient_id, doctor_id, name, dosage, time_of_day, frequency, start_date, is_active, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, 'daily', ?, 1, ?, ?)
  `).run(medEvening, DEMO_PATIENT_ID, DEMO_DOCTOR_ID, 'Amlodipine', '5 mg', '20:00', dateDaysAgo(21), isoDaysAgo(21), now);

  const games = [
    'memory-cards',
    'attention-find',
    'reaction-tap',
    'pattern-sequence',
    'visual-match',
    'language-category',
    'executive-sort',
  ];
  for (const gameId of games) {
    db.prepare(`
      INSERT INTO game_assignments (id, patient_id, doctor_id, game_id, frequency, difficulty, is_active, created_at, updated_at)
      VALUES (?, ?, ?, ?, 'daily', 1, 1, ?, ?)
    `).run(uuidv4(), DEMO_PATIENT_ID, DEMO_DOCTOR_ID, gameId, isoDaysAgo(21), now);
  }

  const insertResult = db.prepare(`
    INSERT INTO game_results (id, patient_id, game_id, timestamp, duration_ms, score, accuracy, errors, attempts, difficulty, completion_status, game_version, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 'completed', '1.0.0', ?, ?)
  `);
  const insertMedLog = db.prepare(`
    INSERT INTO medication_logs (id, medication_id, patient_id, status, scheduled_time, logged_at, logged_by_role, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, 'patient', ?, ?)
  `);
  const insertRitual = db.prepare(`
    INSERT INTO ritual_sessions (id, patient_id, ritual_date, greeting_done, cue_attempted, cue_correct, created_at, updated_at)
    VALUES (?, ?, ?, 1, 1, ?, ?, ?)
  `);

  for (let day = 20; day >= 1; day--) {
    const decline = day <= 5 ? 14 : day <= 10 ? 6 : 0;
    for (let g = 0; g < games.length; g++) {
      if ((day + g) % 2 === 1 && day > 2) continue;
      const jitter = ((day * 7 + g * 13) % 9) - 4;
      const score = Math.max(42, Math.min(96, 82 - decline + jitter - g));
      const ts = isoDaysAgo(day, 9 + g, 10);
      insertResult.run(
        uuidv4(),
        DEMO_PATIENT_ID,
        games[g],
        ts,
        90000 + g * 4000,
        score,
        score / 100,
        Math.max(0, 6 - Math.round(score / 20)),
        8,
        ts,
        ts,
      );
    }

    const morningStatus = day === 2 || day === 8 ? 'missed' : 'taken';
    const eveningStatus = day === 3 ? 'skipped' : 'taken';
    insertMedLog.run(uuidv4(), medMorning, DEMO_PATIENT_ID, morningStatus, isoDaysAgo(day, 8, 0), isoDaysAgo(day, 8, 12), isoDaysAgo(day, 8, 12), isoDaysAgo(day, 8, 12));
    insertMedLog.run(uuidv4(), medEvening, DEMO_PATIENT_ID, eveningStatus, isoDaysAgo(day, 20, 0), isoDaysAgo(day, 20, 8), isoDaysAgo(day, 20, 8), isoDaysAgo(day, 20, 8));

    if (day !== 4 && day !== 11) {
      insertRitual.run(uuidv4(), DEMO_PATIENT_ID, dateDaysAgo(day), day === 6 ? 0 : 1, isoDaysAgo(day, 9, 20), isoDaysAgo(day, 9, 20));
    }
  }

  db.prepare(`
    INSERT INTO care_notes (id, patient_id, author_role, author_id, kind, body, created_at)
    VALUES (?, ?, 'caretaker', ?, 'dusk', ?, ?)
  `).run(uuidv4(), DEMO_PATIENT_ID, DEMO_CARETAKER_ID, 'More confused after sunset yesterday. Asked for school twice.', isoDaysAgo(2, 21, 15));

  db.prepare(`
    INSERT INTO care_notes (id, patient_id, author_role, author_id, kind, body, created_at)
    VALUES (?, ?, 'caretaker', ?, 'mood', ?, ?)
  `).run(uuidv4(), DEMO_PATIENT_ID, DEMO_CARETAKER_ID, 'Cheerful in the morning. Ate well.', isoDaysAgo(1, 10, 0));

  db.prepare(`
    INSERT INTO messages (id, patient_id, sender_role, sender_id, content, message_type, created_at, updated_at)
    VALUES (?, ?, 'doctor', ?, ?, 'message', ?, ?)
  `).run(uuidv4(), DEMO_PATIENT_ID, DEMO_DOCTOR_ID, 'Priya, please keep the evening tablet with dinner. We will review next visit.', isoDaysAgo(5, 11, 0), isoDaysAgo(5, 11, 0));

  db.prepare(`
    INSERT INTO messages (id, patient_id, sender_role, sender_id, content, message_type, created_at, updated_at)
    VALUES (?, ?, 'caretaker', ?, ?, 'message', ?, ?)
  `).run(uuidv4(), DEMO_PATIENT_ID, DEMO_CARETAKER_ID, 'He completed the ritual today. A little slower on the matching game.', isoDaysAgo(1, 12, 30), isoDaysAgo(1, 12, 30));

  console.log('Demo data seeded. Family invite code:', inviteCode);
  return { seeded: true, familyInviteCode: inviteCode };
}

if (process.argv[1]?.endsWith('seed.js')) {
  initDatabase();
  const result = seedDemoIfNeeded();
  console.log(result.seeded ? 'Seed complete' : 'Demo data already present');
  console.log('Clinician:  meera@smritisetu.demo / demo123');
  console.log('Family:     priya@smritisetu.demo / demo123');
  console.log('Patient pairing code: BRIDGE');
}
