import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/domain/providers/auth_providers.dart';
import '../features/authentication/presentation/screens/login_screen.dart';
import '../features/authentication/presentation/screens/register_screen.dart';
import '../features/categories/presentation/screens/category_list_screen.dart';
import '../features/categories/presentation/screens/add_edit_category_screen.dart';
import '../features/experiences/presentation/screens/experience_list_screen.dart';
import '../features/experiences/presentation/screens/add_edit_experience_screen.dart';
import '../features/experiences/presentation/screens/experience_details_screen.dart';
import '../features/sessions/presentation/screens/session_timeline_screen.dart';
import '../features/sessions/presentation/screens/add_edit_session_screen.dart';
import '../features/reviews/presentation/screens/add_edit_review_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isAuthRoute = state.matchedLocation == AppRoutes.login || 
                          state.matchedLocation == AppRoutes.register;
      final isInitial = authState.status == AuthStatus.initial;

      if (isInitial) return null;

      if (!isAuthenticated && !isAuthRoute) {
        return AppRoutes.login;
      }

      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // --- Bottom navigation shell: 4 persistent tabs ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              name: 'dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.experiences,
              name: 'experiences',
              builder: (context, state) => const ExperienceListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.sessions,
              name: 'sessions',
              builder: (context, state) => const SessionTimelineScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.categories,
              name: 'categories',
              builder: (context, state) => const CategoryListScreen(),
            ),
          ]),
        ],
      ),

      // --- Full-screen pushed routes (no bottom bar) ---
      GoRoute(
        path: AppRoutes.addCategory,
        name: 'addCategory',
        builder: (context, state) => const AddEditCategoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.editCategory,
        name: 'editCategory',
        builder: (context, state) =>
            AddEditCategoryScreen(categoryId: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.addExperience,
        name: 'addExperience',
        builder: (context, state) => const AddEditExperienceScreen(),
      ),
      GoRoute(
        path: AppRoutes.editExperience,
        name: 'editExperience',
        builder: (context, state) =>
            AddEditExperienceScreen(experienceId: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.experienceDetails,
        name: 'experienceDetails',
        builder: (context, state) =>
            ExperienceDetailsScreen(experienceId: state.uri.queryParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.addSession,
        name: 'addSession',
        builder: (context, state) =>
            AddEditSessionScreen(experienceId: state.uri.queryParameters['experienceId']),
      ),
      GoRoute(
        path: AppRoutes.editSession,
        name: 'editSession',
        builder: (context, state) =>
            AddEditSessionScreen(sessionId: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.addEditReview,
        name: 'addEditReview',
        builder: (context, state) => AddEditReviewScreen(
          experienceId: state.uri.queryParameters['experienceId'] ?? '',
          experienceTitle:
              Uri.decodeComponent(state.uri.queryParameters['title'] ?? 'Experience'),
        ),
      ),
    ],
  );
});