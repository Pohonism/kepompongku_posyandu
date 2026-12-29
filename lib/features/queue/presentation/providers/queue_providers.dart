import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../../../../shared/models/queue_entry.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';

enum QueueFilterStatus { all, menunggu, diperiksa, selesai }

class SelectedQueueFilterNotifier extends Notifier<QueueFilterStatus> {
  @override
  QueueFilterStatus build() => QueueFilterStatus.all;

  void select(QueueFilterStatus filter) {
    state = filter;
  }
}

final selectedQueueFilterProvider =
    NotifierProvider<SelectedQueueFilterNotifier, QueueFilterStatus>(
      SelectedQueueFilterNotifier.new,
    );

class QueueSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String query) {
    state = query;
  }
}

final queueSearchQueryProvider =
    NotifierProvider<QueueSearchQueryNotifier, String>(
      QueueSearchQueryNotifier.new,
    );

class ActiveQueueSessionIdNotifier extends Notifier<String> {
  @override
  String build() => MockDataStore.todaySessionId;

  void selectSession(String sessionId) {
    state = sessionId;
  }
}

final activeQueueSessionIdProvider =
    NotifierProvider<ActiveQueueSessionIdNotifier, String>(
      ActiveQueueSessionIdNotifier.new,
    );

final todaySessionBannerProvider = FutureProvider<PosyanduSession?>((
  ref,
) async {
  final posyandu = await ref.watch(activePosyanduProvider.future);
  return ref
      .watch(sessionRepositoryProvider)
      .getActiveOrNextSession(posyandu.id);
});

final todayQueueListProvider = FutureProvider<List<QueueEntry>>((ref) async {
  var sessionId = ref.watch(activeQueueSessionIdProvider);
  if (!AppConfig.useMockData && sessionId == MockDataStore.todaySessionId) {
    final activeSession = await ref.watch(todaySessionBannerProvider.future);
    if (activeSession != null) {
      sessionId = activeSession.id;
    }
  }
  return ref.watch(queueRepositoryProvider).getQueue(sessionId: sessionId);
});

class FilteredQueueViewData {
  const FilteredQueueViewData({
    required this.allEntries,
    required this.visibleEntries,
    required this.waitingCount,
    required this.examiningCount,
    required this.doneCount,
  });

  final List<QueueEntry> allEntries;
  final List<QueueEntry> visibleEntries;
  final int waitingCount;
  final int examiningCount;
  final int doneCount;

  int get totalCount => allEntries.length;
}

final filteredQueueViewProvider = Provider<AsyncValue<FilteredQueueViewData>>((
  ref,
) {
  final asyncQueue = ref.watch(todayQueueListProvider);
  final selectedFilter = ref.watch(selectedQueueFilterProvider);
  final rawQuery = ref.watch(queueSearchQueryProvider).trim().toLowerCase();

  return asyncQueue.whenData((entries) {
    int waiting = 0;
    int examining = 0;
    int done = 0;

    for (final e in entries) {
      switch (e.status) {
        case QueueStatus.menunggu:
          waiting++;
        case QueueStatus.diperiksa:
          examining++;
        case QueueStatus.selesai:
          done++;
      }
    }

    final visible = entries.where((entry) {
      final matchesStatus = switch (selectedFilter) {
        QueueFilterStatus.all => true,
        QueueFilterStatus.menunggu => entry.status == QueueStatus.menunggu,
        QueueFilterStatus.diperiksa => entry.status == QueueStatus.diperiksa,
        QueueFilterStatus.selesai => entry.status == QueueStatus.selesai,
      };
      if (!matchesStatus) return false;

      if (rawQuery.isEmpty) return true;
      final numberStr = '${entry.queueNumber}';
      final hashNumber = '#${entry.queueNumber}';
      return entry.childName.toLowerCase().contains(rawQuery) ||
          entry.motherName.toLowerCase().contains(rawQuery) ||
          numberStr.contains(rawQuery) ||
          hashNumber.contains(rawQuery);
    }).toList();

    return FilteredQueueViewData(
      allEntries: entries,
      visibleEntries: visible,
      waitingCount: waiting,
      examiningCount: examining,
      doneCount: done,
    );
  });
});
