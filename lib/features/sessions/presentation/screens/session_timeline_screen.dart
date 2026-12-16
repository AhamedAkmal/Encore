import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_message_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../routing/routes.dart';
import '../../domain/providers/session_providers.dart';
import '../widgets/session_card.dart';

class SessionTimelineScreen extends ConsumerStatefulWidget {
  const SessionTimelineScreen({super.key});

  @override
  ConsumerState<SessionTimelineScreen> createState() => _SessionTimelineScreenState();
}

class _SessionTimelineScreenState extends ConsumerState<SessionTimelineScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sessionNotifierProvider.notifier).fetchSessions();
    });
  }

  Future<void> _confirmDelete(String sessionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Session'),
        content: const Text('Are you sure you want to delete this session log? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await ref.read(sessionNotifierProvider.notifier).deleteSession(sessionId);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete session')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sessionNotifierProvider);

    ref.listen<SessionState>(sessionNotifierProvider, (prev, next) {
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
        title: const Text('Session Timeline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(sessionNotifierProvider.notifier).fetchSessions(),
          ),
        ],
      ),
      body: _buildBody(context, state),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addSession),
        icon: const Icon(Icons.add),
        label: const Text('Log Session'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SessionState state) {
    if (state.isLoading && state.sessions.isEmpty) {
      return const LoadingIndicator(message: 'Loading sessions...');
    }
    if (state.errorMessage != null && state.sessions.isEmpty) {
      return ErrorMessageWidget(
        message: state.errorMessage!,
        onRetry: () => ref.read(sessionNotifierProvider.notifier).fetchSessions(),
      );
    }
    if (state.sessions.isEmpty) {
      return EmptyStateWidget(
        title: 'No sessions yet',
        description: 'Log your first session to start building your entertainment timeline.',
        icon: Icons.timeline_outlined,
        actionLabel: 'Log Session',
        onAction: () => context.push(AppRoutes.addSession),
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(sessionNotifierProvider.notifier).fetchSessions(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.sessions.length,
        itemBuilder: (context, index) {
          final session = state.sessions[index];
          return SessionCard(
            session: session,
            onEdit: () => context.push('${AppRoutes.editSession}?id=${session.id}'),
            onDelete: () => _confirmDelete(session.id),
          );
        },
      ),
    );
  }
}