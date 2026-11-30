import 'package:flutter/material.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_reveal.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../domain/entities/case_category.dart';
import '../../../../domain/entities/site_settings.dart';

class ServicesSection extends StatelessWidget {
  final List<ClinicalService> services;
  final SiteSection? sectionCopy;
  final void Function(String? categoryId)? onServiceTap;

  const ServicesSection({
    super.key,
    required this.services,
    this.sectionCopy,
    this.onServiceTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompact = ResponsiveLayout.isCompact(context);

    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsetsDirectional.symmetric(
        vertical: isCompact ? AppSpacing.sectionYCompact : AppSpacing.sectionY,
      ),
      child: ContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorialReveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 20, height: 1.5, color: AppColors.sand),
                      const SizedBox(width: 8),
                      Text(
                        l10n.t('areas_eyebrow'),
                        style: const TextStyle(
                          color: AppColors.clinicalTeal,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    switch (sectionCopy) {
                      final copy? => l10n.pick(copy.titleEn, copy.titleAr),
                      null => l10n.t('areas_title'),
                    },
                    style: AppTypography.display(
                      context,
                      fontSize: isCompact ? 26 : 36,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 1024
                    ? 4
                    : constraints.maxWidth >= 600
                        ? 2
                        : 1;
                const spacing = AppSpacing.md;
                final cardWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: services.asMap().entries.map((entry) {
                    return SizedBox(
                      width: cardWidth,
                      child: _BentoServiceCard(
                        index: entry.key,
                        service: entry.value,
                        onTap: onServiceTap != null
                            ? () => onServiceTap!(entry.value.categoryId)
                            : null,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BentoServiceCard extends StatefulWidget {
  final int index;
  final ClinicalService service;
  final VoidCallback? onTap;

  const _BentoServiceCard({
    required this.index,
    required this.service,
    this.onTap,
  });

  @override
  State<_BentoServiceCard> createState() => _BentoServiceCardState();
}

class _BentoServiceCardState extends State<_BentoServiceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reducedMotion ? Duration.zero : const Duration(milliseconds: 240);

    return EditorialReveal(
      delay: Duration(milliseconds: widget.index * 80),
      child: MouseRegion(
        cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: AnimatedContainer(
            duration: duration,
            transform: Matrix4.translationValues(0, _hovered && !reducedMotion ? -4 : 0, 0),
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: _hovered ? AppColors.sand : AppColors.border,
                width: _hovered ? 1.4 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: _hovered ? 0.08 : 0.02),
                  blurRadius: _hovered ? 22 : 8,
                  offset: Offset(0, _hovered ? 10 : 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AnimatedContainer(
                      duration: duration,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _hovered ? AppColors.sand : AppColors.navy,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(
                        _resolveIcon(widget.service.iconKey),
                        color: _hovered ? AppColors.navyDark : AppColors.sandLight,
                        size: 22,
                      ),
                    ),
                    Text(
                      (widget.index + 1).toString().padLeft(2, '0'),
                      style: AppTypography.display(
                        context,
                        fontSize: 24,
                        color: AppColors.sand,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.pick(widget.service.titleEn, widget.service.titleAr),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.pick(widget.service.descriptionEn, widget.service.descriptionAr),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _resolveIcon(String key) {
    switch (key) {
      case 'healing':
        return Icons.healing_outlined;
      case 'biotech':
        return Icons.biotech_outlined;
      case 'camera_alt':
        return Icons.camera_alt_outlined;
      default:
        return Icons.medical_services_outlined;
    }
  }
}
