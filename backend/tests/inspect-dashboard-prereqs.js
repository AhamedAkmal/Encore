const db = require('../src/database/connection');

try {
  const syncTable = db.prepare(`SELECT name FROM sqlite_master WHERE type='table' AND name='sync_queue'`).get();
  console.log(syncTable
    ? 'sync_queue table EXISTS (reserved for Modules 09-10; dashboard will return null until then)'
    : 'sync_queue table does NOT exist (dashboard will return null for pendingSyncCount)');

  for (const table of ['experiences', 'reviews', 'session_logs']) {
    const t = db.prepare(`SELECT name FROM sqlite_master WHERE type='table' AND name=?`).get(table);
    if (!t) { console.error(`✗ FAIL: missing table ${table}`); process.exit(1); }
    console.log(`✓ ${table} table present for aggregation`);
  }

  console.log('\n✓ PASS: dashboard prerequisites satisfied');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL:', error.message);
  process.exit(1);
}