import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/doctor_profile.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminProfileView extends StatefulWidget {
  const AdminProfileView({super.key});

  @override
  State<AdminProfileView> createState() => _AdminProfileViewState();
}

class _AdminProfileViewState extends State<AdminProfileView> {
  final _nameEn = TextEditingController();
  final _nameAr = TextEditingController();
  final _headlineEn = TextEditingController();
  final _headlineAr = TextEditingController();
  final _degreeEn = TextEditingController();
  final _degreeAr = TextEditingController();
  final _bioEn = TextEditingController();
  final _bioAr = TextEditingController();
  bool _hydrated = false;

  @override
  void dispose() {
    _nameEn.dispose();
    _nameAr.dispose();
    _headlineEn.dispose();
    _headlineAr.dispose();
    _degreeEn.dispose();
    _degreeAr.dispose();
    _bioEn.dispose();
    _bioAr.dispose();
    super.dispose();
  }

  void _hydrate(DoctorProfile p) {
    if (_hydrated) return;
    _nameEn.text = p.fullNameEn;
    _nameAr.text = p.fullNameAr;
    _headlineEn.text = p.headlineEn;
    _headlineAr.text = p.headlineAr;
    _degreeEn.text = p.degreeEn;
    _degreeAr.text = p.degreeAr;
    _bioEn.text = p.bioEn;
    _bioAr.text = p.bioAr;
    _hydrated = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());
        _hydrate(ws.profile);

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('admin_nav_profile'),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(controller: _nameEn, decoration: InputDecoration(labelText: l10n.t('title_en'))),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _nameAr, textDirection: TextDirection.rtl, decoration: InputDecoration(labelText: l10n.t('title_ar'))),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _degreeEn, decoration: const InputDecoration(labelText: 'Degree (English)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _degreeAr, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'المؤهل العلمي (عربي)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _headlineEn, decoration: const InputDecoration(labelText: 'Headline (English)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _headlineAr, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'العنوان التعريفي (عربي)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _bioEn, maxLines: 4, decoration: const InputDecoration(labelText: 'Biography (English)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _bioAr, maxLines: 4, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'النبذة التعريفية (عربي)')),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.t('save'),
                        icon: Icons.save_outlined,
                        isLoading: state.saveStatus == RequestStatus.loading,
                        onPressed: () {
                          context.read<AdminCubit>().saveProfile(
                                ws.profile.copyWith(
                                  fullNameEn: _nameEn.text.trim(),
                                  fullNameAr: _nameAr.text.trim(),
                                  degreeEn: _degreeEn.text.trim(),
                                  degreeAr: _degreeAr.text.trim(),
                                  headlineEn: _headlineEn.text.trim(),
                                  headlineAr: _headlineAr.text.trim(),
                                  bioEn: _bioEn.text.trim(),
                                  bioAr: _bioAr.text.trim(),
                                ),
                                l10n.t('saved_successfully'),
                              );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
