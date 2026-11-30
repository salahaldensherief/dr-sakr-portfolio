import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'image_zoom_dialog.dart';
import 'smart_media_image.dart';

/// Accessible, full-range (0% -> 100%) Before/After clinical comparison widget:
/// - Sweeps cleanly from 0.0 (100% After) to 1.0 (100% Before) — never stops short!
/// - Keeps image divider and bottom Slider synchronized left-to-right in BOTH EN & AR (RTL).
/// - Uses onHorizontalDragUpdate so it never traps vertical page scrolling.
/// - Includes quick-jump pills (Before 100% / 50-50 / After 100%), Slider vs Side-by-Side mode,
///   Full-Frame vs Fill toggle, and Fullscreen Zoom.
class ClinicalComparisonSlider extends StatefulWidget {
  final String beforePath;
  final String afterPath;
  final Uint8List? beforeBytes;
  final Uint8List? afterBytes;
  final String? beforeAlt;
  final String? afterAlt;
  final double aspectRatio;

  const ClinicalComparisonSlider({
    super.key,
    required this.beforePath,
    required this.afterPath,
    this.beforeBytes,
    this.afterBytes,
    this.beforeAlt,
    this.afterAlt,
    this.aspectRatio = 16 / 10,
  });

  @override
  State<ClinicalComparisonSlider> createState() => _ClinicalComparisonSliderState();
}

class _ClinicalComparisonSliderState extends State<ClinicalComparisonSlider> {
  double _position = 0.5; // 0.0 = 100% After, 1.0 = 100% Before
  bool _sideBySide = false;
  bool _fillFrame = true;

  void _animateTo(double target) {
    setState(() => _position = target.clamp(0.0, 1.0));
  }

