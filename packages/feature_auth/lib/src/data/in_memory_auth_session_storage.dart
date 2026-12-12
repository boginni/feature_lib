import '../domain/contracts/auth_session_storage.dart';

class InMemoryAuthSessionStorage implements AuthSessionStorage {
  InMemoryAuthSessionStorage();

  String? _session;

  @override
  Future<String?> read() async => _session;

  @override
  Future<void> write(String session) async => _session = session;

  @override
  Future<void> delete() async => _session = null;
}
