import { createRequire } from 'module';
import { readFileSync, mkdirSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
import { v4 as uuidv4 } from 'uuid';
import bcrypt from 'bcryptjs';

const require = createRequire(import.meta.url);

const __dirname = dirname(fileURLToPath(import.meta.url));
const DB_PATH = process.env.DB_PATH || join(__dirname, '../../data/smriti-setu.db');

let db;

function createDatabaseInstance(filePath) {
  try {
    const BetterSqlite3 = require('better-sqlite3');
    const instance = new BetterSqlite3(filePath);
    instance.pragma('journal_mode = WAL');
    instance.pragma('foreign_keys = ON');
    return instance;
  } catch {
    const { DatabaseSync } = require('node:sqlite');
    const instance = new DatabaseSync(filePath);
    instance.exec('PRAGMA journal_mode = WAL;');
    instance.exec('PRAGMA foreign_keys = ON;');
    if (!instance.pragma) {
      instance.pragma = (str) => instance.exec(`PRAGMA ${str};`);
    }
    return instance;
  }
}

export function getDb() {
  if (!db) {
    mkdirSync(dirname(DB_PATH), { recursive: true });
    db = createDatabaseInstance(DB_PATH);
  }
  return db;
}

function ensureColumn(database, table, column, ddl) {
  const cols = database.prepare(`PRAGMA table_info(${table})`).all();
  if (!cols.some((c) => c.name === column)) {
    database.exec(`ALTER TABLE ${table} ADD COLUMN ${ddl}`);
  }
}

function migrate(database) {
  ensureColumn(database, 'patients', 'paired_at', 'paired_at TEXT');
  ensureColumn(database, 'patients', 'relationship_label', 'relationship_label TEXT');
  ensureColumn(database, 'medication_logs', 'logged_by_role', "logged_by_role TEXT DEFAULT 'patient'");
}

export function initDatabase() {
  const database = getDb();
  const schema = readFileSync(join(__dirname, 'schema.sql'), 'utf8');
  database.exec(schema);
  migrate(database);

  const revision = database.prepare('SELECT value FROM server_state WHERE key = ?').get('current_revision');
  if (!revision) {
    database.prepare('INSERT INTO server_state (key, value) VALUES (?, ?)').run('current_revision', '0');
    seedGameDefinitions(database);
  }
  return database;
}

function seedGameDefinitions(db) {
  const games = [
    { id: 'memory-cards', category: 'memory', name_key: 'game_memory_cards', description_key: 'game_memory_cards_desc', version: '1.0.0' },
    { id: 'attention-find', category: 'attention', name_key: 'game_attention_find', description_key: 'game_attention_find_desc', version: '1.0.0' },
    { id: 'reaction-tap', category: 'reaction', name_key: 'game_reaction_tap', description_key: 'game_reaction_tap_desc', version: '1.0.0' },
    { id: 'pattern-sequence', category: 'pattern', name_key: 'game_pattern_sequence', description_key: 'game_pattern_sequence_desc', version: '1.0.0' },
    { id: 'visual-match', category: 'visual', name_key: 'game_visual_match', description_key: 'game_visual_match_desc', version: '1.0.0' },
    { id: 'language-category', category: 'language', name_key: 'game_language_category', description_key: 'game_language_category_desc', version: '1.0.0' },
    { id: 'executive-sort', category: 'executive', name_key: 'game_executive_sort', description_key: 'game_executive_sort_desc', version: '1.0.0' },
  ];
  const now = new Date().toISOString();
  const insert = db.prepare(`
    INSERT OR IGNORE INTO game_definitions (id, category, name_key, description_key, version, created_at)
    VALUES (?, ?, ?, ?, ?, ?)
  `);
  for (const g of games) {
    insert.run(g.id, g.category, g.name_key, g.description_key, g.version, now);
  }
}

export function getCurrentRevision() {
  const row = getDb().prepare('SELECT value FROM server_state WHERE key = ?').get('current_revision');
  return parseInt(row?.value || '0', 10);
}

export function incrementRevision(entityType, entityId, operation, payload) {
  const db = getDb();
  const now = new Date().toISOString();
  const current = getCurrentRevision();
  const newRevision = current + 1;
  db.prepare('UPDATE server_state SET value = ? WHERE key = ?').run(String(newRevision), 'current_revision');
  db.prepare(`
    INSERT INTO sync_revisions (entity_type, entity_id, operation, payload, revision, created_at)
    VALUES (?, ?, ?, ?, ?, ?)
  `).run(entityType, entityId, operation, JSON.stringify(payload), newRevision, now);
  return newRevision;
}

export function generatePairingCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let code = '';
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

export { uuidv4, bcrypt };

if (process.argv[1]?.endsWith('init.js')) {
  initDatabase();
  console.log('Database initialized at', DB_PATH);
}