  void _openZoom(BuildContext context, AppLocalizations l10n) {
    ImageZoomDialog.open(
      context,
      items: [
        ZoomableImageItem(
          pathOrUrl: widget.beforePath,
          memoryBytes: widget.beforeBytes,
          title: l10n.t('before_label'),
          caption: widget.beforeAlt ?? '',
          badge: l10n.t('before_label'),
        ),
        ZoomableImageItem(
          pathOrUrl: widget.afterPath,
          memoryBytes: widget.afterBytes,
          title: l10n.t('after_label'),
          caption: widget.afterAlt ?? '',
          badge: l10n.t('after_label'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isCompact = MediaQuery.sizeOf(context).width < AppSpacing.compactMax;

    final modeSwitch = SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment<bool>(
          value: false,
          label: Text(l10n.t('compare_mode_slider')),
          icon: const Icon(Icons.compare, size: 16),
        ),
        ButtonSegment<bool>(
          value: true,
          label: Text(l10n.t('compare_mode_side')),
          icon: const Icon(Icons.view_column_outlined, size: 16),
        ),
      ],
      selected: {_sideBySide},
      onSelectionChanged: (sel) => setState(() => _sideBySide = sel.first),
    );

    final fitToggle = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 38),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      ),
      onPressed: () => setState(() => _fillFrame = !_fillFrame),
      icon: Icon(_fillFrame ? Icons.fit_screen_outlined : Icons.crop_free, size: 15),
      label: Text(
        _fillFrame
            ? l10n.pick('Full Frame', 'كامل الإطار')
            : l10n.pick('Fill View', 'ملء العرض'),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );

    final zoomBtn = IconButton.outlined(
      tooltip: l10n.t('zoom_in'),
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      onPressed: () => _openZoom(context, l10n),
      icon: const Icon(Icons.fullscreen, size: 18),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isCompact) ...[
          Row(
            children: [
              Expanded(child: modeSwitch),
              const SizedBox(width: 8),
              zoomBtn,
            ],
          ),
          if (!_sideBySide) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _presetPill(
                    label: l10n.pick('100% Before', 'قبل 100%'),
                    active: _position >= 0.99,
                    onTap: () => _animateTo(1.0),
                  ),
                  const SizedBox(width: 6),
                  _presetPill(
                    label: '50 / 50',
                    active: (_position - 0.5).abs() < 0.03,
                    onTap: () => _animateTo(0.5),
                  ),
                  const SizedBox(width: 6),
                  _presetPill(
                    label: l10n.pick('100% After', 'بعد 100%'),
                    active: _position <= 0.01,
                    onTap: () => _animateTo(0.0),
                  ),
                  const SizedBox(width: 6),
                  fitToggle,
                ],
              ),
            ),
          ],
        ] else
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (!_sideBySide)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _presetPill(
                      label: l10n.pick('100% Before', 'قبل 100%'),
                      active: _position >= 0.99,
                      onTap: () => _animateTo(1.0),
                    ),
                    _presetPill(
                      label: '50 / 50',
                      active: (_position - 0.5).abs() < 0.03,
                      onTap: () => _animateTo(0.5),
                    ),
                    _presetPill(
                      label: l10n.pick('100% After', 'بعد 100%'),
                      active: _position <= 0.01,
                      onTap: () => _animateTo(0.0),
                    ),
                  ],
                )
              else
                Text(
                  l10n.t('slider_hint'),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [fitToggle, zoomBtn, modeSwitch],
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedSwitcher(
          duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 260),
          child: _sideBySide
              ? KeyedSubtree(key: const ValueKey('side'), child: _buildSideBySide(l10n))
              : KeyedSubtree(key: const ValueKey('slider'), child: _buildSliderView(l10n)),
        ),
      ],
    );
  }

  Widget _presetPill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.navy : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.navy : AppColors.borderStrong,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildSideBySide(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 520;
        final beforeCard = _labeledImageCard(
          label: l10n.t('before_label'),
          isAfter: false,
          path: widget.beforePath,
          bytes: widget.beforeBytes,
          alt: widget.beforeAlt,
        );
        final afterCard = _labeledImageCard(
          label: l10n.t('after_label'),
          isAfter: true,
          path: widget.afterPath,
          bytes: widget.afterBytes,
          alt: widget.afterAlt,
        );

        if (stackVertically) {
          return Column(
            children: [
              beforeCard,
              const SizedBox(height: AppSpacing.sm),
              afterCard,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: beforeCard),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: afterCard),
          ],
        );
      },
    );
  }

  Widget _labeledImageCard({
    required String label,
    required bool isAfter,
    required String path,
    Uint8List? bytes,
    String? alt,
  }) {
    final fit = _fillFrame ? BoxFit.cover : BoxFit.contain;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.radiographSurface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SmartMediaImage(
                pathOrUrl: path,
                memoryBytes: bytes,
                fit: fit,
                semanticLabel: alt ?? label,
                backgroundColor: AppColors.radiographSurface,
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: _badge(label, isPrimary: isAfter),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliderView(AppLocalizations l10n) {
    final fit = _fillFrame ? BoxFit.cover : BoxFit.contain;
    return Directionality(
      // Keep BOTH the visual divider and the bottom Slider in identical physical LTR coordinates
      // so dragging left/right always matches 1:1 in Arabic RTL and English LTR.
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.radiographSurface,
                border: Border.all(color: AppColors.borderStrong),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;
                    final splitX = width * _position;
                    final handleLeft = (splitX - 22).clamp(4.0, width - 48.0);
                    final showBeforeBadge = _position > 0.14;
                    final showAfterBadge = _position < 0.86;

                    return MouseRegion(
                      cursor: SystemMouseCursors.resizeLeftRight,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            _position = (details.localPosition.dx / width).clamp(0.0, 1.0);
                          });
                        },
                        onTapDown: (details) {
                          setState(() {
                            _position = (details.localPosition.dx / width).clamp(0.0, 1.0);
                          });
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Full After Image (revealed 100% when _position == 0.0)
                            SmartMediaImage(
                              pathOrUrl: widget.afterPath,
                              memoryBytes: widget.afterBytes,
                              fit: fit,
                              semanticLabel: widget.afterAlt,
                              backgroundColor: AppColors.radiographSurface,
                            ),
                            // Clipped Before Image (revealed 100% when _position == 1.0)
                            if (_position > 0.0)
                              ClipRect(
                                clipper: _HorizontalClipper(_position),
                                child: SmartMediaImage(
                                  pathOrUrl: widget.beforePath,
                                  memoryBytes: widget.beforeBytes,
                                  fit: fit,
                                  semanticLabel: widget.beforeAlt,
                                  backgroundColor: AppColors.radiographSurface,
                                ),
                              ),
                            // Divider hairline (hidden cleanly at 0% / 100% so full image is unobstructed)
                            if (_position > 0.005 && _position < 0.995)
                              Positioned(
                                left: splitX - 1.5,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  width: 3,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(color: Colors.black45, blurRadius: 6),
                                    ],
                                  ),
                                ),
                              ),
                            // Grab handle (stays reachable at edges while clip reaches true 0% / 100%)
                            Positioned(
                              left: handleLeft,
                              top: height / 2 - 22,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 160),
                                opacity: (_position <= 0.005 || _position >= 0.995) ? 0.65 : 1.0,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.navy,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.sandLight, width: 2.2),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black45,
                                        blurRadius: 12,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.compare_arrows,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                            if (showBeforeBadge)
                              Positioned(
                                top: 14,
                                left: 14,
                                child: _badge(l10n.t('before_label')),
                              ),
                            if (showAfterBadge)
                              Positioned(
                                top: 14,
                                right: 14,
                                child: _badge(l10n.t('after_label'), isPrimary: true),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // Synchronized full-range 0.0 -> 1.0 Slider (keyboard & accessibility friendly)
          Row(
            children: [
              Text(
                l10n.t('after_label'),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: Semantics(
                  label: l10n.t('before_after_comparison'),
                  child: Slider(
                    value: _position,
                    min: 0.0,
                    max: 1.0,
                    activeColor: AppColors.navy,
                    inactiveColor: AppColors.sandLight,
                    onChanged: (v) => setState(() => _position = v),
                  ),
                ),
              ),
              Text(
                l10n.t('before_label'),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPrimary
            ? AppColors.navy.withValues(alpha: 0.92)
            : Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPrimary ? AppColors.sand.withValues(alpha: 0.7) : Colors.white24,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _HorizontalClipper extends CustomClipper<Rect> {
  final double factor;
  const _HorizontalClipper(this.factor);

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width * factor, size.height);

  @override
  bool shouldReclip(covariant _HorizontalClipper oldClipper) =>
      oldClipper.factor != factor;
}
