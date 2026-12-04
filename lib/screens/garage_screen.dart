import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../repository/vehicle_repository.dart';
import 'vehicle/vehicle_details_screen.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Vehicle> vehicles = VehicleRepository.vehicles;

    return Scaffold(
      appBar: AppBar(title: const Text("My Garage")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: const Icon(Icons.directions_car, size: 40),
              title: Text(vehicle.fullName),
              subtitle: Text("${vehicle.year} • ${vehicle.engine}"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VehicleDetailsScreen(vehicle: vehicle),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
