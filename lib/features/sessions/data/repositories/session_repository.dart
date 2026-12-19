import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/database/user_local_store.dart';
import '../../../../core/sync/sync_models.dart';
import '../../../../core/sync/sync_queue_repository.dart';
import '../../../experiences/data/local/experience_local_store.dart';
import '../local/session_local_store.dart';
import '../models/session_log_model.dart';
import '../services/session_api_service.dart';

class SessionRepository {
  final SessionApiService _apiService;
  final SessionLocalStore _localStore;
  final ExperienceLocalStore _experienceStore;
  final SyncQueueRepository _syncQueue;
  final Future<String?> Function() _getUserId;

  SessionRepository({
    required SessionApiService apiService,
    required SessionLocalStore localStore,
    required ExperienceLocalStore experienceStore,
    required SyncQueueRepository syncQueue,
    required Future<String?> Function() getUserId,
  })  : _apiService = apiService,
        _localStore = localStore,
        _experienceStore = experienceStore,
        _syncQueue = syncQueue,
        _getUserId = getUserId;

  Map<String, dynamic> _payload(SessionLogModel s) => {
        'experience_id': s.experienceId,
        'session_date': s.sessionDate,
        'duration_minutes': s.durationMinutes,
        'mood_rating': s.moodRating,
        'notes': s.notes,
      };

  void _validate(SessionLogModel s) {
    if (s.sessionDate.trim().isEmpty) {
      throw SessionException('Session date is required', SessionErrorCode.validationError);
    }
    if (s.durationMinutes != null && s.durationMinutes! <= 0) {
      throw SessionException('Duration must be a positive number', SessionErrorCode.validationError);
    }
    if (s.moodRating != null && (s.moodRating! < 1 || s.moodRating! > 5)) {
      throw SessionException('Mood rating must be between 1 and 5', SessionErrorCode.validationError);
    }
  }

  Future<List<SessionLogModel>> getSessions() async {
    final userId = await _getUserId();
    if (userId == null) return [];
    return _localStore.query(userId);
  }

  Future<List<SessionLogModel>> getSessionsByExperience(String experienceId) async {
    final userId = await _getUserId();
    if (userId == null) return [];
    return _localStore.query(userId, experienceId: experienceId);
  }

  Future<SessionLogModel> createSession(SessionLogModel session) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw SessionException('Not authenticated', SessionErrorCode.unknown);
    }
    _validate(session);
    await UserLocalStore.ensureUser(userId);

    final experience = await _experienceStore.getById(session.experienceId);
    if (experience == null || experience.userId != userId) {
      throw SessionException('Experience not found', SessionErrorCode.notFound);
    }

    final id = const Uuid().v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final newSession = session.copyWith(
      id: id,
      userId: userId,
      createdAt: now,
      updatedAt: now,
    );

    await _localStore.upsert(newSession);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.session,
      entityId: id,
      operation: SyncOperation.create,
      payload: jsonEncode(_payload(newSession)),
    );

    return newSession;
  }

  Future<SessionLogModel> updateSession(String id, SessionLogModel session) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw SessionException('Not authenticated', SessionErrorCode.unknown);
    }
    _validate(session);
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getById(id);
    if (existing == null || existing.userId != userId) {
      throw SessionException('Session not found', SessionErrorCode.notFound);
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final updated = SessionLogModel(
      id: id,
      experienceId: existing.experienceId,
      userId: existing.userId,
      sessionDate: session.sessionDate,
      durationMinutes: session.durationMinutes,
      moodRating: session.moodRating,
      notes: session.notes,
      createdAt: existing.createdAt,
      updatedAt: now,
    );

    await _localStore.upsert(updated);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.session,
      entityId: id,
      operation: SyncOperation.update,
      payload: jsonEncode(_payload(updated)),
    );

    return updated;
  }

  Future<void> deleteSession(String id) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw SessionException('Not authenticated', SessionErrorCode.unknown);
    }
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getById(id);
    if (existing == null || existing.userId != userId) {
      throw SessionException('Session not found', SessionErrorCode.notFound);
    }

    await _localStore.softDelete(id);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.session,
      entityId: id,
      operation: SyncOperation.delete,
      payload: null,
    );
  }

  Future<void> refreshFromServer() async {
    final userId = await _getUserId();
    if (userId == null) return;
    await UserLocalStore.ensureUser(userId);

    final serverSessions = await _apiService.getSessions();
    for (final session in serverSessions) {
      final hasPending = await _syncQueue.hasPendingChanges(
        SyncEntityType.session.name,
        session.id,
      );
      if (!hasPending) {
        await _localStore.upsert(session);
      }
    }
  }
}