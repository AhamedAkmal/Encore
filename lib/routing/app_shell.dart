// lib/routing/app_shell.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/connectivity/connectivity_providers.dart';
import '../core/sync/sync_providers.dart';
import '../core/sync/sync_status_provider.dart';
import '../features/categories/domain/providers/category_providers.dart';
import '../features/dashboard/domain/providers/dashboard_providers.dart';
import '../features/experiences/domain/providers/experience_providers.dart';
import '../features/sessions/domain/providers/session_providers.dart';

class AppShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _seeded = false;
  Timer? _debounce;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onReady());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _onReady() async {
    if (!mounted) return;

    if (!_seeded) {
      _seeded = true;
      if (ref.read(isOnlineProvider)) {
        try {
          await ref.read(cacheSeedServiceProvider).seed();
          if (!mounted) return;
          _refreshLists();
        } catch (_) {
          if (!mounted) return;
        }
      }
    }

    if (!mounted) return;
    if (ref.read(isOnlineProvider)) {
      _runSyncNow();
    }
  }

  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _syncScheduled = false;
      if (!mounted) return;
      _runSyncNow();
    });
  }

  void _runSyncNow() {
    if (!mounted) return;
    if (!ref.read(isOnlineProvider)) return;
    if (ref.read(syncStatusProvider).phase == SyncPhase.syncing) return;

    ref.read(syncStatusProvider.notifier).setSyncing();
    ref.read(syncManagerProvider).runSync().then((outcome) {
      if (!mounted) return;
      if (outcome.skipped) return;
      ref.invalidate(pendingSyncCountProvider);
      ref.read(syncStatusProvider.notifier).setCompleted(
            pendingCount: outcome.pendingCount,
            failedCount: outcome.failedCount,
            conflictCount: outcome.conflictCount,
            lastError: outcome.lastError,
          );
      _refreshLists();
    }).catchError((e) {
      if (!mounted) return;
      ref.invalidate(pendingSyncCountProvider);
      ref.read(syncStatusProvider.notifier).setCompleted(
            pendingCount: 0,
            failedCount: 0,
            conflictCount: 0,
            lastError: e.toString(),
          );
    });
  }

  void _refreshLists() {
    if (!mounted) return;
    ref.read(categoryNotifierProvider.notifier).fetchCategories();
    ref.read(experienceNotifierProvider.notifier).fetchExperiences();
    ref.read(sessionNotifierProvider.notifier).fetchSessions();
    ref.read(dashboardNotifierProvider.notifier).loadSummary();
  }

  void _onTabTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final status = ref.watch(syncStatusProvider);
    final pendingAsync = ref.watch(pendingSyncCountProvider);

    ref.listen<bool>(isOnlineProvider, (prev, next) {
      if (!mounted) return;
      if (next && !(prev ?? false)) {
        ref.read(syncStatusProvider.notifier).setOnline();
        _runSyncNow();
      } else if (!next) {
        ref.read(syncStatusProvider.notifier).setOffline();
      }
    });

    ref.listen<AsyncValue<int>>(pendingSyncCountProvider, (prev, next) {
      if (!mounted) return;
      next.whenData((count) {
        if (!mounted) return;
        final current = ref.read(syncStatusProvider);
        if (current.phase == SyncPhase.syncing ||
            current.phase == SyncPhase.failed ||
            current.phase == SyncPhase.conflict) {
          return;
        }
        if (current.pendingCount != count) {
          ref.read(syncStatusProvider.notifier).setPending(count);
        }
      });
    });

    return Scaffold(
      body: Column(
        children: [
          _buildBanner(status, isOnline),
          Expanded(child: widget.navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _onTabTap,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.movie_outlined), selectedIcon: Icon(Icons.movie), label: 'Experiences'),
          NavigationDestination(icon: Icon(Icons.timeline_outlined), selectedIcon: Icon(Icons.timeline), label: 'Sessions'),
          NavigationDestination(icon: Icon(Icons.category_outlined), selectedIcon: Icon(Icons.category), label: 'Categories'),
        ],
      ),
    );
  }

  Widget _buildBanner(SyncStatusState status, bool isOnline) {
    if (!isOnline || status.phase == SyncPhase.offline) {
      return _banner(Colors.orange.shade700, Icons.cloud_off, 'Offline mode');
    }
    switch (status.phase) {
      case SyncPhase.syncing:
        return _banner(Colors.blue.shade700, Icons.sync, 'Synchronising…', spinning: true);
      case SyncPhase.conflict:
        return _banner(Colors.purple.shade700, Icons.merge_type, '${status.conflictCount} conflict${status.conflictCount == 1 ? '' : 's'} resolved (server won)');
      case SyncPhase.failed:
        return _banner(Colors.red.shade700, Icons.sync_problem, '${status.failedCount} failed · tap Dashboard to retry');
      case SyncPhase.pending:
        return _banner(Colors.blue.shade700, Icons.upload_outlined, '${status.pendingCount} pending ${status.pendingCount == 1 ? 'change' : 'changes'}');
      case SyncPhase.online:
      case SyncPhase.offline:
        return const SizedBox.shrink();
    }
  }

  Widget _banner(Color color, IconData icon, String text, {bool spinning = false}) {
    return Material(
      color: color,
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              spinning
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Flexible(child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    );
  }
}