const db = require('../src/database/connection');

try {
  const tableInfo = db.prepare(`PRAGMA table_info(users)`).all();
  
  console.log('=== users table schema ===');
  tableInfo.forEach(col => {
    console.log(`  ${col.name} | ${col.type} | NOT NULL: ${col.notnull ? 'YES' : 'NO'} | DEFAULT: ${col.dflt_value || 'none'} | PK: ${col.pk ? 'YES' : 'NO'}`);
  });

  // Check unique constraint on email
  const indexes = db.prepare(`PRAGMA index_list(users)`).all();
  console.log('\n=== users table indexes ===');
  indexes.forEach(idx => {
    console.log(`  ${idx.name} | UNIQUE: ${idx.unique ? 'YES' : 'NO'}`);
  });

  // Verify required fields exist
  const columnNames = tableInfo.map(c => c.name);
  const required = ['id', 'email', 'password_hash', 'display_name', 'created_at', 'updated_at'];
  const missing = required.filter(r => !columnNames.includes(r));

  if (missing.length > 0) {
    console.error(`\n✗ FAIL: Missing required columns: ${missing.join(', ')}`);
    process.exit(1);
  }

  console.log('\n✓ PASS: users table has all required authentication fields');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Schema inspection failed:', error.message);
  process.exit(1);
}