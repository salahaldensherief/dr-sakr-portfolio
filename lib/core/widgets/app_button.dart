import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outlined, danger, text }

/// Single standardized button component enforcing >= 48dp touch targets,
/// accessible focus states, and consistent visual hierarchy across public and admin UI.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(_foregroundColor),
            ),
          )
        else if (icon != null)
          Icon(icon, size: 18),
        if (isLoading || icon != null) const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
      ],
    );

    final baseStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : 64, AppSpacing.minTouchTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 12),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
    );

    switch (variant) {
      case AppButtonVariant.primary:
        return FilledButton(
          onPressed: effectiveOnPressed,
          style: baseStyle.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return AppColors.navy.withValues(alpha: 0.45);
              }
              return AppColors.navy;
            }),
            foregroundColor: const WidgetStatePropertyAll(Colors.white),
          ),
          child: content,
        );
      case AppButtonVariant.secondary:
        return FilledButton(
          onPressed: effectiveOnPressed,
          style: baseStyle.copyWith(
            backgroundColor: const WidgetStatePropertyAll(AppColors.sandSoft),
            foregroundColor: const WidgetStatePropertyAll(AppColors.navy),
            side: const WidgetStatePropertyAll(BorderSide(color: AppColors.sand)),
          ),
          child: content,
        );
      case AppButtonVariant.outlined:
        return OutlinedButton(
          onPressed: effectiveOnPressed,
          style: baseStyle.copyWith(
            foregroundColor: const WidgetStatePropertyAll(AppColors.navy),
            side: const WidgetStatePropertyAll(BorderSide(color: AppColors.borderStrong)),
          ),
          child: content,
        );
      case AppButtonVariant.danger:
        return FilledButton(
          onPressed: effectiveOnPressed,
          style: baseStyle.copyWith(
            backgroundColor: const WidgetStatePropertyAll(AppColors.danger),
            foregroundColor: const WidgetStatePropertyAll(Colors.white),
          ),
          child: content,
        );
      case AppButtonVariant.text:
        return TextButton(
          onPressed: effectiveOnPressed,
          style: baseStyle.copyWith(
            foregroundColor: const WidgetStatePropertyAll(AppColors.navy),
          ),
          child: content,
        );
    }
  }

  Color get _foregroundColor {
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return Colors.white;
      case AppButtonVariant.secondary:
      case AppButtonVariant.outlined:
      case AppButtonVariant.text:
        return AppColors.navy;
    }
  }
}
