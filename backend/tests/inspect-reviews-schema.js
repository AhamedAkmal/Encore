const db = require('../src/database/connection');

try {
  const tableInfo = db.prepare(`PRAGMA table_info(reviews)`).all();

  console.log('=== reviews table schema ===');
  tableInfo.forEach(col => {
    console.log(`  ${col.name} | ${col.type} | NOT NULL: ${col.notnull ? 'YES' : 'NO'} | DEFAULT: ${col.dflt_value || 'none'} | PK: ${col.pk ? 'YES' : 'NO'}`);
  });

  const indexes = db.prepare(`PRAGMA index_list(reviews)`).all();
  console.log('\n=== reviews indexes ===');
  indexes.forEach(idx => console.log(`  ${idx.name} | UNIQUE: ${idx.unique ? 'YES' : 'NO'}`));

  for (const idx of indexes.filter(i => i.unique)) {
    const cols = db.prepare(`PRAGMA index_info('${idx.name}')`).all();
    console.log(`  ${idx.name} columns: ${cols.map(c => c.name).join(', ')}`);
  }

  const foreignKeys = db.prepare(`PRAGMA foreign_key_list(reviews)`).all();
  console.log('\n=== reviews foreign keys ===');
  foreignKeys.forEach(fk => console.log(`  ${fk.from} -> ${fk.table}.${fk.to} | ON DELETE: ${fk.on_delete}`));

  const columnNames = tableInfo.map(c => c.name);
  const required = ['id', 'experience_id', 'user_id', 'rating', 'comment', 'created_at', 'updated_at', 'deleted_at'];
  const missing = required.filter(r => !columnNames.includes(r));

  if (missing.length > 0) {
    console.error(`\n✗ FAIL: Missing required columns: ${missing.join(', ')}`);
    process.exit(1);
  }

  const tableSql = db.prepare(`SELECT sql FROM sqlite_master WHERE type='table' AND name='reviews'`).get();
  console.log('\n=== table DDL ===');
  console.log(tableSql.sql);

  const indexSql = db.prepare(`SELECT sql FROM sqlite_master WHERE type='index' AND tbl_name='reviews' AND sql IS NOT NULL`).all();
  console.log('\n=== custom index DDL ===');
  indexSql.forEach(i => console.log(i.sql));

  console.log('\n✓ PASS: reviews table exists with all required fields');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Schema inspection failed:', error.message);
  process.exit(1);
}