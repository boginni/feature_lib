abstract interface class AuthSessionDatasource {
  Future<String?> read();

  Future<void> write(String session);

  Future<void> delete();
}
