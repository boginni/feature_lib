import '../domain/contracts/auth_session_datasource.dart';

class InMemoryAuthSessionDatasource implements AuthSessionDatasource {
  InMemoryAuthSessionDatasource([Map<String, String> initial = const {}])
    : values = {...initial};

  final Map<String, String> values;

  @override
  Future<String?> read() async => values['session'];

  @override
  Future<void> write(String session) async => values['session'] = session;

  @override
  Future<void> delete() async => values.clear();
}
