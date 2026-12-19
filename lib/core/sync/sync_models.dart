enum SyncEntityType { category, experience, session, review }

enum SyncOperation { create, update, delete }

enum SyncStatus { pending, syncing, failed, conflict }

class SyncQueueEntry {
  final String id;
  final SyncEntityType entityType;
  final String entityId;
  final SyncOperation operation;
  final String? payload;
  final SyncStatus status;
  final int attempts;
  final String? lastError;
  final String createdAt;
  final String updatedAt;

  const SyncQueueEntry({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    this.payload,
    required this.status,
    required this.attempts,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SyncQueueEntry.fromMap(Map<String, dynamic> map) {
    return SyncQueueEntry(
      id: map['id'] as String,
      entityType: SyncEntityType.values.firstWhere((e) => e.name == map['entity_type']),
      entityId: map['entity_id'] as String,
      operation: SyncOperation.values.firstWhere((e) => e.name == map['operation']),
      payload: map['payload'] as String?,
      status: SyncStatus.values.firstWhere((e) => e.name == map['status']),
      attempts: map['attempts'] as int,
      lastError: map['last_error'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType.name,
      'entity_id': entityId,
      'operation': operation.name,
      'payload': payload,
      'status': status.name,
      'attempts': attempts,
      'last_error': lastError,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}