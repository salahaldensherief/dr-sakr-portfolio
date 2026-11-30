import 'package:flutter/material.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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
            Text(
              l10n.t('areas_eyebrow'),
              style: const TextStyle(
                color: AppColors.clinicalTeal,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              sectionCopy != null
                  ? l10n.pick(sectionCopy!.titleEn, sectionCopy!.titleAr)
                  : l10n.t('areas_title'),
              style: TextStyle(
                color: AppColors.navy,
                fontSize: isCompact ? 24 : 32,
                fontWeight: FontWeight.w800,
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
                final spacing = AppSpacing.md;
                final cardWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: services.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final srv = entry.value;
                    return SizedBox(
                      width: cardWidth,
                      child: InkWell(
                        onTap: onServiceTap != null
                            ? () => onServiceTap!(srv.categoryId)
                            : null,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        child: Container(
                          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.navy,
                                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                    ),
                                    child: Icon(
                                      _resolveIcon(srv.iconKey),
                                      color: AppColors.sandLight,
                                      size: 22,
                                    ),
                                  ),
                                  Text(
                                    (idx + 1).toString().padLeft(2, '0'),
                                    style: const TextStyle(
                                      color: AppColors.sand,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                l10n.pick(srv.titleEn, srv.titleAr),
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.pick(srv.descriptionEn, srv.descriptionAr),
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
