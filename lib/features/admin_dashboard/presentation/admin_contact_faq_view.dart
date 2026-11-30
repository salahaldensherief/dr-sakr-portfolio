import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/url_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/site_settings.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminContactFaqView extends StatefulWidget {
  const AdminContactFaqView({super.key});

  @override
  State<AdminContactFaqView> createState() => _AdminContactFaqViewState();
}

class _AdminContactFaqViewState extends State<AdminContactFaqView> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _instaCtrl = TextEditingController();
  final _locEnCtrl = TextEditingController();
  final _locArCtrl = TextEditingController();
  final _hoursEnCtrl = TextEditingController();
  final _hoursArCtrl = TextEditingController();
  bool _hydrated = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _waCtrl.dispose();
    _emailCtrl.dispose();
    _instaCtrl.dispose();
    _locEnCtrl.dispose();
    _locArCtrl.dispose();
    _hoursEnCtrl.dispose();
    _hoursArCtrl.dispose();
    super.dispose();
  }

  void _hydrate(SiteSettings s) {
    if (_hydrated) return;
    _phoneCtrl.text = s.phone;
    _waCtrl.text = s.whatsapp;
    _emailCtrl.text = s.email;
    _instaCtrl.text = s.instagramUrl;
    _locEnCtrl.text = s.clinicLocationEn;
    _locArCtrl.text = s.clinicLocationAr;
    _hoursEnCtrl.text = s.clinicHoursEn;
    _hoursArCtrl.text = s.clinicHoursAr;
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('direct_channels'),
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _phoneCtrl, decoration: InputDecoration(labelText: l10n.t('call_phone'))),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _waCtrl, decoration: InputDecoration(labelText: l10n.t('whatsapp'))),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _emailCtrl, decoration: InputDecoration(labelText: l10n.t('email'))),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _instaCtrl,
                              decoration: InputDecoration(labelText: l10n.t('instagram')),
                              validator: (v) => UrlHelper.isValidHttpUrl(v ?? '')
                                  ? null
                                  : l10n.t('validation_invalid_url'),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _locEnCtrl, decoration: InputDecoration(labelText: '${l10n.t('clinic_location')} (EN)')),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _locArCtrl, textDirection: TextDirection.rtl, decoration: InputDecoration(labelText: '${l10n.t('clinic_location')} (AR)')),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _hoursEnCtrl, decoration: InputDecoration(labelText: '${l10n.t('clinic_hours')} (EN)')),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(controller: _hoursArCtrl, textDirection: TextDirection.rtl, decoration: InputDecoration(labelText: '${l10n.t('clinic_hours')} (AR)')),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.t('save'),
                              icon: Icons.save_outlined,
                              onPressed: () {
                                if (!(_formKey.currentState?.validate() ?? false)) return;
                                context.read<AdminCubit>().saveSettings(
                                      ws.settings.copyWith(
                                        phone: _phoneCtrl.text.trim(),
                                        whatsapp: _waCtrl.text.trim(),
                                        email: _emailCtrl.text.trim(),
                                        instagramUrl: _instaCtrl.text.trim(),
                                        clinicLocationEn: _locEnCtrl.text.trim(),
                                        clinicLocationAr: _locArCtrl.text.trim(),
                                        clinicHoursEn: _hoursEnCtrl.text.trim(),
                                        clinicHoursAr: _hoursArCtrl.text.trim(),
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
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('faq_title'),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ...ws.faqs.map(
                            (faq) => ListTile(
                              contentPadding: EdgeInsetsDirectional.zero,
                              title: Text(
                                l10n.pick(faq.questionEn, faq.questionAr),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(l10n.pick(faq.answerEn, faq.answerAr)),
                              trailing: Switch(
                                value: faq.isPublished,
                                onChanged: (v) => context.read<AdminCubit>().saveFaq(
                                      faq.copyWith(isPublished: v),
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
}
