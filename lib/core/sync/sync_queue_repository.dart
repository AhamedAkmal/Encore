import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/local_database.dart';
import 'sync_models.dart';

class SyncQueueRepository {
  static const Uuid _uuid = Uuid();

  Future<void> enqueue({
    required SyncEntityType entityType,
    required String entityId,
    required SyncOperation operation,
    String? payload,
    Transaction? txn,
  }) async {
    final db = await LocalDatabase.database;
    final now = DateTime.now().toUtc().toIso8601String();

    Future<void> run(DatabaseExecutor executor) async {
      final existing = await executor.query(
        'sync_queue',
        where: 'entity_type = ? AND entity_id = ? AND status IN (?, ?)',
        whereArgs: [
          entityType.name,
          entityId,
          SyncStatus.pending.name,
          SyncStatus.syncing.name,
        ],
      );

      if (existing.isEmpty) {
        await executor.insert(
          'sync_queue',
          SyncQueueEntry(
            id: _uuid.v4(),
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: payload,
            status: SyncStatus.pending,
            attempts: 0,
            createdAt: now,
            updatedAt: now,
          ).toMap(),
        );
        return;
      }

      final old = SyncQueueEntry.fromMap(existing.first);

      if (old.operation == SyncOperation.create && operation == SyncOperation.update) {
        await executor.update(
          'sync_queue',
          {'payload': payload, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [old.id],
        );
      } else if (old.operation == SyncOperation.create && operation == SyncOperation.delete) {
        await executor.delete('sync_queue', where: 'id = ?', whereArgs: [old.id]);
      } else if (old.operation == SyncOperation.update && operation == SyncOperation.update) {
        await executor.update(
          'sync_queue',
          {'payload': payload, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [old.id],
        );
      } else if (old.operation == SyncOperation.update && operation == SyncOperation.delete) {
        await executor.update(
          'sync_queue',
          {'operation': SyncOperation.delete.name, 'payload': null, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [old.id],
        );
      }
    }

    if (txn != null) {
      await run(txn);
    } else {
      await db.transaction(run);
    }
  }

  Future<int> pendingCount() async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'sync_queue',
      where: 'status IN (?, ?)',
      whereArgs: [SyncStatus.pending.name, SyncStatus.failed.name],
    );
    return rows.length;
  }

  Future<List<SyncQueueEntry>> pendingEntries() async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'sync_queue',
      where: 'status IN (?, ?)',
      whereArgs: [SyncStatus.pending.name, SyncStatus.failed.name],
      orderBy: 'created_at ASC',
    );
    return rows.map(SyncQueueEntry.fromMap).toList();
  }

  Future<bool> hasPendingChanges(String entityType, String entityId) async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'sync_queue',
      where: 'entity_type = ? AND entity_id = ?',
      whereArgs: [entityType, entityId],
    );
    return rows.isNotEmpty;
  }

  Future<void> updateStatus(String id, SyncStatus status, {String? lastError}) async {
    final db = await LocalDatabase.database;
    await db.update(
      'sync_queue',
      {
        'status': status.name,
        'last_error': lastError,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> incrementAttempts(String id) async {
    final db = await LocalDatabase.database;
    await db.rawUpdate(
      'UPDATE sync_queue SET attempts = attempts + 1, updated_at = ? WHERE id = ?',
      [DateTime.now().toUtc().toIso8601String(), id],
    );
  }
}