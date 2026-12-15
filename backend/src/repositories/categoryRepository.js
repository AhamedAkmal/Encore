const db = require('../database/connection');
const crypto = require('crypto');

function findAllByUserId(userId) {
  const stmt = db.prepare(`
    SELECT id, user_id, name, description, icon_name, color_code, created_at, updated_at
    FROM categories
    WHERE user_id = ? AND deleted_at IS NULL
    ORDER BY created_at DESC
  `);
  return stmt.all(userId);
}


function findByIdAndUserId(id, userId) {
  const stmt = db.prepare(`
    SELECT id, user_id, name, description, icon_name, color_code, created_at, updated_at
    FROM categories
    WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  return stmt.get(id, userId);
}


function nameExistsForUser(name, userId, excludeId = null) {
  let query = `
    SELECT id FROM categories
    WHERE user_id = ? AND LOWER(name) = LOWER(?) AND deleted_at IS NULL
  `;
  const params = [userId, name.trim()];
  
  if (excludeId) {
    query += ' AND id != ?';
    params.push(excludeId);
  }
  
  const stmt = db.prepare(query);
  return stmt.get(...params) !== undefined;
}

function create(userId, categoryData) {
  const id = crypto.randomUUID();
  const now = new Date().toISOString();
  
  const stmt = db.prepare(`
    INSERT INTO categories (id, user_id, name, description, icon_name, color_code, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `);
  
  stmt.run(
    id,
    userId,
    categoryData.name.trim(),
    categoryData.description?.trim() || null,
    categoryData.iconName?.trim() || null,
    categoryData.colorCode?.trim() || null,
    now,
    now
  );
  
  return findByIdAndUserId(id, userId);
}

function update(id, userId, categoryData) {
  const now = new Date().toISOString();
  
  const stmt = db.prepare(`
    UPDATE categories
    SET name = ?, description = ?, icon_name = ?, color_code = ?, updated_at = ?
    WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  
  const result = stmt.run(
    categoryData.name.trim(),
    categoryData.description?.trim() || null,
    categoryData.iconName?.trim() || null,
    categoryData.colorCode?.trim() || null,
    now,
    id,
    userId
  );
  
  if (result.changes === 0) return null;
  return findByIdAndUserId(id, userId);
}

function softDelete(id, userId) {
  const experienceCheck = db.prepare(`
    SELECT COUNT(*) as count FROM experiences
    WHERE category_id = ? AND deleted_at IS NULL
  `).get(id);
  
  if (experienceCheck.count > 0) {
    const error = new Error('Cannot delete category with associated experiences');
    error.statusCode = 409;
    error.code = 'CATEGORY_HAS_EXPERIENCES';
    throw error;
  }
  
  const now = new Date().toISOString();
  const stmt = db.prepare(`
    UPDATE categories SET deleted_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  
  const result = stmt.run(now, id, userId);
  return result.changes > 0;
}

module.exports = {
  findAllByUserId,
  findByIdAndUserId,
  nameExistsForUser,
  create,
  update,
  softDelete,
};