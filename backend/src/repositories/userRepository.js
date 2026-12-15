const db = require('../database/connection');
const crypto = require('crypto');

function findByEmail(email) {
  const stmt = db.prepare('SELECT * FROM users WHERE email = ?');
  return stmt.get(email.toLowerCase().trim());
}

function findById(id) {
  const stmt = db.prepare('SELECT * FROM users WHERE id = ?');
  return stmt.get(id);
}

function create(userData) {
  const id = crypto.randomUUID();
  const now = new Date().toISOString();
  
  const stmt = db.prepare(`
    INSERT INTO users (id, email, password_hash, display_name, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?)
  `);
  
  stmt.run(
    id,
    userData.email.toLowerCase().trim(),
    userData.passwordHash,
    userData.displayName.trim(),
    now,
    now
  );
  
  return findById(id);
}

function emailExists(email) {
  const user = findByEmail(email);
  return user !== undefined && user !== null;
}

module.exports = { findByEmail, findById, create, emailExists };