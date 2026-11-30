import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/smart_media_image.dart';
import '../../../domain/entities/clinical_case.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminCasesListView extends StatefulWidget {
  const AdminCasesListView({super.key});

  @override
  State<AdminCasesListView> createState() => _AdminCasesListViewState();
}

class _AdminCasesListViewState extends State<AdminCasesListView> {
  final TextEditingController _searchCtrl = TextEditingController();
  CaseStatus? _statusFilter;
  String _search = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      buildWhen: (p, c) => p.workspace != c.workspace || p.saveStatus != c.saveStatus,
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());

        final catMap = {for (final c in ws.categories) c.id: c};
        final memMap = {
          for (final m in ws.mediaLibrary)
            if (m.memoryBytes != null) m.pathOrUrl: m.memoryBytes!,
        };

        final filtered = ws.draftCases.where((c) {
          if (_statusFilter != null && c.status != _statusFilter) return false;
          final q = _search.trim().toLowerCase();
          if (q.isEmpty) return true;
          return c.titleEn.toLowerCase().contains(q) ||
              c.titleAr.toLowerCase().contains(q) ||
              c.slug.toLowerCase().contains(q);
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
                        l10n.t('admin_nav_cases'),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      AppButton(
                        label: l10n.t('new_case'),
                        icon: Icons.add,
                        onPressed: () => context.go('/admin/cases/new'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: l10n.t('search_cases_hint'),
                            prefixIcon: const Icon(Icons.search),
                          ),
                          onChanged: (v) => setState(() => _search = v),
                        ),
                      ),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.t('all_categories')),
                            selected: _statusFilter == null,
                            labelStyle: TextStyle(
                              color: _statusFilter == null ? Colors.white : AppColors.navy,
                            ),
                            onSelected: (_) => setState(() => _statusFilter = null),
                          ),
                          ...CaseStatus.values.map((s) {
                            final sel = _statusFilter == s;
                            return ChoiceChip(
                              label: Text(_statusLabel(l10n, s)),
                              selected: sel,
                              labelStyle: TextStyle(color: sel ? Colors.white : AppColors.navy),
                              onSelected: (_) => setState(() => _statusFilter = s),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...filtered.map((c) {
                    final cat = catMap[c.categoryId];
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final compact = constraints.maxWidth < 680;
                              final thumb = ClipRRect(
                                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                child: SizedBox(
                                  width: compact ? double.infinity : 112,
                                  height: compact ? 150 : 80,
                                  child: SmartMediaImage(
                                    pathOrUrl: c.coverImagePath,
                                    memoryBytes: memMap[c.coverImagePath],
                                    fit: BoxFit.cover,
                                    backgroundColor: AppColors.radiographSurface,
                                  ),
                                ),
                              );
                              final info = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      _statusBadge(l10n, c.status),
                                      if (cat != null)
                                        _pill(l10n.pick(cat.nameEn, cat.nameAr), AppColors.surfaceSubtle, AppColors.navy),
                                      if (c.isFeatured)
                                        _pill(l10n.t('featured_case'), AppColors.sandSoft, AppColors.navy),
                                      if (c.hasUnpublishedEdits)
                                        _pill(l10n.t('unpublished_changes'), AppColors.warningSoft, AppColors.warning),
                                      if (!c.permissionConfirmed)
                                        _pill(l10n.t('missing_consent'), AppColors.dangerSoft, AppColors.danger),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.pick(c.titleEn, c.titleAr),
                                    style: const TextStyle(
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '/cases/${c.slug}  •  ${c.stages.length} ${l10n.t('stages_count')}  •  ${c.media.length} ${l10n.t('images_count')}${c.sourcePdfPages.isNotEmpty ? '  •  PDF pp. ${c.sourcePdfPages.join(", ")}' : ''}',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              );

                              final actions = Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  AppButton(
                                    label: l10n.t('edit_case'),
                                    variant: AppButtonVariant.primary,
                                    icon: Icons.edit_outlined,
                                    onPressed: () => context.go('/admin/cases/${c.id}'),
                                  ),
                                  AppButton(
                                    label: l10n.t('duplicate_draft'),
                                    variant: AppButtonVariant.outlined,
                                    icon: Icons.copy_outlined,
                                    onPressed: () async {
                                      final copy = await context
                                          .read<AdminCubit>()
                                          .duplicateCase(c.id, l10n.t('saved_successfully'));
                                      if (copy != null && context.mounted) {
                                        context.go('/admin/cases/${copy.id}');
                                      }
                                    },
                                  ),
                                  if (c.status == CaseStatus.published)
                                    AppButton(
                                      label: l10n.t('unpublish_case'),
                                      variant: AppButtonVariant.danger,
                                      icon: Icons.unpublished_outlined,
                                      onPressed: () async {
                                        final ok = await AppConfirmDialog.show(
                                          context,
                                          title: l10n.t('unpublish_case'),
                                          message: l10n.pick(
                                            'Remove "${c.titleEn}" from the public website and archive it?',
                                            'هل تريد إزالة "${c.titleAr.isNotEmpty ? c.titleAr : c.titleEn}" من الموقع العام وأرشفتها؟',
                                          ),
                                          isDestructive: true,
                                        );
                                        if (ok && context.mounted) {
                                          await context.read<AdminCubit>().unpublishCase(
                                                c.id,
                                                l10n.t('unpublished_successfully'),
                                              );
                                        }
                                      },
                                    ),
                                ],
                              );

                              if (compact) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    thumb,
                                    const SizedBox(height: AppSpacing.sm),
                                    info,
                                    const SizedBox(height: AppSpacing.md),
                                    actions,
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  thumb,
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(child: info),
                                  const SizedBox(width: AppSpacing.md),
                                  actions,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statusBadge(AppLocalizations l10n, CaseStatus status) {
    final (bg, fg) = switch (status) {
      CaseStatus.published => (AppColors.successSoft, AppColors.success),
      CaseStatus.draft => (AppColors.warningSoft, AppColors.warning),
      CaseStatus.archived => (AppColors.surfaceSubtle, AppColors.textMuted),
    };
    return _pill(_statusLabel(l10n, status), bg, fg);
  }

  Widget _pill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, CaseStatus status) {
    switch (status) {
      case CaseStatus.draft:
        return l10n.t('status_draft');
      case CaseStatus.published:
        return l10n.t('status_published');
      case CaseStatus.archived:
        return l10n.t('status_archived');
    }
  }
}
