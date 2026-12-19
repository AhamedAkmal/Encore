import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/services/dashboard_api_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../data/local/dashboard_local_store.dart';
import '../../../categories/domain/providers/category_providers.dart';

// --- Service Providers ---
final dashboardApiServiceProvider = Provider<DashboardApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return DashboardApiService(dio, () => secureStorage.getToken());
});

final dashboardLocalStoreProvider = Provider<DashboardLocalStore>((ref) {
  return DashboardLocalStore();
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final helper = ref.watch(secureStorageHelperProvider);
  return DashboardRepository(
    localStore: ref.watch(dashboardLocalStoreProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
    getUserId: helper.getCurrentUserId,
  );
});

class DashboardState {
  final DashboardSummaryModel? summary;
  final bool isLoading;
  final String? errorMessage;

  const DashboardState({
    this.summary,
    this.isLoading = false,
    this.errorMessage,
  });

  DashboardState copyWith({
    DashboardSummaryModel? summary,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DashboardNotifier extends Notifier<DashboardState> {
  @override
  DashboardState build() => const DashboardState();

  DashboardRepository get _repo => ref.read(dashboardRepositoryProvider);

  Future<void> loadSummary() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final summary = await _repo.getSummary();
      state = DashboardState(summary: summary, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final dashboardNotifierProvider = NotifierProvider<DashboardNotifier, DashboardState>(() => DashboardNotifier());