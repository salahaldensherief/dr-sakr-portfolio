import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_reveal.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/smart_media_image.dart';
import '../../../../domain/entities/doctor_profile.dart';
import '../../../../domain/entities/site_settings.dart';

/// Editorial luxury Hero engineered intentionally for EVERY screen class:
/// - Desktop (>= 1024px): 60/40 split with full offset architectural portrait frame
/// - Tablet (640-1023px): True editorial 2-column split (62/38) matching desktop luxury!
/// - Mobile (< 640px): Crisp top portrait+identity card, full-width pill CTAs, full-width fact strip above the fold.
class HeroSection extends StatelessWidget {
  final DoctorProfile profile;
  final SiteSection? sectionCopy;
  final Map<String, Uint8List> memoryMedia;
  final VoidCallback onContactTap;

  const HeroSection({
    super.key,
    required this.profile,
    this.sectionCopy,
    required this.memoryMedia,
    required this.onContactTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AppSpacing.mediumMax;
    final isTablet = width >= AppSpacing.compactMax && width < AppSpacing.mediumMax;
    final isCompact = width < AppSpacing.compactMax;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            AppColors.navyLight,
          ],
        ),
        border: Border(bottom: BorderSide(color: AppColors.sand, width: 2)),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -120,
            end: -80,
            child: IgnorePointer(
              child: Container(
                width: isCompact ? 260 : 440,
                height: isCompact ? 260 : 440,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.sand.withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -140,
            start: -90,
            child: IgnorePointer(
              child: Container(
                width: isCompact ? 220 : 380,
                height: isCompact ? 220 : 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.clinicalTeal.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          ContentContainer(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: ResponsiveLayout.horizontalPadding(context),
              vertical: isCompact ? AppSpacing.lg : (isTablet ? 40 : 56),
            ),
            child: (isDesktop || isTablet)
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: isDesktop ? 7 : 6,
                        child: _buildHeadlineAndActions(
                          context,
                          isCompact: false,
                          isTablet: isTablet,
                          showIdentityHeader: true,
                        ),
                      ),
                      SizedBox(width: isDesktop ? AppSpacing.xxl : AppSpacing.xl),
                      Expanded(
                        flex: isDesktop ? 5 : 4,
                        child: _buildFramedPortrait(
                          context,
                          maxWidth: isDesktop ? 386 : 265,
                        ),
                      ),
                    ],
                  )
                : _buildCompactMobileHero(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactMobileHero(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTiny = MediaQuery.sizeOf(context).width < 360;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialReveal(
          child: Container(
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: isTiny ? 76 : 90,
                  height: isTiny ? 94 : 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.sand, width: 1.8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SmartMediaImage(
                    pathOrUrl: profile.portraitPath,
                    memoryBytes: memoryMedia[profile.portraitPath],
                    fit: BoxFit.cover,
                    semanticLabel: l10n.pick(profile.fullNameEn, profile.fullNameAr),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.pick(profile.fullNameEn, profile.fullNameAr),
                        style: AppTypography.display(
                          context,
                          fontSize: isTiny ? 19 : 22,
                          color: Colors.white,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.pick(profile.degreeEn, profile.degreeAr),
                        style: const TextStyle(
                          color: AppColors.sandLight,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildHeadlineAndActions(
          context,
          isCompact: true,
          isTablet: false,
          showIdentityHeader: false,
        ),
      ],
    );
  }

  Widget _buildHeadlineAndActions(
    BuildContext context, {
    required bool isCompact,
    required bool isTablet,
    required bool showIdentityHeader,
  }) {
    final l10n = AppLocalizations.of(context);
    final headline = sectionCopy != null
        ? l10n.pick(sectionCopy!.titleEn, sectionCopy!.titleAr)
        : l10n.pick(profile.headlineEn, profile.headlineAr);
    final subtitle = sectionCopy != null && sectionCopy!.subtitleEn.isNotEmpty
        ? l10n.pick(sectionCopy!.subtitleEn, sectionCopy!.subtitleAr)
        : l10n.pick(profile.bioEn, profile.bioAr);

    final primaryBtn = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.sand,
        foregroundColor: AppColors.navyDark,
        minimumSize: Size(isCompact ? double.infinity : 170, AppSpacing.minTouchTarget),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      onPressed: () => context.go('/cases'),
      icon: const Icon(Icons.collections_bookmark_outlined, size: 18),
      label: Text(
        l10n.t('hero_cta_cases'),
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );

    final secondaryBtn = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: AppColors.sand.withValues(alpha: 0.65)),
        minimumSize: Size(isCompact ? double.infinity : 170, AppSpacing.minTouchTarget),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      onPressed: onContactTap,
      icon: const Icon(Icons.chat_bubble_outline, size: 18),
      label: Text(
        l10n.t('hero_cta_contact'),
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );

    return Column(
      crossAxisAlignment: isCompact ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: [
        if (showIdentityHeader) ...[
          EditorialReveal(child: _degreeChip(l10n)),
          const SizedBox(height: AppSpacing.md),
          EditorialReveal(
            delay: const Duration(milliseconds: 70),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 1.8, color: AppColors.sand),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.pick(profile.fullNameEn, profile.fullNameAr),
                    style: TextStyle(
                      color: AppColors.sandLight,
                      fontSize: isTablet ? 15 : 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        EditorialReveal(
          delay: const Duration(milliseconds: 120),
          child: Text(
            headline,
            style: AppTypography.display(
              context,
              fontSize: isCompact ? 30 : (isTablet ? 38 : 52),
              color: Colors.white,
              height: 1.12,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        EditorialReveal(
          delay: const Duration(milliseconds: 200),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: isCompact ? 14.5 : (isTablet ? 15.5 : 17),
                height: 1.65,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        EditorialReveal(
          delay: const Duration(milliseconds: 280),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    primaryBtn,
                    const SizedBox(height: AppSpacing.xs),
                    secondaryBtn,
                  ],
                )
              : Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [primaryBtn, secondaryBtn],
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        EditorialReveal(
          delay: const Duration(milliseconds: 350),
          child: Container(
            width: isCompact ? double.infinity : null,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                _factPill(Icons.verified_outlined, l10n.pick('ACU Class of 2025', 'جامعة الأهرام الكندية 2025')),
                _factPill(Icons.camera_alt_outlined, l10n.pick('Nikon D5300 Photography', 'تصوير سريري Nikon D5300')),
                _factPill(Icons.visibility_outlined, l10n.pick('Magnifying Loupes', 'عدسات تكبير طبية')),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _degreeChip(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.65)),
      ),
      child: Text(
        l10n.pick(profile.degreeEn, profile.degreeAr),
        style: const TextStyle(
          color: AppColors.sandLight,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _factPill(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.sand),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFramedPortrait(BuildContext context, {required double maxWidth}) {
    final l10n = AppLocalizations.of(context);
    return EditorialReveal(
      delay: const Duration(milliseconds: 180),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                top: 12,
                start: 12,
                end: -12,
                bottom: -12,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    border: Border.all(
                      color: AppColors.sand.withValues(alpha: 0.55),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  border: Border.all(color: AppColors.sandLight, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black38,
                      blurRadius: 32,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: AspectRatio(
                  aspectRatio: 622 / 780,
                  child: SmartMediaImage(
                    pathOrUrl: profile.portraitPath,
                    memoryBytes: memoryMedia[profile.portraitPath],
                    fit: BoxFit.cover,
                    semanticLabel: l10n.pick(profile.fullNameEn, profile.fullNameAr),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
