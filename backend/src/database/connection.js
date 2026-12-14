const Database = require('better-sqlite3');
const path = require('path');
const config = require('../config/env');

// Resolve database path relative to backend root
const dbPath = path.resolve(__dirname, '../../', config.databasePath);

// Ensure data directory exists
const fs = require('fs');
const dataDir = path.dirname(dbPath);
if (!fs.existsSync(dataDir)) {
  fs.mkdirSync(dataDir, { recursive: true });
}

// Create database connection
const db = new Database(dbPath);

// Enable foreign keys and WAL mode for better concurrency
db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');

console.log(`✓ Database initialized at: ${dbPath}`);

module.exports = db;