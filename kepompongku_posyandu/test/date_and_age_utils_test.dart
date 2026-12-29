import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/core/services/growth_assessment_service.dart';
import 'package:kepompongku_posyandu/core/utils/age_utils.dart';
import 'package:kepompongku_posyandu/core/utils/date_utils.dart';
import 'package:kepompongku_posyandu/features/parent_registration/presentation/providers/parent_registration_providers.dart';
import 'package:kepompongku_posyandu/shared/models/app_user.dart';
import 'package:kepompongku_posyandu/shared/models/child.dart';
import 'package:kepompongku_posyandu/shared/models/enums.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(AppDateUtils.localeId);
  });

  group('Kalkulasi Hitung Mundur & Format Tanggal id_ID', () {
    test('formatFullDate menghasilkan "Kamis, 16 Mei 2024"', () {
      final formatted = AppDateUtils.formatFullDate(DateTime(2024, 5, 16));
      expect(formatted, 'Kamis, 16 Mei 2024');
    });

    test('formatInputDate menghasilkan format dd/MM/yyyy', () {
      expect(AppDateUtils.formatInputDate(DateTime(2022, 5, 4)), '04/05/2022');
    });

    test('formatCountdownLabel menghitung selisih hari secara dinamis', () {
      final refParent = DateTime(2024, 5, 14, 9, 30);
      expect(
        AppDateUtils.formatCountdownLabel(
          targetDate: DateTime(2024, 5, 16),
          referenceDate: refParent,
        ),
        '2 Hari Lagi',
      );

      final refCadre = DateTime(2024, 5, 16, 11, 42);
      expect(
        AppDateUtils.formatCountdownLabel(
          targetDate: DateTime(2024, 5, 28),
          referenceDate: refCadre,
        ),
        '12 Hari Lagi',
      );
      expect(
        AppDateUtils.formatCountdownLabel(
          targetDate: DateTime(2024, 5, 16),
          referenceDate: refCadre,
        ),
        'Hari Ini',
      );
      expect(
        AppDateUtils.formatCountdownLabel(
          targetDate: DateTime(2024, 5, 17),
          referenceDate: refCadre,
        ),
        'Besok',
      );
    });

    test('greetingForTime menyesuaikan jam pagi/siang/sore/malam', () {
      expect(
        AppDateUtils.greetingForTime(DateTime(2024, 5, 16, 7)),
        'Selamat Pagi',
      );
      expect(
        AppDateUtils.greetingForTime(DateTime(2024, 5, 16, 13)),
        'Selamat Siang',
      );
      expect(
        AppDateUtils.greetingForTime(DateTime(2024, 5, 16, 16)),
        'Selamat Sore',
      );
      expect(
        AppDateUtils.greetingForTime(DateTime(2024, 5, 16, 20)),
        'Selamat Malam',
      );
    });
  });

  group('Kalkulasi Usia Balita & Serialisasi snake_case', () {
    test('AgeUtils menghitung usia bulan & label ringkas secara akurat', () {
      final months = AgeUtils.ageInMonths(
        birthDate: DateTime(2022, 5, 14),
        referenceDate: DateTime(2024, 5, 14),
      );
      expect(months, 24);
      expect(AgeUtils.formatMonthsLabel(months), '24 Bulan');
      expect(AgeUtils.formatYearsMonthsCompact(months), '2 thn');
      expect(AgeUtils.formatYearsMonthsCompact(27), '2 thn 3 bln');
      expect(AgeUtils.formatYearsMonthsCompact(6), '6 bln');
    });

    test('Model AppUser & Child memakai key JSON snake_case', () {
      const user = AppUser(
        id: 'u-1',
        role: UserRole.cadre,
        fullName: 'Bidan Siti Aminah',
        phone: '081322004412',
        cadreCode: 'KDR-3204-0012',
        posyanduId: 'psy-melati-03',
        isSipVerified: true,
      );
      final json = user.toJson();
      expect(json['full_name'], 'Bidan Siti Aminah');
      expect(json['cadre_code'], 'KDR-3204-0012');
      expect(json['posyandu_id'], 'psy-melati-03');
      expect(AppUser.fromJson(json), user);
      expect(user.initials, 'SA');

      final child = Child(
        id: 'c-1',
        parentId: 'u-parent',
        motherName: 'Nurul Aini',
        fullName: 'Rayyan Al-Fatih',
        birthDate: DateTime(2022, 5, 14),
        gender: Gender.male,
        nik: '3204121405220021',
        lastWeightKg: 12.4,
      );
      final childJson = child.toJson();
      expect(childJson['parent_id'], 'u-parent');
      expect(childJson['last_weight_kg'], 12.4);
      expect(child.maskedNik, '320412••••••0021');
    });

    test('PlaceholderGrowthAssessmentService & generator sandi sementara', () {
      const service = PlaceholderGrowthAssessmentService();
      final normal = service.assess(
        ageMonths: 24,
        gender: Gender.male,
        weightKg: 12.4,
        prevWeightKg: 12.1,
        heightCm: 88.5,
        prevHeightCm: 87.5,
        headCircumferenceCm: 48.2,
        upperArmCircumferenceCm: 15.0,
      );
      expect(normal.kmsStatus, GrowthStatus.garisHijau);
      expect(normal.weightBadgeLabel, '+0.3 kg (Normal)');
      expect(normal.heightBadgeLabel, '+1.0 cm');
      expect(normal.lkStatus, HeadCircumferenceStatus.normosefal);
      expect(normal.lilaStatus, LilaStatus.pitaHijau);

      final pwd = generateTemporaryPassword(length: 9, seed: 42);
      expect(pwd.length, inInclusiveRange(8, 10));
    });
  });
}
