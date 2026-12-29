class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.marketingConsent = false,
    this.emailVerified = true,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String?,
    emailVerified: json['email_verified'] as bool? ?? true,
    marketingConsent: json['marketing_consent'] as bool? ?? false,
  );

  final String id;
  final String name;
  final String email;
  final String? phone;
  final bool marketingConsent;
  final bool emailVerified;
}
