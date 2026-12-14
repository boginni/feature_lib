import 'package:feature_auth/feature_auth.dart';

class FailingOnceAuthSessionDatasource extends InMemoryAuthSessionDatasource {
  bool _hasFailed = false;

  @override
  Future<String?> read() async {
    if (!_hasFailed) {
      _hasFailed = true;

      throw AuthFailure(
        AuthFailureReasonEnum.serverUnavailable,
        StackTrace.current,
      );
    }

    return super.read();
  }
}
