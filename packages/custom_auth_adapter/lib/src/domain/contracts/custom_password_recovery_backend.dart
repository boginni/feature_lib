abstract interface class CustomPasswordRecoveryBackend {
  Future<void> sendPasswordResetEmail(String email);

  Future<void> confirmPasswordReset(String code, String newPassword);
}
