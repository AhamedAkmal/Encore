import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/session_log_model.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/services/session_api_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../data/local/session_local_store.dart';
import '../../../categories/domain/providers/category_providers.dart';
import '../../../experiences/domain/providers/experience_providers.dart';

final sessionApiServiceProvider = Provider<SessionApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return SessionApiService(dio, () => secureStorage.getToken());
});

final sessionLocalStoreProvider = Provider<SessionLocalStore>((ref) {
  return SessionLocalStore();
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final helper = ref.watch(secureStorageHelperProvider);
  return SessionRepository(
    apiService: ref.watch(sessionApiServiceProvider),
    localStore: ref.watch(sessionLocalStoreProvider),
    experienceStore: ref.watch(experienceLocalStoreProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
    getUserId: helper.getCurrentUserId,
  );
});

class SessionState {
  final List<SessionLogModel> sessions;
  final bool isLoading;
  final String? errorMessage;

  const SessionState({
    this.sessions = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SessionState copyWith({
    List<SessionLogModel>? sessions,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SessionState(
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  SessionRepository get _repo => ref.read(sessionRepositoryProvider);

  Future<void> fetchSessions() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sessions = await _repo.getSessions();
      state = state.copyWith(sessions: sessions, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> createSession({
    required String experienceId,
    required String sessionDate,
    int? durationMinutes,
    int? moodRating,
    String? notes,
  }) async {
    try {
      await _repo.createSession(SessionLogModel(
        id: '',
        experienceId: experienceId,
        userId: '',
        sessionDate: sessionDate,
        durationMinutes: durationMinutes,
        moodRating: moodRating,
        notes: notes,
        createdAt: '',
        updatedAt: '',
      ));
      await fetchSessions();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateSession({
    required String id,
    required String sessionDate,
    int? durationMinutes,
    int? moodRating,
    String? notes,
  }) async {
    try {
      await _repo.updateSession(id, SessionLogModel(
        id: id,
        experienceId: '',
        userId: '',
        sessionDate: sessionDate,
        durationMinutes: durationMinutes,
        moodRating: moodRating,
        notes: notes,
        createdAt: '',
        updatedAt: '',
      ));
      await fetchSessions();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteSession(String id) async {
    try {
      await _repo.deleteSession(id);
      await fetchSessions();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final sessionNotifierProvider = NotifierProvider<SessionNotifier, SessionState>(() => SessionNotifier());

final sessionsForExperienceProvider = Provider.family<List<SessionLogModel>, String>((ref, experienceId) {
  return ref.watch(sessionNotifierProvider).sessions
      .where((s) => s.experienceId == experienceId)
      .toList();
});