import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';

/// Satu akun Orang Tua beserta daftar seluruh anak (multi-anak) yang terdaftar.
class ParentFamilyAccount {
  const ParentFamilyAccount({
    required this.parent,
    required this.children,
  });

  final AppUser parent;
  final List<Child> children;

  int get childCount => children.length;
}

/// Kontrak repository bagi Kader untuk mengelola akun Orang Tua & banyak anak (multi-anak).
abstract interface class FamilyManagementRepository {
  Future<List<ParentFamilyAccount>> getParentFamilies({
    required String posyanduId,
  });

  Future<Child> addChildToParent({
    required String parentId,
    required String posyanduId,
    required String fullName,
    required DateTime birthDate,
    required Gender gender,
    String? nik,
    bool enqueueTodaySession = false,
  });

  Future<Child> updateChild({
    required String childId,
    required String fullName,
    required DateTime birthDate,
    required Gender gender,
    String? nik,
  });

  Future<void> removeChild({required String childId});

  Future<AppUser> updateParentInfo({
    required String parentId,
    required String fullName,
    required String whatsappNumber,
  });

  Future<QueueEntry> enqueueChildToTodaySession({
    required String childId,
    required String posyanduId,
  });
}
