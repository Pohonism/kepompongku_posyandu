import 'package:flutter_test/flutter_test.dart';
import 'package:kepompongku_posyandu/features/family_management/data/mock_family_management_repository.dart';
import 'package:kepompongku_posyandu/features/parent_registration/data/mock_parent_registration_repository.dart';
import 'package:kepompongku_posyandu/features/parent_registration/domain/parent_registration_repository.dart';
import 'package:kepompongku_posyandu/shared/mock/mock_data.dart';
import 'package:kepompongku_posyandu/shared/models/enums.dart';

void main() {
  group('Multi-Anak per Akun Orang Tua & Pengelolaan oleh Kader', () {
    test('Kader dapat mendaftarkan 1 akun Orang Tua dengan 2 anak sekaligus', () async {
      final store = MockDataStore();
      final regRepo = MockParentRegistrationRepository(store: store);
      final famRepo = MockFamilyManagementRepository(store: store);

      final res = await regRepo.registerParentAndChild(
        parentFullName: 'Ibu Kartika Dewi',
        whatsappNumber: '081277778888',
        temporaryPassword: 'Posyandu24',
        childFullName: 'Bima Sakti',
        birthDate: DateTime(2023, 3, 10),
        gender: Gender.male,
        posyanduId: MockDataStore.defaultPosyanduId,
        additionalChildren: [
          NewChildDraft(
            fullName: 'Larasati Dewi',
            birthDate: DateTime(2025, 1, 20),
            gender: Gender.female,
          ),
        ],
      );

      expect(res.effectiveChildren.length, 2);

      final families = await famRepo.getParentFamilies(
        posyanduId: MockDataStore.defaultPosyanduId,
      );
      final kartikaFamily = families.firstWhere(
        (f) => f.parent.id == res.parent.id,
      );
      expect(kartikaFamily.childCount, 2);
      expect(
        kartikaFamily.children.map((c) => c.fullName),
        containsAll(['Bima Sakti', 'Larasati Dewi']),
      );
    });

    test('Kader dapat menambah, mengubah, mengantrekan, & menghapus anak pada akun Orang Tua eksisting', () async {
      final store = MockDataStore();
      final famRepo = MockFamilyManagementRepository(store: store);

      final initialFamilies = await famRepo.getParentFamilies(
        posyanduId: MockDataStore.defaultPosyanduId,
      );
      final nurul = initialFamilies.firstWhere(
        (f) => f.parent.phone == '081234567890',
      );
      final initialCount = nurul.childCount;

      // 1. Tambah anak baru ke akun Ibu Nurul
      final added = await famRepo.addChildToParent(
        parentId: nurul.parent.id,
        posyanduId: MockDataStore.defaultPosyanduId,
        fullName: 'Hafiz Al-Fatih',
        birthDate: DateTime(2025, 6, 1),
        gender: Gender.male,
        enqueueTodaySession: true,
      );

      var refreshed = (await famRepo.getParentFamilies(
        posyanduId: MockDataStore.defaultPosyanduId,
      )).firstWhere((f) => f.parent.id == nurul.parent.id);
      expect(refreshed.childCount, initialCount + 1);

      // 2. Ubah data anak tersebut
      final updated = await famRepo.updateChild(
        childId: added.id,
        fullName: 'Muhammad Hafiz Al-Fatih',
        birthDate: DateTime(2025, 6, 1),
        gender: Gender.male,
        nik: '3204120106250077',
      );
      expect(updated.fullName, 'Muhammad Hafiz Al-Fatih');
      expect(updated.nik, '3204120106250077');

      // 3. Hapus profil anak tersebut
      await famRepo.removeChild(childId: added.id);
      refreshed = (await famRepo.getParentFamilies(
        posyanduId: MockDataStore.defaultPosyanduId,
      )).firstWhere((f) => f.parent.id == nurul.parent.id);
      expect(refreshed.childCount, initialCount);
    });
  });
}
