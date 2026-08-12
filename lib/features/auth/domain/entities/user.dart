class User {
  final String id;
  final String? email;
  final String? phoneNumber;
  final bool emailVerified;
  final bool phoneVerified;

  User({
    required this.id,
    this.email,
    this.phoneNumber,
    required this.emailVerified,
    required this.phoneVerified,
  });
}