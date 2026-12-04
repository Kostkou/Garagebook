import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/vehicle.dart';
import '../../repository/vehicle_repository.dart';
import 'edit_vehicle_screen.dart';
import 'service_history_screen.dart';
import '../../widgets/vehicle/vehicle_header.dart';
import '../../widgets/vehicle/vehicle_info_card.dart';
import '../../widgets/vehicle/vehicle_stats_grid.dart';
import '../../widgets/vehicle/vehicle_actions.dart';
import '../gallery_screen.dart';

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
          VehicleHeader(vehicle: vehicle),
          const SizedBox(height: 24),

          VehicleStatsGrid(vehicle: vehicle),
          const SizedBox(height: 24),

          const VehicleActions(),
          const SizedBox(height: 24),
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
          const SizedBox(height: 16),

          const SizedBox(height: 16),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: const Text("Gallery"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GalleryScreen(vehicle: vehicle),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          VehicleInfoCard(title: "Year", value: vehicle.year.toString()),

          VehicleInfoCard(title: "Engine", value: vehicle.engine),

          VehicleInfoCard(
            title: "Horsepower",
            value: "${vehicle.horsepower} HP",
          ),

          VehicleInfoCard(title: "Colour", value: vehicle.colour),

          VehicleInfoCard(title: "Plate", value: vehicle.plate),

          VehicleInfoCard(title: "VIN", value: vehicle.vin),

          VehicleInfoCard(title: "Mileage", value: "${vehicle.mileage} km"),
        ],
      ),
    );
  }
}
