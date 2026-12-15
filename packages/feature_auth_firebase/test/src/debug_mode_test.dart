import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const linux = FirebaseSdkPlatformFormat(
    platform: TargetPlatform.linux,
    isWeb: false,
  );

  Dio firebaseAnswering(Map<String, Object?> answer) {
    return Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(requestOptions: options, statusCode: 400, data: answer),
            );
          },
        ),
      );
  }

  Future<AuthFailure> signInFailureWith({required bool isDebugMode}) async {
    final adapter = createFirebaseAuthAdapter(
      firebaseAnswering({
        'error': {'code': 400, 'message': 'CONFIGURATION_NOT_FOUND'},
      }),
      InMemoryAuthSessionDatasource(),
      settings: FirebaseAuthSettingsEntity(
        apiKey: 'test-key',
        isDebugMode: isDebugMode,
      ),
      platform: linux,
    );
    final signInResult = await adapter.emailPassword!.signIn(
      'someone@example.com',
      'secret123',
    );

    expect(adapter.isDebugMode, isDebugMode);

    return signInResult.failure as AuthFailure;
  }

  test('given debug mode when Firebase refuses a sign-in '
      'then the failure carries the call and its whole answer', () async {
    final failure = await signInFailureWith(isDebugMode: true);

    expect(failure.reason, AuthFailureReasonEnum.methodNotEnabled);
    expect(failure.detail, contains('CONFIGURATION_NOT_FOUND'));
    expect(failure.detail, contains('accounts:signInWithPassword'));
    expect(failure.detail, contains('HTTP 400'));
  });

  test('given no debug mode when Firebase refuses a sign-in '
      'then the failure carries only its message', () async {
    final failure = await signInFailureWith(isDebugMode: false);

    expect(failure.detail, 'CONFIGURATION_NOT_FOUND');
  });
}
