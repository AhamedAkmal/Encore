const db = require('../database/connection');
const crypto = require('crypto');

function buildFilterWhereClause(userId, filters) {
  let where = 'WHERE e.user_id = ? AND e.deleted_at IS NULL';
  const params = [userId];

  if (filters.search) {
    where += ' AND LOWER(e.title) LIKE LOWER(?)';
    params.push(`%${filters.search}%`);
  }

  if (filters.categoryId) {
    where += ' AND e.category_id = ?';
    params.push(filters.categoryId);
  }

  if (filters.status) {
    where += ' AND e.status = ?';
    params.push(filters.status);
  }

  if (filters.favourite !== undefined && filters.favourite !== null) {
    const favValue = filters.favourite === 'true' || filters.favourite === '1' ? 1 : 0;
    where += ' AND e.is_favourite = ?';
    params.push(favValue);
  }

  return { where, params };
}

function buildOrderByClause(sortBy, sortOrder) {
  const allowedFields = ['created_at', 'updated_at', 'title', 'planned_date', 'status'];
  const field = allowedFields.includes(sortBy) ? sortBy : 'created_at';
  const order = sortOrder?.toLowerCase() === 'asc' ? 'ASC' : 'DESC';
  return `ORDER BY e.${field} ${order}`;
}

function findAllByUserId(userId, filters = {}, sortBy = 'created_at', sortOrder = 'desc') {
  const { where, params } = buildFilterWhereClause(userId, filters);
  const orderBy = buildOrderByClause(sortBy, sortOrder);

  const stmt = db.prepare(`
    SELECT e.*, c.name as category_name, c.icon_name as category_icon, c.color_code as category_color,
           r.rating as user_rating
    FROM experiences e
    LEFT JOIN categories c ON e.category_id = c.id AND c.deleted_at IS NULL
    LEFT JOIN reviews r ON r.experience_id = e.id AND r.user_id = e.user_id AND r.deleted_at IS NULL
    ${where}
    ${orderBy}
  `);

  return stmt.all(...params);
}

function findByIdAndUserId(id, userId) {
  const stmt = db.prepare(`
    SELECT e.*, c.name as category_name, c.icon_name as category_icon, c.color_code as category_color,
           r.rating as user_rating
    FROM experiences e
    LEFT JOIN categories c ON e.category_id = c.id AND c.deleted_at IS NULL
    LEFT JOIN reviews r ON r.experience_id = e.id AND r.user_id = e.user_id AND r.deleted_at IS NULL
    WHERE e.id = ? AND e.user_id = ? AND e.deleted_at IS NULL
  `);
  return stmt.get(id, userId);
}

function create(userId, experienceData) {
  const id = crypto.randomUUID();
  const now = new Date().toISOString();

  const stmt = db.prepare(`
    INSERT INTO experiences (id, user_id, category_id, title, description, status, planned_date, is_favourite, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);

  stmt.run(
    id,
    userId,
    experienceData.categoryId || null,
    experienceData.title.trim(),
    experienceData.description?.trim() || null,
    experienceData.status || 'planned',
    experienceData.plannedDate || null,
    experienceData.isFavourite ? 1 : 0,
    now,
    now
  );

  return findByIdAndUserId(id, userId);
}

function update(id, userId, experienceData) {
  const now = new Date().toISOString();

  const stmt = db.prepare(`
    UPDATE experiences
    SET category_id = ?, title = ?, description = ?, status = ?, planned_date = ?, is_favourite = ?, updated_at = ?
    WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);

  const result = stmt.run(
    experienceData.categoryId || null,
    experienceData.title.trim(),
    experienceData.description?.trim() || null,
    experienceData.status || 'planned',
    experienceData.plannedDate || null,
    experienceData.isFavourite ? 1 : 0,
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
    UPDATE experiences SET deleted_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL
  `);
  const result = stmt.run(now, id, userId);
  return result.changes > 0;
}

function verifyCategoryOwnership(categoryId, userId) {
  if (!categoryId) return true;
  const stmt = db.prepare('SELECT id FROM categories WHERE id = ? AND user_id = ? AND deleted_at IS NULL');
  return stmt.get(categoryId, userId) !== undefined;
}

function createWithId(userId, id, experienceData) {
  const now = new Date().toISOString();
  const existing = db.prepare(
    'SELECT * FROM experiences WHERE id = ? AND user_id = ?'
  ).get(id, userId);
  if (existing) {
    return findByIdAndUserId(id, userId);
  }

  const stmt = db.prepare(`
    INSERT INTO experiences (id, user_id, category_id, title, description, status, planned_date, is_favourite, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);
  stmt.run(
    id,
    userId,
    experienceData.category_id || null,
    experienceData.title.trim(),
    experienceData.description?.trim() || null,
    experienceData.status || 'planned',
    experienceData.planned_date || null,
    experienceData.is_favourite ? 1 : 0,
    now,
    now
  );
  return findByIdAndUserId(id, userId);
}

function findForSync(userId, since) {
  const stmt = db.prepare(`
    SELECT id, user_id, category_id, title, description, status, planned_date, is_favourite, created_at, updated_at, deleted_at
    FROM experiences
    WHERE user_id = ? AND updated_at > ?
    ORDER BY updated_at ASC
  `);
  return stmt.all(userId, since);
}

module.exports = {
  createWithId,
  findForSync,
  findAllByUserId,
  findByIdAndUserId,
  create,
  update,
  softDelete,
  verifyCategoryOwnership,
};