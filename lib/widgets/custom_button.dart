import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Primary buttons in two styles:
/// - [CustomButton]: the pill of the log in screen
/// - [CustomButton.classic]: the rounded one of sign up and reset
enum _ButtonKind { pill, classic }

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.height = 56,
    this.isEnabled = true,
  }) : _kind = _ButtonKind.pill,
       radius = null,
       elevation = null,
       fontSize = null;

  /// The sign up style; the optional values tune its shape.
  const CustomButton.classic({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.height = 54,
    this.isEnabled = true,
    this.radius = 13,
    this.elevation = 4,
    this.fontSize = 16,
  }) : _kind = _ButtonKind.classic;

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final double height;
  final bool isEnabled;
  final _ButtonKind _kind;

  // Used by the classic style only.
  final double? radius;
  final double? elevation;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final isPill = _kind == _ButtonKind.pill;
    final color = isPill ? AppColors.primary : AppColors.formAccent;

    final effectiveRadius = isPill ? height / 2 : (radius ?? 13);
    final effectiveFontSize = isPill ? 17.0 : (fontSize ?? 16);
    final effectiveElevation = !isEnabled
        ? 0.0
        : (isPill ? 5.0 : (elevation ?? 4));

    // [height] is the MINIMUM: a long label or a big system font grows the
    // button (the text wraps) instead of overflowing.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            elevation: effectiveElevation,
            shadowColor: (isPill ? AppColors.primaryDark : AppColors.formAccent)
                .withValues(alpha: isPill ? 0.25 : 0.20),
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primaryLight,
            disabledForegroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(effectiveRadius),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: effectiveFontSize,
                    fontWeight: isPill ? FontWeight.w600 : FontWeight.w700,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
