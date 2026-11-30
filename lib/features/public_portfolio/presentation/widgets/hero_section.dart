import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/smart_media_image.dart';
import '../../../../domain/entities/doctor_profile.dart';
import '../../../../domain/entities/site_settings.dart';

/// PDF-inspired editorial Hero section:
/// - Deep Clinical Navy accent band & Warm Sand details directly echoing Page 1 of the PDF
/// - Compact mobile layout places Doctor identity, ACU 2025 degree, and primary CTA above the fold
/// - Zero unverified metrics or floating clipped cards.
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
        color: AppColors.navy,
        border: Border(bottom: BorderSide(color: AppColors.sand, width: 3)),
      ),
      child: ContentContainer(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: ResponsiveLayout.horizontalPadding(context),
          vertical: isCompact ? AppSpacing.lg : AppSpacing.xxl,
        ),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 7, child: _buildTextBlock(context, isCompact: false)),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(flex: 5, child: _buildDesktopPortrait(context)),
                ],
              )
            : _buildCompactAndMediumHero(context, isCompact),
      ),
    );
  }

  Widget _buildCompactAndMediumHero(BuildContext context, bool isCompact) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compact top identity strip keeps doctor photo + credentials + CTA above the fold!
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: Container(
                width: isCompact ? 84 : 112,
                height: isCompact ? 104 : 136,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.sand, width: 2),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: SmartMediaImage(
                  pathOrUrl: profile.portraitPath,
                  memoryBytes: memoryMedia[profile.portraitPath],
                  fit: BoxFit.cover,
                  semanticLabel: l10n.pick(profile.fullNameEn, profile.fullNameAr),
                ),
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
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 20 : 26,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildHeadlineAndActions(context, isCompact: isCompact, showIdentityHeader: false),
      ],
    );
  }

  Widget _buildTextBlock(BuildContext context, {required bool isCompact}) {
    return _buildHeadlineAndActions(context, isCompact: isCompact, showIdentityHeader: true);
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
          _degreeChip(l10n),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.pick(profile.fullNameEn, profile.fullNameAr),
            style: const TextStyle(
              color: AppColors.sandLight,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(
          headline,
          style: TextStyle(
            color: Colors.white,
            fontSize: isCompact ? 28 : 44,
            fontWeight: FontWeight.w800,
            height: 1.18,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: isCompact ? 15 : 17,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.sand,
                foregroundColor: AppColors.navyDark,
                minimumSize: const Size(160, AppSpacing.minTouchTarget),
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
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
                side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                minimumSize: const Size(160, AppSpacing.minTouchTarget),
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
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
        const SizedBox(height: AppSpacing.lg),
        // Source-backed factual highlights from PDF Page 2 (zero fabricated percentages!)
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _factPill(Icons.verified_outlined, l10n.pick('ACU Class of 2025', 'جامعة الأهرام الكندية 2025')),
            _factPill(Icons.camera_alt_outlined, l10n.pick('Nikon D5300 Clinical Photography', 'تصوير سريري Nikon D5300')),
            _factPill(Icons.visibility_outlined, l10n.pick('Magnifying Loupes', 'عدسات تكبير طبية')),
          ],
        ),
      ],
    );
  }

  Widget _degreeChip(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.7)),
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
        Icon(icon, size: 16, color: AppColors.sand),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopPortrait(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.sand, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 28,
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
      ),
    );
  }
}
