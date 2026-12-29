import '../../../../shared/models/examination.dart';

/// Kontrak repository pencatatan pemeriksaan balita (final maupun draft sementara).
abstract interface class ExaminationRepository {
  Future<Examination?> getDraftOrExistingByQueueId(String queueEntryId);
  Future<Examination> saveExamination(Examination examination);
}
