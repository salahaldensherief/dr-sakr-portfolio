import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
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
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      Text(
                        l10n.t('admin_nav_overview'),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          AppButton(
                            label: l10n.t('new_case'),
                            icon: Icons.add,
                            onPressed: () => context.go('/admin/cases/new'),
                          ),
                          AppButton(
                            label: l10n.t('admin_view_public'),
                            variant: AppButtonVariant.outlined,
                            icon: Icons.public,
                            onPressed: () => context.go('/'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Real KPI Counts (no fabricated analytics!)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 900
                          ? 4
                          : constraints.maxWidth >= 520
                              ? 2
                              : 1;
                      const gap = AppSpacing.md;
                      final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          _statCard(cardW, l10n.t('stat_published_cases'), '$publishedCount', Icons.verified_outlined, AppColors.success),
                          _statCard(cardW, l10n.t('stat_draft_cases'), '$draftCount', Icons.edit_note_outlined, AppColors.warning),
                          _statCard(cardW, l10n.t('stat_archived_cases'), '$archivedCount', Icons.archive_outlined, AppColors.textMuted),
                          _statCard(cardW, l10n.t('stat_new_inquiries'), '$newInquiries', Icons.inbox_outlined, AppColors.navy),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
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

  Widget _statCard(double width, String label, String value, IconData icon, Color accent) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 24,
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
            ],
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
            Text(
              l10n.t('incomplete_content'),
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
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
                return ListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  title: Text(
                    l10n.pick(c.titleEn, c.titleAr),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Text(
                    reasons.join(' • '),
                    style: const TextStyle(color: AppColors.warning, fontSize: 12.5),
                  ),
                  trailing: TextButton(
                    onPressed: () => context.go('/admin/cases/${c.id}'),
                    child: Text(l10n.t('edit_case')),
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
            Text(
              l10n.t('recent_activity'),
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...logs.take(8).map(
                  (log) => Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.history, size: 16, color: AppColors.textMuted),
                        const SizedBox(width: AppSpacing.xs),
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
