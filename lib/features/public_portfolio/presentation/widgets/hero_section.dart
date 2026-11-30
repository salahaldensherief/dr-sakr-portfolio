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

/// Editorial luxury Hero inspired by Awwwards medical portfolios & Dr. Sakr's PDF:
/// - Deep midnight-navy gradient with subtle champagne ambient glow
/// - Editorial serif display headline paired with clean geometric body text
/// - Offset architectural portrait frame on desktop + compact above-the-fold identity on mobile
/// - Staggered EditorialReveal entrance animations honoring reduced motion.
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
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isCompact = ResponsiveLayout.isCompact(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            Color(0xFF0E396D),
          ],
        ),
        border: Border(bottom: BorderSide(color: AppColors.sand, width: 2.5)),
      ),
      child: Stack(
        children: [
          // Subtle ambient champagne radial accent (static, zero pointer-jank)
          PositionedDirectional(
            top: -120,
            end: -80,
            child: IgnorePointer(
              child: Container(
                width: 440,
                height: 440,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.sand.withValues(alpha: 0.14),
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
              vertical: isCompact ? AppSpacing.lg : 56,
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 7, child: _buildHeadlineAndActions(context, isCompact: false, showIdentityHeader: true)),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(flex: 5, child: _buildDesktopPortrait(context)),
                    ],
                  )
                : _buildCompactAndMediumHero(context, isCompact),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactAndMediumHero(BuildContext context, bool isCompact) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EditorialReveal(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: isCompact ? 86 : 114,
                height: isCompact ? 106 : 138,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.sand, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 6)),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: SmartMediaImage(
                  pathOrUrl: profile.portraitPath,
                  memoryBytes: memoryMedia[profile.portraitPath],
                  fit: BoxFit.cover,
                  semanticLabel: l10n.pick(profile.fullNameEn, profile.fullNameAr),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _degreeChip(l10n),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.pick(profile.fullNameEn, profile.fullNameAr),
                      style: AppTypography.display(
                        context,
                        fontSize: isCompact ? 22 : 28,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildHeadlineAndActions(context, isCompact: isCompact, showIdentityHeader: false),
      ],
    );
  }

  Widget _buildHeadlineAndActions(
    BuildContext context, {
    required bool isCompact,
    required bool showIdentityHeader,
  }) {
    final l10n = AppLocalizations.of(context);
    final headline = sectionCopy != null
        ? l10n.pick(sectionCopy!.titleEn, sectionCopy!.titleAr)
        : l10n.pick(profile.headlineEn, profile.headlineAr);
    final subtitle = sectionCopy != null && sectionCopy!.subtitleEn.isNotEmpty
        ? l10n.pick(sectionCopy!.subtitleEn, sectionCopy!.subtitleAr)
        : l10n.pick(profile.bioEn, profile.bioAr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showIdentityHeader) ...[
          EditorialReveal(child: _degreeChip(l10n)),
          const SizedBox(height: AppSpacing.md),
          EditorialReveal(
            delay: const Duration(milliseconds: 70),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 28, height: 1.8, color: AppColors.sand),
                const SizedBox(width: 10),
                Text(
                  l10n.pick(profile.fullNameEn, profile.fullNameAr),
                  style: const TextStyle(
                    color: AppColors.sandLight,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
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
              fontSize: isCompact ? 30 : 52,
              color: Colors.white,
              height: 1.12,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        EditorialReveal(
          delay: const Duration(milliseconds: 200),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.84),
                fontSize: isCompact ? 15 : 17,
                height: 1.7,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        EditorialReveal(
          delay: const Duration(milliseconds: 280),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sand,
                  foregroundColor: AppColors.navyDark,
                  minimumSize: const Size(176, AppSpacing.minTouchTarget),
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () => context.go('/cases'),
                icon: const Icon(Icons.collections_bookmark_outlined, size: 18),
                label: Text(
                  l10n.t('hero_cta_cases'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: AppColors.sand.withValues(alpha: 0.65)),
                  minimumSize: const Size(176, AppSpacing.minTouchTarget),
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: onContactTap,
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(
                  l10n.t('hero_cta_contact'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        EditorialReveal(
          delay: const Duration(milliseconds: 350),
          child: Container(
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
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 6),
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

  Widget _buildDesktopPortrait(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EditorialReveal(
      delay: const Duration(milliseconds: 180),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 386),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Subtle architectural champagne offset frame
              PositionedDirectional(
                top: 14,
                start: 14,
                end: -14,
                bottom: -14,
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
                      blurRadius: 36,
                      offset: Offset(0, 18),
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
