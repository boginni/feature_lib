/// An account saved on this device. Each has its own session, kept under its
/// [id]; [userId], [email] and [displayName] are remembered to list it while
/// another account is active.
class AuthAccountEntity {
  const AuthAccountEntity({
    required this.id,
    this.userId = '',
    this.email = '',
    this.displayName = '',
  });

  final String id;
  final String userId;
  final String email;
  final String displayName;

  /// False for an account just added, before anyone signs in to it.
  bool get hasUser => userId.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is AuthAccountEntity &&
      other.id == id &&
      other.userId == userId &&
      other.email == email &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(id, userId, email, displayName);
}
