import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/vehicle.dart';
import '../repository/vehicle_repository.dart';
import '../repository/currency_repository.dart';
import '../repository/exchange_rate_repository.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/vehicle_card.dart';

import 'vehicle/add_vehicle/add_vehicle_screen.dart';
import 'vehicle/vehicle_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Vehicle> get vehicles => VehicleRepository.vehicles;
  @override
  void initState() {
    super.initState();
    VehicleRepository.changes.addListener(_refreshVehicles);
    CurrencyRepository.currency.addListener(_refreshVehicles);
    ExchangeRateRepository.changes.addListener(_refreshVehicles);
  }

  void _refreshVehicles() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    VehicleRepository.changes.removeListener(_refreshVehicles);
    CurrencyRepository.currency.removeListener(_refreshVehicles);
    ExchangeRateRepository.changes.removeListener(_refreshVehicles);
    super.dispose();
  }

  Vehicle? get featuredVehicle {
    if (vehicles.isEmpty) return null;

    return vehicles.firstWhere(
      (v) => v.favourite,
      orElse: () => vehicles.first,
    );
  }

  double get collectionValue {
    return vehicles.fold(0, (sum, vehicle) => sum + vehicle.marketValue);
  }

  String get displayCurrency {
    final selected = CurrencyRepository.currentCurrency;

    return ExchangeRateRepository.getRate(selected) != null ? selected : 'EUR';
  }

  double get convertedCollectionValue {
    return ExchangeRateRepository.fromEuro(collectionValue, displayCurrency) ??
        collectionValue;
  }

  String get currencySymbol {
    switch (displayCurrency) {
      case 'USD':
        return '\$';
      case 'GBP':
        return '\u00A3';
      default:
        return '\u20AC';
    }
  }

  String get formattedCollectionValue {
    final amount = convertedCollectionValue
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

    return '$currencySymbol$amount';
  }

  String get compactCollectionValue {
    if (convertedCollectionValue >= 1000000) {
      return '$currencySymbol${(convertedCollectionValue / 1000000).toStringAsFixed(1)}M';
    }

    if (convertedCollectionValue >= 1000) {
      return '$currencySymbol${(convertedCollectionValue / 1000).toStringAsFixed(1)}K';
    }

    return formattedCollectionValue;
  }

  int get totalServices {
    return vehicles.fold<int>(
      0,
      (sum, vehicle) => sum + vehicle.serviceHistory.length,
    );
  }

  void _deleteVehicle(Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Vehicle"),
        content: Text("Are you sure you want to delete\n${vehicle.fullName} ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(context);

              try {
                await VehicleRepository.deleteVehicle(vehicle.id);

                if (!mounted) return;

                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vehicle deleted successfully')),
                );
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting vehicle: $e')),
                );
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Add Vehicle"),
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
              "Welcome Back",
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
              height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2C2C2C), Color(0xFF111111)],
                ),
              ),
              child: Stack(
                children: [
                  if (featuredVehicle != null &&
                      featuredVehicle!.imagePath.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.file(
                        File(featuredVehicle!.imagePath),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.workspace_premium, color: Colors.amber),
                            SizedBox(width: 8),
                            Text(
                              "GARAGEBOOK",
                              style: TextStyle(
                                color: Colors.white70,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        if (featuredVehicle != null)
                          Text(
                            featuredVehicle!.fullName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                        const SizedBox(height: 6),

                        Text(
                          "${vehicles.length} Vehicles",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          "Collection Value",
                          style: TextStyle(color: Colors.grey.shade300),
                        ),

                        Text(
                          formattedCollectionValue,
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                DashboardCard(
                  icon: Icons.directions_car,
                  title: "Vehicles",
                  value: vehicles.length.toString(),
                  color: AppColors.primary,
                ),

                DashboardCard(
                  icon: Icons.attach_money,
                  title: "Value",
                  value: compactCollectionValue,
                  color: Colors.green,
                ),

                DashboardCard(
                  icon: Icons.star,
                  title: "Favorites",
                  value: vehicles.where((v) => v.favourite).length.toString(),
                  color: Colors.amber,
                ),

                DashboardCard(
                  icon: Icons.build,
                  title: "Services",
                  value: totalServices.toString(),
                  color: Colors.lightBlue,
                ),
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
              (vehicle) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: VehicleCard(
                  vehicle: vehicle,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VehicleDetailsScreen(vehicle: vehicle),
                      ),
                    ).then((_) {
                      setState(() {});
                    });
                  },
                  onLongPress: () => _deleteVehicle(vehicle),
                ),
              ),
            ),

            if (vehicles.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 60),
                alignment: Alignment.center,
                child: Column(
                  children: const [
                    Icon(Icons.directions_car, size: 60, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      "No vehicles yet",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Tap the + button to add your first vehicle.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
