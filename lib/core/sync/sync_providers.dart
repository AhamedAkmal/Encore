// lib/core/sync/sync_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/categories/domain/providers/category_providers.dart';
import '../../features/experiences/domain/providers/experience_providers.dart';
import '../../features/reviews/domain/providers/review_providers.dart';
import '../../features/sessions/domain/providers/session_providers.dart';
import 'cache_seed_service.dart';
import 'sync_queue_repository.dart';

/// The persistent local synchronisation queue.
final syncQueueRepositoryProvider = Provider<SyncQueueRepository>(
  (ref) => SyncQueueRepository(),
);

/// Number of local operations waiting to sync (pending + failed).
/// Invalidate after local mutations to refresh banners/dashboard count.
final pendingSyncCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(syncQueueRepositoryProvider).pendingCount();
});

/// Downloads the user's server data into local SQLite (idempotent upserts).
final cacheSeedServiceProvider = Provider<CacheSeedService>((ref) {
  return CacheSeedService(
    categories: ref.read(categoryRepositoryProvider),
    experiences: ref.read(experienceRepositoryProvider),
    sessions: ref.read(sessionRepositoryProvider),
    reviews: ref.read(reviewRepositoryProvider),
  );
});