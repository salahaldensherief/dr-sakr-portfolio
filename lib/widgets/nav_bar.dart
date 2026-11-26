import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'responsive_layout.dart';

class NavBar extends StatelessWidget {
  final VoidCallback onHomeTap;
  final VoidCallback onCasesTap;
  final VoidCallback onWorkflowTap;
  final VoidCallback onContactTap;

  const NavBar({
    super.key,
    required this.onHomeTap,
    required this.onCasesTap,
    required this.onWorkflowTap,
    required this.onContactTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          _buildLogo(context),
          const Spacer(),
          if (isDesktop) ...[
            _buildNavLink(l10n.translate('nav_home'), onHomeTap),
            _buildNavLink(l10n.translate('nav_cases'), onCasesTap),
            _buildNavLink(l10n.translate('nav_workflow'), onWorkflowTap),
            _buildNavLink(l10n.translate('nav_contact'), onContactTap),
            const SizedBox(width: AppDimensions.spaceM),
            _buildLanguageToggle(),
            const SizedBox(width: AppDimensions.spaceM),
            _buildCTA(context),
          ] else ...[
            _buildLanguageToggle(),
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.textPrimary),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.translate('doctor_first_name'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          l10n.translate('doctor_last_name'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            letterSpacing: 4.0,
          ),
        ),
      ],
    );
  }

  Widget _buildNavLink(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextButton(
        onPressed: onTap,
        child: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageToggle() {
    return ValueListenableBuilder<Locale>(
      valueListenable: languageNotifier,
      builder: (context, locale, child) {
        final isArabic = locale.languageCode == 'ar';
        return TextButton(
          onPressed: () {
            languageNotifier.value = isArabic ? const Locale('en') : const Locale('ar');
          },
          child: Text(
            isArabic ? 'EN' : 'عربي',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        );
      },
    );
  }

  Widget _buildCTA(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ElevatedButton(
      onPressed: onContactTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
      ),
      child: Text(l10n.translate('nav_cta')),
    );
  }
}
