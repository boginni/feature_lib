import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<AuthSubmissionStore> submitFailingWith({
    required bool isDebugMode,
  }) async {
    final store = AuthSubmissionStore();
    final controller = AuthSubmissionController(
      store: store,
      isDebugMode: isDebugMode,
    );

    await controller.submit<void>(() async {
      return Result.failure(
        AuthFailure(
          AuthFailureReasonEnum.invalidCredentials,
          StackTrace.current,
          detail: 'INVALID_LOGIN_CREDENTIALS',
        ),
      );
    });

    return store;
  }

  test('given debug mode when a submission fails '
      'then the store keeps the failure in full', () async {
    final store = await submitFailingWith(isDebugMode: true);

    expect(store.failureReason, AuthFailureReasonEnum.invalidCredentials);
    expect(store.failureDetail, contains('INVALID_LOGIN_CREDENTIALS'));
    expect(store.failureDetail, contains('invalidCredentials'));
  });

  test('given no debug mode when a submission fails '
      'then the store keeps only the reason', () async {
    final store = await submitFailingWith(isDebugMode: false);

    expect(store.failureReason, AuthFailureReasonEnum.invalidCredentials);
    expect(store.failureDetail, isEmpty);
  });
}
