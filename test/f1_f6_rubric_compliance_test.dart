import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/core/services/local_notification_engine.dart';
import 'package:kepompongku_posyandu/core/services/service_providers.dart';
import 'package:kepompongku_posyandu/core/services/whatsapp_service.dart';
import 'package:kepompongku_posyandu/core/utils/date_utils.dart';
import 'package:kepompongku_posyandu/features/auth/presentation/providers/auth_providers.dart';
import 'package:kepompongku_posyandu/features/cadre_account/presentation/providers/cadre_account_providers.dart';
import 'package:kepompongku_posyandu/features/child_growth/presentation/providers/child_growth_providers.dart';
import 'package:kepompongku_posyandu/features/examination/presentation/providers/examination_providers.dart';
import 'package:kepompongku_posyandu/features/family_management/presentation/providers/family_management_providers.dart';
import 'package:kepompongku_posyandu/features/parent_home/presentation/providers/parent_home_providers.dart';
import 'package:kepompongku_posyandu/features/queue/presentation/providers/queue_providers.dart';
import 'package:kepompongku_posyandu/shared/mock/mock_data.dart';
import 'package:kepompongku_posyandu/shared/models/enums.dart';
import 'package:kepompongku_posyandu/shared/models/examination.dart';
import 'package:kepompongku_posyandu/shared/models/posyandu_session.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(AppDateUtils.localeId);
  });

  group('Verifikasi Kepatuhan Rubrik F1 – F6 KepompongKu Posyandu', () {
    test(
      'F1: Register, Login, & Logout dengan 2 Role berbeda (Orang Tua & Kader)',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final authNotifier = container.read(authSessionProvider.notifier);

        // 1. Register Role 1: Orang Tua
        final okParent = await authNotifier.registerParent(
          fullName: 'Ibu Sari Dewi',
          whatsappNumber: '081277665544',
          password: 'password123',
          posyanduId: MockDataStore.defaultPosyanduId,
          childFullName: 'Nadia Putri',
          childBirthDate: DateTime(2024, 1, 10),
          childGender: Gender.female,
        );
        expect(okParent, isTrue);
        expect(
          container.read(authSessionProvider).user?.role,
          UserRole.parent,
        );

        // Logout Orang Tua
        await authNotifier.logout();
        expect(container.read(authSessionProvider).user, isNull);

        // Login ulang Orang Tua
        final reloginParent = await authNotifier.loginParent(
          phone: '081277665544',
          password: 'password123',
          rememberMe: true,
        );
        expect(reloginParent, isTrue);
        await authNotifier.logout();

        // 2. Register Role 2: Kader Posyandu
        final okCadre = await authNotifier.registerCadre(
          fullName: 'Kader Lestari',
          nikOrCadreId: '3204125508909988',
          whatsappNumber: '081399887766',
          password: 'password123',
          posyanduId: MockDataStore.defaultPosyanduId,
          jabatan: 'Kader Meja 2',
        );
        expect(okCadre, isTrue);
        expect(
          container.read(authSessionProvider).user?.role,
          UserRole.cadre,
        );

        await authNotifier.logout();
        expect(container.read(authSessionProvider).user, isNull);
      },
    );

    test(
      'F2: CRUD Lengkap 2 Data Master (Balita & Jadwal Sesi) + Data Referensi',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        // Data Referensi: Unit Posyandu & Vaksin Wajib
        final posyanduList = await container.read(posyanduListProvider.future);
        expect(posyanduList, isNotEmpty);

        // Master Data 1 (Balita): Create, Read, Update, Delete
        final familyRepo = container.read(familyManagementRepositoryProvider);
        final initialFamilies = await familyRepo.getParentFamilies(
          posyanduId: MockDataStore.defaultPosyanduId,
        );
        final targetParent = initialFamilies.first.parent;

        final addedChild = await familyRepo.addChildToParent(
          parentId: targetParent.id,
          posyanduId: MockDataStore.defaultPosyanduId,
          fullName: 'Balita Uji CRUD',
          birthDate: DateTime(2023, 8, 12),
          gender: Gender.male,
        );
        expect(addedChild.fullName, 'Balita Uji CRUD');

        final updatedChild = await familyRepo.updateChild(
          childId: addedChild.id,
          fullName: 'Balita Uji CRUD Revisi',
          birthDate: DateTime(2023, 8, 12),
          gender: Gender.male,
        );
        expect(updatedChild.fullName, 'Balita Uji CRUD Revisi');

        await familyRepo.removeChild(childId: addedChild.id);

        // Master Data 2 (Jadwal Sesi Posyandu): Create, Read, Update, Delete
        final sessionRepo = container.read(sessionRepositoryProvider);
        final createdSession = await sessionRepo.createSession(
          PosyanduSession(
            id: 'ses-crud-01',
            posyanduId: MockDataStore.defaultPosyanduId,
            title: 'Sesi Uji CRUD',
            date: DateTime(2024, 5, 29),
            startTime: '08:00',
            endTime: '11:00',
            location: 'Balai RW 05',
            services: const ['Penimbangan', 'Imunisasi'],
            status: SessionStatus.upcoming,
            targetCount: 25,
            attendedCount: 0,
            registeredParentCount: 0,
          ),
        );

        final sessionsMay = await sessionRepo.getSessionsByMonth(
          posyanduId: MockDataStore.defaultPosyanduId,
          year: 2024,
          month: 5,
        );
        expect(sessionsMay.any((s) => s.id == createdSession.id), isTrue);

        await sessionRepo.updateSession(
          createdSession.copyWith(title: 'Sesi Uji CRUD Diperbarui'),
        );
        final afterUpdate = await sessionRepo.getSessionsByMonth(
          posyanduId: MockDataStore.defaultPosyanduId,
          year: 2024,
          month: 5,
        );
        expect(
          afterUpdate.any((s) => s.title == 'Sesi Uji CRUD Diperbarui'),
          isTrue,
        );

        await sessionRepo.deleteSession(createdSession.id);
        final afterDelete = await sessionRepo.getSessionsByMonth(
          posyanduId: MockDataStore.defaultPosyanduId,
          year: 2024,
          month: 5,
        );
        expect(afterDelete.any((s) => s.id == createdSession.id), isFalse);
      },
    );

    test(
      'F3, F4, F5, & F6: Transaksi 3 Status Berurutan, Riwayat Pengguna, Pencarian, Ringkasan Admin, & Notifikasi Lokal',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        // Login sebagai Orang Tua untuk mengecek riwayat transaksi per pengguna
        await container.read(authSessionProvider.notifier).loginParent(
              phone: '081234567890',
              password: 'rahasia123',
              rememberMe: false,
            );
        final growthData = await container.read(
          childGrowthScreenDataProvider.future,
        );
        expect(growthData.immunizations.length, 6); // 6 Referensi Vaksin
        expect(growthData.examinationHistory, isNotEmpty);

        // Transisi 3 Status Berurutan: Menunggu -> Diperiksa -> Selesai
        final queueRepo = container.read(queueRepositoryProvider);
        final allQueue = await queueRepo.getQueue(
          sessionId: MockDataStore.todaySessionId,
        );
        final waitingItem = allQueue.firstWhere(
          (q) => q.status == QueueStatus.menunggu,
        );
        expect(waitingItem.status, QueueStatus.menunggu);

        // Status 1 -> Status 2 (Diperiksa)
        await queueRepo.callQueue(waitingItem.id);
        final calledItem = await queueRepo.getQueueEntryById(waitingItem.id);
        expect(calledItem?.status, QueueStatus.diperiksa);

        // Status 2 -> Status 3 (Selesai)
        await container.read(examinationRepositoryProvider).saveExamination(
              Examination(
                id: 'exam-test-${waitingItem.id}',
                childId: waitingItem.childId,
                childName: waitingItem.childName,
                childAgeMonths: waitingItem.childAgeMonths,
                motherName: waitingItem.motherName,
                sessionId: waitingItem.sessionId,
                sessionDate: DateTime(2024, 5, 16),
                queueEntryId: waitingItem.id,
                weightKg: 10.2,
                heightCm: 78.5,
                headCircumferenceCm: 45.0,
                upperArmCircumferenceCm: 14.2,
                supplements: const [Supplement.vitaminA],
                cadreNotes: 'Tumbuh sehat',
                kmsStatus: GrowthStatus.garisHijau,
                lkStatus: HeadCircumferenceStatus.normosefal,
                lilaStatus: LilaStatus.pitaHijau,
                examinedBy: const ['Bidan Siti'],
                isDraft: false,
                createdAt: DateTime(2024, 5, 16),
              ),
            );
        final finishedItem = await queueRepo.getQueueEntryById(waitingItem.id);
        expect(finishedItem?.status, QueueStatus.selesai);

        // F4 Pencarian: filter daftar keluarga berdasarkan kata kunci
        final sub = container.listen(
          filteredParentFamiliesProvider,
          (_, _) {},
        );
        addTearDown(sub.close);
        await container.read(parentFamiliesListProvider.future);
        container
            .read(familySearchQueryProvider.notifier)
            .updateQuery('Rayyan');
        final searchedFamilies =
            container.read(filteredParentFamiliesProvider).value ?? const [];
        expect(searchedFamilies, isNotEmpty);

        // F5 Ringkasan Admin: total data master & transaksi per status
        container.invalidate(todayQueueListProvider);
        final adminStats = await container.read(
          cadreAdminOverviewProvider.future,
        );
        expect(adminStats.totalParents, greaterThan(0));
        expect(adminStats.totalChildren, greaterThan(0));
        expect(adminStats.totalSchedulesInMonth, greaterThan(0));
        expect(
          adminStats.waitingCount +
              adminStats.examiningCount +
              adminStats.doneCount,
          adminStats.totalQueueTransactions,
        );

        // F6 Fitur Perangkat: Notifikasi Lokal Pop-up (tanpa push server) & Format WA
        LocalNotificationEngine.instance.dismissInAppBanner();
        await container
            .read(notificationServiceProvider)
            .triggerInstantTestNotification(
              title: 'Uji Pop-up F6',
              body: 'Notifikasi lokal tanpa push server aktif!',
            );
        final banner =
            LocalNotificationEngine.instance.activePopupBanner.value;
        expect(banner, isNotNull);
        expect(banner?.title, 'Uji Pop-up F6');

        expect(
          DeviceWhatsAppService.toInternationalDigits('0812-3456-7890'),
          '6281234567890',
        );
      },
    );
  });
}
