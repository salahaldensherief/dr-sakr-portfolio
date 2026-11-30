import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_reveal.dart';
import '../../../../core/widgets/smart_media_image.dart';
import '../../../../domain/entities/case_category.dart';
import '../../../../domain/entities/clinical_case.dart';

/// Editorial case card with smooth hover micro-interactions:
/// - Smooth 1.045x image zoom on hover
/// - Champagne border highlight & refined soft shadow elevation
/// - Animated CTA arrow glide & staggered entrance reveal.
class CaseCard extends StatefulWidget {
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
  State<CaseCard> createState() => _CaseCardState();
}

class _CaseCardState extends State<CaseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final catName = widget.category != null
        ? l10n.pick(widget.category!.nameEn, widget.category!.nameAr)
        : '';

    final animDuration = reducedMotion ? Duration.zero : const Duration(milliseconds: 280);

    return EditorialReveal(
      delay: Duration(milliseconds: ((widget.indexNumber - 1) % 3) * 90),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: animDuration,
          curve: const Cubic(0.22, 1.0, 0.36, 1.0),
          transform: Matrix4.translationValues(0, _hovered && !reducedMotion ? -5 : 0, 0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: _hovered ? AppColors.sand : AppColors.border,
              width: _hovered ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: _hovered ? 0.10 : 0.03),
                blurRadius: _hovered ? 28 : 10,
                offset: Offset(0, _hovered ? 12 : 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go('/cases/${widget.clinicalCase.slug}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRect(
                        child: AnimatedScale(
                          scale: _hovered && !reducedMotion ? 1.045 : 1.0,
                          duration: const Duration(milliseconds: 380),
                          curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                          child: Container(
                            color: AppColors.radiographSurface,
                            child: SmartMediaImage(
                              pathOrUrl: widget.clinicalCase.coverImagePath,
                              memoryBytes: widget.memoryMedia[widget.clinicalCase.coverImagePath],
                              fit: BoxFit.cover,
                              semanticLabel: l10n.pick(
                                widget.clinicalCase.titleEn,
                                widget.clinicalCase.titleAr,
                              ),
                              backgroundColor: AppColors.radiographSurface,
                            ),
                          ),
                        ),
                      ),
                      if (catName.isNotEmpty)
                        PositionedDirectional(
                          top: 12,
                          start: 12,
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navyDark.withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.sand.withValues(alpha: 0.65)),
                            ),
                            child: Text(
                              catName,
                              style: const TextStyle(
                                color: AppColors.sandLight,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.62, 1.0],
                                colors: [
                                  Colors.transparent,
                                  AppColors.navyDark.withValues(alpha: 0.34),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        bottom: 10,
                        end: 10,
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.photo_library_outlined,
                                size: 13,
                                color: AppColors.sandLight,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.clinicalCase.media.length}',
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
                            widget.indexNumber.toString().padLeft(2, '0'),
                            style: AppTypography.display(
                              context,
                              fontSize: 22,
                              color: AppColors.sandDeep,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.pick(widget.clinicalCase.titleEn, widget.clinicalCase.titleAr),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.pick(
                          widget.clinicalCase.patientSummaryEn,
                          widget.clinicalCase.patientSummaryAr,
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
                      Container(height: 1, color: AppColors.border),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Text(
                            '${widget.clinicalCase.stages.length} ${l10n.t('stages_count')}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          AnimatedPadding(
                            duration: animDuration,
                            padding: EdgeInsetsDirectional.only(end: _hovered ? 0 : 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.t('view_case'),
                                  style: TextStyle(
                                    color: _hovered ? AppColors.clinicalTeal : AppColors.navy,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  l10n.isArabic ? Icons.arrow_back : Icons.arrow_forward,
                                  size: 16,
                                  color: _hovered ? AppColors.clinicalTeal : AppColors.navy,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: animDuration,
                  curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                  height: 2.5,
                  width: double.infinity,
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: _hovered ? 1.0 : 0.0,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.sand, AppColors.clinicalTeal],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
