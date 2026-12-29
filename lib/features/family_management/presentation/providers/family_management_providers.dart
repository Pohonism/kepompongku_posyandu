import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/mock_family_management_repository.dart';
import '../../data/remote_family_management_repository.dart';
import '../../domain/family_management_repository.dart';

final familyManagementRepositoryProvider =
    Provider<FamilyManagementRepository>((ref) {
      if (AppConfig.useMockData) {
        return MockFamilyManagementRepository(
          store: ref.watch(mockDataStoreProvider),
        );
      }
      return RemoteFamilyManagementRepository(
        client: ref.watch(supabaseClientProvider),
      );
    });

class FamilySearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String value) {
    state = value;
  }
}

final familySearchQueryProvider =
    NotifierProvider<FamilySearchQueryNotifier, String>(
      FamilySearchQueryNotifier.new,
    );

final parentFamiliesListProvider =
    FutureProvider.autoDispose<List<ParentFamilyAccount>>((ref) async {
      final posyandu = await ref.watch(activePosyanduProvider.future);
      return ref
          .watch(familyManagementRepositoryProvider)
          .getParentFamilies(posyanduId: posyandu.id);
    });

final filteredParentFamiliesProvider =
    Provider.autoDispose<AsyncValue<List<ParentFamilyAccount>>>((ref) {
      final asyncFamilies = ref.watch(parentFamiliesListProvider);
      final q = ref.watch(familySearchQueryProvider).trim().toLowerCase();

      return asyncFamilies.whenData((families) {
        if (q.isEmpty) return families;
        return families.where((f) {
          final parentMatch =
              f.parent.fullName.toLowerCase().contains(q) ||
              f.parent.phone.toLowerCase().contains(q);
          if (parentMatch) return true;
          return f.children.any(
            (c) =>
                c.fullName.toLowerCase().contains(q) ||
                (c.nik?.toLowerCase().contains(q) ?? false),
          );
        }).toList();
      });
    });
