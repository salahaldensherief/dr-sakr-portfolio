import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/editorial_reveal.dart';
import '../../../core/widgets/responsive_layout.dart';
import 'public_portfolio_cubit.dart';
import 'public_portfolio_state.dart';
import 'widgets/case_card.dart';
import 'widgets/faq_contact_section.dart';
import 'widgets/public_nav_bar.dart';

class CasesArchiveScreen extends StatefulWidget {
  const CasesArchiveScreen({super.key});

  @override
  State<CasesArchiveScreen> createState() => _CasesArchiveScreenState();
}

class _CasesArchiveScreenState extends State<CasesArchiveScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _magazineListView = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = context.read<PublicPortfolioCubit>().state.searchQuery;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PublicPortfolioCubit, PublicPortfolioState>(
      buildWhen: (p, c) =>
          p.bundle != c.bundle ||
          p.selectedCategoryId != c.selectedCategoryId ||
          p.searchQuery != c.searchQuery ||
          p.status != c.status,
      builder: (context, state) {
        final bundle = state.bundle;
        if (bundle == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final catMap = {for (final c in bundle.categories) c.id: c};
        final filtered = state.filteredCases;
        final isCompact = ResponsiveLayout.isCompact(context);

        return Scaffold(
          key: _scaffoldKey,
          endDrawer: PublicNavDrawer(profile: bundle.profile),
          body: SafeArea(
            child: Column(
              children: [
                PublicNavBar(
                  profile: bundle.profile,
                  onOpenDrawer: () => _scaffoldKey.currentState?.openEndDrawer(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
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
                                top: -80,
                                end: -60,
                                child: IgnorePointer(
                                  child: EditorialAmbientGlow(
                                    size: 260,
                                    color: AppColors.sand.withValues(alpha: 0.15),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.symmetric(
                                  vertical: isCompact ? AppSpacing.lg : AppSpacing.xl,
                                ),
                                child: ContentContainer(
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.end,
                                    spacing: AppSpacing.md,
                                    runSpacing: AppSpacing.sm,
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
                                                  color: AppColors.sand,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 1.6,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            l10n.t('nav_cases'),
                                            style: AppTypography.display(
                                              context,
                                              fontSize: isCompact ? 28 : 42,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsetsDirectional.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(24),
                                          border: Border.all(
                                            color: AppColors.sand.withValues(alpha: 0.5),
                                          ),
                                        ),
                                        child: Text(
                                          '${filtered.length} / ${bundle.publishedCases.length} ${l10n.pick('Documented Cases', 'حالة موثقة')}',
                                          style: const TextStyle(
                                            color: AppColors.sandLight,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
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
                        ContentContainer(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: ResponsiveLayout.horizontalPadding(context),
                            vertical: AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Search & Category Filters
                              Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.md,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 380),
                                    child: TextField(
                                      controller: _searchCtrl,
                                      decoration: InputDecoration(
                                        hintText: l10n.t('search_cases_hint'),
                                        prefixIcon: const Icon(Icons.search),
                                        suffixIcon: state.searchQuery.isNotEmpty
                                            ? IconButton(
                                                tooltip: l10n.t('clear_filters'),
                                                icon: const Icon(Icons.close),
                                                onPressed: () {
                                                  _searchCtrl.clear();
                                                  context
                                                      .read<PublicPortfolioCubit>()
                                                      .updateSearch('');
                                                },
                                              )
                                            : null,
                                      ),
                                      onChanged: (v) =>
                                          context.read<PublicPortfolioCubit>().updateSearch(v),
                                    ),
                                  ),
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      ChoiceChip(
                                        label: Text(l10n.t('all_categories')),
                                        selected: state.selectedCategoryId == 'all',
                                        labelStyle: TextStyle(
                                          color: state.selectedCategoryId == 'all'
                                              ? Colors.white
                                              : AppColors.navy,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        onSelected: (_) => context
                                            .read<PublicPortfolioCubit>()
                                            .selectCategory('all'),
                                      ),
                                      ...bundle.categories.map((cat) {
                                        final selected = state.selectedCategoryId == cat.id;
                                        return ChoiceChip(
                                          label: Text(l10n.pick(cat.nameEn, cat.nameAr)),
                                          selected: selected,
                                          labelStyle: TextStyle(
                                            color: selected ? Colors.white : AppColors.navy,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          onSelected: (_) => context
                                              .read<PublicPortfolioCubit>()
                                              .selectCategory(cat.id),
                                        );
                                      }),
                                    ],
                                  ),
                                  if (!isCompact)
                                    SegmentedButton<bool>(
                                      segments: [
                                        ButtonSegment(
                                          value: false,
                                          icon: const Icon(Icons.grid_view_rounded, size: 17),
                                          label: Text(l10n.pick('Grid', 'شبكة')),
                                        ),
                                        ButtonSegment(
                                          value: true,
                                          icon: const Icon(Icons.view_agenda_outlined, size: 17),
                                          label: Text(l10n.pick('Editorial', 'مجلة')),
                                        ),
                                      ],
                                      selected: {_magazineListView},
                                      onSelectionChanged: (s) =>
                                          setState(() => _magazineListView = s.first),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              if (filtered.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsetsDirectional.all(AppSpacing.xxl),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.search_off_outlined,
                                        size: 40,
                                        color: AppColors.textMuted,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        l10n.t('no_cases_found'),
                                        style: const TextStyle(color: AppColors.textSecondary),
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      AppButton(
                                        label: l10n.t('clear_filters'),
                                        variant: AppButtonVariant.outlined,
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          context.read<PublicPortfolioCubit>().clearFilters();
                                        },
                                      ),
                                    ],
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final useHorizontal =
                                        _magazineListView && constraints.maxWidth >= 720;
                                    if (useHorizontal) {
                                      return Column(
                                        children: filtered.asMap().entries.map((entry) {
                                          return Padding(
                                            padding: const EdgeInsetsDirectional.only(
                                              bottom: AppSpacing.md,
                                            ),
                                            child: CaseCard(
                                              clinicalCase: entry.value,
                                              category: catMap[entry.value.categoryId],
                                              indexNumber: entry.key + 1,
                                              memoryMedia: bundle.memoryMediaLookup,
                                              horizontal: true,
                                            ),
                                          );
                                        }).toList(),
                                      );
                                    }
                                    final cols = constraints.maxWidth >= 1024
                                        ? 3
                                        : constraints.maxWidth >= 600
                                            ? 2
                                            : 1;
                                    const gap = AppSpacing.lg;
                                    final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: filtered.asMap().entries.map((entry) {
                                        return SizedBox(
                                          width: w,
                                          child: CaseCard(
                                            clinicalCase: entry.value,
                                            category: catMap[entry.value.categoryId],
                                            indexNumber: entry.key + 1,
                                            memoryMedia: bundle.memoryMediaLookup,
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              const SizedBox(height: AppSpacing.xl),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: AppButton(
                                  label: l10n.t('nav_home'),
                                  variant: AppButtonVariant.outlined,
                                  icon: Icons.arrow_back,
                                  onPressed: () => context.go('/'),
                                ),
                              ),
                            ],
                          ),
                        ),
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
}
