import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/logic/auth_fields_format.dart';
import 'auth_submission_controller.dart';
import 'password_reset_store.dart';

class PasswordResetController {
  const PasswordResetController(
    this.adapter, {
    required this.store,
    required this.code,
    this.fieldsFormat = const AuthFieldsFormat(),
  });

  final AuthAdapter adapter;
  final PasswordResetStore store;
  final String? code;
  final AuthFieldsFormat fieldsFormat;

  void init() {
    final isCodeMissing = code?.isEmpty ?? true;

    if (isCodeMissing) {
      store.state = const PasswordResetStoreState.failure(
        AuthFailureReasonEnum.expiredCode,
      );
    }
  }

  void togglePasswordVisibility() {
    store.isPasswordVisible = !store.isPasswordVisible;
  }

  Future<void> saveNewPassword() async {
    final password = store.passwordController.text;

    store.fieldErrors = fieldsFormat.validateNewPassword(
      password,
      store.confirmationController.text,
    );

    if (store.fieldErrors.isNotEmpty) {
      return;
    }

    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () => adapter.passwordRecovery?.confirmPasswordReset(
        code ?? '',
        password,
      ),
    );

    if (result?.isSuccess ?? false) {
      store.state = const PasswordResetStoreState.success();
    }
  }
}
