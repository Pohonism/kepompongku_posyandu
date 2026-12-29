import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Model event pop-up notifikasi lokal untuk ditampilkan juga sebagai
/// Heads-Up Banner visual di bagian atas layar aplikasi.
class LocalPopupBannerEvent {
  const LocalPopupBannerEvent({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.badgeLabel = 'NOTIFIKASI LOKAL PERANGKAT',
  });

  final int id;
  final String title;
  final String body;
  final DateTime timestamp;
  final String badgeLabel;
}

/// Mesin Notifikasi Lokal Perangkat (F6: Fitur Perangkat tanpa Push Server).
///
/// Menggunakan `flutter_local_notifications` untuk menampilkan pop-up
/// *Heads-Up Notification* asli pada sistem operasi Android (dan Browser Web),
/// dilengkapi juga dengan Heads-Up Pop-up Overlay di bagian atas aplikasi agar
/// notifikasi selalu terlihat jelas saat pengujian maupun demonstrasi.
class LocalNotificationEngine {
  LocalNotificationEngine._();

  static final LocalNotificationEngine instance = LocalNotificationEngine._();

  static const String channelId = 'kepompongku_posyandu_heads_up_v1';
  static const String channelName = 'Notifikasi & Pengingat Posyandu';
  static const String channelDesc =
      'Notifikasi lokal pengingat jadwal Posyandu, panggilan antrean, '
      'hasil KMS, dan imunisasi balita tanpa push server.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Stream/Notifier untuk memunculkan kartu pop-up melayang di atas layar.
  final ValueNotifier<LocalPopupBannerEvent?> activePopupBanner =
      ValueNotifier<LocalPopupBannerEvent?>(null);

  bool _initialized = false;
  bool _tzInitialized = false;
  int _nextId = 1001;

  /// Apakah sedang berjalan di dalam `flutter test` (agar tidak memanggil MethodChannel native).
  bool get _isRunningInFlutterTest {
    final bindingName = WidgetsBindingNameHelper.currentBindingTypeName();
    return bindingName.contains('TestWidgetsFlutterBinding') ||
        bindingName.contains('AutomatedTestWidgetsFlutterBinding') ||
        bindingName.contains('LiveTestWidgetsFlutterBinding');
  }

  Future<void> initialize() async {
    if (_initialized || _isRunningInFlutterTest) return;

    try {
      if (!_tzInitialized) {
        tz_data.initializeTimeZones();
        try {
          tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
        } catch (_) {
          // Gunakan zona waktu default bila lokasi spesifik tidak ditemukan.
        }
        _tzInitialized = true;
      }

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Buka KepompongKu',
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
      );

      await _plugin.initialize(settings: settings);

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            channelName,
            description: channelDesc,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
      }

      _initialized = true;
    } on MissingPluginException {
      // Aman diabaikan bila platform saat ini tidak memuat plugin native.
    } catch (e) {
      debugPrint('[LocalNotificationEngine] Init info: $e');
    }
  }

  /// Meminta izin runtime `POST_NOTIFICATIONS` pada Android 13+ (API 33+).
  Future<bool> requestPermissionIfNeeded() async {
    if (_isRunningInFlutterTest) return true;
    await initialize();

    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidImpl?.requestNotificationsPermission();
        return granted ?? true;
      }
      return true;
    } catch (e) {
      debugPrint('[LocalNotificationEngine] Permission check: $e');
      return true;
    }
  }

  NotificationDetails _buildDetails(String body) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        icon: '@mipmap/ic_launcher',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        ticker: 'KepompongKu Posyandu',
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// Menampilkan pop-up notifikasi lokal seketika (tanpa push dari server).
  Future<void> showInstantPopup({
    required String title,
    required String body,
    String? payload,
    String badgeLabel = 'NOTIFIKASI LOKAL PERANGKAT',
    bool showInAppOverlay = true,
  }) async {
    final id = _nextId++;

    if (showInAppOverlay) {
      activePopupBanner.value = LocalPopupBannerEvent(
        id: id,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        badgeLabel: badgeLabel,
      );
    }

    if (_isRunningInFlutterTest) return;

    await requestPermissionIfNeeded();
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _buildDetails(body),
        payload: payload,
      );
    } catch (e) {
      debugPrint('[LocalNotificationEngine] showInstantPopup fallback: $e');
    }
  }

  /// Menjadwalkan notifikasi lokal beberapa detik ke depan (misal 5 detik)
  /// sehingga pengguna dapat menekan tombol Home (keluar ke layar utama HP)
  /// dan melihat pop-up notifikasi Android muncul secara lokal tanpa server.
  Future<void> scheduleDelayedPopup({
    required String title,
    required String body,
    int delaySeconds = 5,
    String? payload,
  }) async {
    final safeSeconds = delaySeconds < 1 ? 1 : delaySeconds;

    if (_isRunningInFlutterTest) {
      activePopupBanner.value = LocalPopupBannerEvent(
        id: _nextId++,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        badgeLabel: 'TERJADWAL LOKAL (${safeSeconds}d)',
      );
      return;
    }

    await requestPermissionIfNeeded();
    final id = _nextId++;
    var scheduledViaOsAlarm = false;

    if (!kIsWeb && _tzInitialized) {
      try {
        final scheduledDate = tz.TZDateTime.now(
          tz.local,
        ).add(Duration(seconds: safeSeconds));

        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: _buildDetails(body),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
        scheduledViaOsAlarm = true;
      } catch (e) {
        debugPrint('[LocalNotificationEngine] zonedSchedule fallback: $e');
      }
    }

    // Timer pendamping: memperbarui overlay in-app (dan memicu show() bila di Web
    // atau bila OS membatasi alarm terjadwal).
    Timer(Duration(seconds: safeSeconds), () async {
      activePopupBanner.value = LocalPopupBannerEvent(
        id: id,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        badgeLabel: 'NOTIFIKASI TERJADWAL LOKAL',
      );
      if (!scheduledViaOsAlarm) {
        try {
          await _plugin.show(
            id: id,
            title: title,
            body: body,
            notificationDetails: _buildDetails(body),
            payload: payload,
          );
        } catch (_) {}
      }
    });
  }

  void dismissInAppBanner() {
    activePopupBanner.value = null;
  }
}

abstract final class WidgetsBindingNameHelper {
  static String currentBindingTypeName() {
    try {
      // ignore: invalid_use_of_protected_member
      return PlatformDispatcher.instance.runtimeType.toString() +
          WidgetsBindingObserverProbe.bindingRuntimeType();
    } catch (_) {
      return '';
    }
  }
}

abstract final class WidgetsBindingObserverProbe {
  static String bindingRuntimeType() {
    try {
      return _probeBinding();
    } catch (_) {
      return '';
    }
  }

  static String _probeBinding() {
    // Memeriksa nama tipe WidgetsBinding aktif tanpa memaksa inisialisasi baru.
    final dynamic binding = _tryReadBinding();
    return binding?.runtimeType.toString() ?? '';
  }

  static Object? _tryReadBinding() {
    try {
      return _WidgetsBindingAccessor.instanceOrNull;
    } catch (_) {
      return null;
    }
  }
}

class _WidgetsBindingAccessor {
  static Object? get instanceOrNull {
    // Menggunakan Zone value flutter_test bila tersedia.
    final testFlag = Zone.current[#test.invoker];
    if (testFlag != null) return 'TestWidgetsFlutterBinding';
    return null;
  }
}
