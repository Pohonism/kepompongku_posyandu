import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contact_service.dart';
import 'export_service.dart';
import 'growth_assessment_service.dart';
import 'notification_service.dart';
import 'qr_scanner_service.dart';
import 'queue_call_service.dart';
import 'reminder_service.dart';
import 'session_storage.dart';
import 'sync_service.dart';
import 'whatsapp_service.dart';

final sessionStorageProvider = Provider<SessionStorage>((ref) {
  return InMemorySessionStorage();
});

final whatsAppServiceProvider = Provider<WhatsAppService>((ref) {
  return const DeviceWhatsAppService();
});

final contactServiceProvider = Provider<ContactService>((ref) {
  return WhatsAppContactService(
    whatsAppService: ref.watch(whatsAppServiceProvider),
  );
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return const LocalDeviceNotificationService();
});

final reminderServiceProvider = Provider<ReminderService>((ref) {
  return const LocalReminderService();
});

final queueCallServiceProvider = Provider<QueueCallService>((ref) {
  return const LocalQueueCallService();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return StubSyncService();
});

final exportServiceProvider = Provider<ExportService>((ref) {
  return const StubExportService();
});

final qrScannerServiceProvider = Provider<QrScannerService>((ref) {
  return const StubQrScannerService();
});

final growthAssessmentServiceProvider = Provider<GrowthAssessmentService>((
  ref,
) {
  return const PlaceholderGrowthAssessmentService();
});
