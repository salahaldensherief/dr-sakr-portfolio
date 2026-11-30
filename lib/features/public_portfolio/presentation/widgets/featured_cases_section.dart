import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/editorial_reveal.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/smart_media_image.dart';
import '../../../../domain/entities/case_category.dart';
import '../../../../domain/entities/clinical_case.dart';
import '../../../../domain/entities/site_settings.dart';
import 'case_card.dart';

class FeaturedCasesSection extends StatefulWidget {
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
  State<FeaturedCasesSection> createState() => _FeaturedCasesSectionState();
}

class _FeaturedCasesSectionState extends State<FeaturedCasesSection> {
  String _selectedCatId = 'all';
  int _spotlightIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompact = ResponsiveLayout.isCompact(context);
    final catMap = {for (final c in widget.categories) c.id: c};

    final filtered = _selectedCatId == 'all'
        ? widget.cases
        : widget.cases.where((c) => c.categoryId == _selectedCatId).toList();

    final safeSpotlightIdx = filtered.isEmpty
        ? 0
        : _spotlightIndex.clamp(0, filtered.length - 1);
    final spotlightCase = filtered.isEmpty ? null : filtered[safeSpotlightIdx];
    final gridCases = filtered.length <= 1
        ? const <ClinicalCase>[]
        : [
            for (var i = 0; i < filtered.length; i++)
              if (i != safeSpotlightIdx) filtered[i],
          ];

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
            // Header row + View All button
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
                        switch (widget.sectionCopy) {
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
            const SizedBox(height: AppSpacing.lg),

            // Inline interactive category filter strip
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterTab(
                    label: l10n.t('all_categories'),
                    count: widget.cases.length,
                    selected: _selectedCatId == 'all',
                    onTap: () => setState(() {
                      _selectedCatId = 'all';
                      _spotlightIndex = 0;
                    }),
                  ),
                  ...widget.categories.map((cat) {
                    final count = widget.cases.where((c) => c.categoryId == cat.id).length;
                    if (count == 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
                      child: _filterTab(
                        label: l10n.pick(cat.nameEn, cat.nameAr),
                        count: count,
                        selected: _selectedCatId == cat.id,
                        onTap: () => setState(() {
                          _selectedCatId = cat.id;
                          _spotlightIndex = 0;
                        }),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            if (spotlightCase == null)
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
            else ...[
              // Cinema Case Spotlight Stage (Interactive Before/After directly on homepage!)
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 360),
                switchInCurve: const Cubic(0.22, 1.0, 0.36, 1.0),
                child: _CaseSpotlightStage(
                  key: ValueKey('${spotlightCase.id}_$_selectedCatId'),
                  clinicalCase: spotlightCase,
                  category: catMap[spotlightCase.categoryId],
                  currentIndex: safeSpotlightIdx,
                  totalCount: filtered.length,
                  memoryMedia: widget.memoryMedia,
                  onPrevious: filtered.length > 1
                      ? () => setState(() {
                            _spotlightIndex =
                                (safeSpotlightIdx - 1 + filtered.length) % filtered.length;
                          })
                      : null,
                  onNext: filtered.length > 1
                      ? () => setState(() {
                            _spotlightIndex = (safeSpotlightIdx + 1) % filtered.length;
                          })
                      : null,
                  onSelectDot: (idx) => setState(() => _spotlightIndex = idx),
                ),
              ),

              if (gridCases.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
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
                      children: gridCases.asMap().entries.map((entry) {
                        final originalIdx = filtered.indexOf(entry.value);
                        return SizedBox(
                          width: width,
                          child: CaseCard(
                            clinicalCase: entry.value,
                            category: catMap[entry.value.categoryId],
                            indexNumber: originalIdx + 1,
                            memoryMedia: widget.memoryMedia,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterTab({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : AppColors.background,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected ? AppColors.sand : AppColors.border,
            width: selected ? 1.3 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.sand.withValues(alpha: 0.25)
                    : AppColors.sandSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: selected ? AppColors.sandLight : AppColors.sandDeep,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CaseSpotlightStage extends StatefulWidget {
  final ClinicalCase clinicalCase;
  final CaseCategory? category;
  final int currentIndex;
  final int totalCount;
  final Map<String, Uint8List> memoryMedia;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final ValueChanged<int> onSelectDot;

  const _CaseSpotlightStage({
    super.key,
    required this.clinicalCase,
    this.category,
    required this.currentIndex,
    required this.totalCount,
    required this.memoryMedia,
    this.onPrevious,
    this.onNext,
    required this.onSelectDot,
  });

  @override
  State<_CaseSpotlightStage> createState() => _CaseSpotlightStageState();
}

class _CaseSpotlightStageState extends State<_CaseSpotlightStage> {
  double _split = 0.50;
  int _activeMediaIdx = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 880;
    final isCompact = ResponsiveLayout.isCompact(context);
    final cat = widget.category;
    final catName = cat != null ? l10n.pick(cat.nameEn, cat.nameAr) : '';

    return EditorialReveal(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              AppColors.navyDark,
              AppColors.navy,
              AppColors.navyLight,
            ],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.sand.withValues(alpha: 0.55), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: AppColors.navyDark.withValues(alpha: 0.22),
              blurRadius: 34,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PositionedDirectional(
              top: -90,
              end: -60,
              child: IgnorePointer(
                child: EditorialAmbientGlow(
                  size: 300,
                  color: AppColors.sand.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(isCompact ? AppSpacing.md : AppSpacing.xl),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 6, child: _buildVisualStage(l10n, isCompact)),
                        const SizedBox(width: AppSpacing.xl),
                        Expanded(flex: 5, child: _buildNarrativeStage(context, l10n, catName, isCompact)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildVisualStage(l10n, isCompact),
                        const SizedBox(height: AppSpacing.lg),
                        _buildNarrativeStage(context, l10n, catName, isCompact),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualStage(AppLocalizations l10n, bool isCompact) {
    final c = widget.clinicalCase;
    final hasCompare = c.hasComparableBeforeAfter &&
        (c.beforeComparePath?.isNotEmpty ?? false) &&
        (c.afterComparePath?.isNotEmpty ?? false);

    if (hasCompare) {
      final beforePath = c.beforeComparePath ?? '';
      final afterPath = c.afterComparePath ?? '';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: isCompact ? 4 / 3 : 16 / 11,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final divX = w * _split;

                    void updateSplit(double dx) {
                      if (w <= 0) return;
                      setState(() => _split = (dx / w).clamp(0.0, 1.0));
                    }

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: (d) => updateSplit(d.localPosition.dx),
                      onTapDown: (d) => updateSplit(d.localPosition.dx),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            color: AppColors.radiographSurface,
                            child: SmartMediaImage(
                              pathOrUrl: afterPath,
                              memoryBytes: widget.memoryMedia[afterPath],
                              fit: BoxFit.cover,
                              backgroundColor: AppColors.radiographSurface,
                            ),
                          ),
                          if (_split > 0.001)
                            ClipRect(
                              clipper: _SpotlightSplitClipper(_split),
                              child: Container(
                                color: AppColors.radiographSurface,
                                child: SmartMediaImage(
                                  pathOrUrl: beforePath,
                                  memoryBytes: widget.memoryMedia[beforePath],
                                  fit: BoxFit.cover,
                                  backgroundColor: AppColors.radiographSurface,
                                ),
                              ),
                            ),
                          if (_split > 0.01 && _split < 0.99)
                            Positioned(
                              left: (divX - 1.25).clamp(0.0, w - 2.5),
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 2.5,
                                color: AppColors.sandLight,
                              ),
                            ),
                          Positioned(
                            left: (divX - 20).clamp(4.0, (w - 44).clamp(4.0, w)),
                            top: (constraints.maxHeight / 2) - 20,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.navyDark,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.sand, width: 2),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black45, blurRadius: 12),
                                ],
                              ),
                              child: const Icon(
                                Icons.compare_arrows_rounded,
                                color: AppColors.sandLight,
                                size: 20,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: _pillLabel(l10n.t('before_label'), dark: true),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: _pillLabel(l10n.t('after_label'), dark: false),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(Icons.touch_app_outlined, size: 14, color: AppColors.sand),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.pick(
                    'Drag across the clinical image to compare Before & After live',
                    'اسحب فوق الصورة السريرية لمقارنة قبل وبعد مباشرة',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 11.5,
                  ),
                ),
              ),
              _miniPreset('100%', _split >= 0.99, () => setState(() => _split = 1.0)),
              const SizedBox(width: 4),
              _miniPreset('50/50', (_split - 0.5).abs() < 0.05, () => setState(() => _split = 0.5)),
              const SizedBox(width: 4),
              _miniPreset('0%', _split <= 0.01, () => setState(() => _split = 0.0)),
            ],
          ),
        ],
      );
    }

    // Radiographic / Surgical Spotlight with clickable photo filmstrip!
    final media = c.media;
    final safeIdx = media.isEmpty ? 0 : _activeMediaIdx.clamp(0, media.length - 1);
    final activePath = media.isEmpty ? c.coverImagePath : media[safeIdx].pathOrUrl;
    final activeLabel = media.isEmpty
        ? ''
        : l10n.pick(media[safeIdx].stageLabelEn, media[safeIdx].stageLabelAr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: isCompact ? 4 / 3 : 16 / 11,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: AppColors.radiographSurface,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: SmartMediaImage(
                      key: ValueKey(activePath),
                      pathOrUrl: activePath,
                      memoryBytes: widget.memoryMedia[activePath],
                      fit: BoxFit.contain,
                      backgroundColor: AppColors.radiographSurface,
                    ),
                  ),
                ),
                if (activeLabel.isNotEmpty)
                  PositionedDirectional(
                    bottom: 12,
                    start: 12,
                    child: _pillLabel(activeLabel, dark: true),
                  ),
              ],
            ),
          ),
        ),
        if (media.length > 1) ...[
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: media.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final m = media[idx];
                final active = idx == safeIdx;
                return GestureDetector(
                  onTap: () => setState(() => _activeMediaIdx = idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: active ? AppColors.sand : Colors.white24,
                        width: active ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SmartMediaImage(
                      pathOrUrl: m.pathOrUrl,
                      memoryBytes: widget.memoryMedia[m.pathOrUrl],
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNarrativeStage(
    BuildContext context,
    AppLocalizations l10n,
    String catName,
    bool isCompact,
  ) {
    final c = widget.clinicalCase;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Spotlight Counter + Prev / Next Arrows
        Row(
          children: [
            Container(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.sand.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.sand.withValues(alpha: 0.6)),
              ),
              child: Text(
                '${l10n.pick('SPOTLIGHT', 'حالة مميزة')}  ${(widget.currentIndex + 1).toString().padLeft(2, '0')} / ${widget.totalCount.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: AppColors.sandLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const Spacer(),
            if (widget.onPrevious != null && widget.onNext != null) ...[
              _arrowBtn(
                icon: l10n.isArabic ? Icons.chevron_right : Icons.chevron_left,
                onTap: widget.onPrevious!,
              ),
              const SizedBox(width: 8),
              _arrowBtn(
                icon: l10n.isArabic ? Icons.chevron_left : Icons.chevron_right,
                onTap: widget.onNext!,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        if (catName.isNotEmpty) ...[
          Text(
            catName.toUpperCase(),
            style: const TextStyle(
              color: AppColors.sand,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
        ],

        Text(
          l10n.pick(c.titleEn, c.titleAr),
          style: AppTypography.display(
            context,
            fontSize: isCompact ? 22 : 28,
            color: Colors.white,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        Text(
          l10n.pick(c.patientSummaryEn, c.patientSummaryAr),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.84),
            fontSize: 14,
            height: 1.65,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Ordered treatment stage mini-timeline
        if (c.stages.isNotEmpty) ...[
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: c.stages.take(3).toList().asMap().entries.map((entry) {
                final numStr = (entry.key + 1).toString().padLeft(2, '0');
                return Padding(
                  padding: EdgeInsetsDirectional.only(
                    bottom: entry.key < c.stages.take(3).length - 1 ? 6 : 0,
                  ),
                  child: Row(
                    children: [
                      Text(
                        numStr,
                        style: const TextStyle(
                          color: AppColors.sand,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.pick(entry.value.titleEn, entry.value.titleAr),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Tags
        if (c.tags.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: c.tags.take(4).map((t) {
              return Container(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: Text(
                  t,
                  style: const TextStyle(
                    color: AppColors.sandLight,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // CTA + Dots
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            EditorialGoldShimmer(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sand,
                  foregroundColor: AppColors.navyDark,
                  minimumSize: Size(isCompact ? double.infinity : 190, AppSpacing.minTouchTarget),
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                onPressed: () => context.go('/cases/${c.slug}'),
                icon: Icon(
                  l10n.isArabic ? Icons.arrow_back : Icons.arrow_forward,
                  size: 18,
                ),
                label: Text(
                  l10n.pick('Inspect Full Case', 'استعراض الحالة بالكامل'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ),
            ),
            if (widget.totalCount > 1)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(widget.totalCount, (idx) {
                  final active = idx == widget.currentIndex;
                  return GestureDetector(
                    onTap: () => widget.onSelectDot(idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      width: active ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: active ? AppColors.sand : Colors.white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _pillLabel(String text, {required bool dark}) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: dark ? Colors.black.withValues(alpha: 0.72) : AppColors.navyDark.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: dark ? Colors.white24 : AppColors.sand.withValues(alpha: 0.7),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: dark ? Colors.white : AppColors.sandLight,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _miniPreset(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: active ? AppColors.sand : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.navyDark : Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _arrowBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.sand.withValues(alpha: 0.45)),
        ),
        child: Icon(icon, color: AppColors.sandLight, size: 20),
      ),
    );
  }
}

class _SpotlightSplitClipper extends CustomClipper<Rect> {
  final double split;
  _SpotlightSplitClipper(this.split);

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * split, size.height);

  @override
  bool shouldReclip(_SpotlightSplitClipper oldClipper) => oldClipper.split != split;
}
