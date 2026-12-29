import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/cadre_login_screen.dart';
import '../../features/auth/presentation/screens/parent_login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/cadre_account/presentation/screens/cadre_account_screen.dart';
import '../../features/child_growth/presentation/screens/child_growth_screen.dart';
import '../../features/examination/presentation/screens/child_examination_screen.dart';
import '../../features/family_management/presentation/screens/family_management_screen.dart';
import '../../features/history/presentation/screens/examination_history_screen.dart';
import '../../features/parent_home/presentation/screens/parent_home_screen.dart';
import '../../features/parent_registration/presentation/screens/parent_registration_screen.dart';
import '../../features/queue/presentation/screens/today_queue_screen.dart';
import '../../features/schedule/presentation/screens/posyandu_schedule_screen.dart';
import '../../shared/models/enums.dart';
import '../widgets/cadre_bottom_nav.dart';
import '../widgets/dev_component_gallery_screen.dart';
import '../widgets/parent_bottom_nav.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final roleNotifier = ValueNotifier<UserRole?>(
    ref.read(authSessionProvider).user?.role,
  );
  ref.onDispose(roleNotifier.dispose);

  ref.listen<AuthSessionState>(authSessionProvider, (_, next) {
    roleNotifier.value = next.user?.role;
  });

  return GoRouter(
    initialLocation: AppRoutes.welcome,
    refreshListenable: roleNotifier,
    redirect: (context, state) {
      final path = state.matchedLocation;

      // Galeri komponen internal tetap dapat diakses pada mode debug.
      if (kDebugMode && path == AppRoutes.devGallery) {
        return null;
      }

      final activeRole = ref.read(authSessionProvider).user?.role;
      final isPublicAuthRoute =
          path == AppRoutes.welcome ||
          path == AppRoutes.parentLogin ||
          path == AppRoutes.cadreLogin ||
          path == AppRoutes.register;

      // Belum login: hanya boleh pilih peran, login, atau register.
      if (activeRole == null) {
        return isPublicAuthRoute ? null : AppRoutes.welcome;
      }

      // Role Orang Tua: hanya boleh rute `/orang-tua/*`.
      if (activeRole == UserRole.parent) {
        if (isPublicAuthRoute || path.startsWith('/kader')) {
          return AppRoutes.parentHome;
        }
      }

      // Role Kader: hanya boleh rute `/kader/*`.
      if (activeRole == UserRole.cadre) {
        if (isPublicAuthRoute || path.startsWith('/orang-tua')) {
          return AppRoutes.cadreQueue;
        }
      }

      return null;
    },
    routes: [
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.devGallery,
          builder: (context, state) => const DevComponentGalleryScreen(),
        ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.parentLogin,
        builder: (context, state) => const ParentLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.cadreLogin,
        builder: (context, state) => const CadreLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) {
          final roleParam = state.uri.queryParameters['role'];
          final initialRole = roleParam == 'cadre'
              ? UserRole.cadre
              : UserRole.parent;
          return RegisterScreen(initialRole: initialRole);
        },
      ),

      // Shell Navigasi Orang Tua (Floating Pill 2 Tab: Layar #4 & #5)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ParentShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.parentHome,
                builder: (context, state) => const ParentHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.childGrowth,
                builder: (context, state) => const ChildGrowthScreen(),
              ),
            ],
          ),
        ],
      ),

      // Shell Navigasi Kader (Bottom Bar 3 Tab: Layar #6, #8, #9)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _CadreShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cadreQueue,
                builder: (context, state) => const TodayQueueScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cadreSchedule,
                builder: (context, state) => const PosyanduScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cadreHistory,
                builder: (context, state) => const ExaminationHistoryScreen(),
              ),
            ],
          ),
        ],
      ),

      // Rute Stack Kader (Layar #7, #10, #11)
      GoRoute(
        path: AppRoutes.childExaminationPattern,
        builder: (context, state) {
          final id = state.pathParameters['queueEntryId'] ?? '';
          return ChildExaminationScreen(queueEntryId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.cadreAccount,
        builder: (context, state) => const CadreAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.parentRegistration,
        builder: (context, state) => const ParentRegistrationScreen(),
      ),
      GoRoute(
        path: AppRoutes.familyManagement,
        builder: (context, state) => const FamilyManagementScreen(),
      ),
    ],
  );
});

class _ParentShellScaffold extends StatelessWidget {
  const _ParentShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: ParentBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

class _CadreShellScaffold extends StatelessWidget {
  const _CadreShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: CadreBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
