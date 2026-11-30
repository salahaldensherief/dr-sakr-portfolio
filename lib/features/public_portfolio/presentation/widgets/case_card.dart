import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/smart_media_image.dart';
import '../../../../domain/entities/case_category.dart';
import '../../../../domain/entities/clinical_case.dart';

class CaseCard extends StatelessWidget {
  final ClinicalCase clinicalCase;
  final CaseCategory? category;
  final int indexNumber;
  final Map<String, Uint8List> memoryMedia;

  const CaseCard({
    super.key,
    required this.clinicalCase,
    this.category,
    required this.indexNumber,
    required this.memoryMedia,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catName = category != null
        ? l10n.pick(category!.nameEn, category!.nameAr)
        : '';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/cases/${clinicalCase.slug}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: AppColors.radiographSurface,
                    child: SmartMediaImage(
                      pathOrUrl: clinicalCase.coverImagePath,
                      memoryBytes: memoryMedia[clinicalCase.coverImagePath],
                      fit: BoxFit.cover,
                      semanticLabel: l10n.pick(clinicalCase.titleEn, clinicalCase.titleAr),
                      backgroundColor: AppColors.radiographSurface,
                    ),
                  ),
                  if (catName.isNotEmpty)
                    PositionedDirectional(
                      top: 12,
                      start: 12,
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.navy.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          catName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    bottom: 10,
                    end: 10,
                    child: Container(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library_outlined, size: 13, color: AppColors.sandLight),
                          const SizedBox(width: 4),
                          Text(
                            '${clinicalCase.media.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        indexNumber.toString().padLeft(2, '0'),
                        style: const TextStyle(
                          color: AppColors.sand,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.pick(clinicalCase.titleEn, clinicalCase.titleAr),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.pick(
                      clinicalCase.patientSummaryEn,
                      clinicalCase.patientSummaryAr,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Text(
                        '${clinicalCase.stages.length} ${l10n.t('stages_count')}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.t('view_case'),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            l10n.isArabic ? Icons.arrow_back : Icons.arrow_forward,
                            size: 16,
                            color: AppColors.navy,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
