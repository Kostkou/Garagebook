import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/vehicle.dart';

class VehicleStatsGrid extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleStatsGrid({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.6,
      children: [
        _StatCard("Year", vehicle.year.toString()),
        _StatCard("Engine", vehicle.engine),
        _StatCard("Power", "${vehicle.horsepower} HP"),
        _StatCard("Mileage", "${vehicle.mileage} km"),
        _StatCard("Colour", vehicle.colour),
        _StatCard("Originality", "${vehicle.originality}%"),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
