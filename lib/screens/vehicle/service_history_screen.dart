import 'service_documents_screen.dart';
import 'package:flutter/material.dart';

import '../../models/service_record.dart';
import '../../models/vehicle.dart';
import '../../repository/service_repository.dart';
import '../../repository/vehicle_repository.dart';
import '../../repository/currency_repository.dart';
import '../../repository/exchange_rate_repository.dart';
import '../../constants/app_colors.dart';
import 'add_service_screen.dart';

class ServiceHistoryScreen extends StatelessWidget {
  final Vehicle vehicle;

  const ServiceHistoryScreen({super.key, required this.vehicle});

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

  String serviceCost(ServiceRecord service) {
    if (!['EUR', 'USD', 'GBP'].contains(service.currency)) {
      return '${service.cost.toStringAsFixed(2)} (Unknown currency)';
    }

    return formatCost(service.cost);
  }

  Future<void> deleteService(
    BuildContext context,
    ServiceRecord service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service Record'),
        content: Text('Delete "${service.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ServiceRepository.deleteService(vehicle.id, service.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Service record deleted')));
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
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
        final services = ServiceRepository.getForVehicle(vehicle.id);

        final total = ServiceRepository.totalCostForVehicle(vehicle.id);

        final hasUnknownCurrency = services.any(
          (service) => !['EUR', 'USD', 'GBP'].contains(service.currency),
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('Service History')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            icon: const Icon(Icons.add),
            label: const Text('Add Service'),
            onPressed: () {
              final currentVehicle = VehicleRepository.getVehicleById(
                vehicle.id,
              );

              if (currentVehicle == null) return;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddServiceScreen(vehicle: currentVehicle),
                ),
              );
            },
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            children: [
              Text(
                vehicle.fullName,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.amber),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Maintenance Cost',
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      formatCost(total),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text('${services.length} Service Records'),

                    if (hasUnknownCurrency)
                      const Text(
                        'Records with unknown currency are excluded from the total.',
                        style: TextStyle(color: Colors.orange),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Service Records',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              if (services.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.build_circle_outlined,
                        size: 60,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text('No service records yet'),
                    ],
                  ),
                ),

              ...services.map(
                (service) => Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.build, color: Colors.amber),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                service.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => deleteService(context, service),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Date: ${service.date.day}/${service.date.month}/${service.date.year}',
                        ),

                        Text('Mileage: ${service.mileage} km'),

                        if (service.workshop.isNotEmpty)
                          Text('Workshop: ${service.workshop}'),

                        if (service.notes.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(service.notes),
                        ],

                        const SizedBox(height: 16),

                        Text(
                          serviceCost(service),
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Divider(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.folder_open,
                              color: Colors.amber,
                            ),
                            label: const Text(
                              "Invoices & Documents",
                              style: TextStyle(color: Colors.amber),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ServiceDocumentsScreen(
                                    vehicleId: vehicle.id,
                                    serviceId: service.id,
                                    serviceTitle: service.title,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (service.originalCost != null)
                          Text(
                            'Original payment: ${service.originalCost!.toStringAsFixed(2)} ${service.currency}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
