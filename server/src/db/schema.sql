-- Smriti Setu Cloud Database Schema

CREATE TABLE IF NOT EXISTS doctors (
  id TEXT PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  password_hash TEXT NOT NULL,
  name TEXT NOT NULL,
  language TEXT DEFAULT 'en',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS caretakers (
  id TEXT PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  password_hash TEXT NOT NULL,
  name TEXT NOT NULL,
  language TEXT DEFAULT 'en',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS patients (
  id TEXT PRIMARY KEY,
  doctor_id TEXT NOT NULL REFERENCES doctors(id),
  name TEXT NOT NULL,
  pairing_code TEXT UNIQUE,
  pairing_code_expires_at TEXT,
  is_paired INTEGER DEFAULT 0,
  paired_at TEXT,
  language TEXT DEFAULT 'en',
  date_of_birth TEXT,
  notes TEXT,
  relationship_label TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS family_memberships (
  id TEXT PRIMARY KEY,
  caretaker_id TEXT NOT NULL REFERENCES caretakers(id),
  patient_id TEXT NOT NULL REFERENCES patients(id),
  relation TEXT DEFAULT 'family',
  is_primary INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  UNIQUE(caretaker_id, patient_id)
);

CREATE TABLE IF NOT EXISTS family_invites (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  invited_by_doctor_id TEXT NOT NULL REFERENCES doctors(id),
  name TEXT,
  email TEXT,
  code TEXT UNIQUE NOT NULL,
  expires_at TEXT NOT NULL,
  used_at TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS patient_sessions (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  device_id TEXT NOT NULL,
  token_hash TEXT NOT NULL,
  created_at TEXT NOT NULL,
  expires_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS game_definitions (
  id TEXT PRIMARY KEY,
  category TEXT NOT NULL,
  name_key TEXT NOT NULL,
  description_key TEXT NOT NULL,
  version TEXT NOT NULL,
  difficulty_levels INTEGER DEFAULT 3,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS game_assignments (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  doctor_id TEXT NOT NULL REFERENCES doctors(id),
  game_id TEXT NOT NULL REFERENCES game_definitions(id),
  scheduled_date TEXT,
  frequency TEXT DEFAULT 'daily',
  difficulty INTEGER DEFAULT 1,
  is_active INTEGER DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS game_results (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  game_id TEXT NOT NULL,
  assignment_id TEXT,
  timestamp TEXT NOT NULL,
  duration_ms INTEGER NOT NULL,
  score REAL NOT NULL,
  accuracy REAL,
  errors INTEGER DEFAULT 0,
  attempts INTEGER DEFAULT 1,
  difficulty INTEGER DEFAULT 1,
  completion_status TEXT NOT NULL,
  game_version TEXT NOT NULL,
  sync_status TEXT DEFAULT 'synced',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS medications (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  doctor_id TEXT NOT NULL REFERENCES doctors(id),
  name TEXT NOT NULL,
  dosage TEXT NOT NULL,
  time_of_day TEXT NOT NULL,
  frequency TEXT NOT NULL,
  start_date TEXT NOT NULL,
  end_date TEXT,
  is_active INTEGER DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS medication_logs (
  id TEXT PRIMARY KEY,
  medication_id TEXT NOT NULL REFERENCES medications(id),
  patient_id TEXT NOT NULL REFERENCES patients(id),
  status TEXT NOT NULL,
  scheduled_time TEXT NOT NULL,
  logged_at TEXT NOT NULL,
  logged_by_role TEXT DEFAULT 'patient',
  sync_status TEXT DEFAULT 'synced',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS messages (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  sender_role TEXT NOT NULL,
  sender_id TEXT NOT NULL,
  content TEXT NOT NULL,
  message_type TEXT DEFAULT 'message',
  is_read INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS emergency_events (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  triggered_at TEXT NOT NULL,
  status TEXT DEFAULT 'pending',
  acknowledged_at TEXT,
  acknowledged_by TEXT,
  notes TEXT,
  sync_status TEXT DEFAULT 'synced',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS identity_cues (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  prompt TEXT NOT NULL,
  correct_label TEXT NOT NULL,
  options_json TEXT NOT NULL,
  kind TEXT DEFAULT 'person',
  is_active INTEGER DEFAULT 1,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS care_notes (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  author_role TEXT NOT NULL,
  author_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  body TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS ritual_sessions (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  ritual_date TEXT NOT NULL,
  greeting_done INTEGER DEFAULT 0,
  cue_attempted INTEGER DEFAULT 0,
  cue_correct INTEGER DEFAULT 0,
  game_result_id TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  UNIQUE(patient_id, ritual_date)
);

CREATE TABLE IF NOT EXISTS sync_revisions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  operation TEXT NOT NULL,
  payload TEXT NOT NULL,
  revision INTEGER NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS server_state (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_patients_doctor ON patients(doctor_id);
CREATE INDEX IF NOT EXISTS idx_game_results_patient ON game_results(patient_id);
CREATE INDEX IF NOT EXISTS idx_medications_patient ON medications(patient_id);
CREATE INDEX IF NOT EXISTS idx_messages_patient ON messages(patient_id);
CREATE INDEX IF NOT EXISTS idx_sync_revisions_revision ON sync_revisions(revision);
CREATE INDEX IF NOT EXISTS idx_emergency_patient ON emergency_events(patient_id);
CREATE INDEX IF NOT EXISTS idx_memberships_caretaker ON family_memberships(caretaker_id);
CREATE INDEX IF NOT EXISTS idx_memberships_patient ON family_memberships(patient_id);
CREATE INDEX IF NOT EXISTS idx_notes_patient ON care_notes(patient_id);
CREATE INDEX IF NOT EXISTS idx_cues_patient ON identity_cues(patient_id);
