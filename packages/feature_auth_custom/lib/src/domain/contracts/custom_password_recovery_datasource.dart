abstract interface class CustomPasswordRecoveryDatasource {
  Future<void> sendPasswordResetEmail(String email);

  Future<void> confirmPasswordReset(String code, String newPassword);
}
