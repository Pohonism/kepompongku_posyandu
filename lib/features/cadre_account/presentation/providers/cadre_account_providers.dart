import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/summary_models.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../family_management/presentation/providers/family_management_providers.dart';
import '../../../queue/presentation/providers/queue_providers.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../data/mock_cadre_account_repository.dart';
import '../../data/remote_cadre_account_repository.dart';
import '../../domain/cadre_account_repository.dart';

/// Model Ringkasan Admin Posyandu (F5: Angka total jumlah data master & jumlah transaksi per status).
class CadreAdminOverviewStats {
  const CadreAdminOverviewStats({
    required this.totalParents,
    required this.totalChildren,
    required this.totalSchedulesInMonth,
    required this.totalVaccineReferences,
    required this.totalQueueTransactions,
    required this.waitingCount,
    required this.examiningCount,
    required this.doneCount,
  });

  final int totalParents;
  final int totalChildren;
  final int totalSchedulesInMonth;
  final int totalVaccineReferences;

  final int totalQueueTransactions;
  final int waitingCount;
  final int examiningCount;
  final int doneCount;
}

final cadreAccountRepositoryProvider = Provider<CadreAccountRepository>((ref) {
  ref.watch(backendModeTickProvider);
  if (AppConfig.useMockData) {
    return MockCadreAccountRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteCadreAccountRepository(client: ref.watch(supabaseClientProvider));
});

final cadreMonthlySummaryProvider = FutureProvider<CadreMonthlySummary>((
  ref,
) async {
  final user = ref.watch(authSessionProvider).user;
  final cadreId = user?.id ?? 'usr-cadre-01';
  return ref
      .watch(cadreAccountRepositoryProvider)
      .getMonthlyPerformance(cadreId);
});

final cadreNotificationPrefProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authSessionProvider).user;
  final cadreId = user?.id ?? 'usr-cadre-01';
  return ref
      .watch(cadreAccountRepositoryProvider)
      .getSessionNotificationEnabled(cadreId);
});

/// Provider F5 Ringkasan Admin: menggabungkan angka total Data Master & Transaksi per Status.
final cadreAdminOverviewProvider = FutureProvider<CadreAdminOverviewStats>((
  ref,
) async {
  final families = await ref.watch(parentFamiliesListProvider.future);
  final sessions = await ref.watch(monthlySessionsProvider.future);
  final queueEntries = await ref.watch(todayQueueListProvider.future);

  final totalParents = families.length;
  final totalChildren = families.fold<int>(
    0,
    (sum, item) => sum + item.children.length,
  );

  final waiting = queueEntries
      .where((e) => e.status == QueueStatus.menunggu)
      .length;
  final examining = queueEntries
      .where((e) => e.status == QueueStatus.diperiksa)
      .length;
  final done = queueEntries
      .where((e) => e.status == QueueStatus.selesai)
      .length;

  return CadreAdminOverviewStats(
    totalParents: totalParents,
    totalChildren: totalChildren,
    totalSchedulesInMonth: sessions.length,
    totalVaccineReferences: 6,
    totalQueueTransactions: queueEntries.length,
    waitingCount: waiting,
    examiningCount: examining,
    doneCount: done,
  );
});
