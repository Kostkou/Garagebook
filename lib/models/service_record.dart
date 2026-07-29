class ServiceRecord {
  final String id;
  final String title;
  final DateTime date;
  final int mileage;
  final double cost;
  final String workshop;
  final String notes;

  const ServiceRecord({
    required this.id,
    required this.title,
    required this.date,
    required this.mileage,
    required this.cost,
    required this.workshop,
    required this.notes,
  });
}
