import '../domain/contracts/auth_session_datasource.dart';
import '../domain/contracts/remember_session_auth_repository.dart';

/// Keeps the session in memory, and in `persistent` only while remembering: a session that isn't remembered
/// ends when the app closes (or the web page reloads). Pass it as the adapter's session storage.
class RememberableAuthSessionDatasource
    implements AuthSessionDatasource, RememberSessionAuthRepository {
  RememberableAuthSessionDatasource(this.persistent);

  final AuthSessionDatasource persistent;

  String? _session;

  bool _isRemembering = true;

  @override
  bool get isRemembering => _isRemembering;

  @override
  Future<void> setRemembering(bool isRemembering) async {
    _isRemembering = isRemembering;

    final session = _session;

    if (isRemembering == false) {
      await persistent.delete();
    } else if (session != null) {
      await persistent.write(session);
    }
  }

  @override
  Future<String?> read() async {
    return _session ??= await persistent.read();
  }

  @override
  Future<void> write(String session) async {
    _session = session;

    if (_isRemembering) {
      await persistent.write(session);
    }
  }

  @override
  Future<void> delete() async {
    _session = null;
    await persistent.delete();
  }
}
