import '../../../../shared/models/immunization_record.dart';
import '../domain/immunization_repository.dart';

class RemoteImmunizationRepository implements ImmunizationRepository {
  const RemoteImmunizationRepository();

  @override
  Future<List<ImmunizationRecord>> getImmunizationsByChild(String childId) {
    // TODO(DB): Query tabel `immunization_records` berdasarkan `child_id` urut `recommended_age_months`.
    throw UnimplementedError(
      'RemoteImmunizationRepository.getImmunizationsByChild belum diimplementasikan',
    );
  }

  @override
  Future<ImmunizationRecord?> getNextUpcomingImmunization(String childId) {
    // TODO(DB): Ambil jadwal imunisasi terdekat yang belum berstatus `selesai`.
    throw UnimplementedError(
      'RemoteImmunizationRepository.getNextUpcomingImmunization belum diimplementasikan',
    );
  }

  @override
  Future<List<String>> getSessionVaccineOptions() {
    // TODO(DB): Ambil daftar master vaksin aktif dari tabel `vaccine_catalog`.
    throw UnimplementedError(
      'RemoteImmunizationRepository.getSessionVaccineOptions belum diimplementasikan',
    );
  }
}
