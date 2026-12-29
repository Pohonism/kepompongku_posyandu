import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/app.dart';
import 'package:kepompongku_posyandu/core/l10n/app_strings.dart';
import 'package:kepompongku_posyandu/core/router/app_router.dart';
import 'package:kepompongku_posyandu/core/router/app_routes.dart';
import 'package:kepompongku_posyandu/core/utils/date_utils.dart';
import 'package:kepompongku_posyandu/core/widgets/avatar_circle.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(AppDateUtils.localeId);
  });

  testWidgets(
    'Alur Login Orang Tua mock -> Beranda Orang Tua -> Perkembangan -> Guard -> Logout',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const KepompongKuApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Layar Pilih Peran -> Login Orang Tua
      await tester.tap(find.text(AppStrings.enterAsParent));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.parentLoginTitle), findsOneWidget);

      // 2. Validasi input tidak sesuai
      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), '12345');
      await tester.enterText(textFields.at(1), '123');
      await tester.tap(find.text(AppStrings.signInButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.errInvalidPhone), findsOneWidget);
      expect(find.text(AppStrings.errPasswordMinLength), findsOneWidget);

      // 3. Login kredensial mock valid (`081234567890` / `rahasia123`)
      await tester.enterText(textFields.at(0), '081234567890');
      await tester.enterText(textFields.at(1), 'rahasia123');
      await tester.tap(find.text(AppStrings.signInButton));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text(AppStrings.connecting), findsOneWidget);

      // Menunggu repository async selesai & data Beranda dimuat
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.titleParentHome), findsOneWidget);
      expect(find.text('Rayyan Al-Fatih'), findsOneWidget);
      expect(find.text('12.4'), findsOneWidget);
      expect(find.text('2 Hari Lagi'), findsOneWidget);
      expect(find.text('Status: Terdaftar (#14)'), findsOneWidget);

      // 4. Buka tab Perkembangan Anak melalui floating bottom nav
      await tester.tap(find.text(AppStrings.navParentGrowth));
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.titleChildGrowth), findsOneWidget);
      expect(find.text('Tumbuh Kembang Rayyan'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('5 dari 6'), findsOneWidget);

      // 5. Role guard menolak akses rute Kader oleh Orang Tua
      container.read(appRouterProvider).go(AppRoutes.cadreQueue);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.titleParentHome), findsOneWidget);

      // 6. Logout lewat AvatarCircle di ParentTopBar -> kembali ke Pilih Peran
      await tester.tap(find.byType(AvatarCircle).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.logoutButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.logoutConfirmTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.logoutButton).last);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.enterAsParent), findsOneWidget);
    },
  );

  testWidgets(
    'Alur Login Kader pada layar kecil 320dp & textScaleFactor 1.3 bebas overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(const ProviderScope(child: KepompongKuApp()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(AppStrings.enterAsCadre));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.enterAsCadre));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.cadreLoginTitle), findsOneWidget);

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), '3204125508900012');
      await tester.enterText(textFields.at(1), 'kader123');
      await tester.ensureVisible(find.text(AppStrings.enterCadrePortal));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.enterCadrePortal));

      // Pastikan seluruh chained FutureProvider (banner sesi + antrean) tuntas
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.titleCadreQueue), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
