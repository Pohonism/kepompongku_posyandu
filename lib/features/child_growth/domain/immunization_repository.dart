import '../../../../shared/models/immunization_record.dart';

/// Kontrak repository rekam & jadwal imunisasi wajib balita.
abstract interface class ImmunizationRepository {
  Future<List<ImmunizationRecord>> getImmunizationsByChild(String childId);
  Future<ImmunizationRecord?> getNextUpcomingImmunization(String childId);
  Future<List<String>> getSessionVaccineOptions();
}
