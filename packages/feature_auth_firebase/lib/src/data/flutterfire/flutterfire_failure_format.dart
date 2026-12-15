import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FlutterFireFailureFormat {
  const FlutterFireFailureFormat();

  static const reasonsByCode = <String, AuthFailureReasonEnum>{
    'invalid-credential': AuthFailureReasonEnum.invalidCredentials,
    'invalid-login-credentials': AuthFailureReasonEnum.invalidCredentials,
    'wrong-password': AuthFailureReasonEnum.invalidCredentials,
    'user-not-found': AuthFailureReasonEnum.invalidCredentials,
    'email-already-in-use': AuthFailureReasonEnum.emailAlreadyInUse,
    'credential-already-in-use':
        AuthFailureReasonEnum.accountExistsWithAnotherProvider,
    'account-exists-with-different-credential':
        AuthFailureReasonEnum.accountExistsWithAnotherProvider,
    'provider-already-linked':
        AuthFailureReasonEnum.accountExistsWithAnotherProvider,
    'weak-password': AuthFailureReasonEnum.weakPassword,
    'password-does-not-meet-requirements': AuthFailureReasonEnum.weakPassword,
    'invalid-email': AuthFailureReasonEnum.invalidEmail,
    'missing-email': AuthFailureReasonEnum.invalidEmail,
    'invalid-phone-number': AuthFailureReasonEnum.invalidPhoneNumber,
    'missing-phone-number': AuthFailureReasonEnum.invalidPhoneNumber,
    'invalid-verification-code': AuthFailureReasonEnum.invalidCode,
    'missing-verification-code': AuthFailureReasonEnum.invalidCode,
    'invalid-verification-id': AuthFailureReasonEnum.expiredCode,
    'session-expired': AuthFailureReasonEnum.expiredCode,
    'expired-action-code': AuthFailureReasonEnum.expiredCode,
    'invalid-action-code': AuthFailureReasonEnum.expiredCode,
    'too-many-requests': AuthFailureReasonEnum.tooManyAttempts,
    'quota-exceeded': AuthFailureReasonEnum.tooManyAttempts,
    'user-disabled': AuthFailureReasonEnum.userDisabled,
    'user-token-expired': AuthFailureReasonEnum.sessionExpired,
    'invalid-user-token': AuthFailureReasonEnum.sessionExpired,
    'user-mismatch': AuthFailureReasonEnum.sessionExpired,
    'requires-recent-login': AuthFailureReasonEnum.recentSignInRequired,
    'popup-closed-by-user': AuthFailureReasonEnum.cancelled,
    'cancelled-popup-request': AuthFailureReasonEnum.cancelled,
    'web-context-cancelled': AuthFailureReasonEnum.cancelled,
    'canceled': AuthFailureReasonEnum.cancelled,
    'network-request-failed': AuthFailureReasonEnum.serverUnavailable,
    'operation-not-allowed': AuthFailureReasonEnum.methodNotEnabled,
    'admin-restricted-operation': AuthFailureReasonEnum.methodNotEnabled,
  };

  AuthFailure toAuthFailure(
    FirebaseAuthException exception,
    StackTrace stackTrace,
  ) {
    return AuthFailure(
      reasonsByCode[exception.code] ?? AuthFailureReasonEnum.unknown,
      stackTrace,
      detail: '${exception.code}: ${exception.message ?? ''}',
    );
  }
}
