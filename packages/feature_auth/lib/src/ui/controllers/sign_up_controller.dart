import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_destination_enum.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/logic/auth_destination_settings.dart';
import '../../domain/logic/auth_fields_format.dart';
import 'auth_submission_controller.dart';
import 'sign_up_store.dart';

class SignUpController {
  const SignUpController(
    this.adapter, {
    required this.store,
    this.isUpgradingGuest = false,
    this.fieldsFormat = const AuthFieldsFormat(),
    this.destinationSettings = const AuthDestinationSettings(),
  });

  final AuthAdapter adapter;
  final SignUpStore store;
  final bool isUpgradingGuest;
  final AuthFieldsFormat fieldsFormat;
  final AuthDestinationSettings destinationSettings;

  void togglePasswordVisibility() {
    store.isPasswordVisible = !store.isPasswordVisible;
  }

  Future<AuthUserEntity?> signUp() async {
    final email = store.emailController.text.trim();
    final password = store.passwordController.text;
    final confirmation = store.confirmationController.text;

    store.fieldErrors = {
      ...fieldsFormat.validateEmail(email),
      ...fieldsFormat.validateNewPassword(password, confirmation),
    };

    if (store.fieldErrors.isNotEmpty) {
      return null;
    }

    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () => _createAccount(email, password)?.then(_sendVerificationEmail),
    );
    final isAuthenticated = result?.isSuccess ?? false;

    return isAuthenticated ? result?.success : null;
  }

  Future<Result<AuthUserEntity>>? _createAccount(
    String email,
    String password,
  ) {
    return isUpgradingGuest
        ? adapter.guest?.upgradeGuest(email, password)
        : adapter.emailPassword?.signUp(email, password);
  }

  /// The account already exists here, so a failed email must not look like a
  /// failed sign-up: the verification page offers to send it again. Unexpected
  /// failures still reach the global handler.
  Future<Result<AuthUserEntity>> _sendVerificationEmail(
    Result<AuthUserEntity> account,
  ) async {
    if (account.isFailure) {
      return account;
    }

    final destination = destinationSettings.destinationFor(account.success);

    if (destination != AuthDestinationEnum.emailVerification) {
      return account;
    }

    final sendResult = await adapter.emailVerification?.sendVerificationEmail();
    final hasUnexpectedFailure =
        sendResult != null &&
        sendResult.isFailure &&
        sendResult.failure.isFatal;

    if (hasUnexpectedFailure) {
      unawaited(
        Future<void>.error(sendResult.failure, sendResult.failure.stackTrace),
      );
    }

    return account;
  }
}
