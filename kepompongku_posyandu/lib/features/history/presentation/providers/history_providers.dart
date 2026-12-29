import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/summary_models.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/mock_history_repository.dart';
import '../../data/remote_history_repository.dart';
import '../../domain/history_repository.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockHistoryRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteHistoryRepository(client: ref.watch(supabaseClientProvider));
});

class SelectedHistoryFilterNotifier extends Notifier<HistoryFilterOption> {
  @override
  HistoryFilterOption build() => HistoryFilterOption.all;

  void select(HistoryFilterOption filter) {
    state = filter;
  }
}

final selectedHistoryFilterProvider =
    NotifierProvider<SelectedHistoryFilterNotifier, HistoryFilterOption>(
      SelectedHistoryFilterNotifier.new,
    );

class HistorySearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String query) {
    state = query;
  }
}

final historySearchQueryProvider =
    NotifierProvider<HistorySearchQueryNotifier, String>(
      HistorySearchQueryNotifier.new,
    );

final historyMonthlySummaryProvider = FutureProvider<HistorySummary>((
  ref,
) async {
  final posyandu = await ref.watch(activePosyanduProvider.future);
  return ref.watch(historyRepositoryProvider).getMonthlySummary(posyandu.id);
});

final examinationHistoryListProvider = FutureProvider<List<Examination>>((
  ref,
) async {
  final posyandu = await ref.watch(activePosyanduProvider.future);
  final filter = ref.watch(selectedHistoryFilterProvider);
  final query = ref.watch(historySearchQueryProvider);
  return ref
      .watch(historyRepositoryProvider)
      .getExaminations(posyanduId: posyandu.id, filter: filter, query: query);
});

class EppgbmSyncNotifier extends AsyncNotifier<SyncStatus> {
  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  @override
  Future<SyncStatus> build() {
    return ref.watch(syncServiceProvider).getSyncStatus();
  }

  Future<SyncStatus> triggerManualSync() async {
    _isSyncing = true;
    final previous = state.asData?.value;
    if (previous != null) {
      state = AsyncData(previous.copyWith(state: SyncState.syncing));
    }
    try {
      final updated = await ref.read(syncServiceProvider).syncNow();
      state = AsyncData(updated);
      return updated;
    } finally {
      _isSyncing = false;
    }
  }
}

final eppgbmSyncStatusProvider =
    AsyncNotifierProvider<EppgbmSyncNotifier, SyncStatus>(
      EppgbmSyncNotifier.new,
    );
