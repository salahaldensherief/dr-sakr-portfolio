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

/// Singleton GoRouter configuration separating public portfolio routes and
/// guarded administrator routes with defensive deep-link handling.
class AppRouter {
  final GoRouter router;

  AppRouter({required AuthCubit authCubit})
      : router = GoRouter(
          initialLocation: '/',
          refreshListenable: authCubit.routerRefreshNotifier,
          redirect: (context, state) {
            final loc = state.matchedLocation;
            final isAdminRoute = loc.startsWith('/admin');
            final isLoginRoute = loc == '/admin/login';
            final isAuthed = authCubit.state.isAuthenticated;

            if (isAdminRoute && !isLoginRoute && !isAuthed) {
              return '/admin/login';
            }
            if (isLoginRoute && isAuthed) {
              return '/admin';
            }
            return null;
          },
          errorBuilder: (context, state) => const HomeScreen(),
          routes: [
            // Public Portfolio Routes
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/cases',
              builder: (context, state) => const CasesArchiveScreen(),
            ),
            GoRoute(
              path: '/cases/:slug',
              builder: (context, state) {
                final slug = state.pathParameters['slug'] ?? '';
                if (slug.trim().isEmpty) return const CasesArchiveScreen();
                return CaseDetailScreen(slug: slug);
              },
            ),

            // Admin Auth Route
            GoRoute(
              path: '/admin/login',
              builder: (context, state) => const AdminLoginScreen(),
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
                  builder: (context, state) => const AdminOverviewView(),
                ),
                GoRoute(
                  path: '/admin/cases',
                  builder: (context, state) => const AdminCasesListView(),
                ),
                GoRoute(
                  path: '/admin/cases/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id'] ?? 'new';
                    return AdminCaseEditorView(caseId: id);
                  },
                ),
                GoRoute(
                  path: '/admin/media',
                  builder: (context, state) => const AdminMediaView(),
                ),
                GoRoute(
                  path: '/admin/profile',
                  builder: (context, state) => const AdminProfileView(),
                ),
                GoRoute(
                  path: '/admin/sections',
                  builder: (context, state) => const AdminSectionsView(),
                ),
                GoRoute(
                  path: '/admin/services',
                  builder: (context, state) => const AdminServicesView(),
                ),
                GoRoute(
                  path: '/admin/contact',
                  builder: (context, state) => const AdminContactFaqView(),
                ),
                GoRoute(
                  path: '/admin/inquiries',
                  builder: (context, state) => const AdminInquiriesView(),
                ),
                GoRoute(
                  path: '/admin/settings',
                  builder: (context, state) => const AdminSettingsView(),
                ),
              ],
            ),
          ],
        );
}
