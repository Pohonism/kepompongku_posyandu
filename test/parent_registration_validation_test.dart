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
    'Validasi form Daftar Akun Orang Tua: wajib isi, HP Indonesia, tombol Acak, & NIK 16 digit',
    (tester) async {
      // Gunakan permukaan layar mobile penuh agar seluruh kartu form terbangun rapi
      tester.view.physicalSize = const Size(390, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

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
      container.read(appRouterProvider).go(AppRoutes.parentRegistration);
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.titleParentRegistration), findsOneWidget);
      // Pastikan placeholder format tanggal adalah dd/MM/yyyy (bukan mm/dd/yyyy)
      expect(find.text('dd/MM/yyyy'), findsOneWidget);
      expect(find.text('mm/dd/yyyy'), findsNothing);

      // Submit kosong -> muncul pesan wajib isi
      final submitFinder = find.text(AppStrings.createAccountAndSave);
      await tester.ensureVisible(submitFinder);
      await tester.pumpAndSettle();
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.errRequiredField), findsWidgets);

      // Uji tombol "Acak" menghasilkan sandi sementara 8–10 karakter
      final randomBtn = find.text(AppStrings.randomAction);
      await tester.ensureVisible(randomBtn);
      await tester.pumpAndSettle();
      await tester.tap(randomBtn);
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      final generatedPwd =
          tester.widget<TextFormField>(fields.at(2)).controller?.text ?? '';
      expect(generatedPwd.length, inInclusiveRange(8, 10));

      // Uji NIK kurang dari 16 digit -> error validasi NIK
      await tester.enterText(fields.at(0), 'Ibu Ratna Sari');
      await tester.enterText(fields.at(1), '081299887766');
      await tester.enterText(fields.at(3), 'Arka Pratama');
      await tester.enterText(fields.at(5), '32041299');

      await tester.ensureVisible(submitFinder);
      await tester.pumpAndSettle();
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.errNikLength), findsOneWidget);

      // Perbaiki NIK menjadi 16 digit valid -> error NIK hilang
      await tester.enterText(fields.at(5), '3204121505230099');
      await tester.ensureVisible(submitFinder);
      await tester.pumpAndSettle();
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.errNikLength), findsNothing);
    },
  );
}
