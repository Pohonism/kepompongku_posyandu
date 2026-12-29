import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/core/widgets/kepompong_logo.dart';
import 'package:kepompongku_posyandu/features/auth/presentation/screens/cadre_login_screen.dart';
import 'package:kepompongku_posyandu/features/history/presentation/screens/examination_history_screen.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets(
    'Revisi 1 & 3: Halaman Login Kader menampilkan KepompongLogo dan tidak menampilkan tombol Daftar Akun Kader',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: CadreLoginScreen())),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(KepompongLogo), findsOneWidget);
      expect(find.text('Masuk Kader Posyandu'), findsOneWidget);
      expect(
        find.text('Daftar Akun Kader / Petugas Baru'),
        findsNothing,
      );
      expect(
        find.text('Mengalami kendala akun atau pergantian petugas piket?'),
        findsOneWidget,
      );
      expect(
        find.text('Ingat saya di tablet/posko ini'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Revisi 2: Riwayat Pemeriksaan memakai Search Bar modern tanpa QR, tombol clear X kondisional, filter real-time, dan label Orang Tua:',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ExaminationHistoryScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      // Pastikan placeholder baru muncul dan tombol QR lama hilang
      expect(
        find.text('Cari nama balita atau orang tua...'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Buka pemindai kode QR Buku KIA/KMS'),
        findsNothing,
      );

      // Saat kosong, tombol clear X belum muncul
      expect(find.bySemanticsLabel('Bersihkan pencarian'), findsNothing);

      // Pastikan label "Orang Tua:" tampil dan tidak ada lagi "Ibu:"
      expect(find.textContaining('Orang Tua:'), findsWidgets);
      expect(find.textContaining('Ibu:'), findsNothing);

      // Ketik pencarian -> tombol X muncul & memfilter real-time seketika
      final searchInput = find.byType(TextFormField);
      await tester.enterText(searchInput, 'zxy_tidak_ada');
      await tester.pump();

      expect(find.bySemanticsLabel('Bersihkan pencarian'), findsOneWidget);
      expect(
        find.textContaining('Belum ada riwayat pemeriksaan yang cocok'),
        findsOneWidget,
      );

      // Klik tombol clear X -> teks bersih & daftar kembali tampil
      await tester.tap(find.bySemanticsLabel('Bersihkan pencarian'));
      await tester.pump();

      expect(find.bySemanticsLabel('Bersihkan pencarian'), findsNothing);
      expect(find.textContaining('Orang Tua:'), findsWidgets);
    },
  );
}
