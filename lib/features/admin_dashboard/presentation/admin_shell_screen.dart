import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/clinical_case.dart';
import '../../../domain/entities/site_settings.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';
import 'auth_cubit.dart';

class AdminNavItem {
  final String route;
  final String labelKey;
  final IconData icon;

  const AdminNavItem(this.route, this.labelKey, this.icon);
}

class AdminShellScreen extends StatefulWidget {
  final String currentPath;
  final Widget child;

  const AdminShellScreen({
    super.key,
    required this.currentPath,
    required this.child,
  });

  static const List<AdminNavItem> navItems = [
    AdminNavItem('/admin', 'admin_nav_overview', Icons.dashboard_outlined),
    AdminNavItem('/admin/cases', 'admin_nav_cases', Icons.medical_information_outlined),
    AdminNavItem('/admin/media', 'admin_nav_media', Icons.photo_library_outlined),
    AdminNavItem('/admin/profile', 'admin_nav_profile', Icons.badge_outlined),
    AdminNavItem('/admin/sections', 'admin_nav_sections', Icons.view_agenda_outlined),
    AdminNavItem('/admin/services', 'admin_nav_services', Icons.category_outlined),
    AdminNavItem('/admin/contact', 'admin_nav_contact', Icons.contact_mail_outlined),
    AdminNavItem('/admin/inquiries', 'admin_nav_inquiries', Icons.inbox_outlined),
    AdminNavItem('/admin/settings', 'admin_nav_settings', Icons.settings_outlined),
  ];

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AdminCubit>();
    if (cubit.state.workspace == null) {
      cubit.loadWorkspace();
    }
  }

  Future<void> _confirmSignOut() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.t('admin_sign_out'),
      message: l10n.t('admin_sign_out_confirm'),
      confirmLabel: l10n.t('admin_sign_out'),
      isDestructive: true,
    );
    if (confirmed && mounted) {
      await context.read<AuthCubit>().signOut();
      if (mounted) context.go('/admin/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isCloud = context.read<AdminCubit>().isCloudConnected;

    return BlocListener<AdminCubit, AdminState>(
      listenWhen: (p, c) =>
          (c.toastMessage != null && c.toastMessage != p.toastMessage) ||
          (c.errorMessage != null && c.errorMessage != p.errorMessage),
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.errorMessage != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.danger,
            ),
          );
          context.read<AdminCubit>().clearMessages();
        } else if (state.toastMessage != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.toastMessage!),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<AdminCubit>().clearMessages();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.background,
        drawer: isDesktop ? null : Drawer(child: _buildSidebar(context, l10n, isDrawer: true)),
        body: SafeArea(
          child: Row(
            children: [
              if (isDesktop)
                SizedBox(
                  width: 264,
                  child: _buildSidebar(context, l10n, isDrawer: false),
                ),
              Expanded(
                child: Column(
                  children: [
                    // Top bar
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border: Border(bottom: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          if (!isDesktop)
                            IconButton(
                              tooltip: l10n.t('open_menu'),
                              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                              icon: const Icon(Icons.menu, color: AppColors.navy),
                              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                            ),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsetsDirectional.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCloud ? AppColors.successSoft : AppColors.infoSoft,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isCloud
                                          ? l10n.t('admin_supabase_badge')
                                          : l10n.t('admin_local_badge'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isCloud ? AppColors.success : AppColors.navy,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          if (isDesktop)
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 44),
                              ),
                              onPressed: () => context.go('/'),
                              icon: const Icon(Icons.public, size: 16),
                              label: Text(l10n.t('admin_view_public')),
                            )
                          else
                            IconButton.outlined(
                              tooltip: l10n.t('admin_view_public'),
                              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                              onPressed: () => context.go('/'),
                              icon: const Icon(Icons.public, size: 18, color: AppColors.navy),
                            ),
                          const SizedBox(width: AppSpacing.xs),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 44),
                            ),
                            onPressed: () => context.read<LocaleCubit>().toggleLocale(),
                            child: Text(l10n.t('switch_lang')),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: BlocBuilder<AdminCubit, AdminState>(
                        buildWhen: (p, c) =>
                            (p.workspace == null) != (c.workspace == null) ||
                            p.status != c.status,
                        builder: (context, state) {
                          if (state.workspace == null &&
                              state.status == RequestStatus.failure) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 420),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.cloud_off_outlined,
                                        size: 48,
                                        color: AppColors.danger,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      Text(
                                        l10n.pick(
                                          'Unable to load admin workspace',
                                          'تعذر تحميل بيانات لوحة التحكم',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      AppButton(
                                        label: l10n.t('retry'),
                                        icon: Icons.refresh,
                                        onPressed: () =>
                                            context.read<AdminCubit>().loadWorkspace(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                          return widget.child;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, AppLocalizations l10n, {required bool isDrawer}) {
    return Container(
      color: AppColors.navyDark,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.sand,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'MS',
                    style: TextStyle(
                      color: AppColors.navyDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.t('admin_title'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12),
          Expanded(
            child: BlocBuilder<AdminCubit, AdminState>(
              buildWhen: (p, c) => p.workspace != c.workspace,
              builder: (context, state) {
                final ws = state.workspace;
                final draftBadge = ws?.draftCases.where((c) => c.status == CaseStatus.draft).length ?? 0;
                final inquiryBadge = ws?.inquiries.where((i) => i.status == InquiryStatus.newInquiry).length ?? 0;
                return ListView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  children: AdminShellScreen.navItems.map((item) {
                    final selected = item.route == '/admin'
                        ? widget.currentPath == '/admin'
                        : widget.currentPath.startsWith(item.route);
                    final count = item.route == '/admin/cases'
                        ? draftBadge
                        : (item.route == '/admin/inquiries' ? inquiryBadge : 0);
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 4),
                      child: ListTile(
                        selected: selected,
                        selectedTileColor: Colors.white.withValues(alpha: 0.14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        leading: Icon(
                          item.icon,
                          color: selected ? AppColors.sandLight : Colors.white70,
                          size: 20,
                        ),
                        title: Text(
                          l10n.t(item.labelKey),
                          style: TextStyle(
                            color: selected ? Colors.white : Colors.white70,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        trailing: count > 0
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.sand,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$count',
                                  style: const TextStyle(
                                    color: AppColors.navyDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () {
                          if (isDrawer) Navigator.of(context).pop();
                          context.go(item.route);
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const Divider(color: Colors.white12),
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              leading: const Icon(Icons.logout, color: Colors.white70, size: 20),
              title: Text(
                l10n.t('admin_sign_out'),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              onTap: _confirmSignOut,
            ),
          ),
        ],
      ),
    );
  }
}
