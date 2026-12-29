import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kepompongku_posyandu/app.dart';
import 'package:kepompongku_posyandu/core/l10n/app_strings.dart';
import 'package:kepompongku_posyandu/core/router/app_router.dart';
import 'package:kepompongku_posyandu/core/router/app_routes.dart';
import 'package:kepompongku_posyandu/core/utils/date_utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(AppDateUtils.localeId);
  });

  testWidgets(
    'Fase 1 Galeri Komponen tampil tanpa overflow pada layar 320dp & font 1.3x',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(
              size: Size(320, 844),
              textScaler: TextScaler.linear(1.3),
            ),
            child: KepompongKuApp(),
          ),
        ),
      );
      container.read(appRouterProvider).go(AppRoutes.devGallery);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(AppStrings.devGalleryTitle), findsOneWidget);

      final listFinder = find.byType(ListView);
      for (int i = 0; i < 5; i++) {
        await tester.drag(listFinder, const Offset(0, -520));
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull);
      }
    },
  );
}
