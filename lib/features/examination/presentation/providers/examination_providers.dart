import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/queue_entry.dart';
import '../../../child_growth/presentation/providers/child_growth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../../data/mock_examination_repository.dart';
import '../../data/remote_examination_repository.dart';
import '../../domain/examination_repository.dart';

final examinationRepositoryProvider = Provider<ExaminationRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockExaminationRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteExaminationRepository(client: ref.watch(supabaseClientProvider));
});

class ExaminationFormBootstrap {
  const ExaminationFormBootstrap({
    required this.queueEntry,
    required this.vaccineOptions,
    this.existingOrDraft,
  });

  final QueueEntry queueEntry;
  final List<String> vaccineOptions;
  final Examination? existingOrDraft;
}

final examinationBootstrapProvider =
    FutureProvider.family<ExaminationFormBootstrap, String>((
      ref,
      queueEntryId,
    ) async {
      final queueEntry = await ref
          .watch(queueRepositoryProvider)
          .getQueueEntryById(queueEntryId);
      if (queueEntry == null) {
        throw StateError('Data antrean pemeriksaan tidak ditemukan.');
      }

      final existing = await ref
          .watch(examinationRepositoryProvider)
          .getDraftOrExistingByQueueId(queueEntryId);
      final vaccines = await ref
          .watch(immunizationRepositoryProvider)
          .getSessionVaccineOptions();

      // Pastikan provider kurva tersedia untuk penyegaran pasca-simpan
      ref.keepAlive();

      return ExaminationFormBootstrap(
        queueEntry: queueEntry,
        vaccineOptions: vaccines,
        existingOrDraft: existing,
      );
    });

void invalidatePostExaminationProviders(Ref ref) {
  ref.invalidate(parentHomeDashboardProvider);
  ref.invalidate(childGrowthScreenDataProvider);
}
