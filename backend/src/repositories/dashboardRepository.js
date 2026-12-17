const db = require('../database/connection');

function getStatistics(userId) {
  const stmt = db.prepare(`
    SELECT
      COUNT(*) AS total_experiences,
      COALESCE(SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END), 0) AS completed_experiences,
      COALESCE(SUM(CASE WHEN status = 'planned' THEN 1 ELSE 0 END), 0) AS planned_experiences
    FROM experiences
    WHERE user_id = ? AND deleted_at IS NULL
  `);
  return stmt.get(userId);
}

function getAverageRating(userId) {
  const stmt = db.prepare(`
    SELECT AVG(rating) AS average_rating
    FROM reviews
    WHERE user_id = ? AND deleted_at IS NULL
  `);
  const row = stmt.get(userId);
  return row && row.average_rating !== null ? row.average_rating : null;
}

function getRecentSessions(userId, limit = 5) {
  const stmt = db.prepare(`
    SELECT s.id, s.experience_id, s.session_date, s.duration_minutes, s.mood_rating,
           e.title AS experience_title
    FROM session_logs s
    JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
    WHERE s.user_id = ? AND s.deleted_at IS NULL
    ORDER BY s.session_date DESC, s.created_at DESC
    LIMIT ?
  `);
  return stmt.all(userId, limit);
}

module.exports = { getStatistics, getAverageRating, getRecentSessions };