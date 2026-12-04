import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/vehicle.dart';

class FeaturedVehicleCard extends StatelessWidget {
  final Vehicle vehicle;

  const FeaturedVehicleCard({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.card, const Color(0xFF20242D)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Icon(
                vehicle.favourite ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 28,
              ),
            ),

            const Spacer(),

            Text(
              vehicle.fullName,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              "${vehicle.year} • ${vehicle.engine}",
              style: const TextStyle(color: Colors.white70, fontSize: 17),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    "Market Value",
                    "£${vehicle.marketValue.toStringAsFixed(0)}",
                  ),
                ),
                Expanded(child: _InfoTile("Mileage", "${vehicle.mileage} km")),
              ],
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.arrow_forward),
              label: const Text("View Vehicle"),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String title;
  final String value;

  const _InfoTile(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
