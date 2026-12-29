import 'package:flutter/foundation.dart';

import '../../shared/models/enums.dart';
import '../../shared/models/summary_models.dart';
import '../config/app_config.dart';

/// Layanan sinkronisasi data pemeriksaan ke e-PPGBM & SATUSEHAT Kementerian Kesehatan.
abstract interface class SyncService {
  Future<SyncStatus> getSyncStatus();
  Future<SyncStatus> syncNow();
}

class StubSyncService implements SyncService {
  SyncStatus _current = SyncStatus(
    lastSyncedAt: AppConfig.mockCadreReferenceDate,
    state: SyncState.synced,
    syncTimeLabel: 'Hari ini, 11:42 WIB (Otomatis)',
  );

  @override
  Future<SyncStatus> getSyncStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
    return _current;
  }

  @override
  Future<SyncStatus> syncNow() async {
    // TODO(INTEGRATION): Kirim batch FHIR Encounter/Observation ke SATUSEHAT
    // dan endpoint pelaporan gizi e-PPGBM Puskesmas.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _current = SyncStatus(
      lastSyncedAt: now,
      state: SyncState.synced,
      syncTimeLabel: 'Baru saja, $hh:$mm WIB (Tersinkronisasi)',
    );
    debugPrint('[SyncService] Sinkronisasi e-PPGBM berhasil pada $hh:$mm');
    return _current;
  }
}
