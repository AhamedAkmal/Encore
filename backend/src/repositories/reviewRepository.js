const db = require('../database/connection');
const crypto = require('crypto');

function findByExperienceAndUser(experienceId, userId, includeDeleted = false) {
  let sql = `SELECT id, experience_id, user_id, rating, comment, created_at, updated_at, deleted_at FROM reviews WHERE experience_id = ? AND user_id = ?`;
  if (!includeDeleted) sql += ` AND deleted_at IS NULL`;
  return db.prepare(sql).get(experienceId, userId);
}

function findByIdAndUser(id, userId) {
  return db.prepare(
    `SELECT id, experience_id, user_id, rating, comment, created_at, updated_at, deleted_at FROM reviews WHERE id = ? AND user_id = ?`
  ).get(id, userId);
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
    `SELECT id, experience_id, user_id, rating, comment, created_at, updated_at, deleted_at FROM reviews WHERE user_id = ? AND deleted_at IS NULL ORDER BY updated_at DESC`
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
  return findByIdAndUser(id, userId);
}

function softDelete(id, userId) {
  const now = new Date().toISOString();
  const result = db.prepare(`
    UPDATE reviews SET deleted_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `).run(now, id, userId);
  return result.changes > 0;
}

function upsertForExperience(experienceId, userId, reviewData) {
  const now = new Date().toISOString();
  const existing = findByExperienceAndUser(experienceId, userId, true); 

  if (existing) {
    db.prepare(`
      UPDATE reviews
      SET rating = ?, comment = ?, updated_at = ?, deleted_at = NULL
      WHERE id = ?
    `).run(
      reviewData.rating,
      reviewData.comment?.trim() || null,
      now,
      existing.id
    );
    return findByIdAndUser(existing.id, userId);
  }

  const id = crypto.randomUUID();
  db.prepare(`
    INSERT INTO reviews (id, experience_id, user_id, rating, comment, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `).run(
    id,
    experienceId,
    userId,
    reviewData.rating,
    reviewData.comment?.trim() || null,
    now,
    now
  );
  return findByIdAndUser(id, userId);
}

function softDeleteByExperience(experienceId, userId) {
  const now = new Date().toISOString();
  const stmt = db.prepare(`
    UPDATE reviews SET deleted_at = ? WHERE experience_id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  stmt.run(now, experienceId, userId);
}

function findForSync(userId, since) {
  const stmt = db.prepare(`
    SELECT id, experience_id, user_id, rating, comment, created_at, updated_at, deleted_at
    FROM reviews
    WHERE user_id = ? AND updated_at > ?
    ORDER BY updated_at ASC
  `);
  return stmt.all(userId, since);
}

module.exports = {
  findAllByUser,
  upsertForExperience,
  softDeleteByExperience,
  findForSync,
  findByExperienceAndUser,
  findByIdAndUser,
  verifyExperienceOwnership,
  create,
  update,
  softDelete,
};