const db = require('../database/connection');
const crypto = require('crypto');

function findByExperienceAndUser(experienceId, userId, includeDeleted = false) {
  let sql = `SELECT * FROM reviews WHERE experience_id = ? AND user_id = ?`;
  if (!includeDeleted) sql += ` AND deleted_at IS NULL`;
  return db.prepare(sql).get(experienceId, userId);
}

function verifyExperienceOwnership(experienceId, userId) {
  const stmt = db.prepare(`
    SELECT id FROM experiences WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  return stmt.get(experienceId, userId) !== undefined;
}

function create(userId, experienceId, data) {
  const id = crypto.randomUUID();
  const now = new Date().toISOString();

  db.prepare(`
    INSERT INTO reviews (id, experience_id, user_id, rating, comment, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `).run(id, experienceId, userId, data.rating, data.comment?.trim() || null, now, now);

  return findByExperienceAndUser(experienceId, userId);
}

function findAllByUser(userId) {
  const stmt = db.prepare(
    `SELECT * FROM reviews WHERE user_id = ? AND deleted_at IS NULL ORDER BY updated_at DESC`
  );
  return stmt.all(userId);
}

function update(id, userId, data, revive = false) {
  const now = new Date().toISOString();
  const sql = revive
    ? `UPDATE reviews SET rating = ?, comment = ?, deleted_at = NULL, updated_at = ? WHERE id = ? AND user_id = ?`
    : `UPDATE reviews SET rating = ?, comment = ?, updated_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL`;

  const result = db.prepare(sql).run(data.rating, data.comment?.trim() || null, now, id, userId);
  if (result.changes === 0) return null;
  return db.prepare(`SELECT * FROM reviews WHERE id = ?`).get(id);
}

function softDelete(id, userId) {
  const now = new Date().toISOString();
  const result = db.prepare(`
    UPDATE reviews SET deleted_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `).run(now, id, userId);
  return result.changes > 0;
}

module.exports = {
  findByExperienceAndUser,
  verifyExperienceOwnership,
  create,
  update,
  softDelete,
};