const db = require('../src/database/connection');

try {
  const foreignKeys = db.pragma('foreign_keys', { simple: true });
  const journalMode = db.pragma('journal_mode', { simple: true });
  
  console.log('Foreign keys enabled:', foreignKeys === 1);
  console.log('Journal mode:', journalMode);
  
  if (foreignKeys !== 1) {
    console.error('✗ FAIL: Foreign keys are not enabled');
    process.exit(1);
  }
  
  console.log('✓ PASS: Database pragmas configured correctly');
  process.exit(0);
} catch (error) {
  console.error('✗ FAIL: Database pragma test failed:', error.message);
  process.exit(1);
}