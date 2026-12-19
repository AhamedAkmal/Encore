import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/local_database.dart';
import 'sync_api_client.dart';
import 'sync_queue_repository.dart';

class SyncManager {
  static const Uuid _uuid = Uuid();

  final SyncApiClient _api;
  final SyncQueueRepository _queue;
  bool _running = false;

  SyncManager({
    required SyncApiClient api,
    required SyncQueueRepository queue,
  })  : _api = api,
        _queue = queue;

  Future<SyncOutcome> runSync() async {
    if (_running) {
      print('=== SYNC skipped (already running) ===');
      return const SyncOutcome.skipped();
    }
    _running = true;
    print('=== SYNC START ===');
      final db = await LocalDatabase.database;
      final failed = await db.query('sync_queue', where: "status='failed'");
      final all = await db.query('sync_queue', columns: ['entity_type','operation','status']);
      print('=== FAILED ROWS: $failed ===');
      print('=== ALL QUEUE: $all ===');
    try {
      final reachable = await _api.isBackendReachable();
      print('=== reachable: $reachable ===');
      if (!reachable) {
        return SyncOutcome(
          pendingCount: await _queue.pendingCount(),
          failedCount: await _failedCount(),
          conflictCount: await _conflictCount(),
          lastError: 'Backend unreachable',
        );
      }

      await _pull();
      print('=== pull done ===');

      await _push();
      print('=== push done ===');

      final pending = await _queue.pendingCount();
      final failed = await _failedCount();
      final conflicts = await _conflictCount();
      await _setMetadata('last_sync_at', DateTime.now().toUtc().toIso8601String());
      return SyncOutcome(
        pendingCount: pending,
        failedCount: failed,
        conflictCount: conflicts,
        lastError: failed > 0 ? 'Some operations could not be synced' : null,
      );
    } on DioException catch (e) {
      print('=== DioException: ${e.message} / status ${e.response?.statusCode} ===');
      final msg = e.response?.statusCode == 401
          ? 'Session expired — please log in again'
          : (e.message ?? 'Network error');
      return SyncOutcome(
        pendingCount: await _queue.pendingCount(),
        failedCount: await _failedCount(),
        conflictCount: await _conflictCount(),
        lastError: msg,
      );
    } catch (e, st) {
      print('=== SYNC ERROR: $e\n$st ===');
      return SyncOutcome(
        pendingCount: await _queue.pendingCount(),
        failedCount: await _failedCount(),
        conflictCount: await _conflictCount(),
        lastError: e.toString(),
      );
    } finally {
      _running = false;
      print('=== SYNC END ===');
    }
  }

  Future<void> _pull() async {
    final since = await _getMetadata('last_pull_at') ?? '1970-01-01T00:00:00.000Z';
    final requestStart = DateTime.now().toUtc().toIso8601String();
    print('=== pulling since $since ===');
    final data = await _api.pull(since: since);

    final db = await LocalDatabase.database;
    await db.transaction((txn) async {
      await _applyEntityRows(txn, 'categories', data['categories'] as List?);
      await _applyEntityRows(txn, 'experiences', data['experiences'] as List?);
      await _applyEntityRows(txn, 'session_logs', data['session_logs'] as List?);
      await _applyEntityRows(txn, 'reviews', data['reviews'] as List?);
    });

    await _setMetadata('last_pull_at', requestStart);
  }

  Future<void> _applyEntityRows(Transaction txn, String table, List? rows) async {
    if (rows == null) return;
    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw as Map);
      final id = row['id'] as String;

      final pending = await txn.query(
        'sync_queue',
        where: 'entity_id = ? AND status IN (?, ?, ?)',
        whereArgs: [id, 'pending', 'syncing', 'failed'],
        limit: 1,
      );

      if (pending.isNotEmpty) {
        final local = await txn.query(table, where: 'id = ?', whereArgs: [id], limit: 1);
        if (local.isNotEmpty) {
          final localUpdated = local.first['updated_at'] as String?;
          final serverUpdated = row['updated_at'] as String?;
          if (serverUpdated != null &&
              localUpdated != null &&
              serverUpdated.compareTo(localUpdated) > 0) {
            await _logConflict(txn, table, id, local.first, row);
            await _upsertRow(txn, table, row); 
            await txn.update(
              'sync_queue',
              {'status': 'conflict', 'updated_at': _now()},
              where: 'entity_id = ?',
              whereArgs: [id],
            );
            continue;
          }
        }
        continue; 
      }

