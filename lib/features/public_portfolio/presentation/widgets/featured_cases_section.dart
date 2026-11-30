import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../domain/entities/case_category.dart';
import '../../../../domain/entities/clinical_case.dart';
import '../../../../domain/entities/site_settings.dart';
import 'case_card.dart';

class FeaturedCasesSection extends StatelessWidget {
  final List<ClinicalCase> cases;
  final List<CaseCategory> categories;
  final SiteSection? sectionCopy;
  final Map<String, Uint8List> memoryMedia;

  const FeaturedCasesSection({
    super.key,
    required this.cases,
    required this.categories,
    this.sectionCopy,
    required this.memoryMedia,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompact = ResponsiveLayout.isCompact(context);
    final catMap = {for (final c in categories) c.id: c};

    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: EdgeInsetsDirectional.symmetric(
        vertical: isCompact ? AppSpacing.sectionYCompact : AppSpacing.sectionY,
      ),
      child: ContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 20, height: 1.5, color: AppColors.sand),
                          const SizedBox(width: 8),
                          Text(
                            l10n.t('featured_eyebrow'),
                            style: const TextStyle(
                              color: AppColors.clinicalTeal,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        switch (sectionCopy) {
                          final copy? => l10n.pick(copy.titleEn, copy.titleAr),
                          null => l10n.t('featured_title'),
                        },
                        style: AppTypography.display(
                          context,
                          fontSize: isCompact ? 26 : 36,
                        ),
                      ),
                    ],
                  ),
                  AppButton(
                    label: l10n.t('view_all_cases'),
                    variant: AppButtonVariant.outlined,
                    icon: Icons.grid_view_outlined,
                    onPressed: () => context.go('/cases'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (cases.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  l10n.t('no_cases_found'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 1024
                      ? 3
                      : constraints.maxWidth >= 600
                          ? 2
                          : 1;
                  const gap = AppSpacing.lg;
                  final width = (constraints.maxWidth - gap * (cols - 1)) / cols;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: cases.asMap().entries.map((entry) {
                      return SizedBox(
                        width: width,
                        child: CaseCard(
                          clinicalCase: entry.value,
                          category: catMap[entry.value.categoryId],
                          indexNumber: entry.key + 1,
                          memoryMedia: memoryMedia,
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
