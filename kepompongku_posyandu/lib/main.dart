import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/utils/date_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(AppDateUtils.localeId);
  Intl.defaultLocale = AppDateUtils.localeId;

  if (!AppConfig.useMockData) {
    if (AppConfig.supabasePublishableKey.trim().isEmpty) {
      throw StateError(
        'SUPABASE_PUBLISHABLE_KEY belum diisi. Jalankan dengan '
        '`flutter run --dart-define-from-file=env.json`',
      );
    }
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
  }

  runApp(const ProviderScope(child: KepompongKuApp()));
}
