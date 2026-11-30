import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin_dashboard/presentation/admin_case_editor_view.dart';
import '../../features/admin_dashboard/presentation/admin_cases_list_view.dart';
import '../../features/admin_dashboard/presentation/admin_contact_faq_view.dart';
import '../../features/admin_dashboard/presentation/admin_inquiries_view.dart';
import '../../features/admin_dashboard/presentation/admin_login_screen.dart';
import '../../features/admin_dashboard/presentation/admin_media_view.dart';
import '../../features/admin_dashboard/presentation/admin_overview_view.dart';
import '../../features/admin_dashboard/presentation/admin_profile_view.dart';
import '../../features/admin_dashboard/presentation/admin_sections_view.dart';
import '../../features/admin_dashboard/presentation/admin_services_view.dart';
import '../../features/admin_dashboard/presentation/admin_settings_view.dart';
import '../../features/admin_dashboard/presentation/admin_shell_screen.dart';
import '../../features/admin_dashboard/presentation/auth_cubit.dart';
import '../../features/public_portfolio/presentation/case_detail_screen.dart';
import '../../features/public_portfolio/presentation/cases_archive_screen.dart';
import '../../features/public_portfolio/presentation/home_screen.dart';

CustomTransitionPage<void> _smoothPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.018),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Singleton GoRouter configuration separating public portfolio routes and
/// guarded administrator routes with smooth cross-fade page transitions.
class AppRouter {
  final GoRouter router;

  /// Pure, open-redirect-safe route guard for `/admin/*` protected routes.
  static String? evaluateAdminRedirect({
    required Uri uri,
    required bool isAuthenticated,
  }) {
    final loc = uri.path;
    final isAdminRoute = loc == '/admin' || loc.startsWith('/admin/');
    final isLoginRoute = loc == '/admin/login';

    if (isAdminRoute && !isLoginRoute && !isAuthenticated) {
      if (loc == '/admin') return '/admin/login';
      return Uri(
        path: '/admin/login',
        queryParameters: {'from': loc},
      ).toString();
    }

    if (isLoginRoute && isAuthenticated) {
      final rawFrom = uri.queryParameters['from'];
      if (rawFrom != null && _isSafeAdminReturnPath(rawFrom)) {
        return rawFrom;
      }
      return '/admin';
    }

    return null;
  }

  static bool _isSafeAdminReturnPath(String path) {
    if (!path.startsWith('/admin')) return false;
    if (path.startsWith('//')) return false;
    if (path == '/admin/login' || path.startsWith('/admin/login/')) return false;
    if (path.contains('://')) return false;
    return true;
  }

  AppRouter({required AuthCubit authCubit})
      : router = GoRouter(
          initialLocation: '/',
          refreshListenable: authCubit.routerRefreshNotifier,
          redirect: (context, state) => evaluateAdminRedirect(
            uri: state.uri,
            isAuthenticated: authCubit.state.isAuthenticated,
          ),
          errorBuilder: (context, state) => const HomeScreen(),
          routes: [
            // Public Portfolio Routes
            GoRoute(
              path: '/',
              pageBuilder: (context, state) => _smoothPage(state, const HomeScreen()),
            ),
            GoRoute(
              path: '/cases',
              pageBuilder: (context, state) => _smoothPage(state, const CasesArchiveScreen()),
            ),
            GoRoute(
              path: '/cases/:slug',
              pageBuilder: (context, state) {
                final slug = state.pathParameters['slug'] ?? '';
                if (slug.trim().isEmpty) {
                  return _smoothPage(state, const CasesArchiveScreen());
                }
                return _smoothPage(state, CaseDetailScreen(slug: slug));
              },
            ),

            // Admin Auth Route
            GoRoute(
              path: '/admin/login',
              pageBuilder: (context, state) => _smoothPage(state, const AdminLoginScreen()),
            ),

            // Guarded Admin Dashboard Shell Routes
            ShellRoute(
              builder: (context, state, child) => AdminShellScreen(
                currentPath: state.matchedLocation,
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/admin',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminOverviewView()),
                ),
                GoRoute(
                  path: '/admin/cases',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminCasesListView()),
                ),
                GoRoute(
                  path: '/admin/cases/:id',
                  pageBuilder: (context, state) {
                    final id = state.pathParameters['id'] ?? 'new';
                    return _smoothPage(state, AdminCaseEditorView(caseId: id));
                  },
                ),
                GoRoute(
                  path: '/admin/media',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminMediaView()),
                ),
                GoRoute(
                  path: '/admin/profile',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminProfileView()),
                ),
                GoRoute(
                  path: '/admin/sections',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminSectionsView()),
                ),
                GoRoute(
                  path: '/admin/services',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminServicesView()),
                ),
                GoRoute(
                  path: '/admin/contact',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminContactFaqView()),
                ),
                GoRoute(
                  path: '/admin/inquiries',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminInquiriesView()),
                ),
                GoRoute(
                  path: '/admin/settings',
                  pageBuilder: (context, state) => _smoothPage(state, const AdminSettingsView()),
                ),
              ],
            ),
          ],
        );
}
