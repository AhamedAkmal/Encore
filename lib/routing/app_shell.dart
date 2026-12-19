// lib/routing/app_shell.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/connectivity/connectivity_providers.dart';
import '../core/sync/sync_providers.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _seedIfOnline());
  }

  Future<void> _seedIfOnline() async {
    if (_seeded) return;
    if (!ref.read(isOnlineProvider)) return;
    _seeded = true;
    try {
      await ref.read(cacheSeedServiceProvider).seed();
      // Refresh visible lists with the seeded data
      ref.read(categoryNotifierProvider.notifier).fetchCategories();
      ref.read(experienceNotifierProvider.notifier).fetchExperiences();
      ref.read(sessionNotifierProvider.notifier).fetchSessions();
      ref.read(dashboardNotifierProvider.notifier).loadSummary();
    } catch (_) {
      _seeded = false; // retry on next reconnect
    }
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
    final pendingCountAsync = ref.watch(pendingSyncCountProvider);

    // Re-seed when connectivity returns
    ref.listen<bool>(isOnlineProvider, (prev, next) {
      if (next && !(prev ?? false)) {
        _seeded = false;
        _seedIfOnline();
      }
    });

    return Scaffold(
      body: Column(
        children: [
          if (!isOnline)
            Material(
              color: Colors.orange.shade700,
              child: SafeArea(
                bottom: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_off, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Offline mode',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            pendingCountAsync.when(
              data: (count) => count > 0
                  ? Material(
                      color: Colors.blue.shade700,
                      child: SafeArea(
                        bottom: false,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.sync, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                '$count pending ${count == 1 ? 'change' : 'changes'}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
          Expanded(child: widget.navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _onTabTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            selectedIcon: Icon(Icons.movie),
            label: 'Experiences',
          ),
          NavigationDestination(
            icon: Icon(Icons.timeline_outlined),
            selectedIcon: Icon(Icons.timeline),
            label: 'Sessions',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Categories',
          ),
        ],
      ),
    );
  }
}