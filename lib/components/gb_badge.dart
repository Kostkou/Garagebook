import 'package:flutter/material.dart';

import '../brand/gb_colors.dart';
import '../brand/gb_typography.dart';

enum GBBadgeStyle { gold, silver, bronze, dark }

class GBBadge extends StatelessWidget {
  final String text;
  final GBBadgeStyle style;

  const GBBadge({
    super.key,
    required this.text,
    this.style = GBBadgeStyle.gold,
  });

  @override
  Widget build(BuildContext context) {
    Color background;
    Color border;
    Color textColor;

    switch (style) {
      case GBBadgeStyle.gold:
        background = GBColors.champagneGold.withValues(alpha: 0.12);
        border = GBColors.champagneGold;
        textColor = GBColors.champagneGold;
        break;

      case GBBadgeStyle.silver:
        background = Colors.white.withValues(alpha: 0.08);
        border = Colors.white24;
        textColor = Colors.white;
        break;

      case GBBadgeStyle.bronze:
        background = GBColors.bronze.withValues(alpha: 0.15);
        border = GBColors.bronze;
        textColor = GBColors.bronze;
        break;

      case GBBadgeStyle.dark:
        background = GBColors.cardLight;
        border = GBColors.divider;
        textColor = GBColors.ivory;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: border),
      ),
      child: Text(
        text.toUpperCase(),
        style: GBTypography.caption.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
