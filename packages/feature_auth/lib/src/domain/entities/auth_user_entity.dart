class AuthUserEntity {
  const AuthUserEntity({
    required this.id,
    this.email = '',
    this.phoneNumber = '',
    this.displayName = '',
    this.photoUrl = '',
    this.isEmailVerified = false,
    this.isGuest = false,
  });

  final String id;
  final String email;
  final String phoneNumber;
  final String displayName;
  final String photoUrl;
  final bool isEmailVerified;
  final bool isGuest;

  bool get hasUnverifiedEmail => email.isNotEmpty && !isEmailVerified;

  @override
  bool operator ==(Object other) =>
      other is AuthUserEntity &&
      other.id == id &&
      other.email == email &&
      other.phoneNumber == phoneNumber &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl &&
      other.isEmailVerified == isEmailVerified &&
      other.isGuest == isGuest;

  @override
  int get hashCode => Object.hash(
    id,
    email,
    phoneNumber,
    displayName,
    photoUrl,
    isEmailVerified,
    isGuest,
  );
}
