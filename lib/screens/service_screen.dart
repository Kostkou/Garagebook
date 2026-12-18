import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../models/service_record.dart';
import '../repository/vehicle_repository.dart';
import '../repository/service_repository.dart';
import '../repository/currency_repository.dart';
import '../repository/exchange_rate_repository.dart';
import 'vehicle/add_service_screen.dart';
import 'vehicle/service_history_screen.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  String? selectedVehicleId;

  String formatCost(double euroAmount) {
    final selected = CurrencyRepository.currentCurrency;

    final currency = ExchangeRateRepository.getRate(selected) != null
        ? selected
        : 'EUR';

    final amount =
        ExchangeRateRepository.fromEuro(euroAmount, currency) ?? euroAmount;

    final symbol = switch (currency) {
      'USD' => '\$',
      'GBP' => '\u00A3',
      _ => '\u20AC',
    };

    final formatted = amount
        .toStringAsFixed(2)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

    return '$symbol$formatted';
  }

  bool knownCurrency(ServiceRecord service) {
    return ['EUR', 'USD', 'GBP'].contains(service.currency);
  }

  Future<void> addService() async {
    final vehicles = VehicleRepository.vehicles;

    if (vehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a vehicle first')),
      );
      return;
    }

    Vehicle? vehicle;

    if (selectedVehicleId != null) {
      vehicle = VehicleRepository.getVehicleById(selectedVehicleId!);
    }

    if (vehicle == null && vehicles.length == 1) {
      vehicle = vehicles.first;
    }

    vehicle ??= await showModalBottomSheet<Vehicle>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Select Vehicle',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...vehicles.map(
              (v) => ListTile(
                leading: const Icon(Icons.directions_car, color: Colors.amber),
                title: Text(v.fullName),
                subtitle: Text(v.year.toString()),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(context, v),
              ),
            ),
          ],
        ),
      ),
    );

    if (!mounted || vehicle == null) return;

    final chosenVehicle = vehicle;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddServiceScreen(vehicle: chosenVehicle),
      ),
    );
  }

  Widget summaryCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF202020),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.amber, size: 28),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        VehicleRepository.changes,
        CurrencyRepository.currency,
        ExchangeRateRepository.changes,
      ]),
      builder: (context, child) {
        final vehicles = VehicleRepository.vehicles;

        final activeId = vehicles.any((v) => v.id == selectedVehicleId)
            ? selectedVehicleId
            : null;

        final filteredVehicles = vehicles
            .where((v) => activeId == null || v.id == activeId)
            .toList();

        final records = <({Vehicle vehicle, ServiceRecord service})>[];

        for (final vehicle in filteredVehicles) {
          for (final service in vehicle.serviceHistory) {
            records.add((vehicle: vehicle, service: service));
          }
        }

        records.sort((a, b) => b.service.date.compareTo(a.service.date));

        final totalCost = records
            .where((r) => knownCurrency(r.service))
            .fold<double>(0, (sum, r) => sum + r.service.cost);

        final servicedVehicles = filteredVehicles
            .where((v) => v.serviceHistory.isNotEmpty)
            .length;

        final hasUnknownCurrency = records.any(
          (r) => !knownCurrency(r.service),
        );

        final expenseVehicles = [...filteredVehicles];

        expenseVehicles.sort(
          (a, b) => ServiceRepository.totalCostForVehicle(
            b.id,
          ).compareTo(ServiceRepository.totalCostForVehicle(a.id)),
        );

        final maxCost = expenseVehicles.isEmpty
            ? 0.0
            : ServiceRepository.totalCostForVehicle(expenseVehicles.first.id);

        return Scaffold(
          backgroundColor: const Color(0xFF111111),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            onPressed: addService,
            icon: const Icon(Icons.add),
            label: const Text('Add Service'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              children: [
                const Text(
                  'Service & Maintenance',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Manage your collection',
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF202020),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.amber),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Maintenance Expenses',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatCost(totalCost),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        activeId == null
                            ? 'Across all vehicles'
                            : 'Selected vehicle',
                      ),
                      if (hasUnknownCurrency)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            'Unknown currency records excluded.',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: summaryCard(
                        'Service Records',
                        records.length.toString(),
                        Icons.build,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: summaryCard(
                        'Vehicles Serviced',
                        servicedVehicles.toString(),
                        Icons.directions_car,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF202020),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: activeId ?? '',
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('All Vehicles'),
                        ),
                        ...vehicles.map(
                          (v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(
                              v.fullName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedVehicleId = value == '' ? null : value;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Expenses by Vehicle',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                if (expenseVehicles.isEmpty) const Text('No vehicles yet'),

                ...expenseVehicles.map((vehicle) {
                  final cost = ServiceRepository.totalCostForVehicle(
                    vehicle.id,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(vehicle.fullName)),
                            Text(
                              formatCost(cost),
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: maxCost > 0
                              ? (cost / maxCost).clamp(0.0, 1.0).toDouble()
                              : 0,
                          minHeight: 8,
                          backgroundColor: Colors.white12,
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 12),

                const Text(
                  'Recent Services',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                if (records.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(child: Text('No service records yet')),
                  ),

                ...records.map((record) {
                  final service = record.service;
                  final vehicle = record.vehicle;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.build_circle,
                        color: Colors.amber,
                        size: 36,
                      ),
                      title: Text(service.title),
                      subtitle: Text(
                        '${vehicle.fullName}\n'
                        '${service.date.day}/${service.date.month}/${service.date.year}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        knownCurrency(service)
                            ? formatCost(service.cost)
                            : 'Unknown',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ServiceHistoryScreen(vehicle: vehicle),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
