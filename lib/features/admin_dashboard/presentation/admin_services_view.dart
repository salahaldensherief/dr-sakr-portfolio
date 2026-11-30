import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/case_category.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminServicesView extends StatelessWidget {
  const AdminServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1020),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('admin_nav_services'),
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.t('category_label'),
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              AppButton(
                                label: '+ ${l10n.t('category_label')}',
                                variant: AppButtonVariant.outlined,
                                onPressed: () => _editCategoryDialog(context, null),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ...ws.categories.map((cat) {
                            final used = ws.draftCases.where((c) => c.categoryId == cat.id).length;
                            return ListTile(
                              contentPadding: EdgeInsetsDirectional.zero,
                              title: Text(
                                '${cat.nameEn} / ${cat.nameAr}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text('slug: ${cat.slug} • $used cases'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _editCategoryDialog(context, cat),
                                  ),
                                  IconButton(
                                    tooltip: used > 0 ? l10n.t('in_use_delete_blocked') : l10n.t('delete'),
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: used > 0 ? AppColors.textMuted : AppColors.danger,
                                    ),
                                    onPressed: used > 0
                                        ? null
                                        : () async {
                                            final ok = await AppConfirmDialog.show(
                                              context,
                                              title: l10n.t('delete'),
                                              message: cat.nameEn,
                                              isDestructive: true,
                                            );
                                            if (ok && context.mounted) {
                                              await context.read<AdminCubit>().deleteCategory(
                                                    cat.id,
                                                    l10n.t('saved_successfully'),
                                                  );
                                            }
                                          },
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('areas_title'),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ...ws.services.map(
                            (srv) => ListTile(
                              contentPadding: EdgeInsetsDirectional.zero,
                              title: Text(
                                l10n.pick(srv.titleEn, srv.titleAr),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(l10n.pick(srv.descriptionEn, srv.descriptionAr)),
                              trailing: Switch(
                                value: srv.isPublished,
                                onChanged: (v) => context.read<AdminCubit>().saveService(
                                      srv.copyWith(isPublished: v),
                                      l10n.t('saved_successfully'),
                                    ),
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
          ),
        );
      },
    );
  }

  void _editCategoryDialog(BuildContext context, CaseCategory? existing) {
    final l10n = AppLocalizations.of(context);
    final slugCtrl = TextEditingController(text: existing?.slug ?? '');
    final enCtrl = TextEditingController(text: existing?.nameEn ?? '');
    final arCtrl = TextEditingController(text: existing?.nameAr ?? '');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('category_label')),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: slugCtrl, decoration: InputDecoration(labelText: l10n.t('slug_label'))),
              const SizedBox(height: 12),
              TextField(controller: enCtrl, decoration: InputDecoration(labelText: l10n.t('title_en'))),
              const SizedBox(height: 12),
              TextField(controller: arCtrl, textDirection: TextDirection.rtl, decoration: InputDecoration(labelText: l10n.t('title_ar'))),
            ],
          ),
        ),
        actions: [
          AppButton(
            label: l10n.t('cancel'),
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          AppButton(
            label: l10n.t('save'),
            onPressed: () {
              if (enCtrl.text.trim().isEmpty || slugCtrl.text.trim().isEmpty) return;
              final item = (existing ??
                      CaseCategory(
                        id: '',
                        slug: slugCtrl.text.trim(),
                        nameEn: enCtrl.text.trim(),
                        nameAr: arCtrl.text.trim(),
                      ))
                  .copyWith(
                slug: slugCtrl.text.trim(),
                nameEn: enCtrl.text.trim(),
                nameAr: arCtrl.text.trim(),
              );
              context.read<AdminCubit>().saveCategory(item, l10n.t('saved_successfully'));
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }
}
