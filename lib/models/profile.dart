class UserProfile {
  final String id;
  final String fullName;
  final String phone;
  final String role;
  final String email;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.email,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json, String email) {
    return UserProfile(
      id: json['id'],
      fullName: json['full_name'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'patient',
      email: email,
    );
  }
}
