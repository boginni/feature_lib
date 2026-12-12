abstract interface class AuthSessionStorage {
  Future<String?> read();

  Future<void> write(String session);

  Future<void> delete();
}
