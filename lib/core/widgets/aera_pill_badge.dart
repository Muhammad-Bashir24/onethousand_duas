import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Flat pill badge with 1px structural border used for categories and status chips.
class AeraPillBadge extends StatelessWidget {
  const AeraPillBadge({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.emeraldMint,
    this.borderColor = AppColors.deepInk,
    this.textColor = AppColors.deepInk,
    this.dotColor,
    this.trailingIcon,
    this.onTap,
    this.mono = false,
  });

  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final Color? dotColor;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.deepInk, width: 1),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: mono
                ? AppTypography.monoXs(color: textColor, fontWeight: FontWeight.w600)
                : AppTypography.labelMd(color: textColor),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 4),
            Icon(trailingIcon, size: 16, color: textColor),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}
