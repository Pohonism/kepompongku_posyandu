import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepompongku_posyandu/core/theme/app_colors.dart';
import 'package:kepompongku_posyandu/core/theme/app_theme.dart';
import 'package:kepompongku_posyandu/core/widgets/metric_tile.dart';
import 'package:kepompongku_posyandu/core/widgets/status_chip.dart';
import 'package:kepompongku_posyandu/shared/models/enums.dart';

void main() {
  setUpAll(() {
  });

  testWidgets('Golden & anti-ellipsis test untuk seluruh varian StatusChip', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 220));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final showcase = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const Scaffold(
        backgroundColor: AppColors.canvasBase,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: RepaintBoundary(
              key: ValueKey('status-chip-golden'),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusChip(variant: StatusChipVariant.terdaftar),
                  StatusChip(variant: StatusChipVariant.menunggu),
                  StatusChip(variant: StatusChipVariant.diperiksa),
                  StatusChip(variant: StatusChipVariant.selesai),
                  StatusChip(variant: StatusChipVariant.pantauan),
                  StatusChip(variant: StatusChipVariant.mendatang),
                  StatusChip(variant: StatusChipVariant.sedangAktif),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(showcase);
    await tester.pump(const Duration(milliseconds: 100));

    // Pastikan tidak ada satupun Text pada StatusChip yang memakai ellipsis
    for (final textWidget in tester.widgetList<Text>(find.byType(Text))) {
      expect(textWidget.overflow, isNot(TextOverflow.ellipsis));
    }

    await expectLater(
      find.byKey(const ValueKey('status-chip-golden')),
      matchesGoldenFile('goldens/status_chips.png'),
    );
  });

  testWidgets('Golden test untuk MetricTile (Garis Hijau & Garis Kuning)', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 180));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final showcase = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const Scaffold(
        backgroundColor: AppColors.canvasBase,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: RepaintBoundary(
              key: ValueKey('metric-tile-golden'),
              child: Row(
                children: [
                  Expanded(
                    child: MetricTile(
                      label: 'Berat Badan',
                      value: '12.4',
                      unit: 'kg',
                      kmsStatus: GrowthStatus.garisHijau,
                      backgroundColor: AppColors.surfaceContainer,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: MetricTile(
                      label: 'Berat Badan',
                      value: '8.4',
                      unit: 'kg',
                      kmsStatus: GrowthStatus.garisKuning,
                      backgroundColor: AppColors.surfaceContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(showcase);
    await tester.pump(const Duration(milliseconds: 100));

    await expectLater(
      find.byKey(const ValueKey('metric-tile-golden')),
      matchesGoldenFile('goldens/metric_tiles.png'),
    );
  });
}
