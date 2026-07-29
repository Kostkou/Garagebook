import 'service_record.dart';

class Vehicle {
  final String id;
  final String brand;
  final String model;
  final int year;
  final String engine;
  final int horsepower;
  final String colour;
  final String plate;
  final String vin;
  final int mileage;
  final String imageUrl;
  final bool favourite;
  final List<ServiceRecord> serviceHistory;
  const Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.engine,
    required this.horsepower,
    required this.colour,
    required this.plate,
    required this.vin,
    required this.mileage,
    required this.imageUrl,
    this.favourite = false,
    this.serviceHistory = const [],
  });

  String get fullName => '$brand $model';

  factory Vehicle.fromMap(String id, Map<String, dynamic> data) {
    return Vehicle(
      id: id,
      brand: data['brand'] ?? '',
      model: data['model'] ?? '',
      year: data['year'] ?? 0,
      engine: data['engine'] ?? '',
      horsepower: data['horsepower'] ?? 0,
      colour: data['colour'] ?? '',
      plate: data['plate'] ?? '',
      vin: data['vin'] ?? '',
      mileage: data['mileage'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      favourite: data['favourite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'brand': brand,
      'model': model,
      'year': year,
      'engine': engine,
      'horsepower': horsepower,
      'colour': colour,
      'plate': plate,
      'vin': vin,
      'mileage': mileage,
      'imageUrl': imageUrl,
      'favourite': favourite,
    };
  }
}
