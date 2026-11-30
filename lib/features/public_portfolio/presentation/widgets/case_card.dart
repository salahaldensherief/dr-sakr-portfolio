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

/// Luxury editorial case card with:
/// - Smooth 1.045x image zoom & lift on hover
/// - Interactive in-card Before / After quick-peek pill when comparable photos exist
/// - Clinical technique tags strip
/// - Animated gold-to-teal accent hairline along bottom border
/// - Optional horizontal magazine row layout for wide Archive list mode.
class CaseCard extends StatefulWidget {
  final ClinicalCase clinicalCase;
  final CaseCategory? category;
  final int indexNumber;
  final Map<String, Uint8List> memoryMedia;
  final bool horizontal;

  const CaseCard({
    super.key,
    required this.clinicalCase,
    this.category,
    required this.indexNumber,
    required this.memoryMedia,
    this.horizontal = false,
  });

  @override
  State<CaseCard> createState() => _CaseCardState();
}

class _CaseCardState extends State<CaseCard> {
  bool _hovered = false;
  bool _showingBefore = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final cat = widget.category;
    final catName = cat != null ? l10n.pick(cat.nameEn, cat.nameAr) : '';
    final animDuration = reducedMotion ? Duration.zero : const Duration(milliseconds: 280);

    final canPeek = widget.clinicalCase.hasComparableBeforeAfter;
    final beforePath = widget.clinicalCase.beforeComparePath ?? '';
    final afterPath = widget.clinicalCase.afterComparePath ?? widget.clinicalCase.coverImagePath;
    final activeImagePath = (canPeek && _showingBefore && beforePath.isNotEmpty)
        ? beforePath
        : (canPeek && afterPath.isNotEmpty ? afterPath : widget.clinicalCase.coverImagePath);

    final mediaVisual = AspectRatio(
      aspectRatio: widget.horizontal ? 4 / 3 : 16 / 10,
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
                child: AnimatedSwitcher(
                  duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 300),
                  child: SmartMediaImage(
                    key: ValueKey(activeImagePath),
                    pathOrUrl: activeImagePath,
                    memoryBytes: widget.memoryMedia[activeImagePath],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    semanticLabel: l10n.pick(
                      widget.clinicalCase.titleEn,
                      widget.clinicalCase.titleAr,
                    ),
                    backgroundColor: AppColors.radiographSurface,
                  ),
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
                    stops: const [0.55, 1.0],
                    colors: [
                      Colors.transparent,
                      AppColors.navyDark.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (catName.isNotEmpty)
            PositionedDirectional(
              top: 12,
              start: 12,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.navyDark.withValues(alpha: 0.88),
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
          if (canPeek)
            PositionedDirectional(
              bottom: 10,
              start: 10,
              child: Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  color: AppColors.navyDark.withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.sand.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _peekChip(
                      label: l10n.t('before_label'),
                      active: _showingBefore,
                      onTap: () => setState(() => _showingBefore = true),
                    ),
                    _peekChip(
                      label: l10n.t('after_label'),
                      active: !_showingBefore,
                      onTap: () => setState(() => _showingBefore = false),
                    ),
                  ],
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
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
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
    );

    final bodyContent = Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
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
                maxLines: widget.horizontal ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.55,
                ),
              ),
              if (widget.clinicalCase.tags.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.clinicalCase.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.sandSoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Container(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(Icons.layers_outlined, size: 14, color: AppColors.sandDeep),
                  const SizedBox(width: 4),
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
                            color: _hovered ? AppColors.navy : AppColors.clinicalTeal,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          l10n.isArabic ? Icons.arrow_back : Icons.arrow_forward,
                          size: 15,
                          color: _hovered ? AppColors.sandDeep : AppColors.clinicalTeal,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    return EditorialReveal(
      delay: Duration(milliseconds: ((widget.indexNumber - 1) % 3) * 85),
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
                color: AppColors.navy.withValues(alpha: _hovered ? 0.11 : 0.03),
                blurRadius: _hovered ? 28 : 10,
                offset: Offset(0, _hovered ? 12 : 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go('/cases/${widget.clinicalCase.slug}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.horizontal)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(width: 310, child: mediaVisual),
                      Expanded(child: bodyContent),
                    ],
                  )
                else ...[
                  mediaVisual,
                  bodyContent,
                ],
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

  Widget _peekChip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.sand : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.navyDark : Colors.white.withValues(alpha: 0.85),
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
