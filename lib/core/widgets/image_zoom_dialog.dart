import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'smart_media_image.dart';

class ZoomableImageItem {
  final String pathOrUrl;
  final Uint8List? memoryBytes;
  final String title;
  final String caption;
  final String badge;

  const ZoomableImageItem({
    required this.pathOrUrl,
    this.memoryBytes,
    required this.title,
    this.caption = '',
    this.badge = '',
  });
}

class ImageZoomDialog extends StatefulWidget {
  final List<ZoomableImageItem> items;
  final int initialIndex;

  const ImageZoomDialog({
    super.key,
    required this.items,
    this.initialIndex = 0,
  });

  static Future<void> open(
    BuildContext context, {
    required List<ZoomableImageItem> items,
    int initialIndex = 0,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (_) => ImageZoomDialog(items: items, initialIndex: initialIndex),
    );
  }

  @override
  State<ImageZoomDialog> createState() => _ImageZoomDialogState();
}

class _ImageZoomDialogState extends State<ImageZoomDialog> {
  late int _index;
  final TransformationController _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _setIndex(int next) {
    if (next < 0 || next >= widget.items.length) return;
    _transformController.value = Matrix4.identity();
    setState(() => _index = next);
  }

  void _zoomBy(double factor) {
    final current = _transformController.value.getMaxScaleOnAxis();
    final target = (current * factor).clamp(1.0, 4.0);
    _transformController.value = Matrix4.diagonal3Values(target, target, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.items[_index];

    return Dialog.fullscreen(
      backgroundColor: AppColors.radiographSurface,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  if (item.badge.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.sand.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.sand),
                      ),
                      child: Text(
                        item.badge,
                        style: const TextStyle(
                          color: AppColors.sandLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      '${_index + 1} / ${widget.items.length} — ${item.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.t('zoom_out'),
                    icon: const Icon(Icons.zoom_out, color: Colors.white),
                    onPressed: () => _zoomBy(0.75),
                  ),
                  IconButton(
                    tooltip: l10n.t('zoom_reset'),
                    icon: const Icon(Icons.center_focus_strong, color: Colors.white),
                    onPressed: () => _transformController.value = Matrix4.identity(),
                  ),
                  IconButton(
                    tooltip: l10n.t('zoom_in'),
                    icon: const Icon(Icons.zoom_in, color: Colors.white),
                    onPressed: () => _zoomBy(1.35),
                  ),
                  IconButton(
                    tooltip: l10n.t('close'),
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  InteractiveViewer(
                    transformationController: _transformController,
                    minScale: 1.0,
                    maxScale: 4.5,
                    child: Center(
                      child: SmartMediaImage(
                        pathOrUrl: item.pathOrUrl,
                        memoryBytes: item.memoryBytes,
                        fit: BoxFit.contain,
                        semanticLabel: item.caption.isNotEmpty ? item.caption : item.title,
                        backgroundColor: AppColors.radiographSurface,
                      ),
                    ),
                  ),
                  if (widget.items.length > 1) ...[
                    PositionedDirectional(
                      start: 12,
                      child: IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: _index > 0 ? () => _setIndex(_index - 1) : null,
                        icon: const Icon(Icons.chevron_left, color: Colors.white),
                      ),
                    ),
                    PositionedDirectional(
                      end: 12,
                      child: IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: _index < widget.items.length - 1
                            ? () => _setIndex(_index + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right, color: Colors.white),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.caption.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                color: Colors.black45,
                child: Text(
                  item.caption,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
