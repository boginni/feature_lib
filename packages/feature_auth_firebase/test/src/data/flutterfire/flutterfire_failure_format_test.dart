import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_firebase/src/data/flutterfire/flutterfire_failure_format.dart'; // ignore: implementation_imports
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const format = FlutterFireFailureFormat();

  AuthFailure failureFor(String code) => format.toAuthFailure(
    FirebaseAuthException(code: code, message: 'message'),
    StackTrace.empty,
  );

  test('given firebase_auth error codes when translated '
      'then each gets the reason the pages explain', () {
    final reasons = {
      for (final code in [
        'invalid-credential',
        'email-already-in-use',
        'weak-password',
        'invalid-verification-code',
        'expired-action-code',
        'network-request-failed',
        'popup-closed-by-user',
        'user-token-expired',
        'something-new',
      ])
        code: failureFor(code).reason,
    };

    expect(reasons, {
      'invalid-credential': AuthFailureReasonEnum.invalidCredentials,
      'email-already-in-use': AuthFailureReasonEnum.emailAlreadyInUse,
      'weak-password': AuthFailureReasonEnum.weakPassword,
      'invalid-verification-code': AuthFailureReasonEnum.invalidCode,
      'expired-action-code': AuthFailureReasonEnum.expiredCode,
      'network-request-failed': AuthFailureReasonEnum.serverUnavailable,
      'popup-closed-by-user': AuthFailureReasonEnum.cancelled,
      'user-token-expired': AuthFailureReasonEnum.sessionExpired,
      'something-new': AuthFailureReasonEnum.unknown,
    });
  });

  test('given an unknown code when translated '
      'then the failure keeps the code and is reported', () {
    final failure = failureFor('something-new');

    expect(failure.detail, 'something-new: message');
    expect(failure.isFatal, isTrue);
  });
}
