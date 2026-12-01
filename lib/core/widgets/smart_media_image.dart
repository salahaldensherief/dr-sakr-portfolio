import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Unified image renderer supporting bundled clinical assets, network URLs (Supabase Storage),
/// and in-memory bytes (for instant local uploads in admin preview mode), with graceful error fallback.
class SmartMediaImage extends StatelessWidget {
  final String pathOrUrl;
  final Uint8List? memoryBytes;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final Color backgroundColor;

  const SmartMediaImage({
    super.key,
    required this.pathOrUrl,
    this.memoryBytes,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
    this.backgroundColor = AppColors.surfaceSubtle,
  });

  @override
  Widget build(BuildContext context) {
    if (memoryBytes != null && memoryBytes!.isNotEmpty) {
      return Image.memory(
        memoryBytes!,
        fit: fit,
        width: width,
        height: height,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Image.network(
        pathOrUrl,
        fit: fit,
        width: width,
        height: height,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        semanticLabel: semanticLabel,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            color: backgroundColor,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    if (pathOrUrl.isEmpty) return _fallback();

    return Image.asset(
      pathOrUrl,
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: backgroundColor,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textMuted,
        size: 32,
      ),
    );
  }
}
