import '../../../../core/sync/sync_queue_repository.dart';
import '../local/dashboard_local_store.dart';
import '../models/dashboard_summary_model.dart';

class DashboardRepository {
  final DashboardLocalStore _localStore;
  final SyncQueueRepository _syncQueue;
  final Future<String?> Function() _getUserId;

  DashboardRepository({
    required DashboardLocalStore localStore,
    required SyncQueueRepository syncQueue,
    required Future<String?> Function() getUserId,
  })  : _localStore = localStore,
        _syncQueue = syncQueue,
        _getUserId = getUserId;

  Future<DashboardSummaryModel> getSummary() async {
    final userId = await _getUserId();
    if (userId == null) {
      return const DashboardSummaryModel(
        statistics: DashboardStatistics(
          totalExperiences: 0,
          completedExperiences: 0,
          plannedExperiences: 0,
        ),
        recentSessions: [],
      );
    }

    final stats = await _localStore.getStatistics(userId);
    final averageRating = await _localStore.getAverageRating(userId);
    final recentSessions = await _localStore.getRecentSessions(userId, limit: 5);
    final pendingSyncCount = await _syncQueue.pendingCount();

    return DashboardSummaryModel(
      statistics: DashboardStatistics(
        totalExperiences: stats['total_experiences'] as int,
        completedExperiences: stats['completed_experiences'] as int,
        plannedExperiences: stats['planned_experiences'] as int,
        averageRating: averageRating,
      ),
      recentSessions: recentSessions
          .map((s) => RecentSessionModel(
                id: s.id,
                experienceId: s.experienceId,
                sessionDate: s.sessionDate,
                durationMinutes: s.durationMinutes,
                moodRating: s.moodRating,
                experienceTitle: s.experienceTitle,
              ))
          .toList(),
      pendingSyncCount: pendingSyncCount,
    );
  }
}