      await _upsertRow(txn, table, row);
    }
  }

  Future<void> _upsertRow(Transaction txn, String table, Map<String, dynamic> row) async {
    final isDeleted = row['deleted_at'] != null;
    if (isDeleted) {
      await txn.update(table, {'deleted_at': row['deleted_at']}, where: 'id = ?', whereArgs: [row['id']]);
      return;
    }
    final cols = await _columnsOf(txn, table);
    final safe = <String, dynamic>{
      for (final entry in row.entries)
        if (cols.contains(entry.key)) entry.key: entry.value,
    };
    await txn.insert(table, safe, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Set<String>> _columnsOf(Transaction txn, String table) async {
    final info = await txn.rawQuery('PRAGMA table_info($table)');
    return info.map((c) => c['name'] as String).toSet();
  }

  Future<void> _logConflict(
    Transaction txn,
    String entityType,
    String entityId,
    Map<String, dynamic> local,
    Map<String, dynamic> server,
  ) async {
    await txn.insert('conflict_log', {
      'id': _uuid.v4(),
      'entity_type': entityType,
      'entity_id': entityId,
      'local_payload': jsonEncode(local),
      'server_payload': jsonEncode(server),
      'resolution': 'server_wins',
      'created_at': _now(),
    });
  }

  // ---------- PUSH ----------
  Future<void> _push() async {
    const order = ['category', 'experience', 'session', 'review'];
    for (final entityType in order) {
      await _pushEntityType(entityType);
    }
  }

  Future<void> _pushEntityType(String entityType) async {
    final db = await LocalDatabase.database;
    final ops = await db.query(
      'sync_queue',
      where:
          "entity_type = ? AND (status = 'pending' OR (status = 'failed' AND (next_attempt_at IS NULL OR next_attempt_at <= ?)))",
      whereArgs: [entityType, _now()],
      orderBy: 'created_at ASC',
    );
    if (ops.isEmpty) return;

    print('=== pushing ${ops.length} $entityType ops ===');
    final operations = ops
        .map((o) => {
              'id': o['id'],
              'entity_type': o['entity_type'],
              'entity_id': o['entity_id'],
              'operation': o['operation'],
              'payload': o['payload'],
            })
        .toList();

    List<Map<String, dynamic>> results;
    try {
      results = await _api.push(operations);
            for (var i = 0; i < results.length; i++) {
        print('=== PUSH RESULT [$entityType]: ${results[i]} ===');
      }
    } on DioException catch (e) {
      print('=== push DioException for $entityType: ${e.message} ===');
      for (final o in ops) {
        await _markRetryable(o['id'] as String, e.message ?? 'Network error');
      }
      return;
    }

    for (var i = 0; i < results.length && i < ops.length; i++) {
      final opId = ops[i]['id'] as String;
      final res = results[i];
      final status = res['status'] as String;
      if (status == 'success') {
        await db.delete('sync_queue', where: 'id = ?', whereArgs: [opId]);
      } else if (status == 'permanent_failure') {
        final err = res['error'] as Map<String, dynamic>?;
        await db.update(
          'sync_queue',
          {
            'status': 'failed',
            'attempts': (ops[i]['attempts'] as int) + 1,
            'last_error': err?['message']?.toString(),
            'next_attempt_at': null, // manual retry only
            'updated_at': _now(),
          },
          where: 'id = ?',
          whereArgs: [opId],
        );
      } else {
        await _markRetryable(opId, (res['error'] as Map?)?['message']?.toString() ?? 'Retryable failure');
      }
    }
  }

  Future<void> _markRetryable(String opId, String error) async {
    final db = await LocalDatabase.database;
    final rows = await db.query('sync_queue', where: 'id = ?', whereArgs: [opId], limit: 1);
    if (rows.isEmpty) return;
    final attempts = (rows.first['attempts'] as int) + 1;
    final backoffSeconds = (30 * (1 << (attempts > 5 ? 5 : attempts - 1))).clamp(30, 900);
    await db.update(
      'sync_queue',
      {
        'status': 'failed',
        'attempts': attempts,
        'last_error': error,
        'next_attempt_at':
            DateTime.now().add(Duration(seconds: backoffSeconds)).toUtc().toIso8601String(),
        'updated_at': _now(),
      },
      where: 'id = ?',
      whereArgs: [opId],
    );
  }

  // ---------- Helpers ----------
  Future<int> _failedCount() async {
    final db = await LocalDatabase.database;
    final rows = await db.query('sync_queue', where: "status = 'failed'");
    return rows.length;
  }

  Future<int> _conflictCount() async {
    final db = await LocalDatabase.database;
    final rows = await db.query('conflict_log');
    return rows.length;
  }

  Future<String?> _getMetadata(String key) async {
    final db = await LocalDatabase.database;
    final rows = await db.query('sync_metadata', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> _setMetadata(String key, String value) async {
    final db = await LocalDatabase.database;
    await db.insert(
      'sync_metadata',
      {'key': key, 'value': value, 'updated_at': _now()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  String _now() => DateTime.now().toUtc().toIso8601String();
}

class SyncOutcome {
  final int pendingCount;
  final int failedCount;
  final int conflictCount;
  final String? lastError;
  final bool skipped;

  const SyncOutcome({
    this.pendingCount = 0,
    this.failedCount = 0,
    this.conflictCount = 0,
    this.lastError,
    this.skipped = false,
  });

  const SyncOutcome.skipped()
      : pendingCount = 0,
        failedCount = 0,
        conflictCount = 0,
        lastError = null,
        skipped = true;
}