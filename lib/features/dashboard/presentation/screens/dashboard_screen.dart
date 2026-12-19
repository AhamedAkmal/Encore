// lib/features/dashboard/presentation/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/local_database.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/sync/sync_status_provider.dart';
import '../../../../core/widgets/error_message_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../routing/routes.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../../domain/providers/dashboard_providers.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardNotifierProvider.notifier).loadSummary();
    });
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return isoDate;
    }
  }

  String _sessionSubtitle(RecentSessionModel s) {
    final parts = <String>[_formatDate(s.sessionDate)];
    if (s.durationMinutes != null) parts.add('${s.durationMinutes} min');
    if (s.moodRating != null) parts.add('mood ${s.moodRating}/5');
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardNotifierProvider);
    final user = ref.watch(authNotifierProvider).user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.grey.shade300 : Colors.grey.shade600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardNotifierProvider.notifier).loadSummary(),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Welcome back,',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: subtitleColor),
            ),
            const SizedBox(height: 4),
            Text(
              user?.displayName ?? 'there',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Here is your entertainment and lifestyle overview.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: subtitleColor),
            ),
            const SizedBox(height: 24),
            if (state.isLoading && state.summary == null)
              const LoadingIndicator(message: 'Loading your summary...')
            else if (state.errorMessage != null && state.summary == null)
              ErrorMessageWidget(
                message: state.errorMessage!,
                onRetry: () => ref.read(dashboardNotifierProvider.notifier).loadSummary(),
              )
            else if (state.summary != null) ...[
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Total Experiences',
                      value: '${state.summary!.statistics.totalExperiences}',
                      icon: Icons.movie_outlined,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Completed',
                      value: '${state.summary!.statistics.completedExperiences}',
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Planned',
                      value: '${state.summary!.statistics.plannedExperiences}',
                      icon: Icons.schedule_outlined,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Average Rating',
                      value: state.summary!.statistics.averageRating == null
                          ? '--'
                          : state.summary!.statistics.averageRating!.toStringAsFixed(1),
                      icon: Icons.star_outline,
                      color: Colors.amber.shade600,
                    ),
                  ),
                ],
              ),
              // --- Synchronisation card with manual controls ---
              const SizedBox(height: 12),
              Builder(builder: (context) {
                final syncStatus = ref.watch(syncStatusProvider);
                final isSyncing = syncStatus.phase == SyncPhase.syncing;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              syncStatus.phase == SyncPhase.failed
                                  ? Icons.sync_problem
                                  : syncStatus.phase == SyncPhase.conflict
                                      ? Icons.merge_type
                                      : Icons.sync_outlined,
                              color: syncStatus.phase == SyncPhase.failed
                                  ? Colors.red
                                  : syncStatus.phase == SyncPhase.conflict
                                      ? Colors.purple
                                      : null,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                syncStatus.phase == SyncPhase.failed
                                    ? 'Synchronisation failed'
                                    : syncStatus.phase == SyncPhase.conflict
                                        ? 'Conflict resolved (server won)'
                                        : 'Synchronisation',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            if (isSyncing)
                              const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${syncStatus.pendingCount} pending · ${syncStatus.failedCount} failed · ${syncStatus.conflictCount} conflicts',
                          style: TextStyle(fontSize: 12, color: subtitleColor),
                        ),
                        if (syncStatus.lastSyncAt != null)
                          Text(
                            'Last synced: ${_formatDate(syncStatus.lastSyncAt!.toIso8601String())}',
                            style: TextStyle(fontSize: 12, color: subtitleColor),
                          ),
                        if (syncStatus.lastError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              syncStatus.lastError!,
                              style: TextStyle(fontSize: 12, color: Colors.red.shade300),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: isSyncing
                                    ? null
                                    : () {
                                        ref.invalidate(pendingSyncCountProvider);
                                        ref.read(syncManagerProvider).runSync().then((outcome) {
                                          if (!mounted) return;
                                          ref.invalidate(pendingSyncCountProvider);
                                          ref.read(syncStatusProvider.notifier).setCompleted(
                                                pendingCount: outcome.pendingCount,
                                                failedCount: outcome.failedCount,
                                                conflictCount: outcome.conflictCount,
                                                lastError: outcome.lastError,
                                              );
                                          ref.read(dashboardNotifierProvider.notifier).loadSummary();
                                        }).catchError((_) {});
                                      },
                                icon: const Icon(Icons.sync),
                                label: const Text('Sync now'),
                              ),
                            ),
                            if (syncStatus.failedCount > 0) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: isSyncing
                                      ? null
                                      : () async {
                                          final db = await LocalDatabase.database;
                                          await db.update(
                                            'sync_queue',
                                            {'status': 'pending', 'next_attempt_at': null},
                                            where: "status = 'failed'",
                                          );
                                          ref.invalidate(pendingSyncCountProvider);
                                          ref.read(syncStatusProvider.notifier).setPending(
                                                await ref.read(syncQueueRepositoryProvider).pendingCount(),
                                              );
                                          if (!mounted) return;
                                          ref.read(syncManagerProvider).runSync().then((outcome) {
                                            if (!mounted) return;
                                            ref.invalidate(pendingSyncCountProvider);
                                            ref.read(syncStatusProvider.notifier).setCompleted(
                                                  pendingCount: outcome.pendingCount,
                                                  failedCount: outcome.failedCount,
                                                  conflictCount: outcome.conflictCount,
                                                  lastError: outcome.lastError,
                                                );
                                            ref.read(dashboardNotifierProvider.notifier).loadSummary();
                                          }).catchError((_) {});
                                        },
                                  icon: const Icon(Icons.replay),
                                  label: const Text('Retry failed'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Text('Recent Sessions', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go(AppRoutes.sessions),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.summary == null)
              const SizedBox.shrink()
            else if (state.summary!.recentSessions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'No sessions logged yet',
                      style: TextStyle(color: subtitleColor),
                    ),
                  ),
                ),
              )
            else
              ...state.summary!.recentSessions.map(
                (s) => Card(
                  child: ListTile(
                    leading: Icon(Icons.event_outlined, color: subtitleColor),
                    title: Text(
                      s.experienceTitle ?? 'Experience',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                    ),
                    subtitle: Text(
                      _sessionSubtitle(s),
                      style: TextStyle(fontSize: 12, color: subtitleColor),
                    ),
                    trailing: s.moodRating != null
                        ? Icon(Icons.favorite, color: Colors.pink.shade300, size: 18)
                        : null,
                    onTap: () => context.push('${AppRoutes.experienceDetails}?id=${s.experienceId}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}