import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';

enum ViewportSize { compact, medium, large, wide }

class ResponsiveLayout {
  ResponsiveLayout._();

  static ViewportSize sizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < AppSpacing.compactMax) return ViewportSize.compact;
    if (width < AppSpacing.mediumMax) return ViewportSize.medium;
    if (width < AppSpacing.largeMax) return ViewportSize.large;
    return ViewportSize.wide;
  }

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppSpacing.compactMax;

  static bool isMedium(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= AppSpacing.compactMax && w < AppSpacing.mediumMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppSpacing.mediumMax;

  static double horizontalPadding(BuildContext context) {
    switch (sizeOf(context)) {
      case ViewportSize.compact:
        return AppSpacing.md;
      case ViewportSize.medium:
        return AppSpacing.lg;
      case ViewportSize.large:
      case ViewportSize.wide:
        return AppSpacing.xl;
    }
  }
}

/// Centers content inside a bounded max width so ultrawide monitors (1920-2560px)
/// never stretch cards or text lines to unreadable widths.
class ContentContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ContentContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final horizontal = ResponsiveLayout.horizontalPadding(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsetsDirectional.symmetric(horizontal: horizontal),
          child: child,
        ),
      ),
    );
  }
}
