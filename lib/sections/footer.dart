import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../l10n/app_localizations.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceXXL, horizontal: AppDimensions.spaceXL),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          _buildSocialRow(),
          const SizedBox(height: AppDimensions.spaceXL),
          _buildBrandInfo(context),
          const SizedBox(height: AppDimensions.spaceXL),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppDimensions.spaceXL),
          _buildCopyright(context),
        ],
      ),
    );
  }

  Widget _buildSocialRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialIcon(FontAwesomeIcons.instagram, SiteConfig.instagramHandle),
        const SizedBox(width: AppDimensions.spaceM),
        _buildSocialIcon(FontAwesomeIcons.whatsapp, SiteConfig.whatsappNumber),
        const SizedBox(width: AppDimensions.spaceM),
        _buildSocialIcon(FontAwesomeIcons.linkedin, SiteConfig.linkedinProfile),
      ],
    );
  }

  Widget _buildBrandInfo(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.translate('doctor_name'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        Text(
          l10n.translate('doctor_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildCopyright(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      '© ${DateTime.now().year} ${l10n.translate('doctor_name')}. All Rights Reserved.',
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
    );
  }

  Widget _buildSocialIcon(dynamic icon, String handle) {
    return IconButton(
      icon: FaIcon(icon, color: AppColors.textPrimary, size: 24),
      onPressed: () {},
      hoverColor: AppColors.primary.withOpacity(0.1),
      tooltip: handle,
    );
  }
}
