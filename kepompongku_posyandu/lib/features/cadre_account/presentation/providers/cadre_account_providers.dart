import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/summary_models.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/mock_cadre_account_repository.dart';
import '../../data/remote_cadre_account_repository.dart';
import '../../domain/cadre_account_repository.dart';

final cadreAccountRepositoryProvider = Provider<CadreAccountRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockCadreAccountRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemoteCadreAccountRepository(client: ref.watch(supabaseClientProvider));
});

final cadreMonthlySummaryProvider = FutureProvider<CadreMonthlySummary>((
  ref,
) async {
  final user = ref.watch(authSessionProvider).user;
  final cadreId = user?.id ?? 'usr-cadre-01';
  return ref
      .watch(cadreAccountRepositoryProvider)
      .getMonthlyPerformance(cadreId);
});

final cadreNotificationPrefProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authSessionProvider).user;
  final cadreId = user?.id ?? 'usr-cadre-01';
  return ref
      .watch(cadreAccountRepositoryProvider)
      .getSessionNotificationEnabled(cadreId);
});
