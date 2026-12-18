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
  final List<String> gallery;

  /// Local image path
  final String imagePath;

  /// Estimated market value
  final double marketValue;

  /// Originality score (0-100)
  final int originality;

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
    this.imagePath = '',
    this.marketValue = 0,
    this.originality = 100,
    this.favourite = false,
    this.gallery = const [],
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
      imagePath: data['imagePath'] ?? '',
      marketValue: (data['marketValue'] ?? 0).toDouble(),
      originality: data['originality'] ?? 100,
      favourite: data['favourite'] ?? false,
      gallery: List<String>.from(data['gallery'] ?? []),
      serviceHistory: (data['serviceHistory'] as List? ?? [])
          .map(
            (item) =>
                ServiceRecord.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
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
      'imagePath': imagePath,
      'marketValue': marketValue,
      'originality': originality,
      'favourite': favourite,
      'gallery': gallery,
      'serviceHistory': serviceHistory.map((record) => record.toMap()).toList(),
    };
  }

  Vehicle copyWith({
    String? brand,
    String? model,
    int? year,
    String? engine,
    int? horsepower,
    String? colour,
    String? plate,
    String? vin,
    int? mileage,
    String? imagePath,
    double? marketValue,
    int? originality,
    bool? favourite,
    List<String>? gallery,
    List<ServiceRecord>? serviceHistory,
  }) {
    return Vehicle(
      id: id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      engine: engine ?? this.engine,
      horsepower: horsepower ?? this.horsepower,
      colour: colour ?? this.colour,
      plate: plate ?? this.plate,
      vin: vin ?? this.vin,
      mileage: mileage ?? this.mileage,
      imagePath: imagePath ?? this.imagePath,
      marketValue: marketValue ?? this.marketValue,
      originality: originality ?? this.originality,
      favourite: favourite ?? this.favourite,
      gallery: gallery ?? this.gallery,
      serviceHistory: serviceHistory ?? this.serviceHistory,
    );
  }
}
