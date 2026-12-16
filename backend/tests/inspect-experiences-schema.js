const db = require('../src/database/connection');

try {
  const tableInfo = db.prepare(`PRAGMA table_info(experiences)`).all();
  
  console.log('=== experiences table schema ===');
  tableInfo.forEach(col => {
    console.log(`  ${col.name} | ${col.type} | NOT NULL: ${col.notnull ? 'YES' : 'NO'} | DEFAULT: ${col.dflt_value || 'none'} | PK: ${col.pk ? 'YES' : 'NO'}`);
  });

  const indexes = db.prepare(`PRAGMA index_list(experiences)`).all();
  console.log('\n=== experiences table indexes ===');
  indexes.forEach(idx => {
    console.log(`  ${idx.name} | UNIQUE: ${idx.unique ? 'YES' : 'NO'}`);
  });

  const foreignKeys = db.prepare(`PRAGMA foreign_key_list(experiences)`).all();
  console.log('\n=== experiences foreign keys ===');
  foreignKeys.forEach(fk => {
    console.log(`  ${fk.from} -> ${fk.table}.${fk.to} | ON DELETE: ${fk.on_delete}`);
  });

  const columnNames = tableInfo.map(c => c.name);
  const required = [
    'id', 'user_id', 'category_id', 'title', 'description', 
    'status', 'planned_date', 'is_favourite', 'created_at', 
    'updated_at', 'deleted_at', 'client_id'
  ];
  const missing = required.filter(r => !columnNames.includes(r));

  if (missing.length > 0) {
    console.error(`\n✗ FAIL: Missing required columns: ${missing.join(', ')}`);
    process.exit(1);
  }

  const tableSql = db.prepare(`SELECT sql FROM sqlite_master WHERE type='table' AND name='experiences'`).get();
  if (!tableSql.sql.includes("CHECK(status IN ('planned', 'in_progress', 'completed', 'dropped'))")) {
    console.error('\n✗ FAIL: Missing status CHECK constraint');
    process.exit(1);
  }

  const favCol = tableInfo.find(c => c.name === 'is_favourite');
  if (!favCol || !favCol.dflt_value || !favCol.dflt_value.includes('0')) {
    console.error('\n✗ FAIL: is_favourite must default to 0 (false)');
    process.exit(1);
  }

  console.log('\n✓ PASS: experiences table matches Module 05 specification');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Schema inspection failed:', error.message);
  process.exit(1);
}