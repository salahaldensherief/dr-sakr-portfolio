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

class AdminSettingsView extends StatefulWidget {
  const AdminSettingsView({super.key});

  @override
  State<AdminSettingsView> createState() => _AdminSettingsViewState();
}

class _AdminSettingsViewState extends State<AdminSettingsView> {
  final _seoTitleEn = TextEditingController();
  final _seoTitleAr = TextEditingController();
  final _seoDescEn = TextEditingController();
  final _seoDescAr = TextEditingController();
  bool _enableInquiries = true;
  bool _enablePdfDownload = false;
  String _defaultLocale = 'en';
  bool _hydrated = false;

  @override
  void dispose() {
    _seoTitleEn.dispose();
    _seoTitleAr.dispose();
    _seoDescEn.dispose();
    _seoDescAr.dispose();
    super.dispose();
  }

  void _hydrate(SiteSettings s) {
    if (_hydrated) return;
    _seoTitleEn.text = s.seoTitleEn;
    _seoTitleAr.text = s.seoTitleAr;
    _seoDescEn.text = s.seoDescriptionEn;
    _seoDescAr.text = s.seoDescriptionAr;
    _enableInquiries = s.enableInquiries;
    _enablePdfDownload = s.enablePdfDownload;
    _defaultLocale = s.defaultLocale;
    _hydrated = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());
        _hydrate(ws.settings);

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
                        l10n.t('admin_nav_settings'),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DropdownButtonFormField<String>(
                        initialValue: _defaultLocale,
                        decoration: const InputDecoration(labelText: 'Default Language'),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English (EN)')),
                          DropdownMenuItem(value: 'ar', child: Text('العربية (AR)')),
                        ],
                        onChanged: (v) => setState(() => _defaultLocale = v ?? 'en'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SwitchListTile(
                        contentPadding: EdgeInsetsDirectional.zero,
                        value: _enableInquiries,
                        title: const Text('Enable Public Inquiry Form'),
                        onChanged: (v) => setState(() => _enableInquiries = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsetsDirectional.zero,
                        value: _enablePdfDownload,
                        title: const Text('Enable Original Portfolio PDF Download'),
                        onChanged: (v) => setState(() => _enablePdfDownload = v),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _seoTitleEn, decoration: const InputDecoration(labelText: 'SEO Title (EN)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _seoTitleAr, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'عنوان SEO (عربي)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _seoDescEn, maxLines: 2, decoration: const InputDecoration(labelText: 'SEO Description (EN)')),
                      const SizedBox(height: AppSpacing.md),
                      TextField(controller: _seoDescAr, maxLines: 2, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'وصف SEO (عربي)')),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.t('save'),
                        icon: Icons.save_outlined,
                        onPressed: () {
                          context.read<AdminCubit>().saveSettings(
                                ws.settings.copyWith(
                                  defaultLocale: _defaultLocale,
                                  enableInquiries: _enableInquiries,
                                  enablePdfDownload: _enablePdfDownload,
                                  seoTitleEn: _seoTitleEn.text.trim(),
                                  seoTitleAr: _seoTitleAr.text.trim(),
                                  seoDescriptionEn: _seoDescEn.text.trim(),
                                  seoDescriptionAr: _seoDescAr.text.trim(),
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
