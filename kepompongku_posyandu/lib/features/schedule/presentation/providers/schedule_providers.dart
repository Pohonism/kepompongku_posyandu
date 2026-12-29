import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';

class ScheduleMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    if (AppConfig.useMockData) return DateTime(2024, 5);
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1);
  }
}

final scheduleMonthProvider = NotifierProvider<ScheduleMonthNotifier, DateTime>(
  ScheduleMonthNotifier.new,
);

final monthlySessionsProvider = FutureProvider<List<PosyanduSession>>((
  ref,
) async {
  final monthDate = ref.watch(scheduleMonthProvider);
  final posyandu = await ref.watch(activePosyanduProvider.future);
  return ref
      .watch(sessionRepositoryProvider)
      .getSessionsByMonth(
        posyanduId: posyandu.id,
        year: monthDate.year,
        month: monthDate.month,
      );
});
