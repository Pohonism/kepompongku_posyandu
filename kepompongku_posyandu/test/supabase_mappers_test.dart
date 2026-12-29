import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/core/supabase/supabase_mappers.dart';
import 'package:kepompongku_posyandu/shared/models/enums.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('SupabaseMappers — Pemetaan Skema PostgreSQL ke Model Flutter', () {
    test('mapProfile memetakan Kader & Orang Tua dengan benar', () {
      final kader = SupabaseMappers.mapProfile({
        'id': '22222222-2222-4222-8222-222222222201',
        'role': 'kader',
        'nama_lengkap': 'Bidan Siti Aminah',
        'no_whatsapp': '081210000012',
        'id_kader': 'KDR-3204-0012',
        'nik': '3204124501880012',
        'active_posyandu_id': '11111111-1111-4111-8111-111111111101',
        'is_sip_verified': true,
      });

      expect(kader.role, UserRole.cadre);
      expect(kader.nik, '3204124501880012');
      expect(kader.isSipVerified, isTrue);

      final parent = SupabaseMappers.mapProfile({
        'id': '33333333-3333-4333-8333-333333333301',
        'role': 'orang_tua',
        'nama_lengkap': 'Nurul Aini',
        'no_whatsapp': '081234567890',
      });
      expect(parent.role, UserRole.parent);
    });

    test('mapPosyandu menambahkan awalan RW bila belum ada', () {
      final pos = SupabaseMappers.mapPosyandu({
        'id': '11111111-1111-4111-8111-111111111101',
        'nama': 'Posyandu Balita Melati 03',
        'alamat_lokasi': 'Balai Warga RW 05, Kel. Mekarwangi',
        'rw': '05',
        'kelurahan': 'Mekarwangi',
        'pembina': {'nama_lengkap': 'Bidan Siti Fatimah, Amd.Keb'},
      });

      expect(pos.activeBaseLabel, 'Posyandu Balita Melati 03 • RW 05');
      expect(pos.assignedMidwifeName, 'Bidan Siti Fatimah, Amd.Keb');
    });

    test('mapQueueView & mapExaminationView menghitung selisih BB/TB dan status KMS', () {
      final queue = SupabaseMappers.mapQueueView({
        'queue_id': '66666666-6666-4666-8666-666666666614',
        'session_id': '55555555-5555-4555-8555-555555555502',
        'child_id': '44444444-4444-4444-8444-444444444401',
        'nama_balita': 'Rayyan Al-Fatih',
        'jenis_kelamin': 'L',
        'usia_bulan': 24,
        'nik_balita': '3204121605220021',
        'nama_orang_tua': 'Nurul Aini',
        'nomor_antrean': 14,
        'status_antrean': 'diperiksa',
        'bb_sebelumnya_kg': 12.1,
        'tb_sebelumnya_cm': 87.5,
        'layanan_direncanakan': 'Vitamin A & Antropometri',
      });

      expect(queue.queueLabel, '#14');
      expect(queue.status, QueueStatus.diperiksa);
      expect(queue.childNikMasked, '320412••••••0021');
      expect(queue.lastWeightKg, 12.1);

      final exam = SupabaseMappers.mapExaminationView({
        'examination_id': '77777777-7777-4777-8777-777777777701',
        'child_id': '44444444-4444-4444-8444-444444444406',
        'nama_balita': 'Arka Danendra',
        'usia_bulan': 12,
        'nama_ibu': 'Maya Lestari',
        'session_id': '55555555-5555-4555-8555-555555555502',
        'queue_id': '66666666-6666-4666-8666-666666666613',
        'tanggal_periksa': '2026-12-15',
        'berat_badan_kg': 8.4,
        'perubahan_bb_kg': -0.2,
        'tinggi_badan_cm': 74.0,
        'perubahan_tb_cm': 0.8,
        'lingkar_kepala_cm': 45.4,
        'lila_cm': 12.3,
        'vitamin_a_diberikan': true,
        'obat_cacing_diberikan': false,
        'status_kms': 'garis_kuning',
        'status_gizi': 'pantauan_gizi',
        'status_lingkar_kepala': 'normosefal',
        'status_lila': 'pita_kuning',
        'status_pemeriksaan': 'selesai',
      });

      expect(exam.prevWeightKg, 8.6);
      expect(exam.weightDiffKg, -0.2);
      expect(exam.kmsStatus, GrowthStatus.garisKuning);
      expect(exam.lilaStatus, LilaStatus.pitaKuning);
      expect(exam.supplements, contains(Supplement.vitaminA));
      expect(exam.isDraft, isFalse);
    });
  });
}
