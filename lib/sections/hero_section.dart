import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';
import '../data/mock_data.dart';
import '../l10n/app_localizations.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  double _mouseX = 0;
  double _mouseY = 0;

  void _onMouseUpdate(PointerEvent details) {
    setState(() {
      _mouseX = details.localPosition.dx;
      _mouseY = details.localPosition.dy;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return MouseRegion(
      onHover: _onMouseUpdate,
      child: Container(
        width: double.infinity,
        height: isDesktop ? 900 : null,
        decoration: const BoxDecoration(
          color: AppColors.background,
        ),
        child: Stack(
          children: [
            _buildBackgroundGlow(isDesktop),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 100 : AppDimensions.spaceM,
                vertical: isDesktop ? 0 : AppDimensions.spaceXXL,
              ),
              child: isDesktop 
                ? Row(
                    children: [
                      Expanded(flex: 6, child: _buildContent(context, true)),
                      Expanded(flex: 5, child: _buildDoctorImage(context)),
                    ],
                  )
                : Column(
                    children: [
                      _buildDoctorImage(context),
                      const SizedBox(height: AppDimensions.spaceXXL),
                      _buildContent(context, false),
                    ],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundGlow(bool isDesktop) {
    // Parallax effect for the background glow
    double dx = (_mouseX - 500) / 20;
    double dy = (_mouseY - 400) / 20;

    return AnimatedPositioned(
      duration: 200.ms,
      right: -100 - dx,
      top: -100 - dy,
      child: Container(
        width: 600,
        height: 600,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withOpacity(0.08),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: Container(color: Colors.transparent),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isDesktop) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        _buildBadge(context),
        const SizedBox(height: AppDimensions.spaceL),
        _buildHeadline(context, isDesktop),
        const SizedBox(height: AppDimensions.spaceL),
        _buildDescription(context, isDesktop),
        const SizedBox(height: AppDimensions.spaceXL),
        _buildCtaButtons(context, isDesktop),
      ],
    );
  }

  Widget _buildBadge(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceS, vertical: AppDimensions.spaceXS),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        l10n.translate('hero_badge'),
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    ).animate().fadeIn(duration: 800.ms).slideX(begin: -0.2);
  }

  Widget _buildHeadline(BuildContext context, bool isDesktop) {
    final l10n = AppLocalizations.of(context);
    return RichText(
      textAlign: isDesktop ? TextAlign.left : TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          fontSize: isDesktop ? 72 : 44,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
          height: 1.1,
          fontFamily: 'Plus Jakarta Sans',
        ),
        children: [
          TextSpan(text: '${l10n.translate('hero_title_1')}\n'),
          TextSpan(
            text: l10n.translate('hero_title_2'),
            style: const TextStyle(color: AppColors.primary),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 800.ms).slideY(begin: 0.1);
  }

  Widget _buildDescription(BuildContext context, bool isDesktop) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Text(
        l10n.translate('hero_description'),
        textAlign: isDesktop ? TextAlign.left : TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          color: AppColors.textSecondary,
          height: 1.8,
        ),
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 800.ms);
  }

  Widget _buildCtaButtons(BuildContext context, bool isDesktop) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: isDesktop ? MainAxisAlignment.start : MainAxisAlignment.center,
      children: [
        _HoverButton(text: l10n.translate('hero_primary_cta'), isPrimary: true),
        const SizedBox(width: AppDimensions.spaceS),
        _HoverButton(text: l10n.translate('hero_secondary_cta'), isPrimary: false),
      ],
    ).animate().fadeIn(delay: 600.ms).scaleXY(begin: 0.9);
  }

  Widget _buildDoctorImage(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final l10n = AppLocalizations.of(context);
    
    // Slight parallax for floating cards
    double cardDx = (_mouseX - 1000) / 40;
    double cardDy = (_mouseY - 400) / 40;

    return SizedBox(
      height: isDesktop ? 900 : 500,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _buildImageGlow(isDesktop),
          _buildMainImage(context, isDesktop),
          
          if (isDesktop) ...[
            AnimatedPositioned(
              duration: 100.ms,
              bottom: 50 + cardDy,
              left: -30 + cardDx,
              child: _buildFloatingCard('EXPERT', l10n.translate('success_rate')),
            ),
            AnimatedPositioned(
              duration: 100.ms,
              top: 50 - cardDy,
              right: -30 - cardDx,
              child: _buildFloatingCard('MASTERY', l10n.translate('clinical_cases_count')),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageGlow(bool isDesktop) {
    return Container(
      width: isDesktop ? 600 : 350,
      height: isDesktop ? 600 : 350,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.primary.withOpacity(0.15),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildMainImage(BuildContext context, bool isDesktop) {
    return Container(
      width: isDesktop ? 550 : 380,
      height: isDesktop ? 550 : 380,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        border: Border.all(color: AppColors.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Image.asset(
            MockData.doctorImagePath,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.background.withOpacity(0.4),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 1200.ms).scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutCubic);
  }

  Widget _buildFloatingCard(String title, String sub) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceS),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.85),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
          Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.5);
  }
}

class _HoverButton extends StatefulWidget {
  final String text;
  final bool isPrimary;
  const _HoverButton({required this.text, required this.isPrimary});

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL, vertical: 18),
        decoration: BoxDecoration(
          color: widget.isPrimary 
            ? (_isHovered ? AppColors.secondary : AppColors.primary)
            : (_isHovered ? AppColors.primary.withOpacity(0.1) : Colors.transparent),
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          border: widget.isPrimary ? null : Border.all(color: _isHovered ? AppColors.primary : AppColors.border),
          boxShadow: widget.isPrimary 
            ? [BoxShadow(color: AppColors.primary.withOpacity(_isHovered ? 0.5 : 0.3), blurRadius: 20, offset: const Offset(0, 10))]
            : null,
        ),
        transform: Matrix4.identity()..scale(_isHovered ? 1.05 : 1.0),
        child: Text(
          widget.text,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}
