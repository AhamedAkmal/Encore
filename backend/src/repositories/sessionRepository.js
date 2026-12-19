const db = require('../database/connection');
const crypto = require('crypto');

function findAllByUserId(userId) {
  const stmt = db.prepare(`
    SELECT s.*, e.title AS experience_title
    FROM session_logs s
    JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
    WHERE s.user_id = ? AND s.deleted_at IS NULL
    ORDER BY s.session_date DESC, s.created_at DESC
  `);
  return stmt.all(userId);
}

function findAllByExperienceId(experienceId, userId) {
  const stmt = db.prepare(`
    SELECT s.*, e.title AS experience_title
    FROM session_logs s
    JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
    WHERE s.experience_id = ? AND s.user_id = ? AND s.deleted_at IS NULL
    ORDER BY s.session_date DESC, s.created_at DESC
  `);
  return stmt.all(experienceId, userId);
}

function findByIdAndUserId(id, userId) {
  const stmt = db.prepare(`
    SELECT s.*, e.title AS experience_title
    FROM session_logs s
    JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
    WHERE s.id = ? AND s.user_id = ? AND s.deleted_at IS NULL
  `);
  return stmt.get(id, userId);
}

function verifyExperienceOwnership(experienceId, userId) {
  const stmt = db.prepare(`
    SELECT id FROM experiences WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  return stmt.get(experienceId, userId) !== undefined;
}

function create(userId, data) {
  const id = crypto.randomUUID();
  const now = new Date().toISOString();

  const stmt = db.prepare(`
    INSERT INTO session_logs (id, experience_id, user_id, session_date, duration_minutes, mood_rating, notes, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);

  stmt.run(
    id,
    data.experienceId,
    userId,
    data.sessionDate,
    data.durationMinutes ?? null,
    data.moodRating ?? null,
    data.notes?.trim() || null,
    now,
    now
  );

  return findByIdAndUserId(id, userId);
}

function update(id, userId, data) {
  const now = new Date().toISOString();

  const stmt = db.prepare(`
    UPDATE session_logs
    SET session_date = ?, duration_minutes = ?, mood_rating = ?, notes = ?, updated_at = ?
    WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);

  const result = stmt.run(
    data.sessionDate,
    data.durationMinutes ?? null,
    data.moodRating ?? null,
    data.notes?.trim() || null,
    now,
    id,
    userId
  );

  if (result.changes === 0) return null;
  return findByIdAndUserId(id, userId);
}

function softDelete(id, userId) {
  const now = new Date().toISOString();
  const stmt = db.prepare(`
    UPDATE session_logs SET deleted_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  const result = stmt.run(now, id, userId);
  return result.changes > 0;
}

function createWithId(userId, id, sessionData) {
  const now = new Date().toISOString();
  const existing = db.prepare(
    'SELECT * FROM session_logs WHERE id = ? AND user_id = ?'
  ).get(id, userId);
  if (existing) {
    return findByIdAndUserId(id, userId);
  }

  const stmt = db.prepare(`
    INSERT INTO session_logs (id, experience_id, user_id, session_date, duration_minutes, mood_rating, notes, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);
  stmt.run(
    id,
    sessionData.experience_id,
    userId,
    sessionData.session_date,
    sessionData.duration_minutes || null,
    sessionData.mood_rating || null,
    sessionData.notes?.trim() || null,
    now,
    now
  );
  return findByIdAndUserId(id, userId);
}

function findForSync(userId, since) {
  const stmt = db.prepare(`
    SELECT id, experience_id, user_id, session_date, duration_minutes, mood_rating, notes, created_at, updated_at, deleted_at
    FROM session_logs
    WHERE user_id = ? AND updated_at > ?
    ORDER BY updated_at ASC
  `);
  return stmt.all(userId, since);
}

module.exports = {
  createWithId,
  findForSync,
  findAllByUserId,
  findAllByExperienceId,
  findByIdAndUserId,
  verifyExperienceOwnership,
  create,
  update,
  softDelete,
};