import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/entities/auth_user_entity.dart';
import 'auth_submission_controller.dart';
import 'email_verification_store.dart';

class EmailVerificationController {
  const EmailVerificationController(
    this.adapter, {
    required this.store,
    this.code,
  });

  final AuthAdapter adapter;
  final EmailVerificationStore store;
  final String? code;

  Future<void> init() async {
    store.state = const EmailVerificationStoreState.loading();

    final hasCode = code?.isNotEmpty ?? false;

    if (hasCode) {
      await _confirmEmail(code!);
      return;
    }

    await showCurrentUser();
  }

  Future<void> showCurrentUser() async {
    store.state = const EmailVerificationStoreState.loading();

    final result = await adapter.session.currentUser();

    if (result.isFailure) {
      _showFailure(result.failure);
      return;
    }

    _showUser(result.success);
  }

  Future<bool> resendEmail() async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () => adapter.emailVerification?.sendVerificationEmail(),
    );

    return result?.isSuccess ?? false;
  }

  Future<bool> checkVerification() async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      adapter.session.reloadUser,
    );

    if (result?.isSuccess ?? false) {
      _showUser(result!.success);
    }

    return switch (store.state) {
      EmailVerificationStoreSuccessState(:final isVerified) => isVerified,
      _ => true,
    };
  }

  Future<bool> signOut() async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(adapter.session.signOut);

    return result?.isSuccess ?? false;
  }

  /// The link may be opened where no one is signed in, so a confirmed email
  /// counts as verified even without a user.
  Future<void> _confirmEmail(String code) async {
    final confirmationResult = await adapter.emailVerification?.confirmEmail(
      code,
    );

    if (confirmationResult == null) {
      _showFailure(
        AuthFailure(AuthFailureReasonEnum.methodNotEnabled, StackTrace.current),
      );
      return;
    }

    if (confirmationResult.isFailure) {
      _showFailure(confirmationResult.failure);
      return;
    }

    final reloadResult = await adapter.session.reloadUser();

    store.state = EmailVerificationStoreState.success(
      reloadResult.isSuccess ? reloadResult.success : null,
      isVerified: true,
    );
  }

  void _showUser(AuthUserEntity? user) {
    if (user == null) {
      store.state = const EmailVerificationStoreState.empty();
      return;
    }

    store.state = EmailVerificationStoreState.success(
      user,
      isVerified: !user.hasUnverifiedEmail,
    );
  }

  void _showFailure(Failure failure) {
    store.state = EmailVerificationStoreState.failure(
      failure is AuthFailure ? failure.reason : AuthFailureReasonEnum.unknown,
    );

    if (failure.isFatal) {
      failure.throwError();
    }
  }
}
