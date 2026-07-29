import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/vehicle.dart';
import '../repository/vehicle_repository.dart';
import 'vehicle/add_vehicle/add_vehicle_screen.dart';
import 'vehicle/vehicle_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Vehicle> get vehicles => VehicleRepository.vehicles;

  void _deleteVehicle(Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Vehicle"),
        content: Text("Delete ${vehicle.fullName}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              VehicleRepository.deleteVehicle(vehicle.id);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddVehicleScreen()),
          );

          setState(() {});
        },
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              "Welcome Back 👋",
              style: TextStyle(color: AppColors.textSecondary, fontSize: 18),
            ),

            const SizedBox(height: 6),

            const Text(
              "My Garage",
              style: TextStyle(
                color: AppColors.text,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2A2A2A), Color(0xFF151515)],
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.directions_car,
                  size: 110,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                _statCard("Vehicles", vehicles.length.toString(), Icons.garage),
                const SizedBox(width: 12),
                _statCard(
                  "Favorites",
                  vehicles.where((v) => v.favourite).length.toString(),
                  Icons.star,
                ),
                const SizedBox(width: 12),
                _statCard("Services", "18", Icons.build),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "My Collection",
              style: TextStyle(
                color: AppColors.text,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...vehicles.map(
              (vehicle) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withOpacity(.15),
                    child: const Icon(
                      Icons.directions_car,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    vehicle.fullName,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    "${vehicle.year} • ${vehicle.engine}",
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VehicleDetailsScreen(vehicle: vehicle),
                      ),
                    );
                  },
                  onLongPress: () => _deleteVehicle(vehicle),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
