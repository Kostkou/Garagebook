import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class VehicleInfoCard extends StatelessWidget {
  final String title;
  final String value;

  const VehicleInfoCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
