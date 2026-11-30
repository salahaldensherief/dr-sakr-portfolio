import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/site_settings.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminSectionsView extends StatefulWidget {
  const AdminSectionsView({super.key});

  @override
  State<AdminSectionsView> createState() => _AdminSectionsViewState();
}

class _AdminSectionsViewState extends State<AdminSectionsView> {
  List<SiteSection> _sections = [];
  bool _hydrated = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());
        if (!_hydrated) {
          _sections = List<SiteSection>.from(ws.sections);
          _hydrated = true;
        }

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.t('admin_nav_sections'),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      AppButton(
                        label: l10n.t('save'),
                        icon: Icons.save_outlined,
                        onPressed: () {
                          final ordered = _sections
                              .asMap()
                              .entries
                              .map((e) => e.value.copyWith(sortOrder: e.key + 1))
                              .toList();
                          context.read<AdminCubit>().saveSections(
                                ordered,
                                l10n.t('saved_successfully'),
                              );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ..._sections.asMap().entries.map((entry) {
                    final i = entry.key;
                    final s = entry.value;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Switch(
                                value: s.isVisible,
                                onChanged: (v) => setState(() {
                                  _sections[i] = s.copyWith(isVisible: v);
                                }),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${s.key.toUpperCase()} — ${l10n.pick(s.titleEn, s.titleAr)}',
                                      style: const TextStyle(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (s.subtitleEn.isNotEmpty)
                                      Text(
                                        l10n.pick(s.subtitleEn, s.subtitleAr),
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.t('move_up'),
                                icon: const Icon(Icons.arrow_upward, size: 18),
                                onPressed: i > 0
                                    ? () => setState(() {
                                          final item = _sections.removeAt(i);
                                          _sections.insert(i - 1, item);
                                        })
                                    : null,
                              ),
                              IconButton(
                                tooltip: l10n.t('move_down'),
                                icon: const Icon(Icons.arrow_downward, size: 18),
                                onPressed: i < _sections.length - 1
                                    ? () => setState(() {
                                          final item = _sections.removeAt(i);
                                          _sections.insert(i + 1, item);
                                        })
                                    : null,
                              ),
                            ],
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
}
