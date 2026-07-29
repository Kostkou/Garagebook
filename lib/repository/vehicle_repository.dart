import '../models/vehicle.dart';

class VehicleRepository {
  static final List<Vehicle> _vehicles = [
    Vehicle(
      id: '1',
      brand: 'Mini',
      model: 'Cooper Sportpack',
      year: 1992,
      engine: '1275cc',
      horsepower: 78,
      colour: 'British Racing Green',
      plate: 'MIN-1992',
      vin: 'SAXXL2S102048001',
      mileage: 134220,
      imageUrl: '',
    ),
    Vehicle(
      id: '2',
      brand: 'Porsche',
      model: '911 Carrera',
      year: 1988,
      engine: '3.2L Flat-6',
      horsepower: 231,
      colour: 'Guards Red',
      plate: 'POR-911',
      vin: 'WP0ZZZ91ZJS100001',
      mileage: 98400,
      imageUrl: '',
    ),
    Vehicle(
      id: '3',
      brand: 'Jaguar',
      model: 'E-Type',
      year: 1968,
      engine: '4.2L',
      horsepower: 265,
      colour: 'British Racing Green',
      plate: 'JAG-1968',
      vin: '1E1968XYZ123456',
      mileage: 76500,
      imageUrl: '',
    ),
  ];

  static List<Vehicle> get vehicles => _vehicles;

  static void addVehicle(Vehicle vehicle) {
    _vehicles.add(vehicle);
  }

  static void deleteVehicle(String id) {
    _vehicles.removeWhere((vehicle) => vehicle.id == id);
  }
}
