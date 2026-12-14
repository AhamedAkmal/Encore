const db = require('../src/database/connection');

try {
  // Check all tables exist
  const tables = db.prepare(`
    SELECT name FROM sqlite_master 
    WHERE type='table' AND name NOT LIKE 'sqlite_%'
    ORDER BY name
  `).all();

  const expectedTables = ['categories', 'experiences', 'reviews', 'session_logs', 'users'];
  const tableNames = tables.map(t => t.name);

  console.log('Tables found:', tableNames.join(', '));

  for (const expected of expectedTables) {
    if (!tableNames.includes(expected)) {
      console.error(`✗ FAIL: Missing table '${expected}'`);
      process.exit(1);
    }
  }

  // Verify foreign keys are enforced
  const fkCheck = db.pragma('foreign_key_list(experiences)');
  if (fkCheck.length < 2) {
    console.error('✗ FAIL: experiences table missing foreign keys');
    process.exit(1);
  }

  // Verify unique constraint on reviews
  const reviewIndexes = db.prepare(`
    SELECT sql FROM sqlite_master 
    WHERE type='index' AND tbl_name='reviews' AND sql LIKE '%UNIQUE%'
  `).all();
  
  // Check the table creation SQL for UNIQUE constraint
  const reviewTableSql = db.prepare(`
    SELECT sql FROM sqlite_master WHERE type='table' AND name='reviews'
  `).get();

  if (!reviewTableSql.sql.includes('UNIQUE(experience_id, user_id)')) {
    console.error('✗ FAIL: reviews table missing UNIQUE(experience_id, user_id) constraint');
    process.exit(1);
  }

  console.log('✓ PASS: All tables created with correct constraints');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Schema test failed:', error.message);
  process.exit(1);
}