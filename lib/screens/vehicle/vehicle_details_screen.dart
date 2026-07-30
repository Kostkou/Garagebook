import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/vehicle.dart';
import '../../repository/vehicle_repository.dart';
import 'edit_vehicle_screen.dart';
import 'service_history_screen.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailsScreen({super.key, required this.vehicle});

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final vehicle =
        VehicleRepository.getVehicleById(widget.vehicle.id) ?? widget.vehicle;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(vehicle.fullName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditVehicleScreen(vehicle: vehicle),
                ),
              );

              setState(() {});
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Icon(
                Icons.directions_car,
                size: 110,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            vehicle.fullName,
            style: Theme.of(context).textTheme.displayMedium,
          ),

          const SizedBox(height: 8),

          Text(
            "${vehicle.year} • ${vehicle.engine}",
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.build),
              label: const Text("Service History"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceHistoryScreen(vehicle: vehicle),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          _infoCard("Year", vehicle.year.toString()),
          _infoCard("Engine", vehicle.engine),
          _infoCard("Horsepower", "${vehicle.horsepower} HP"),
          _infoCard("Colour", vehicle.colour),
          _infoCard("Plate", vehicle.plate),
          _infoCard("VIN", vehicle.vin),
          _infoCard("Mileage", "${vehicle.mileage} km"),
        ],
      ),
    );
  }

  Widget _infoCard(String title, String value) {
    return Card(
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
