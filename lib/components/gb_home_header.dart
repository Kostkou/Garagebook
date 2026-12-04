import 'package:flutter/material.dart';

import '../brand/gb_colors.dart';
import '../brand/gb_typography.dart';

class GBHomeHeader extends StatelessWidget {
  const GBHomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),

        // Temporary silhouette
        Icon(
          Icons.directions_car_filled_rounded,
          color: GBColors.champagneGold,
          size: 42,
        ),

        const SizedBox(height: 12),

        Text("GARAGEBOOK", style: GBTypography.logo),

        const SizedBox(height: 6),

        Text("AUTOMOTIVE HERITAGE", style: GBTypography.heritage),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(child: Container(height: 1, color: GBColors.divider)),
            const SizedBox(width: 14),
            Text(
              "YOUR COLLECTION",
              style: GBTypography.caption.copyWith(letterSpacing: 2),
            ),
            const SizedBox(width: 14),
            Expanded(child: Container(height: 1, color: GBColors.divider)),
          ],
        ),
      ],
    );
  }
}
