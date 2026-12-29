import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/services/local_notification_engine.dart';
import 'core/utils/date_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(AppDateUtils.localeId);
  Intl.defaultLocale = AppDateUtils.localeId;

  await AppConfig.initializeBackend();
  await LocalNotificationEngine.instance.initialize();

  runApp(const ProviderScope(child: KepompongKuApp()));
}
