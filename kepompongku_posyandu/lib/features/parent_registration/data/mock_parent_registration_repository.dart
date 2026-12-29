import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/age_utils.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/parent_registration_repository.dart';

class MockParentRegistrationRepository implements ParentRegistrationRepository {
  MockParentRegistrationRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<ParentRegistrationResult> registerParentAndChild({
    required String parentFullName,
    required String whatsappNumber,
    required String temporaryPassword,
    required String childFullName,
    required DateTime birthDate,
    required Gender gender,
    required String posyanduId,
    String? childNik,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 480));
    final normalizedPhone = MockDataStore.normalizePhone(whatsappNumber);

    final duplicate = _store.users.any(
      (u) =>
          u.role == UserRole.parent &&
          MockDataStore.normalizePhone(u.phone) == normalizedPhone,
    );
    if (duplicate) {
      throw const ValidationException(
        'Nomor WhatsApp tersebut sudah terdaftar pada akun orang tua lain.',
      );
    }

    final ts = DateTime.now().millisecondsSinceEpoch;
    final parent = AppUser(
      id: 'usr-parent-$ts',
      role: UserRole.parent,
      fullName: parentFullName.trim(),
      phone: normalizedPhone,
      posyanduId: posyanduId,
    );

    final cleanNik = (childNik != null && childNik.trim().isNotEmpty)
        ? childNik.trim()
        : null;

    final child = Child(
      id: 'child-$ts',
      parentId: parent.id,
      motherName: parentFullName.trim(),
      fullName: childFullName.trim(),
      birthDate: birthDate,
      gender: gender,
      nik: cleanNik,
      kmsStatus: GrowthStatus.garisHijau,
    );

    _store.users.add(parent);
    _store.userPasswords[parent.id] = temporaryPassword;
    _store.parentWhatsappReminderPrefs[parent.id] = true;
    _store.children.add(child);

    // Tambahkan juga ke antrean sesi aktif hari ini agar langsung siap diperiksa
    final nextQueueNo = _store.nextQueueNumber(MockDataStore.todaySessionId);
    final ageMonths = AgeUtils.ageInMonths(
      birthDate: birthDate,
      referenceDate: AppConfig.mockCadreReferenceDate,
    );
    _store.queueEntries.add(
      QueueEntry(
        id: _store.nextQueueEntryId(MockDataStore.todaySessionId, nextQueueNo),
        sessionId: MockDataStore.todaySessionId,
        childId: child.id,
        childName: child.fullName,
        childGender: child.gender,
        childAgeMonths: ageMonths,
        childNikMasked: child.maskedNik,
        motherName: parent.fullName,
        queueNumber: nextQueueNo,
        status: QueueStatus.menunggu,
        scheduledImmunization: 'Penimbangan Perdana',
        estimatedWait: 'Baru terdaftar',
      ),
    );
    _store.notifyQueueChanged();

    return ParentRegistrationResult(parent: parent, child: child);
  }
}
