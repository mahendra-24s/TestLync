class MedicalTest {
  final String id;
  final String name;
  final String description;
  final double price;
  final bool homeCollection;
  final int reportHours;

  MedicalTest({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.homeCollection,
    required this.reportHours,
  });

  factory MedicalTest.fromJson(Map<String, dynamic> json) {
    return MedicalTest(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      homeCollection: json['home_collection'] ?? false,
      reportHours: json['report_delivery_hours'] ?? 24,
    );
  }
}
