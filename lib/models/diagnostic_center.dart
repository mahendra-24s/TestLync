class DiagnosticCenter {
  final String id;
  final String name;
  final String city;
  final String address;
  final double rating;
  final bool homeCollection;
  final bool isVerified;

  DiagnosticCenter({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.rating,
    required this.homeCollection,
    required this.isVerified,
  });

  factory DiagnosticCenter.fromJson(Map<String, dynamic> json) {
    return DiagnosticCenter(
      id: json['id'],
      name: json['name'],
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      homeCollection: json['home_collection'] ?? false,
      isVerified: json['is_verified'] ?? false,
    );
  }
}
