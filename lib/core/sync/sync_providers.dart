import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/categories/domain/providers/category_providers.dart';
import '../../features/experiences/domain/providers/experience_providers.dart';
import '../../features/reviews/domain/providers/review_providers.dart';
import '../../features/sessions/domain/providers/session_providers.dart';
import 'cache_seed_service.dart';
import 'sync_queue_repository.dart';
import '../../features/authentication/domain/providers/auth_providers.dart';
import 'sync_api_client.dart';
import 'sync_manager.dart';

final syncManagerProvider = Provider<SyncManager>((ref) {
  return SyncManager(
    api: ref.read(syncApiClientProvider),
    queue: ref.read(syncQueueRepositoryProvider),
  );
});

final syncApiClientProvider = Provider<SyncApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return SyncApiClient(dio, () => secureStorage.getToken());
});

final syncQueueRepositoryProvider = Provider<SyncQueueRepository>(
  (ref) => SyncQueueRepository(),
);

final pendingSyncCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(syncQueueRepositoryProvider).pendingCount();
});

final cacheSeedServiceProvider = Provider<CacheSeedService>((ref) {
  return CacheSeedService(
    categories: ref.read(categoryRepositoryProvider),
    experiences: ref.read(experienceRepositoryProvider),
    sessions: ref.read(sessionRepositoryProvider),
    reviews: ref.read(reviewRepositoryProvider),
  );
});