import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_reveal.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/smart_media_image.dart';
import '../../../../domain/entities/doctor_profile.dart';
import '../../../../domain/entities/site_settings.dart';

class AboutCredentialsSection extends StatelessWidget {
  final DoctorProfile profile;
  final SiteSection? sectionCopy;
  final Map<String, Uint8List> memoryMedia;

  const AboutCredentialsSection({
    super.key,
    required this.profile,
    this.sectionCopy,
    required this.memoryMedia,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isCompact = ResponsiveLayout.isCompact(context);

    return Container(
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
                  Expanded(flex: 7, child: _buildCredentialsColumn(context, l10n)),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(flex: 5, child: _buildGraduationPhoto(l10n)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCredentialsColumn(context, l10n),
                  const SizedBox(height: AppSpacing.xl),
                  _buildGraduationPhoto(l10n),
                ],
              ),
      ),
    );
  }

  Widget _buildCredentialsColumn(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 20, height: 1.5, color: AppColors.sand),
            const SizedBox(width: 8),
            Text(
              l10n.t('about_eyebrow'),
              style: const TextStyle(
                color: AppColors.clinicalTeal,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        EditorialReveal(
          child: Text(
            switch (sectionCopy) {
              final copy? => l10n.pick(copy.titleEn, copy.titleAr),
              null => l10n.t('about_title'),
            },
            style: AppTypography.display(
              context,
              fontSize: ResponsiveLayout.isCompact(context) ? 26 : 36,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.pick(profile.bioEn, profile.bioAr),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            height: 1.7,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ...profile.credentials.asMap().entries.map(
          (entry) => EditorialReveal(
            delay: Duration(milliseconds: entry.key * 75),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              child: _buildCredentialCard(l10n, entry.value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCredentialCard(AppLocalizations l10n, DoctorCredential cred) {
    return Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.sandSoft,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(_iconFor(cred.type), color: AppColors.navy, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.pick(cred.titleEn, cred.titleAr),
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (cred.periodEn.isNotEmpty || cred.periodAr.isNotEmpty) ...[
                              const SizedBox(width: AppSpacing.xs),
                              Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  l10n.pick(cred.periodEn, cred.periodAr),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (cred.subtitleEn.isNotEmpty || cred.subtitleAr.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            l10n.pick(cred.subtitleEn, cred.subtitleAr),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
    );
  }

  Widget _buildGraduationPhoto(AppLocalizations l10n) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: EditorialTiltFrame(
          maxTiltRadians: 0.03,
          child: Container(
          decoration: BoxDecoration(
            color: AppColors.sandSoft,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.navy, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: SmartMediaImage(
                  pathOrUrl: profile.graduationPhotoPath,
                  memoryBytes: memoryMedia[profile.graduationPhotoPath],
                  fit: BoxFit.cover,
                  semanticLabel: l10n.pick(
                    'Dr. Muhammad Magdy Sakr at Ahram Canadian University graduation',
                    'د. محمد مجدي صقر في حفل تخرج جامعة الأهرام الكندية',
                  ),
                ),
              ),
              Container(
                color: AppColors.navy,
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Text(
                  l10n.pick(profile.degreeEn, profile.degreeAr),
                  style: const TextStyle(
                    color: AppColors.sandLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  IconData _iconFor(CredentialType type) {
    switch (type) {
      case CredentialType.education:
        return Icons.school_outlined;
      case CredentialType.experience:
        return Icons.local_hospital_outlined;
      case CredentialType.certification:
        return Icons.camera_alt_outlined;
      case CredentialType.skill:
        return Icons.visibility_outlined;
    }
  }
}
