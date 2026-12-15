/// Whether the next sign-in is kept after the app closes ("Remember me").
abstract interface class RememberSessionAuthRepository {
  bool get isRemembering;

  /// Applies to the session that the next sign-in starts; set it before signing in.
  Future<void> setRemembering(bool isRemembering);
}
