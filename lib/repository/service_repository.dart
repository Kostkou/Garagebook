import '../models/service_record.dart';

class ServiceRepository {
  static final Map<String, List<ServiceRecord>> records = {
    '1': [
      ServiceRecord(
        id: 's1',
        title: 'Oil Service',
        date: DateTime(2025, 3, 15),
        mileage: 134220,
        cost: 95,
        workshop: 'Classic Garage',
        notes: 'Oil & filter replaced',
      ),
      ServiceRecord(
        id: 's2',
        title: 'Spark Plugs',
        date: DateTime(2024, 10, 2),
        mileage: 131500,
        cost: 120,
        workshop: 'Mini Specialist',
        notes: 'NGK plugs installed',
      ),
    ],
  };

  static List<ServiceRecord> getForVehicle(String vehicleId) {
    return records[vehicleId] ?? [];
  }

  static void addService(String vehicleId, ServiceRecord record) {
    records.putIfAbsent(vehicleId, () => []);
    records[vehicleId]!.add(record);
  }

  static void deleteService(String vehicleId, String serviceId) {
    records[vehicleId]?.removeWhere((e) => e.id == serviceId);
  }
}
