import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/url_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../domain/entities/doctor_profile.dart';
import '../../../../domain/entities/site_settings.dart';
import '../public_portfolio_cubit.dart';
import '../public_portfolio_state.dart';

class FaqContactSection extends StatefulWidget {
  final List<FaqItem> faqs;
  final SiteSettings settings;
  final bool showFaq;
  final GlobalKey? contactAnchorKey;

  const FaqContactSection({
    super.key,
    required this.faqs,
    required this.settings,
    this.showFaq = true,
    this.contactAnchorKey,
  });

  @override
  State<FaqContactSection> createState() => _FaqContactSectionState();
}

class _FaqContactSectionState extends State<FaqContactSection> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String _channel = 'whatsapp';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<PublicPortfolioCubit>().submitInquiry(
          senderName: _nameCtrl.text,
          contactChannel: _channel,
          contactValue: _contactCtrl.text,
          message: _messageCtrl.text,
        );
    if (ok && mounted) {
      _nameCtrl.clear();
      _contactCtrl.clear();
      _messageCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompact = ResponsiveLayout.isCompact(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Column(
      children: [
        if (widget.showFaq && widget.faqs.isNotEmpty)
          Container(
            width: double.infinity,
            color: AppColors.background,
            padding: EdgeInsetsDirectional.symmetric(
              vertical: isCompact ? AppSpacing.sectionYCompact : AppSpacing.sectionY,
            ),
            child: ContentContainer(
              maxWidth: 920,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('faq_eyebrow'),
                    style: const TextStyle(
                      color: AppColors.clinicalTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.t('faq_title'),
                    style: AppTypography.display(
                      context,
                      fontSize: isCompact ? 24 : 32,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...widget.faqs.map(
                    (f) => Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                      child: Card(
                        child: ExpansionTile(
                          shape: const Border(),
                          collapsedShape: const Border(),
                          tilePadding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 4,
                          ),
                          childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                            AppSpacing.md,
                            0,
                            AppSpacing.md,
                            AppSpacing.md,
                          ),
                          title: Text(
                            l10n.pick(f.questionEn, f.questionAr),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.pick(f.answerEn, f.answerAr),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
          key: widget.contactAnchorKey,
          width: double.infinity,
          color: AppColors.surface,
          padding: EdgeInsetsDirectional.symmetric(
            vertical: isCompact ? AppSpacing.sectionYCompact : AppSpacing.sectionY,
          ),
          child: ContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: _buildDirectContact(l10n)),
                      const SizedBox(width: AppSpacing.xxl),
                      if (widget.settings.enableInquiries)
                        Expanded(flex: 7, child: _buildInquiryForm(l10n)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDirectContact(l10n),
                      if (widget.settings.enableInquiries) ...[
                        const SizedBox(height: AppSpacing.xl),
                        _buildInquiryForm(l10n),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildDirectContact(AppLocalizations l10n) {
    final s = widget.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('contact_eyebrow'),
          style: const TextStyle(
            color: AppColors.clinicalTeal,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.t('contact_title'),
          style: AppTypography.display(
            context,
            fontSize: ResponsiveLayout.isCompact(context) ? 24 : 32,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.t('inquiry_disclaimer'),
          style: const TextStyle(color: AppColors.textSecondary, height: 1.6),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (s.phone.isNotEmpty)
          _channelTile(
            iconWidget: const Icon(Icons.phone_outlined, color: AppColors.sandLight, size: 18),
            label: l10n.t('call_phone'),
            value: s.phone,
            onTap: () => UrlHelper.launchSafe(UrlHelper.telUrl(s.phone)),
          ),
        if (s.whatsapp.isNotEmpty)
          _channelTile(
            iconWidget: const FaIcon(FontAwesomeIcons.whatsapp, color: AppColors.sandLight, size: 18),
            label: l10n.t('whatsapp'),
            value: s.whatsapp,
            onTap: () => UrlHelper.launchSafe(UrlHelper.whatsAppUrl(s.whatsapp)),
          ),
        if (s.email.isNotEmpty)
          _channelTile(
            iconWidget: const Icon(Icons.email_outlined, color: AppColors.sandLight, size: 18),
            label: l10n.t('email'),
            value: s.email,
            onTap: () => UrlHelper.launchSafe(UrlHelper.mailtoUrl(s.email)),
          ),
        if (s.instagramUrl.isNotEmpty)
          _channelTile(
            iconWidget: const FaIcon(FontAwesomeIcons.instagram, color: AppColors.sandLight, size: 18),
            label: l10n.t('instagram'),
            value: '@dr.muhammadmagdysakr',
            onTap: () => UrlHelper.launchSafe(s.instagramUrl),
          ),
        if (s.clinicLocationEn.isNotEmpty || s.clinicLocationAr.isNotEmpty)
          _channelTile(
            iconWidget: const Icon(Icons.location_on_outlined, color: AppColors.sandLight, size: 18),
            label: l10n.t('clinic_location'),
            value: l10n.pick(s.clinicLocationEn, s.clinicLocationAr),
            onTap: null,
          ),
        if (s.clinicHoursEn.isNotEmpty || s.clinicHoursAr.isNotEmpty)
          _channelTile(
            iconWidget: const Icon(Icons.schedule_outlined, color: AppColors.sandLight, size: 18),
            label: l10n.t('clinic_hours'),
            value: l10n.pick(s.clinicHoursEn, s.clinicHoursAr),
            onTap: null,
          ),
      ],
    );
  }

  Widget _channelTile({
    required Widget iconWidget,
    required String label,
    required String value,
    required VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                alignment: Alignment.center,
                child: iconWidget,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.open_in_new, size: 18, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInquiryForm(AppLocalizations l10n) {
    return BlocBuilder<PublicPortfolioCubit, PublicPortfolioState>(
      buildWhen: (p, c) =>
          p.inquiryStatus != c.inquiryStatus || p.inquiryError != c.inquiryError,
      builder: (context, state) {
        return Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.inquiryStatus == RequestStatus.success) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        border: Border.all(color: AppColors.success),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('inquiry_sent_title'),
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.t('inquiry_sent_body'),
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (state.inquiryError case final err?) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Text(
                        err,
                        style: const TextStyle(color: AppColors.danger, fontSize: 13),
                      ),
                    ),
                  ],
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(labelText: l10n.t('form_name')),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? l10n.t('validation_required')
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _channel,
                    decoration: InputDecoration(labelText: l10n.t('form_channel')),
                    items: [
                      DropdownMenuItem(value: 'whatsapp', child: Text(l10n.t('whatsapp'))),
                      DropdownMenuItem(value: 'phone', child: Text(l10n.t('call_phone'))),
                      DropdownMenuItem(value: 'email', child: Text(l10n.t('email'))),
                    ],
                    onChanged: (v) => setState(() => _channel = v ?? 'whatsapp'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _contactCtrl,
                    decoration: InputDecoration(labelText: l10n.t('form_contact_value')),
                    validator: (v) => (v == null || v.trim().length < 5)
                        ? l10n.t('validation_min_chars')
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _messageCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(labelText: l10n.t('form_message')),
                    validator: (v) => (v == null || v.trim().length < 5)
                        ? l10n.t('validation_min_chars')
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: l10n.t('form_submit_inquiry'),
                    icon: Icons.send_outlined,
                    isLoading: state.inquiryStatus == RequestStatus.loading,
                    expand: true,
                    onPressed: _submit,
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

class PublicFooter extends StatelessWidget {
  final DoctorProfile profile;
  final SiteSettings settings;

  const PublicFooter({
    super.key,
    required this.profile,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      color: AppColors.navyDark,
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xl),
      child: ContentContainer(
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.md,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pick(profile.fullNameEn, profile.fullNameAr),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.pick(profile.degreeEn, profile.degreeAr),
                      style: const TextStyle(color: AppColors.sandLight, fontSize: 13),
                    ),
                  ],
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    if (settings.instagramUrl.isNotEmpty)
                      IconButton(
                        tooltip: l10n.t('instagram'),
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        icon: const FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 20),
                        onPressed: () => UrlHelper.launchSafe(settings.instagramUrl),
                      ),
                    if (settings.whatsapp.isNotEmpty)
                      IconButton(
                        tooltip: l10n.t('whatsapp'),
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 20),
                        onPressed: () => UrlHelper.launchSafe(UrlHelper.whatsAppUrl(settings.whatsapp)),
                      ),
                    if (settings.email.isNotEmpty)
                      IconButton(
                        tooltip: l10n.t('email'),
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        icon: const Icon(Icons.email_outlined, color: Colors.white, size: 22),
                        onPressed: () => UrlHelper.launchSafe(UrlHelper.mailtoUrl(settings.email)),
                      ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.sandLight,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => context.go('/admin'),
                      icon: const Icon(Icons.lock_outline, size: 16),
                      label: Text(l10n.t('footer_admin_link')),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(color: Colors.white24, height: 32),
            Text(
              '© ${DateTime.now().year} ${l10n.pick(profile.fullNameEn, profile.fullNameAr)}. ${l10n.t('footer_rights')}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(
                  l10n.pick('Developed by Salah Eldin Sherief', 'تطوير: صلاح الدين شريف'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text('•', style: TextStyle(color: AppColors.sand, fontSize: 12)),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.sandLight,
                    minimumSize: const Size(48, 36),
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 4),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => UrlHelper.launchSafe('tel:01003403606'),
                  icon: const Icon(Icons.phone_outlined, size: 14),
                  label: const Text(
                    '01003403606',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
