import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_message_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../routing/routes.dart';
import '../../../categories/domain/providers/category_providers.dart';
import '../../data/models/experience_model.dart';
import '../../domain/providers/experience_providers.dart';
import '../widgets/experience_summary_card.dart';

class ExperienceListScreen extends ConsumerStatefulWidget {
  const ExperienceListScreen({super.key});

  @override
  ConsumerState<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends ConsumerState<ExperienceListScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(experienceNotifierProvider.notifier).fetchExperiences();
      if (ref.read(categoryNotifierProvider).categories.isEmpty) {
        ref.read(categoryNotifierProvider.notifier).fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  ExperienceNotifier get _notifier => ref.read(experienceNotifierProvider.notifier);
  ExperienceFilters get _filters => ref.read(experienceNotifierProvider).filters;

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _notifier.updateFilters(_filters.copyWith(search: value));
    });
  }

  void _setStatus(String? statusValue) {
    _notifier.updateFilters(
      _filters.copyWith(status: statusValue, clearStatus: statusValue == null),
    );
  }

  void _setCategory(String? categoryId) {
    _notifier.updateFilters(
      _filters.copyWith(categoryId: categoryId, clearCategory: categoryId == null),
    );
  }

  void _toggleFavourite() {
    final newValue = _filters.favourite == true ? null : true;
    _notifier.updateFilters(
      _filters.copyWith(favourite: newValue, clearFavourite: newValue == null),
    );
  }

  void _setSort(String sortBy, String sortOrder) {
    _notifier.updateFilters(_filters.copyWith(sortBy: sortBy, sortOrder: sortOrder));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(experienceNotifierProvider);

    ref.listen<ExperienceState>(experienceNotifierProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Experiences'),
        actions: [
          _buildSortMenu(state.filters),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _notifier.fetchExperiences(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search experiences by title...',
                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade300
                      : Colors.grey.shade600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildStatusChips(state.filters),
          const SizedBox(height: 8),
          _buildCategoryChips(state.filters),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(context, state)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addExperience),
        icon: const Icon(Icons.add),
        label: const Text('Add Experience'),
      ),
    );
  }

  Widget _buildSortMenu(ExperienceFilters filters) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort',
      onSelected: (value) {
        switch (value) {
          case 'newest': _setSort('created_at', 'desc');
          case 'oldest': _setSort('created_at', 'asc');
          case 'title_asc': _setSort('title', 'asc');
          case 'title_desc': _setSort('title', 'desc');
        }
      },
      itemBuilder: (context) => [
        CheckedPopupMenuItem(
          value: 'newest',
          checked: filters.sortBy == 'created_at' && filters.sortOrder == 'desc',
          child: const Text('Newest first'),
        ),
        CheckedPopupMenuItem(
          value: 'oldest',
          checked: filters.sortBy == 'created_at' && filters.sortOrder == 'asc',
          child: const Text('Oldest first'),
        ),
        CheckedPopupMenuItem(
          value: 'title_asc',
          checked: filters.sortBy == 'title' && filters.sortOrder == 'asc',
          child: const Text('Title A–Z'),
        ),
        CheckedPopupMenuItem(
          value: 'title_desc',
          checked: filters.sortBy == 'title' && filters.sortOrder == 'desc',
          child: const Text('Title Z–A'),
        ),
      ],
    );
  }

  Widget _buildStatusChips(ExperienceFilters filters) {
    final statuses = <ExperienceStatus?>[null, ...ExperienceStatus.values];
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final s in statuses)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(s == null ? 'All statuses' : s.displayName),
                selected: filters.status == s?.value,
                onSelected: (_) => _setStatus(s?.value),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(ExperienceFilters filters) {
    final categories = ref.watch(categoryNotifierProvider).categories;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('All categories'),
              selected: filters.categoryId == null,
              onSelected: (_) => _setCategory(null),
            ),
          ),
          for (final c in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(c.name),
                selected: filters.categoryId == c.id,
                onSelected: (_) => _setCategory(c.id),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Favourites'),
              avatar: Icon(
                Icons.favorite,
                size: 16,
                color: filters.favourite == true ? Colors.red.shade400 : Colors.grey,
              ),
              selected: filters.favourite == true,
              onSelected: (_) => _toggleFavourite(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ExperienceState state) {
    if (state.isLoading && state.experiences.isEmpty) {
      return const LoadingIndicator(message: 'Loading experiences...');
    }
    if (state.errorMessage != null && state.experiences.isEmpty) {
      return ErrorMessageWidget(
        message: state.errorMessage!,
        onRetry: () => _notifier.fetchExperiences(),
      );
    }
    if (state.experiences.isEmpty) {
      return EmptyStateWidget(
        title: 'No experiences found',
        description: 'Create your first experience or adjust your filters.',
        icon: Icons.movie_outlined,
        actionLabel: 'Add Experience',
        onAction: () => context.push(AppRoutes.addExperience),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _notifier.fetchExperiences(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.experiences.length,
        itemBuilder: (context, index) {
          final exp = state.experiences[index];
          return ExperienceSummaryCard(
            experience: exp,
            onTap: () => context.push('${AppRoutes.experienceDetails}?id=${exp.id}'),
          );
        },
      ),
    );
  }
}