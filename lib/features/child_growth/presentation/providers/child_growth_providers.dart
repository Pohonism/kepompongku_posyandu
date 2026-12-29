import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/growth_models.dart';
import '../../../../shared/models/immunization_record.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../../data/mock_growth_repository.dart';
import '../../data/remote_growth_repository.dart';
import '../../domain/growth_repository.dart';

enum GrowthMetricKind { weight, height }

final growthRepositoryProvider = Provider<GrowthRepository>((ref) {
  ref.watch(backendModeTickProvider);
  if (AppConfig.useMockData) {
    return MockGrowthRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteGrowthRepository(client: ref.watch(supabaseClientProvider));
});

class SelectedGrowthMetricNotifier extends Notifier<GrowthMetricKind> {
  @override
  GrowthMetricKind build() => GrowthMetricKind.weight;

  void select(GrowthMetricKind kind) {
    state = kind;
  }
}

final selectedGrowthMetricProvider =
    NotifierProvider<SelectedGrowthMetricNotifier, GrowthMetricKind>(
      SelectedGrowthMetricNotifier.new,
    );

class ChildGrowthScreenData {
  const ChildGrowthScreenData({
    required this.child,
    required this.weightPoints,
    required this.heightPoints,
    required this.whoWeightBand,
    required this.whoHeightBand,
    required this.immunizations,
    this.examinationHistory = const [],
  });

  final Child child;
  final List<GrowthPoint> weightPoints;
  final List<GrowthPoint> heightPoints;
  final List<WhoBandPoint> whoWeightBand;
  final List<WhoBandPoint> whoHeightBand;
  final List<ImmunizationRecord> immunizations;
  final List<Examination> examinationHistory;

  int get completedImmunizationCount =>
      immunizations.where((i) => i.status.name == 'selesai').length;
}

final childGrowthScreenDataProvider = FutureProvider<ChildGrowthScreenData>((
  ref,
) async {
  final activeChild = await ref.watch(activeParentChildProvider.future);
  if (activeChild == null) {
    throw StateError('Profil anak belum tersedia.');
  }

  final growthRepo = ref.watch(growthRepositoryProvider);
  final immRepo = ref.watch(immunizationRepositoryProvider);
  final historyRepo = ref.watch(historyRepositoryProvider);

  final weightPoints = await growthRepo.getWeightHistory(activeChild.id);
  final heightPoints = await growthRepo.getHeightHistory(activeChild.id);
  final whoWeight = await growthRepo.getWhoWeightBand(activeChild.gender);
  final whoHeight = await growthRepo.getWhoHeightBand(activeChild.gender);
  final immunizations = await immRepo.getImmunizationsByChild(activeChild.id);
  final examHistory = await historyRepo.getExaminationsByChild(activeChild.id);

  return ChildGrowthScreenData(
    child: activeChild,
    weightPoints: weightPoints,
    heightPoints: heightPoints,
    whoWeightBand: whoWeight,
    whoHeightBand: whoHeight,
    immunizations: immunizations,
    examinationHistory: examHistory,
  );
});
