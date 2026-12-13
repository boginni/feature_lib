import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_failure_reason_enum.dart';
import 'auth_submission_store.dart';

class AuthSubmissionController {
  const AuthSubmissionController({required this.store});

  final AuthSubmissionStore store;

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

    store.fail(
      failure is AuthFailure ? failure.reason : AuthFailureReasonEnum.unknown,
    );

    if (failure.isFatal) {
      failure.throwError();
    }

    return result;
  }
}
