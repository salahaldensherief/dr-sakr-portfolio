import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/editorial_reveal.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/clinical_case.dart';
import '../../../domain/entities/site_settings.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminOverviewView extends StatelessWidget {
  const AdminOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      buildWhen: (p, c) => p.workspace != c.workspace || p.status != c.status,
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final publishedCount = ws.draftCases.where((c) => c.status == CaseStatus.published).length;
        final draftCount = ws.draftCases.where((c) => c.status == CaseStatus.draft).length;
        final archivedCount = ws.draftCases.where((c) => c.status == CaseStatus.archived).length;
        final newInquiries = ws.inquiries.where((i) => i.status == InquiryStatus.newInquiry).length;

        final incompleteCases = ws.draftCases.where((c) {
          return c.titleAr.trim().isEmpty ||
              c.patientSummaryAr.trim().isEmpty ||
              !c.permissionConfirmed ||
              !c.piiCleared ||
              c.hasUnpublishedEdits;
        }).toList();

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome & Instant Actions Banner
                  EditorialReveal(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.navyDark, AppColors.navy],
                        ),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.sand.withValues(alpha: 0.45)),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.pick(
                                  'Welcome back, Dr. Muhammad',
                                  'أهلاً بك، د. محمد مجدي صقر',
                                ),
                                style: AppTypography.display(
                                  context,
                                  fontSize: ResponsiveLayout.isCompact(context) ? 22 : 28,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.pick(
                                  'Everything you publish here updates your live dental portfolio immediately.',
                                  'كل تعديل تنشره من هنا ينعكس فوراً على موقع البورتفوليو العام.',
                                ),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.sand,
                                  foregroundColor: AppColors.navyDark,
                                  minimumSize: const Size(150, 46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                onPressed: () => context.go('/admin/cases/new'),
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(
                                  l10n.t('new_case'),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                                  minimumSize: const Size(140, 46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                onPressed: () => context.go('/'),
                                icon: const Icon(Icons.public, size: 17),
                                label: Text(l10n.t('admin_view_public')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Clickable KPI Cards
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 900
                          ? 4
                          : constraints.maxWidth >= 340
                              ? 2
                              : 1;
                      const gap = AppSpacing.sm;
                      final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          _statCard(
                            context,
                            cardW,
                            l10n.t('stat_published_cases'),
                            '$publishedCount',
                            Icons.verified_outlined,
                            AppColors.success,
                            () => context.go('/admin/cases'),
                          ),
                          _statCard(
                            context,
                            cardW,
                            l10n.t('stat_draft_cases'),
                            '$draftCount',
                            Icons.edit_note_outlined,
                            AppColors.warning,
                            () => context.go('/admin/cases'),
                          ),
                          _statCard(
                            context,
                            cardW,
                            l10n.t('stat_archived_cases'),
                            '$archivedCount',
                            Icons.archive_outlined,
                            AppColors.textMuted,
                            () => context.go('/admin/cases'),
                          ),
                          _statCard(
                            context,
                            cardW,
                            l10n.t('stat_new_inquiries'),
                            '$newInquiries',
                            Icons.inbox_outlined,
                            AppColors.navy,
                            () => context.go('/admin/inquiries'),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Quick 1-Click Shortcuts Strip
                  Text(
                    l10n.t('quick_actions'),
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _shortcutChip(context, Icons.photo_library_outlined, l10n.t('admin_nav_media'), '/admin/media'),
                      _shortcutChip(context, Icons.badge_outlined, l10n.t('admin_nav_profile'), '/admin/profile'),
                      _shortcutChip(context, Icons.view_agenda_outlined, l10n.t('admin_nav_sections'), '/admin/sections'),
                      _shortcutChip(context, Icons.contact_mail_outlined, l10n.t('admin_nav_contact'), '/admin/contact'),
                      _shortcutChip(context, Icons.category_outlined, l10n.t('admin_nav_services'), '/admin/services'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Incomplete Content + Activity Feed
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final sideBySide = constraints.maxWidth >= 860;
                      final incompleteCard = _buildIncompleteCard(context, l10n, incompleteCases);
                      final activityCard = _buildActivityCard(l10n, ws.activityLogs);
                      if (sideBySide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: incompleteCard),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(flex: 5, child: activityCard),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          incompleteCard,
                          const SizedBox(height: AppSpacing.lg),
                          activityCard,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _shortcutChip(BuildContext context, IconData icon, String label, String route) {
    return ActionChip(
      avatar: Icon(icon, size: 17, color: AppColors.navy),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border),
      onPressed: () => context.go(route),
    );
  }

  Widget _statCard(
    BuildContext context,
    double width,
    String label,
    String value,
    IconData icon,
    Color accent,
    VoidCallback onTap,
  ) {
    final compactCard = width < 220;
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.all(compactCard ? AppSpacing.sm + 4 : AppSpacing.md),
            child: compactCard
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, color: accent, size: 19),
                          ),
                          const Spacer(),
                          AnimatedStatNumber(
                            value: int.tryParse(value) ?? 0,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: accent),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedStatNumber(
                              value: int.tryParse(value) ?? 0,
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              label,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildIncompleteCard(
    BuildContext context,
    AppLocalizations l10n,
    List<ClinicalCase> items,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.fact_check_outlined, color: AppColors.warning, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.t('incomplete_content'),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (items.isEmpty)
              Text(
                l10n.t('no_incomplete'),
                style: const TextStyle(color: AppColors.textSecondary),
              )
            else
              ...items.map((c) {
                final reasons = <String>[];
                if (c.titleAr.trim().isEmpty || c.patientSummaryAr.trim().isEmpty) {
                  reasons.add(l10n.t('missing_arabic'));
                }
                if (!c.permissionConfirmed || !c.piiCleared) {
                  reasons.add(l10n.t('missing_consent'));
                }
                if (c.hasUnpublishedEdits) {
                  reasons.add(l10n.t('unpublished_changes'));
                }
                return Container(
                  margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
                  padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pick(c.titleEn, c.titleAr),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              reasons.join(' • '),
                              style: const TextStyle(color: AppColors.warning, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton(
                        label: l10n.t('edit_case'),
                        variant: AppButtonVariant.secondary,
                        onPressed: () => context.go('/admin/cases/${c.id}'),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(AppLocalizations l10n, List<ActivityLogEntry> logs) {
    final fmt = DateFormat.Hm();
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history, color: AppColors.navy, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.t('recent_activity'),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...logs.take(8).map(
                  (log) => Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.sandDeep,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.summary,
                                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                              ),
                              Text(
                                '${log.action.toUpperCase()} • ${fmt.format(log.createdAt)}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
