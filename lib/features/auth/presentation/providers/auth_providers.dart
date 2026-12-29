import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu.dart';
import '../../data/mock_auth_repository.dart';
import '../../data/mock_posyandu_repository.dart';
import '../../data/remote_auth_repository.dart';
import '../../data/remote_posyandu_repository.dart';
import '../../domain/auth_repository.dart';
import '../../domain/posyandu_repository.dart';

/// Tick pemicu rebuild seluruh provider backend bila pengguna mengganti
/// konfigurasi Cloud Supabase / Mode Offline saat aplikasi berjalan.
class BackendModeTickNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notifyModeChanged() => state++;
}

final backendModeTickProvider = NotifierProvider<BackendModeTickNotifier, int>(
  BackendModeTickNotifier.new,
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  ref.watch(backendModeTickProvider);
  if (AppConfig.useMockData) {
    return MockAuthRepository(
      store: ref.watch(mockDataStoreProvider),
      sessionStorage: ref.watch(sessionStorageProvider),
    );
  }
  return RemoteAuthRepository(
    client: ref.watch(supabaseClientProvider),
    sessionStorage: ref.watch(sessionStorageProvider),
  );
});

final posyanduRepositoryProvider = Provider<PosyanduRepository>((ref) {
  ref.watch(backendModeTickProvider);
  if (AppConfig.useMockData) {
    return MockPosyanduRepository(store: ref.watch(mockDataStoreProvider));
  }
  return RemotePosyanduRepository(client: ref.watch(supabaseClientProvider));
});

final posyanduListProvider = FutureProvider<List<Posyandu>>((ref) {
  return ref.watch(posyanduRepositoryProvider).getPosyanduList();
});

class SelectedPosyanduIdNotifier extends Notifier<String> {
  @override
  String build() => MockDataStore.defaultPosyanduId;

  void select(String id) {
    state = id;
  }
}

final selectedPosyanduIdProvider =
    NotifierProvider<SelectedPosyanduIdNotifier, String>(
      SelectedPosyanduIdNotifier.new,
    );

final activePosyanduProvider = FutureProvider<Posyandu>((ref) {
  final sessionUser = ref.watch(authSessionProvider).user;
  final String fallbackId = ref.watch(selectedPosyanduIdProvider);
  final String posyanduId = sessionUser?.posyanduId ?? fallbackId;
  return ref.watch(posyanduRepositoryProvider).getPosyanduById(posyanduId);
});

class AuthSessionState {
  const AuthSessionState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  final AppUser? user;
  final bool isLoading;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthSessionState copyWith({
    AppUser? user,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthSessionState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    ref.watch(backendModeTickProvider);
    if (!AppConfig.useMockData) {
      Future.microtask(_restoreSessionIfAvailable);
    }
    return const AuthSessionState();
  }

  Future<void> _restoreSessionIfAvailable() async {
    final restored = await ref.read(authRepositoryProvider).restoreSession();
    if (restored != null && state.user == null) {
      if (restored.posyanduId != null) {
        ref
            .read(selectedPosyanduIdProvider.notifier)
            .select(restored.posyanduId!);
      }
      state = AuthSessionState(user: restored);
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  Future<bool> loginParent({
    required String phone,
    required String password,
    required bool rememberMe,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .loginParent(
            phone: phone,
            password: password,
            rememberMe: rememberMe,
          );
      state = AuthSessionState(user: user);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.genericErrorBody,
      );
      return false;
    }
  }

  Future<bool> loginCadre({
    required String identifier,
    required String password,
    required String posyanduId,
    required bool rememberMe,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .loginCadre(
            identifier: identifier,
            password: password,
            posyanduId: posyanduId,
            rememberMe: rememberMe,
          );
      ref.read(selectedPosyanduIdProvider.notifier).select(posyanduId);
      state = AuthSessionState(user: user);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.genericErrorBody,
      );
      return false;
    }
  }

  Future<bool> registerParent({
    required String fullName,
    required String whatsappNumber,
    required String password,
    required String posyanduId,
    required String childFullName,
    required DateTime childBirthDate,
    required Gender childGender,
    String? childNik,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .registerParent(
            fullName: fullName,
            whatsappNumber: whatsappNumber,
            password: password,
            posyanduId: posyanduId,
            childFullName: childFullName,
            childBirthDate: childBirthDate,
            childGender: childGender,
            childNik: childNik,
          );
      state = AuthSessionState(user: user);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.genericErrorBody,
      );
      return false;
    }
  }

  Future<bool> registerCadre({
    required String fullName,
    required String nikOrCadreId,
    required String whatsappNumber,
    required String password,
    required String posyanduId,
    String jabatan = 'Kader Posyandu',
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .registerCadre(
            fullName: fullName,
            nikOrCadreId: nikOrCadreId,
            whatsappNumber: whatsappNumber,
            password: password,
            posyanduId: posyanduId,
            jabatan: jabatan,
          );
      ref.read(selectedPosyanduIdProvider.notifier).select(posyanduId);
      state = AuthSessionState(user: user);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.genericErrorBody,
      );
      return false;
    }
  }

  void updateCurrentUser(AppUser updatedUser) {
    state = state.copyWith(user: updatedUser);
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await ref.read(authRepositoryProvider).logout();
    state = const AuthSessionState();
  }
}

final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
      AuthSessionNotifier.new,
    );
