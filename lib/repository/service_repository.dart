import '../models/service_record.dart';
import 'vehicle_repository.dart';

class ServiceRepository {
  static List<ServiceRecord> getForVehicle(String vehicleId) {
    final vehicle = VehicleRepository.getVehicleById(vehicleId);

    final services = List<ServiceRecord>.from(vehicle?.serviceHistory ?? []);

    services.sort((a, b) => b.date.compareTo(a.date));

    return services;
  }

  static Future<void> addService(String vehicleId, ServiceRecord record) async {
    final vehicle = VehicleRepository.getVehicleById(vehicleId);

    if (vehicle == null) {
      throw StateError('Vehicle not found');
    }

    if (vehicle.serviceHistory.any((s) => s.id == record.id)) {
      throw StateError('Service record already exists');
    }

    final services = [...vehicle.serviceHistory, record];

    await VehicleRepository.updateVehicle(
      vehicle.copyWith(serviceHistory: services),
    );
  }

  static Future<void> updateService(
    String vehicleId,
    ServiceRecord record,
  ) async {
    final vehicle = VehicleRepository.getVehicleById(vehicleId);

    if (vehicle == null) {
      throw StateError('Vehicle not found');
    }

    if (!vehicle.serviceHistory.any((s) => s.id == record.id)) {
      throw StateError('Service record not found');
    }

    final services = vehicle.serviceHistory.map((service) {
      return service.id == record.id ? record : service;
    }).toList();

    await VehicleRepository.updateVehicle(
      vehicle.copyWith(serviceHistory: services),
    );
  }

  static Future<void> deleteService(String vehicleId, String serviceId) async {
    final vehicle = VehicleRepository.getVehicleById(vehicleId);

    if (vehicle == null) {
      throw StateError('Vehicle not found');
    }

    final services = vehicle.serviceHistory
        .where((service) => service.id != serviceId)
        .toList();

    await VehicleRepository.updateVehicle(
      vehicle.copyWith(serviceHistory: services),
    );
  }

  static int get totalRecords {
    return VehicleRepository.vehicles.fold<int>(
      0,
      (sum, vehicle) => sum + vehicle.serviceHistory.length,
    );
  }

  static double get totalCost {
    return VehicleRepository.vehicles.fold<double>(
      0,
      (sum, vehicle) => sum + totalCostForVehicle(vehicle.id),
    );
  }

  static double totalCostForVehicle(String vehicleId) {
    return getForVehicle(vehicleId)
        .where((service) => ['EUR', 'USD', 'GBP'].contains(service.currency))
        .fold<double>(0, (sum, service) => sum + service.cost);
  }
}
