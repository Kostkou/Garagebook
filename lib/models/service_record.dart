class ServiceRecord {
  final String id;
  final String title;
  final DateTime date;
  final int mileage;
  final double cost;
  final String workshop;
  final String notes;

  final String currency;
  final double? originalCost;
  final double? exchangeRate;

  const ServiceRecord({
    required this.id,
    required this.title,
    required this.date,
    required this.mileage,
    required this.cost,
    required this.workshop,
    required this.notes,
    this.currency = 'UNKNOWN',
    this.originalCost,
    this.exchangeRate,
  });

  factory ServiceRecord.fromMap(Map<String, dynamic> data) {
    return ServiceRecord(
      id: data['id'] as String? ?? '',
      title: data['title'] as String? ?? '',
      date: DateTime.parse(data['date'] as String),
      mileage: (data['mileage'] as num?)?.toInt() ?? 0,
      cost: (data['cost'] as num?)?.toDouble() ?? 0,
      workshop: data['workshop'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      currency: data['currency'] as String? ?? 'UNKNOWN',
      originalCost: (data['originalCost'] as num?)?.toDouble(),
      exchangeRate: (data['exchangeRate'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'mileage': mileage,
      'cost': cost,
      'workshop': workshop,
      'notes': notes,
      'currency': currency,
      'originalCost': originalCost,
      'exchangeRate': exchangeRate,
    };
  }
}
