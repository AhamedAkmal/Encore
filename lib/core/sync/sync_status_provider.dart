import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SyncPhase {
  online, 
  offline, 
  pending, 
  syncing, 
  failed, 
  conflict, 
}

class SyncStatusState {
  final SyncPhase phase;
  final int pendingCount;
  final int failedCount;
  final int conflictCount;
  final String? lastError;
  final DateTime? lastSyncAt;

  const SyncStatusState({
    this.phase = SyncPhase.online,
    this.pendingCount = 0,
    this.failedCount = 0,
    this.conflictCount = 0,
    this.lastError,
    this.lastSyncAt,
  });

  SyncStatusState copyWith({
    SyncPhase? phase,
    int? pendingCount,
    int? failedCount,
    int? conflictCount,
    String? lastError,
    DateTime? lastSyncAt,
    bool clearError = false,
  }) {
    return SyncStatusState(
      phase: phase ?? this.phase,
      pendingCount: pendingCount ?? this.pendingCount,
      failedCount: failedCount ?? this.failedCount,
      conflictCount: conflictCount ?? this.conflictCount,
      lastError: clearError ? null : (lastError ?? this.lastError),
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }
}

class SyncStatusNotifier extends Notifier<SyncStatusState> {
  @override
  SyncStatusState build() => const SyncStatusState();

  void setOffline() => state = state.copyWith(phase: SyncPhase.offline);

  void setOnline() {
    if (state.phase == SyncPhase.offline) {
      state = state.copyWith(phase: SyncPhase.online, clearError: true);
    }
  }

  void setPending(int count) {
    state = state.copyWith(
      pendingCount: count,
      phase: (state.phase == SyncPhase.offline || state.phase == SyncPhase.syncing)
          ? state.phase
          : (count > 0 ? SyncPhase.pending : SyncPhase.online),
    );
  }

  void setSyncing() => state = state.copyWith(phase: SyncPhase.syncing, clearError: true);

  void setCompleted({
    required int pendingCount,
    required int failedCount,
    required int conflictCount,
    String? lastError,
  }) {
    SyncPhase phase;
    if (failedCount > 0) {
      phase = SyncPhase.failed;
    } else if (conflictCount > 0) {
      phase = SyncPhase.conflict;
    } else if (pendingCount > 0) {
      phase = SyncPhase.pending;
    } else {
      phase = SyncPhase.online;
    }
    state = state.copyWith(
      phase: phase,
      pendingCount: pendingCount,
      failedCount: failedCount,
      conflictCount: conflictCount,
      lastError: lastError,
      lastSyncAt: DateTime.now(),
    );
  }
}

final syncStatusProvider =
    NotifierProvider<SyncStatusNotifier, SyncStatusState>(() => SyncStatusNotifier());