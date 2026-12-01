import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../domain/entities/site_settings.dart';
import 'public_portfolio_cubit.dart';
import 'public_portfolio_state.dart';
import 'widgets/about_credentials_section.dart';
import 'widgets/faq_contact_section.dart';
import 'widgets/featured_cases_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/public_nav_bar.dart';
import 'widgets/services_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _scrollViewportKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _servicesKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_scrollController.offset / max).clamp(0.0, 1.0);
    if ((next - _scrollProgress.value).abs() > 0.005) {
      _scrollProgress.value = next;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollProgress.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) {
      _scrollController.jumpTo(0.0);
    } else {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 520),
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      );
    }
  }

  void _scrollTo(GlobalKey key) {
    if (!_scrollController.hasClients) return;
    final targetContext = key.currentContext;
    final viewportContext = _scrollViewportKey.currentContext;
    if (targetContext == null || viewportContext == null) return;

    final targetBox = targetContext.findRenderObject() as RenderBox?;
    final viewportBox = viewportContext.findRenderObject() as RenderBox?;
    if (targetBox == null || viewportBox == null) return;

    // Exact pixel offset of the section's top edge relative to the scroll viewport
    final relativeTop = targetBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final targetOffset = (_scrollController.offset + relativeTop).clamp(0.0, maxScroll);

    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) {
      _scrollController.jumpTo(targetOffset);
    } else {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 580),
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PublicPortfolioCubit, PublicPortfolioState>(
      buildWhen: (p, c) => p.status != c.status || p.bundle != c.bundle,
      builder: (context, state) {
        final bundle = state.bundle;
        if (state.status == RequestStatus.loading && bundle == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == RequestStatus.failure && bundle == null) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        state.errorMessage ?? l10n.t('loading'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: l10n.t('retry'),
                        onPressed: () => context.read<PublicPortfolioCubit>().load(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (bundle == null) return const SizedBox.shrink();

        final sectionMap = {for (final s in bundle.visibleSections) s.key: s};
        final orderedKeys = bundle.visibleSections.map((s) => s.key).toList();

        Widget? buildSection(String key) {
          final SiteSection? copy = sectionMap[key];
          switch (key) {
            case 'hero':
              return HeroSection(
                profile: bundle.profile,
                sectionCopy: copy,
                memoryMedia: bundle.memoryMediaLookup,
                onContactTap: () => _scrollTo(_contactKey),
              );
            case 'about':
              return AboutCredentialsSection(
                key: _aboutKey,
                profile: bundle.profile,
                sectionCopy: copy,
                memoryMedia: bundle.memoryMediaLookup,
              );
            case 'services':
              return ServicesSection(
                key: _servicesKey,
                services: bundle.services,
                sectionCopy: copy,
                onServiceTap: (categoryId) {
                  if (categoryId != null) {
                    context.read<PublicPortfolioCubit>().selectCategory(categoryId);
                  }
                  context.go('/cases');
                },
              );
            case 'featured_cases':
              return FeaturedCasesSection(
                cases: state.featuredCases,
                categories: bundle.categories,
                sectionCopy: copy,
                memoryMedia: bundle.memoryMediaLookup,
              );
            case 'faq':
              return const SizedBox.shrink();
            case 'contact':
              return FaqContactSection(
                contactAnchorKey: _contactKey,
                faqs: bundle.publishedFaqs,
                settings: bundle.settings,
                showFaq: sectionMap.containsKey('faq'),
              );
            default:
              return null;
          }
        }

        return Scaffold(
          key: _scaffoldKey,
          endDrawer: PublicNavDrawer(
            profile: bundle.profile,
            onHomeTap: _scrollToTop,
            onAboutTap: () => _scrollTo(_aboutKey),
            onAreasTap: () => _scrollTo(_servicesKey),
            onContactTap: () => _scrollTo(_contactKey),
          ),
          body: SafeArea(
            child: Column(
              children: [
                PublicNavBar(
                  profile: bundle.profile,
                  onHomeTap: _scrollToTop,
                  onAboutTap: () => _scrollTo(_aboutKey),
                  onAreasTap: () => _scrollTo(_servicesKey),
                  onContactTap: () => _scrollTo(_contactKey),
                  onOpenDrawer: () => _scaffoldKey.currentState?.openEndDrawer(),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _scrollProgress,
                  builder: (context, progress, _) {
                    return SizedBox(
                      height: 2.5,
                      width: double.infinity,
                      child: ColoredBox(
                        color: AppColors.border.withValues(alpha: 0.45),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.sand, AppColors.clinicalTeal],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Expanded(
                  key: _scrollViewportKey,
                  child: RefreshIndicator(
                    onRefresh: () => context.read<PublicPortfolioCubit>().load(),
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          ...orderedKeys.map(buildSection).whereType<Widget>(),
                          PublicFooter(
                            profile: bundle.profile,
                            settings: bundle.settings,
                          ),
                        ],
                      ),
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
