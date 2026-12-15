import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_failure_reason_enum.dart';
import 'auth_submission_store.dart';

class AuthSubmissionController {
  const AuthSubmissionController({
    required this.store,
    this.isDebugMode = false,
  });

  final AuthSubmissionStore store;

  /// Keeps the failure's full detail for the screen and logs it with its stack trace.
  final bool isDebugMode;

  /// A null request means the adapter does not offer this method. Expected
  /// failures are shown to the user; the others also reach the global handler.
  Future<Result<T>?> submit<T>(
    Future<Result<T>>? Function() request,
  ) async {
    if (store.isSubmitting) {
      return null;
    }

    store.start();

    final result =
        await request() ??
        Result<T>.failure(
          AuthFailure(
            AuthFailureReasonEnum.methodNotEnabled,
            StackTrace.current,
          ),
        );

    if (result.isSuccess) {
      store.succeed();

      return result;
    }

    final failure = result.failure;

    if (isDebugMode) {
      debugPrint('feature_auth: $failure\n${failure.stackTrace}');
    }

    store.fail(
      failure is AuthFailure ? failure.reason : AuthFailureReasonEnum.unknown,
      detail: isDebugMode ? '${failure.runtimeType}: $failure' : '',
    );

    if (failure.isFatal) {
      failure.throwError();
    }

    return result;
  }
}
