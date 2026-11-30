import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'smart_media_image.dart';

/// Accessible optional before/after comparison widget:
/// - Uses onHorizontalDragUpdate (NEVER traps vertical page scrolling!)
/// - Provides a Side-by-Side accessible toggle + discrete Slider bar for keyboard/touch users
/// - Preserves aspect ratio using BoxFit.contain on a clean neutral backdrop so clinical margins are never clipped
/// - Separates badges cleanly with zero overlapping icons.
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
  double _position = 0.5;
  bool _sideBySide = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              l10n.t('slider_hint'),
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            SegmentedButton<bool>(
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
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_sideBySide) _buildSideBySide(l10n) else _buildSliderView(l10n),
      ],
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
                fit: BoxFit.contain,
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
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.radiographSurface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;
                  return Directionality(
                    // Keep physical left/right drag coordinates deterministic regardless of locale
                    textDirection: TextDirection.ltr,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: (details) {
                        setState(() {
                          _position = (details.localPosition.dx / width).clamp(0.05, 0.95);
                        });
                      },
                      onTapDown: (details) {
                        setState(() {
                          _position = (details.localPosition.dx / width).clamp(0.05, 0.95);
                        });
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SmartMediaImage(
                            pathOrUrl: widget.afterPath,
                            memoryBytes: widget.afterBytes,
                            fit: BoxFit.contain,
                            semanticLabel: widget.afterAlt,
                            backgroundColor: AppColors.radiographSurface,
                          ),
                          ClipRect(
                            clipper: _HorizontalClipper(_position),
                            child: SmartMediaImage(
                              pathOrUrl: widget.beforePath,
                              memoryBytes: widget.beforeBytes,
                              fit: BoxFit.contain,
                              semanticLabel: widget.beforeAlt,
                              backgroundColor: AppColors.radiographSurface,
                            ),
                          ),
                          Positioned(
                            left: width * _position - 1.5,
                            top: 0,
                            bottom: 0,
                            child: Container(width: 3, color: Colors.white),
                          ),
                          Positioned(
                            left: width * _position - 22,
                            top: height / 2 - 22,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.navy,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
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
                          Positioned(
                            top: 12,
                            left: 12,
                            child: _badge(l10n.t('before_label')),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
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
        // Keyboard & screen-reader accessible slider control
        Semantics(
          label: l10n.t('before_after_comparison'),
          child: Slider(
            value: _position,
            min: 0.05,
            max: 0.95,
            activeColor: AppColors.navy,
            onChanged: (v) => setState(() => _position = v),
          ),
        ),
      ],
    );
  }

  Widget _badge(String text, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPrimary
            ? AppColors.navy.withValues(alpha: 0.92)
            : Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(6),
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
