import 'package:flutter/material.dart';

import '../../models/service_record.dart';
import '../../models/vehicle.dart';
import '../../repository/service_repository.dart';
import '../../constants/app_colors.dart';

class ServiceHistoryScreen extends StatelessWidget {
  final Vehicle vehicle;

  const ServiceHistoryScreen({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final List<ServiceRecord> services = ServiceRepository.getForVehicle(
      vehicle.id,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Service History")),
      backgroundColor: AppColors.background,

      body: services.isEmpty
          ? const Center(
              child: Text(
                "No service records yet",
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.build, color: Colors.white),
                    ),
                    title: Text(service.title),
                    subtitle: Text(
                      "${service.mileage} km\n${service.workshop}",
                    ),
                    trailing: Text(
                      "£${service.cost.toStringAsFixed(0)}",
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
