import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class QuickStats extends StatelessWidget {
  final int vehicles;
  final double value;

  const QuickStats({super.key, required this.vehicles, required this.value});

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
        _StatCard(
          icon: Icons.directions_car,
          title: "Vehicles",
          value: vehicles.toString(),
        ),
        _StatCard(
          icon: Icons.attach_money,
          title: "Collection",
          value: "£${value.toStringAsFixed(0)}",
        ),
        const _StatCard(icon: Icons.build, title: "Services", value: "18"),
        const _StatCard(
          icon: Icons.description,
          title: "Documents",
          value: "32",
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
