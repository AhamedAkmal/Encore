import 'package:sqflite/sqflite.dart';
import 'local_database.dart';

class UserLocalStore {
  static Future<void> ensureUser(String userId) async {
    final db = await LocalDatabase.database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.insert(
      'user_profile',
      {
        'id': userId,
        'email': '$userId@local.encore',
        'display_name': null,
        'created_at': now,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}