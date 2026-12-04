import 'package:flutter/material.dart';

import '../brand/gb_colors.dart';
import '../brand/gb_typography.dart';

class GBButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const GBButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: icon != null
            ? Icon(icon, color: GBColors.background)
            : const SizedBox.shrink(),
        label: Text(
          text,
          style: GBTypography.button.copyWith(color: GBColors.background),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: GBColors.champagneGold,
          foregroundColor: GBColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
