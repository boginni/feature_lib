import '../../domain/entities/auth_adapter.dart';
import '../../domain/logic/auth_fields_validator.dart';
import 'auth_submission_controller.dart';
import 'password_reset_store.dart';

class PasswordResetController {
  const PasswordResetController(
    this.adapter, {
    required this.store,
    required this.code,
    this.validator = const AuthFieldsValidator(),
  });

  final AuthAdapter adapter;
  final PasswordResetStore store;
  final String? code;
  final AuthFieldsValidator validator;

  void init() {
    final isCodeMissing = code?.isEmpty ?? true;

    if (isCodeMissing) {
      store.state = const PasswordResetStoreState.invalidParams();
    }
  }

  void togglePasswordVisibility() {
    store.isPasswordVisible = !store.isPasswordVisible;
  }

  Future<void> saveNewPassword() async {
    final password = store.passwordController.text;
    store.fieldErrors = validator.validateNewPassword(
      password,
      store.confirmationController.text,
    );

    if (store.fieldErrors.isNotEmpty) {
      return;
    }

    final submissionController = AuthSubmissionController(
      store: store.submission,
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
