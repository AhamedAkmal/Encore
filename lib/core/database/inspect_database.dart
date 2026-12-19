import 'local_database.dart';

Future<void> inspectDatabase() async {
  final db = await LocalDatabase.database;

  print('=== Local Database Inspection ===');

  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
  );
  print('\nTables:');
  for (final table in tables) {
    print('  - ${table['name']}');
  }

  for (final table in tables) {
    final tableName = table['name'] as String;
    print('\n=== $tableName schema ===');
    
    final columns = await db.rawQuery('PRAGMA table_info($tableName)');
    for (final col in columns) {
      print('  ${col['name']} | ${col['type']} | NOT NULL: ${col['notnull'] == 1 ? 'YES' : 'NO'} | DEFAULT: ${col['dflt_value'] ?? 'none'}');
    }

    final indexes = await db.rawQuery('PRAGMA index_list($tableName)');
    if (indexes.isNotEmpty) {
      print('\n  Indexes:');
      for (final idx in indexes) {
        final idxName = idx['name'] as String;
        final unique = idx['unique'] == 1;
        print('    $idxName | UNIQUE: ${unique ? 'YES' : 'NO'}');
      }
    }

    final foreignKeys = await db.rawQuery('PRAGMA foreign_key_list($tableName)');
    if (foreignKeys.isNotEmpty) {
      print('\n  Foreign keys:');
      for (final fk in foreignKeys) {
        print('    ${fk['from']} -> ${fk['table']}.${fk['to']}');
      }
    }
  }

  final fkStatus = await db.rawQuery('PRAGMA foreign_keys');
  print('\nForeign key enforcement: ${fkStatus.first['foreign_keys'] == 1 ? 'ENABLED' : 'DISABLED'}');

  print('\n✓ Database inspection complete');
}