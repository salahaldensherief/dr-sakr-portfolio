import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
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
                          color: AppColors.navy,
                          padding: EdgeInsetsDirectional.symmetric(
                            vertical: isCompact ? AppSpacing.lg : AppSpacing.xl,
                          ),
                          child: ContentContainer(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.t('featured_eyebrow'),
                                  style: const TextStyle(
                                    color: AppColors.sand,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  l10n.t('nav_cases'),
                                  style: AppTypography.display(
                                    context,
                                    fontSize: isCompact ? 28 : 40,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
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
