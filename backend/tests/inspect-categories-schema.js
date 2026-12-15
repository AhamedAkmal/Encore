const db = require('../src/database/connection');

try {
  const tableInfo = db.prepare(`PRAGMA table_info(categories)`).all();
  
  console.log('=== categories table schema ===');
  tableInfo.forEach(col => {
    console.log(`  ${col.name} | ${col.type} | NOT NULL: ${col.notnull ? 'YES' : 'NO'} | DEFAULT: ${col.dflt_value || 'none'} | PK: ${col.pk ? 'YES' : 'NO'}`);
  });

  // Check indexes and constraints
  const indexes = db.prepare(`PRAGMA index_list(categories)`).all();
  console.log('\n=== categories table indexes ===');
  indexes.forEach(idx => {
    console.log(`  ${idx.name} | UNIQUE: ${idx.unique ? 'YES' : 'NO'}`);
  });

  // Check foreign keys
  const foreignKeys = db.prepare(`PRAGMA foreign_key_list(categories)`).all();
  console.log('\n=== categories foreign keys ===');
  foreignKeys.forEach(fk => {
    console.log(`  ${fk.from} -> ${fk.table}.${fk.to} | ON DELETE: ${fk.on_delete}`);
  });

  // Verify required fields exist
  const columnNames = tableInfo.map(c => c.name);
  const required = ['id', 'user_id', 'name', 'created_at', 'updated_at'];
  const missing = required.filter(r => !columnNames.includes(r));

  if (missing.length > 0) {
    console.error(`\n✗ FAIL: Missing required columns: ${missing.join(', ')}`);
    process.exit(1);
  }

  console.log('\n✓ PASS: categories table has all required fields for user-owned categories');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Schema inspection failed:', error.message);
  process.exit(1);
}