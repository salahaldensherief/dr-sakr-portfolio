import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../domain/entities/doctor_profile.dart';

class PublicNavBar extends StatelessWidget {
  final DoctorProfile profile;
  final VoidCallback? onHomeTap;
  final VoidCallback? onAboutTap;
  final VoidCallback? onAreasTap;
  final VoidCallback? onContactTap;
  final VoidCallback? onOpenDrawer;

  const PublicNavBar({
    super.key,
    required this.profile,
    this.onHomeTap,
    this.onAboutTap,
    this.onAreasTap,
    this.onContactTap,
    this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AppSpacing.mediumMax;
    final isMedium = width >= AppSpacing.compactMax && width < AppSpacing.mediumMax;
    final isCompact = width < AppSpacing.compactMax;
    final isTiny = width < 360;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ContentContainer(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: isTiny ? 12 : ResponsiveLayout.horizontalPadding(context),
          vertical: 10,
        ),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: InkWell(
                  onTap: onHomeTap ?? () => context.go('/'),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: 4, horizontal: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: isTiny ? 32 : 36,
                          height: isTiny ? 32 : 36,
                          decoration: BoxDecoration(
                            color: AppColors.navy,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'MS',
                            style: TextStyle(
                              color: AppColors.sandLight,
                              fontWeight: FontWeight.w800,
                              fontSize: isTiny ? 12 : 14,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        SizedBox(width: isTiny ? 8 : AppSpacing.sm),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.pick(profile.brandShortEn, profile.brandShortAr),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: isTiny ? 12.5 : (isCompact ? 13.5 : 15),
                                  letterSpacing: l10n.isArabic ? 0 : 0.5,
                                ),
                              ),
                              if (!isCompact)
                                Text(
                                  l10n.pick('DENTAL CLINICAL PORTFOLIO', 'بورتفوليو طب الأسنان السريري'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (isDesktop) ...[
              _navLink(l10n.t('nav_home'), onHomeTap ?? () => context.go('/')),
              if (onAboutTap != null) _navLink(l10n.t('nav_about'), onAboutTap!),
              if (onAreasTap != null) _navLink(l10n.t('nav_areas'), onAreasTap!),
              _navLink(l10n.t('nav_cases'), () => context.go('/cases')),
              if (onContactTap != null) _navLink(l10n.t('nav_contact'), onContactTap!),
              const SizedBox(width: AppSpacing.xs),
              _langToggle(context, l10n, compact: false),
              const SizedBox(width: AppSpacing.xs),
              AppButton(
                label: l10n.t('nav_admin'),
                variant: AppButtonVariant.secondary,
                icon: Icons.dashboard_customize_outlined,
                onPressed: () => context.go('/admin'),
              ),
            ] else if (isMedium) ...[
              _navLink(l10n.t('nav_cases'), () => context.go('/cases')),
              const SizedBox(width: 4),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  foregroundColor: AppColors.navy,
                  backgroundColor: AppColors.sandSoft,
                  side: const BorderSide(color: AppColors.sand),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                ),
                onPressed: () => context.go('/admin'),
                icon: const Icon(Icons.dashboard_customize_outlined, size: 16),
                label: Text(l10n.t('nav_admin'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              const SizedBox(width: 8),
              _langToggle(context, l10n, compact: false),
              const SizedBox(width: 4),
              IconButton(
                tooltip: l10n.t('open_menu'),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.menu, color: AppColors.navy),
                onPressed: onOpenDrawer ?? () => Scaffold.of(context).openEndDrawer(),
              ),
            ] else ...[
              _langToggle(context, l10n, compact: true),
              IconButton(
                tooltip: l10n.t('open_menu'),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.menu, color: AppColors.navy),
                onPressed: onOpenDrawer ?? () => Scaffold.of(context).openEndDrawer(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _navLink(String label, VoidCallback onTap) {
    return TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        foregroundColor: AppColors.textPrimary,
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }

  Widget _langToggle(BuildContext context, AppLocalizations l10n, {required bool compact}) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(compact ? 44 : 52, 44),
        padding: EdgeInsetsDirectional.symmetric(horizontal: compact ? 10 : 14),
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.borderStrong),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
      onPressed: () => context.read<LocaleCubit>().toggleLocale(),
      child: Text(
        l10n.t('switch_lang'),
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }
}

class PublicNavDrawer extends StatelessWidget {
  final DoctorProfile profile;
  final VoidCallback? onHomeTap;
  final VoidCallback? onAboutTap;
  final VoidCallback? onAreasTap;
  final VoidCallback? onContactTap;

  const PublicNavDrawer({
    super.key,
    required this.profile,
    this.onHomeTap,
    this.onAboutTap,
    this.onAreasTap,
    this.onContactTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            Text(
              l10n.pick(profile.fullNameEn, profile.fullNameAr),
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.pick(profile.degreeEn, profile.degreeAr),
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const Divider(height: 32),
            _item(context, Icons.home_outlined, l10n.t('nav_home'), onHomeTap ?? () => context.go('/')),
            if (onAboutTap != null)
              _item(context, Icons.school_outlined, l10n.t('nav_about'), onAboutTap!),
            if (onAreasTap != null)
              _item(context, Icons.medical_services_outlined, l10n.t('nav_areas'), onAreasTap!),
            _item(context, Icons.collections_bookmark_outlined, l10n.t('nav_cases'), () => context.go('/cases')),
            if (onContactTap != null)
              _item(context, Icons.mail_outline, l10n.t('nav_contact'), onContactTap!),
            const Divider(height: 32),
            AppButton(
              label: l10n.t('nav_admin'),
              variant: AppButtonVariant.secondary,
              icon: Icons.dashboard_customize_outlined,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/admin');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      minTileHeight: AppSpacing.minTouchTarget,
      leading: Icon(icon, color: AppColors.navy),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }
}
