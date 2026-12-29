import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/age_utils.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/immunization_record.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/family_management_repository.dart';

class MockFamilyManagementRepository implements FamilyManagementRepository {
  MockFamilyManagementRepository({required MockDataStore store})
    : _store = store;

  final MockDataStore _store;

  @override
  Future<List<ParentFamilyAccount>> getParentFamilies({
    required String posyanduId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final parents = _store.users
        .where((u) => u.role == UserRole.parent)
        .toList();

    // Tampilkan juga orang tua implisit dari daftar anak mock bila belum ada objek AppUser-nya
    final knownIds = parents.map((p) => p.id).toSet();
    for (final c in _store.children) {
      if (!knownIds.contains(c.parentId)) {
        knownIds.add(c.parentId);
        parents.add(
          AppUser(
            id: c.parentId,
            role: UserRole.parent,
            fullName: c.motherName.isNotEmpty ? c.motherName : 'Orang Tua Wali',
            phone: '081200000000',
            posyanduId: posyanduId,
          ),
        );
      }
    }

    return [
      for (final p in parents)
        ParentFamilyAccount(
          parent: p,
          children: _store.children
              .where((c) => c.parentId == p.id)
              .toList(),
        ),
    ];
  }

  @override
  Future<Child> addChildToParent({
    required String parentId,
    required String posyanduId,
    required String fullName,
    required DateTime birthDate,
    required Gender gender,
    String? nik,
    bool enqueueTodaySession = false,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
    final cleanNik = (nik != null && nik.trim().isNotEmpty) ? nik.trim() : null;
    if (cleanNik != null && _store.children.any((c) => c.nik == cleanNik)) {
      throw const ValidationException(
        'NIK balita tersebut sudah terdaftar pada data anak lain.',
      );
    }

    final parent = _store.users.firstWhere(
      (u) => u.id == parentId,
      orElse: () => AppUser(
        id: parentId,
        role: UserRole.parent,
        fullName: 'Orang Tua',
        phone: '',
        posyanduId: posyanduId,
      ),
    );

    final ts = DateTime.now().millisecondsSinceEpoch;
    final child = Child(
      id: 'child-$ts',
      parentId: parentId,
      motherName: parent.fullName,
      fullName: fullName.trim(),
      birthDate: birthDate,
      gender: gender,
      nik: cleanNik,
      kmsStatus: GrowthStatus.garisHijau,
    );

    _store.children.add(child);
    _store.immunizationsByChild[child.id] = <ImmunizationRecord>[
      ImmunizationRecord(
        id: 'imm-${child.id}-1',
        childId: child.id,
        name: 'Hepatitis B (HB-0)',
        description: 'Usia 0 Bulan • Dosis Pertama',
        recommendedAgeMonths: 0,
        badgeText: 'Bulan Ini',
        status: ImmunizationStatus.bulanIni,
      ),
    ];

    if (enqueueTodaySession) {
      await enqueueChildToTodaySession(
        childId: child.id,
        posyanduId: posyanduId,
      );
    }

    return child;
  }

  @override
  Future<Child> updateChild({
    required String childId,
    required String fullName,
    required DateTime birthDate,
    required Gender gender,
    String? nik,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final idx = _store.children.indexWhere((c) => c.id == childId);
    if (idx == -1) {
      throw const NotFoundException('Data balita tidak ditemukan.');
    }

    final cleanNik = (nik != null && nik.trim().isNotEmpty) ? nik.trim() : null;
    if (cleanNik != null &&
        _store.children.any((c) => c.id != childId && c.nik == cleanNik)) {
      throw const ValidationException(
        'NIK balita tersebut sudah dipakai oleh anak lain.',
      );
    }

    final updated = _store.children[idx].copyWith(
      fullName: fullName.trim(),
      birthDate: birthDate,
      gender: gender,
      nik: cleanNik,
    );
    _store.children[idx] = updated;
    return updated;
  }

  @override
  Future<void> removeChild({required String childId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    _store.children.removeWhere((c) => c.id == childId);
    _store.queueEntries.removeWhere(
      (q) => q.childId == childId && q.status == QueueStatus.menunggu,
    );
    _store.notifyQueueChanged();
  }

  @override
  Future<AppUser> updateParentInfo({
    required String parentId,
    required String fullName,
    required String whatsappNumber,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    final normPhone = MockDataStore.normalizePhone(whatsappNumber);

    final dup = _store.users.any(
      (u) =>
          u.id != parentId &&
          MockDataStore.normalizePhone(u.phone) == normPhone,
    );
    if (dup) {
      throw const ValidationException(
        'Nomor WhatsApp sudah digunakan oleh akun lain.',
      );
    }

    final idx = _store.users.indexWhere((u) => u.id == parentId);
    if (idx == -1) {
      throw const NotFoundException('Akun Orang Tua tidak ditemukan.');
    }

    final updated = _store.users[idx].copyWith(
      fullName: fullName.trim(),
      phone: normPhone,
    );
    _store.users[idx] = updated;

    for (var i = 0; i < _store.children.length; i++) {
      if (_store.children[i].parentId == parentId) {
        _store.children[i] = _store.children[i].copyWith(
          motherName: fullName.trim(),
        );
      }
    }

    return updated;
  }

  @override
  Future<QueueEntry> enqueueChildToTodaySession({
    required String childId,
    required String posyanduId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final existing = _store.queueEntries.where(
      (q) =>
          q.sessionId == MockDataStore.todaySessionId && q.childId == childId,
    );
    if (existing.isNotEmpty) return existing.first;

    final child = _store.children.firstWhere(
      (c) => c.id == childId,
      orElse: () => throw const NotFoundException('Data anak tidak ditemukan.'),
    );

    final nextNo = _store.nextQueueNumber(MockDataStore.todaySessionId);
    final entry = QueueEntry(
      id: _store.nextQueueEntryId(MockDataStore.todaySessionId, nextNo),
      sessionId: MockDataStore.todaySessionId,
      childId: child.id,
      childName: child.fullName,
      childGender: child.gender,
      childAgeMonths: AgeUtils.ageInMonths(
        birthDate: child.birthDate,
        referenceDate: AppConfig.mockCadreReferenceDate,
      ),
      childNikMasked: child.maskedNik,
      motherName: child.motherName,
      queueNumber: nextNo,
      status: QueueStatus.menunggu,
      scheduledService: 'Penimbangan & Antropometri',
      estimatedWait: 'Baru terdaftar',
    );

    _store.queueEntries.add(entry);
    _store.notifyQueueChanged();
    return entry;
  }
}
