const db = require('../src/database/connection');

try {
  const tableInfo = db.prepare(`PRAGMA table_info(session_logs)`).all();

  console.log('=== session_logs table schema ===');
  tableInfo.forEach(col => {
    console.log(`  ${col.name} | ${col.type} | NOT NULL: ${col.notnull ? 'YES' : 'NO'} | DEFAULT: ${col.dflt_value || 'none'} | PK: ${col.pk ? 'YES' : 'NO'}`);
  });

  const indexes = db.prepare(`PRAGMA index_list(session_logs)`).all();
  console.log('\n=== session_logs indexes ===');
  indexes.forEach(idx => console.log(`  ${idx.name} | UNIQUE: ${idx.unique ? 'YES' : 'NO'}`));

  const foreignKeys = db.prepare(`PRAGMA foreign_key_list(session_logs)`).all();
  console.log('\n=== session_logs foreign keys ===');
  foreignKeys.forEach(fk => console.log(`  ${fk.from} -> ${fk.table}.${fk.to} | ON DELETE: ${fk.on_delete}`));

  const columnNames = tableInfo.map(c => c.name);
  const required = [
    'id', 'experience_id', 'user_id', 'session_date',
    'duration_minutes', 'mood_rating', 'notes',
    'created_at', 'updated_at', 'deleted_at',
  ];
  const missing = required.filter(r => !columnNames.includes(r));

  if (missing.length > 0) {
    console.error(`\n✗ FAIL: Missing required columns: ${missing.join(', ')}`);
    process.exit(1);
  }

  const tableSql = db.prepare(`SELECT sql FROM sqlite_master WHERE type='table' AND name='session_logs'`).get();
  console.log('\n=== table DDL ===');
  console.log(tableSql.sql);

  console.log('\n✓ PASS: session_logs table exists with all required fields');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Schema inspection failed:', error.message);
  process.exit(1);
}