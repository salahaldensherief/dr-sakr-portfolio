import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BeforeAfterSlider extends StatefulWidget {
  final String beforeImage;
  final String afterImage;
  final double height;

  const BeforeAfterSlider({
    super.key,
    required this.beforeImage,
    required this.afterImage,
    this.height = 400,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _clipFactor = 0.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _clipFactor = (details.localPosition.dx / width).clamp(0.0, 1.0);
              });
            },
            child: Stack(
              children: [
                // After Image (Base)
                Positioned.fill(
                  child: Image.asset(
                    widget.afterImage,
                    fit: BoxFit.cover,
                  ),
                ),
                // Before Image (Clipped)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _RectClipper(_clipFactor),
                    child: Image.asset(
                      widget.beforeImage,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Slider Line
                Positioned(
                  left: width * _clipFactor - 2,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    color: AppColors.primary,
                  ),
                ),
                // Slider Handle
                Positioned(
                  left: width * _clipFactor - 20,
                  top: widget.height / 2 - 20,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.unfold_more, color: Colors.white),
                  ),
                ),
                // Badges
                Positioned(
                  top: 16,
                  left: 16,
                  child: _buildBadge('BEFORE'),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: _buildBadge('AFTER', isPrimary: true),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBadge(String text, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primary : Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _RectClipper extends CustomClipper<Rect> {
  final double clipFactor;
  _RectClipper(this.clipFactor);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * clipFactor, size.height);
  }

  @override
  bool shouldReclip(_RectClipper oldClipper) =>
      oldClipper.clipFactor != clipFactor;
}
