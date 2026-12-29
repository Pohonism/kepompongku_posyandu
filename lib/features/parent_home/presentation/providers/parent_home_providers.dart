import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/immunization_record.dart';
import '../../../../shared/models/posyandu.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../../../../shared/models/queue_entry.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../child_growth/data/mock_immunization_repository.dart';
import '../../../child_growth/data/remote_immunization_repository.dart';
import '../../../child_growth/domain/immunization_repository.dart';
import '../../../queue/data/mock_queue_repository.dart';
import '../../../queue/data/remote_queue_repository.dart';
import '../../../queue/domain/queue_repository.dart';
import '../../../schedule/data/mock_session_repository.dart';
import '../../../schedule/data/remote_session_repository.dart';
import '../../../schedule/domain/session_repository.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../data/mock_child_repository.dart';
import '../../data/remote_child_repository.dart';
import '../../domain/child_repository.dart';

final childRepositoryProvider = Provider<ChildRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockChildRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteChildRepository(client: ref.watch(supabaseClientProvider));
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockSessionRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteSessionRepository(client: ref.watch(supabaseClientProvider));
});

final queueRepositoryProvider = Provider<QueueRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockQueueRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteQueueRepository(client: ref.watch(supabaseClientProvider));
});

final immunizationRepositoryProvider = Provider<ImmunizationRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockImmunizationRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteImmunizationRepository(
    client: ref.watch(supabaseClientProvider),
  );
});

class SelectedParentChildIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String childId) {
    state = childId;
  }
}

final selectedParentChildIdProvider =
    NotifierProvider<SelectedParentChildIdNotifier, String?>(
      SelectedParentChildIdNotifier.new,
    );

final parentChildrenProvider = FutureProvider.autoDispose<List<Child>>((
  ref,
) async {
  final user = ref.watch(authSessionProvider).user;
  if (user == null) return const [];
  return ref.watch(childRepositoryProvider).getChildrenByParent(user.id);
});

final activeParentChildProvider = FutureProvider.autoDispose<Child?>((
  ref,
) async {
  final children = await ref.watch(parentChildrenProvider.future);
  if (children.isEmpty) return null;
  final selectedId = ref.watch(selectedParentChildIdProvider);
  if (selectedId == null) return children.first;
  return children.firstWhere(
    (c) => c.id == selectedId,
    orElse: () => children.first,
  );
});

class ParentHomeDashboardData {
  const ParentHomeDashboardData({
    required this.children,
    required this.activeChild,
    required this.posyandu,
    required this.nextSession,
    required this.queueEntry,
    required this.upcomingImmunization,
    required this.whatsappReminderEnabled,
  });

  final List<Child> children;
  final Child activeChild;
  final Posyandu posyandu;
  final PosyanduSession? nextSession;
  final QueueEntry? queueEntry;
  final ImmunizationRecord? upcomingImmunization;
  final bool whatsappReminderEnabled;
}

final parentHomeDashboardProvider = FutureProvider<ParentHomeDashboardData>((
  ref,
) async {
  final user = ref.watch(authSessionProvider).user;
  final parentId = user?.id ?? 'usr-parent-01';
  final posyanduId = user?.posyanduId ?? MockDataStore.defaultPosyanduId;

  final children = await ref.watch(parentChildrenProvider.future);
  final activeChild = await ref.watch(activeParentChildProvider.future);
  if (activeChild == null) {
    throw StateError('Belum ada data anak terdaftar pada akun ini.');
  }

  final posyandu = await ref
      .watch(posyanduRepositoryProvider)
      .getPosyanduById(posyanduId);
  final nextSession = await ref
      .watch(sessionRepositoryProvider)
      .getActiveOrNextSession(posyanduId);

  QueueEntry? queueEntry;
  if (nextSession != null) {
    queueEntry = await ref
        .watch(queueRepositoryProvider)
        .getChildQueueEntry(sessionId: nextSession.id, childId: activeChild.id);
  }

  final upcomingImm = await ref
      .watch(immunizationRepositoryProvider)
      .getNextUpcomingImmunization(activeChild.id);

  final waEnabled = await ref
      .watch(childRepositoryProvider)
      .getWhatsappReminderEnabled(parentId);

  return ParentHomeDashboardData(
    children: children,
    activeChild: activeChild,
    posyandu: posyandu,
    nextSession: nextSession,
    queueEntry: queueEntry,
    upcomingImmunization: upcomingImm,
    whatsappReminderEnabled: waEnabled,
  );
});
