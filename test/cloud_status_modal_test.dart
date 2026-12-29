import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepompongku_posyandu/app.dart';

void main() {
  testWidgets(
    'Popup ikon awan hanya menampilkan status sederhana tanpa URL, API key, maupun form input',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: KepompongKuApp()));
      await tester.pumpAndSettle();

      final cloudButton = find.bySemanticsLabel('Status Koneksi Server');
      expect(cloudButton, findsOneWidget);

      await tester.tap(cloudButton);
      await tester.pumpAndSettle();

      expect(find.text('Status Koneksi'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'Terhubung ke Server|Offline')),
        findsWidgets,
      );

      // Pastikan tidak ada form input maupun detail kredensial/URL Supabase di UI
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.textContaining('Publishable Key'), findsNothing);
      expect(find.textContaining('Supabase Project URL'), findsNothing);
      expect(find.textContaining('sb_publishable'), findsNothing);
      expect(find.textContaining('supabase.co'), findsNothing);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('Status Koneksi'), findsNothing);
    },
  );
}
