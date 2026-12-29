import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/app.dart';
import 'package:kepompongku_posyandu/core/l10n/app_strings.dart';
import 'package:kepompongku_posyandu/core/router/app_router.dart';
import 'package:kepompongku_posyandu/core/router/app_routes.dart';
import 'package:kepompongku_posyandu/core/utils/date_utils.dart';
import 'package:kepompongku_posyandu/features/auth/presentation/providers/auth_providers.dart';
import 'package:kepompongku_posyandu/shared/mock/mock_data.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(AppDateUtils.localeId);
  });

  testWidgets(
    'Antrean Kader: jumlah filter 24/14/3/7, filter status, pencarian real-time, & empty state',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Login sebagai Kader (majukan jam virtual FakeAsync)
      final loginFuture = container
          .read(authSessionProvider.notifier)
          .loginCadre(
            identifier: '3204125508900012',
            password: 'kader123',
            posyanduId: MockDataStore.defaultPosyanduId,
            rememberMe: true,
          );
      await tester.pump(const Duration(milliseconds: 600));
      await loginFuture;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const KepompongKuApp(),
        ),
      );
      container.read(appRouterProvider).go(AppRoutes.cadreQueue);
      await tester.pumpAndSettle();

      // Verifikasi ringkasan sasaran 24 & 4 kartu utama
      expect(find.text('24'), findsWidgets);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Rayyan Al-Fatih'), findsOneWidget);

      // Filter hanya status `Diperiksa` (3 balita)
      await tester.tap(find.text(AppStrings.filterExamining));
      await tester.pumpAndSettle();
      expect(find.text('Rayyan Al-Fatih'), findsOneWidget);
      expect(find.text('Aisyah Putri Maharani'), findsNothing);

      // Kembalikan ke `Semua` lalu uji pencarian nomor antrean / nama balita
      await tester.tap(find.text(AppStrings.filterAll));
      await tester.pumpAndSettle();

      final searchField = find.byType(TextFormField).first;
      await tester.enterText(searchField, 'Kenzo');
      await tester.pumpAndSettle();
      expect(find.text('Kenzo Alvaro Pratama'), findsOneWidget);
      expect(find.text('Rayyan Al-Fatih'), findsNothing);

      // Uji pencarian tidak ditemukan -> tampilkan empty state sesuai spesifikasi
      await tester.enterText(searchField, 'TidakAdaBalita999');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.emptyQueueSearchTitle), findsOneWidget);
      expect(find.text(AppStrings.emptyQueueSearchBody), findsOneWidget);
    },
  );
}
