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

final contactServiceProvider = Provider<ContactService>((ref) {
  return StubContactService();
});

final whatsAppServiceProvider = Provider<WhatsAppService>((ref) {
  return const StubWhatsAppService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return const StubNotificationService();
});

final reminderServiceProvider = Provider<ReminderService>((ref) {
  return const StubReminderService();
});

final queueCallServiceProvider = Provider<QueueCallService>((ref) {
  return const StubQueueCallService();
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
