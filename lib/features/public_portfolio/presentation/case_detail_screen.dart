import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/clinical_comparison_slider.dart';
import '../../../core/widgets/editorial_reveal.dart';
import '../../../core/widgets/image_zoom_dialog.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/smart_media_image.dart';
import '../../../domain/entities/clinical_case.dart';
import 'public_portfolio_cubit.dart';
import 'public_portfolio_state.dart';
import 'widgets/faq_contact_section.dart';
import 'widgets/public_nav_bar.dart';

class CaseDetailScreen extends StatefulWidget {
  final String slug;
  final ClinicalCase? previewDraft;

  const CaseDetailScreen({
    super.key,
    required this.slug,
    this.previewDraft,
  });

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showClinicalDetails = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PublicPortfolioCubit, PublicPortfolioState>(
      buildWhen: (p, c) => p.bundle != c.bundle || p.status != c.status,
      builder: (context, state) {
        final bundle = state.bundle;
        if (bundle == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final ClinicalCase? clinicalCase = widget.previewDraft ??
            bundle.publishedCases.where((c) => c.slug == widget.slug).firstOrNull;

        if (clinicalCase == null) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.folder_off_outlined, size: 52, color: AppColors.textMuted),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.t('case_not_found_title'),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.t('case_not_found_body'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.t('back_to_archive'),
                        icon: Icons.arrow_back,
                        onPressed: () => context.go('/cases'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final cat = bundle.categories
            .where((c) => c.id == clinicalCase.categoryId)
            .firstOrNull;
        final isCompact = ResponsiveLayout.isCompact(context);
        final zoomItems = clinicalCase.media
            .map(
              (m) => ZoomableImageItem(
                pathOrUrl: m.pathOrUrl,
                memoryBytes: bundle.memoryMediaLookup[m.pathOrUrl],
                title: l10n.pick(m.stageLabelEn, m.stageLabelAr).isNotEmpty
                    ? l10n.pick(m.stageLabelEn, m.stageLabelAr)
                    : l10n.pick(clinicalCase.titleEn, clinicalCase.titleAr),
                caption: l10n.pick(m.captionEn, m.captionAr),
                badge: _mediaTypeLabel(l10n, m.mediaType),
              ),
            )
            .toList();

        return Scaffold(
          key: _scaffoldKey,
          endDrawer: PublicNavDrawer(profile: bundle.profile),
          body: SafeArea(
            child: Column(
              children: [
                if (widget.previewDraft != null)
                  Container(
                    width: double.infinity,
                    color: AppColors.warningSoft,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.visibility_outlined, color: AppColors.warning, size: 18),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.pick(
                              'Draft Preview Mode — Not yet visible to anonymous visitors until published.',
                              'وضع معاينة المسودة — غير ظاهر للجمهور حتى يتم النشر.',
                            ),
                            style: const TextStyle(
                              color: AppColors.warning,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.t('close')),
                        ),
                      ],
                    ),
                  )
                else
                  PublicNavBar(
                    profile: bundle.profile,
                    onOpenDrawer: () => _scaffoldKey.currentState?.openEndDrawer(),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Luxury Editorial Header Band
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                              colors: [AppColors.navyDark, AppColors.navy, AppColors.navyLight],
                            ),
                            border: Border(bottom: BorderSide(color: AppColors.sand, width: 2)),
                          ),
                          child: Stack(
                            children: [
                              PositionedDirectional(
                                top: -90,
                                end: -60,
                                child: IgnorePointer(
                                  child: EditorialAmbientGlow(
                                    size: 280,
                                    color: AppColors.sand.withValues(alpha: 0.15),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.symmetric(
                                  vertical: isCompact ? AppSpacing.lg : AppSpacing.xl,
                                ),
                                child: ContentContainer(
                                  maxWidth: 1040,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (widget.previewDraft == null)
                                        TextButton.icon(
                                          style: TextButton.styleFrom(
                                            foregroundColor: AppColors.sandLight,
                                            padding: EdgeInsetsDirectional.zero,
                                          ),
                                          onPressed: () => context.go('/cases'),
                                          icon: Icon(
                                            l10n.isArabic ? Icons.arrow_forward : Icons.arrow_back,
                                            size: 18,
                                          ),
                                          label: Text(l10n.t('back_to_archive')),
                                        ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Wrap(
                                        spacing: AppSpacing.xs,
                                        runSpacing: AppSpacing.xs,
                                        children: [
                                          if (cat != null)
                                            _darkTag(l10n.pick(cat.nameEn, cat.nameAr), isGold: true),
                                          ...clinicalCase.tags.map((tag) => _darkTag(tag)),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      EditorialReveal(
                                        child: Text(
                                          l10n.pick(clinicalCase.titleEn, clinicalCase.titleAr),
                                          style: AppTypography.display(
                                            context,
                                            fontSize: isCompact ? 26 : 38,
                                            color: Colors.white,
                                            height: 1.2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Main content
                        ContentContainer(
                          maxWidth: 1040,
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: ResponsiveLayout.horizontalPadding(context),
                            vertical: AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Patient-friendly overview
                              Card(
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.t('patient_overview'),
                                        style: const TextStyle(
                                          color: AppColors.clinicalTeal,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        l10n.pick(
                                          clinicalCase.patientSummaryEn,
                                          clinicalCase.patientSummaryAr,
                                        ),
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 16,
                                          height: 1.7,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // 2. Optional Before/After comparison ONLY when genuinely comparable
                              if (clinicalCase.hasComparableBeforeAfter) ...[
                                Text(
                                  l10n.t('before_after_comparison'),
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                ClinicalComparisonSlider(
                                  beforePath: clinicalCase.beforeComparePath!,
                                  afterPath: clinicalCase.afterComparePath!,
                                  beforeBytes: bundle.memoryMediaLookup[clinicalCase.beforeComparePath],
                                  afterBytes: bundle.memoryMediaLookup[clinicalCase.afterComparePath],
                                ),
                                const SizedBox(height: AppSpacing.xl),
                              ],

                              // 3. Clinical Photography & Radiographs Gallery (with zoom)
                              if (clinicalCase.media.isNotEmpty) ...[
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: AppSpacing.md,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      l10n.t('clinical_gallery'),
                                      style: const TextStyle(
                                        color: AppColors.navy,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      l10n.t('tap_to_zoom'),
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final cols = constraints.maxWidth >= 820
                                        ? 3
                                        : constraints.maxWidth >= 520
                                            ? 2
                                            : 1;
                                    const gap = AppSpacing.md;
                                    final cardW =
                                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: clinicalCase.media.asMap().entries.map((entry) {
                                        final idx = entry.key;
                                        final m = entry.value;
                                        return SizedBox(
                                          width: cardW,
                                          child: Card(
                                            clipBehavior: Clip.antiAlias,
                                            child: InkWell(
                                              onTap: () => ImageZoomDialog.open(
                                                context,
                                                items: zoomItems,
                                                initialIndex: idx,
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  AspectRatio(
                                                    aspectRatio: 4 / 3,
                                                    child: Stack(
                                                      fit: StackFit.expand,
                                                      children: [
                                                        Container(
                                                          color: AppColors.radiographSurface,
                                                          child: SmartMediaImage(
                                                            pathOrUrl: m.pathOrUrl,
                                                            memoryBytes: bundle
                                                                .memoryMediaLookup[m.pathOrUrl],
                                                            fit: BoxFit.contain,
                                                            semanticLabel: l10n.pick(
                                                              m.captionEn,
                                                              m.captionAr,
                                                            ),
                                                            backgroundColor:
                                                                AppColors.radiographSurface,
                                                          ),
                                                        ),
                                                        PositionedDirectional(
                                                          top: 8,
                                                          start: 8,
                                                          child: Container(
                                                            padding: const EdgeInsetsDirectional
                                                                .symmetric(
                                                              horizontal: 8,
                                                              vertical: 4,
                                                            ),
                                                            decoration: BoxDecoration(
                                                              color: Colors.black
                                                                  .withValues(alpha: 0.72),
                                                              borderRadius:
                                                                  BorderRadius.circular(6),
                                                            ),
                                                            child: Text(
                                                              _mediaTypeLabel(l10n, m.mediaType),
                                                              style: const TextStyle(
                                                                color: AppColors.sandLight,
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w700,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        PositionedDirectional(
                                                          bottom: 8,
                                                          end: 8,
                                                          child: Container(
                                                            padding: const EdgeInsets.all(6),
                                                            decoration: BoxDecoration(
                                                              color: Colors.black
                                                                  .withValues(alpha: 0.65),
                                                              shape: BoxShape.circle,
                                                            ),
                                                            child: const Icon(
                                                              Icons.zoom_in,
                                                              size: 16,
                                                              color: Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsetsDirectional.all(
                                                      AppSpacing.sm,
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: [
                                                        if (m.stageLabelEn.isNotEmpty ||
                                                            m.stageLabelAr.isNotEmpty)
                                                          Text(
                                                            l10n.pick(
                                                              m.stageLabelEn,
                                                              m.stageLabelAr,
                                                            ),
                                                            style: const TextStyle(
                                                              color: AppColors.navy,
                                                              fontWeight: FontWeight.w700,
                                                              fontSize: 13.5,
                                                            ),
                                                          ),
                                                        if (m.captionEn.isNotEmpty ||
                                                            m.captionAr.isNotEmpty) ...[
                                                          const SizedBox(height: 4),
                                                          Text(
                                                            l10n.pick(m.captionEn, m.captionAr),
                                                            style: const TextStyle(
                                                              color: AppColors.textSecondary,
                                                              fontSize: 12.5,
                                                              height: 1.45,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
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
                                const SizedBox(height: AppSpacing.xl),
                              ],

                              // 4. Ordered Treatment Stages
                              if (clinicalCase.stages.isNotEmpty) ...[
                                Text(
                                  l10n.t('treatment_stages'),
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                ...clinicalCase.stages.asMap().entries.map((entry) {
                                  final idx = entry.key + 1;
                                  final stage = entry.value;
                                  return Padding(
                                    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                                    child: Card(
                                      child: Padding(
                                        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 36,
                                              height: 36,
                                              decoration: BoxDecoration(
                                                color: AppColors.sandSoft,
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: AppColors.sand),
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                idx.toString().padLeft(2, '0'),
                                                style: const TextStyle(
                                                  color: AppColors.navy,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: AppSpacing.md),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    l10n.pick(stage.titleEn, stage.titleAr),
                                                    style: const TextStyle(
                                                      color: AppColors.navy,
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  if (stage.notesEn.isNotEmpty ||
                                                      stage.notesAr.isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      l10n.pick(stage.notesEn, stage.notesAr),
                                                      style: const TextStyle(
                                                        color: AppColors.textSecondary,
                                                        height: 1.55,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(height: AppSpacing.lg),
                              ],

                              // 5. Optional Deeper Clinical Information (Collapsible)
                              Card(
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: () => setState(
                                          () => _showClinicalDetails = !_showClinicalDetails,
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.biotech_outlined,
                                              color: AppColors.navy,
                                            ),
                                            const SizedBox(width: AppSpacing.sm),
                                            Expanded(
                                              child: Text(
                                                l10n.t('clinical_details'),
                                                style: const TextStyle(
                                                  color: AppColors.navy,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              _showClinicalDetails
                                                  ? Icons.expand_less
                                                  : Icons.expand_more,
                                              color: AppColors.navy,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (_showClinicalDetails) ...[
                                        const Divider(height: 24),
                                        if (clinicalCase.presentingComplaintEn.isNotEmpty ||
                                            clinicalCase.presentingComplaintAr.isNotEmpty)
                                          _detailBlock(
                                            l10n.t('presenting_complaint'),
                                            l10n.pick(
                                              clinicalCase.presentingComplaintEn,
                                              clinicalCase.presentingComplaintAr,
                                            ),
                                          ),
                                        _detailBlock(
                                          l10n.t('clinical_details'),
                                          l10n.pick(
                                            clinicalCase.clinicalDescriptionEn,
                                            clinicalCase.clinicalDescriptionAr,
                                          ),
                                        ),
                                        if (clinicalCase.materialsEn.isNotEmpty ||
                                            clinicalCase.materialsAr.isNotEmpty)
                                          _detailBlock(
                                            l10n.t('materials_techniques'),
                                            l10n.pick(
                                              clinicalCase.materialsEn,
                                              clinicalCase.materialsAr,
                                            ),
                                          ),
                                        if (clinicalCase.followUpEn.isNotEmpty ||
                                            clinicalCase.followUpAr.isNotEmpty)
                                          _detailBlock(
                                            l10n.t('follow_up'),
                                            l10n.pick(
                                              clinicalCase.followUpEn,
                                              clinicalCase.followUpAr,
                                            ),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),

                              // 6. Explore Next Case flow card
                              if (widget.previewDraft == null && bundle.publishedCases.length > 1) ...[
                                const SizedBox(height: AppSpacing.xl),
                                _buildNextCaseBanner(context, l10n, bundle.publishedCases, clinicalCase),
                              ],
                            ],
                          ),
                        ),
                        if (widget.previewDraft == null)
                          PublicFooter(
                            profile: bundle.profile,
                            settings: bundle.settings,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNextCaseBanner(
    BuildContext context,
    AppLocalizations l10n,
    List<ClinicalCase> allPublished,
    ClinicalCase current,
  ) {
    final idx = allPublished.indexWhere((c) => c.slug == current.slug);
    final nextCase = allPublished[(idx + 1) % allPublished.length];
    return InkWell(
      onTap: () => context.go('/cases/${nextCase.slug}'),
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [AppColors.navyDark, AppColors.navy],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.sand.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.pick('NEXT DOCUMENTED CASE', 'الحالة السريرية التالية'),
                    style: const TextStyle(
                      color: AppColors.sand,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.pick(nextCase.titleEn, nextCase.titleAr),
                    style: AppTypography.display(
                      context,
                      fontSize: ResponsiveLayout.isCompact(context) ? 18 : 24,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.sand,
                shape: BoxShape.circle,
              ),
              child: Icon(
                l10n.isArabic ? Icons.arrow_back : Icons.arrow_forward,
                color: AppColors.navyDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _darkTag(String text, {bool isGold = false}) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isGold ? AppColors.sand : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isGold ? AppColors.navyDark : Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _detailBlock(String title, String body) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }

  String _mediaTypeLabel(AppLocalizations l10n, ClinicalMediaType type) {
    switch (type) {
      case ClinicalMediaType.clinicalPhoto:
        return l10n.t('media_clinical_photo');
      case ClinicalMediaType.radiograph:
        return l10n.t('media_radiograph');
      case ClinicalMediaType.cbct:
        return l10n.t('media_cbct');
      case ClinicalMediaType.negativeRadiograph:
        return l10n.t('media_negative_radiograph');
      case ClinicalMediaType.extractedTooth:
        return l10n.t('media_extracted_tooth');
    }
  }
}
