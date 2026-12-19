import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/experience_model.dart';
import '../../data/repositories/experience_repository.dart';
import '../../data/services/experience_api_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../data/local/experience_local_store.dart';
import '../../../categories/domain/providers/category_providers.dart';


final experienceApiServiceProvider = Provider<ExperienceApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return ExperienceApiService(dio, () => secureStorage.getToken());
});

final experienceLocalStoreProvider = Provider<ExperienceLocalStore>((ref) {
  return ExperienceLocalStore();
});

final experienceRepositoryProvider = Provider<ExperienceRepository>((ref) {
  final helper = ref.watch(secureStorageHelperProvider);
  return ExperienceRepository(
    apiService: ref.watch(experienceApiServiceProvider),
    localStore: ref.watch(experienceLocalStoreProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
    getUserId: helper.getCurrentUserId,
  );
});


class ExperienceFilters {
  final String search;
  final String? categoryId;
  final String? status;
  final bool? favourite;
  final String sortBy;
  final String sortOrder;

  const ExperienceFilters({
    this.search = '',
    this.categoryId,
    this.status,
    this.favourite,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  ExperienceFilters copyWith({
    String? search,
    String? categoryId,
    String? status,
    bool? favourite,
    String? sortBy,
    String? sortOrder,
    bool clearCategory = false,
    bool clearStatus = false,
    bool clearFavourite = false,
  }) {
    return ExperienceFilters(
      search: search ?? this.search,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      status: clearStatus ? null : (status ?? this.status),
      favourite: clearFavourite ? null : (favourite ?? this.favourite),
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}


class ExperienceState {
  final List<ExperienceModel> experiences;
  final ExperienceFilters filters;
  final bool isLoading;
  final String? errorMessage;

  const ExperienceState({
    this.experiences = const [],
    this.filters = const ExperienceFilters(),
    this.isLoading = false,
    this.errorMessage,
  });

  ExperienceState copyWith({
    List<ExperienceModel>? experiences,
    ExperienceFilters? filters,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExperienceState(
      experiences: experiences ?? this.experiences,
      filters: filters ?? this.filters,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}


class ExperienceNotifier extends Notifier<ExperienceState> {
  @override
  ExperienceState build() => const ExperienceState();

  ExperienceRepository get _repo => ref.read(experienceRepositoryProvider);

  Future<void> fetchExperiences() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final f = state.filters;
      final list = await _repo.getExperiences(
        search: f.search.isEmpty ? null : f.search,
        categoryId: f.categoryId,
        status: f.status,
        favourite: f.favourite,
        sortBy: f.sortBy,
        sortOrder: f.sortOrder,
      );
      state = state.copyWith(experiences: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void updateFilters(ExperienceFilters newFilters) {
    state = state.copyWith(filters: newFilters);
    fetchExperiences();
  }

  Future<bool> createExperience(ExperienceModel exp) async {
    try {
      await _repo.createExperience(exp);
      await fetchExperiences();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateExperience(String id, ExperienceModel exp) async {
    try {
      await _repo.updateExperience(id, exp);
      await fetchExperiences();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteExperience(String id) async {
    try {
      await _repo.deleteExperience(id);
      await fetchExperiences();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final experienceNotifierProvider = NotifierProvider<ExperienceNotifier, ExperienceState>(
  () => ExperienceNotifier(),
);