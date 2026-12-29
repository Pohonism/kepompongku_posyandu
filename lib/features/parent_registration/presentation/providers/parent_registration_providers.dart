import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../data/mock_parent_registration_repository.dart';
import '../../data/remote_parent_registration_repository.dart';
import '../../domain/parent_registration_repository.dart';

final parentRegistrationRepositoryProvider =
    Provider<ParentRegistrationRepository>((ref) {
      if (AppConfig.useMockData) {
        return MockParentRegistrationRepository(
          store: ref.watch(mockDataStoreProvider),
        );
      }
      return RemoteParentRegistrationRepository(
        client: ref.watch(supabaseClientProvider),
      );
    });

/// Generator kata sandi sementara 8–10 karakter alfanumerik mudah dibaca
/// (tanpa karakter ambigu seperti `0/O` atau `1/l/I`).
String generateTemporaryPassword({int length = 9, int? seed}) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
  final safeLength = length.clamp(8, 10);
  final rng = seed != null ? math.Random(seed) : math.Random.secure();
  final buffer = StringBuffer();
  for (int i = 0; i < safeLength; i++) {
    buffer.write(alphabet[rng.nextInt(alphabet.length)]);
  }
  return buffer.toString();
}
