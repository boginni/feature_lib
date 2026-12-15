import '../../domain/entities/auth_adapter.dart';
import '../../domain/logic/auth_fields_format.dart';
import 'auth_submission_controller.dart';
import 'password_recovery_store.dart';

class PasswordRecoveryController {
  const PasswordRecoveryController(
    this.adapter, {
    required this.store,
    this.fieldsFormat = const AuthFieldsFormat(),
  });

  final AuthAdapter adapter;
  final PasswordRecoveryStore store;
  final AuthFieldsFormat fieldsFormat;

  Future<void> sendResetLink() async {
    final email = store.emailController.text.trim();

    store.fieldErrors = fieldsFormat.validateEmail(email);

    if (store.fieldErrors.isNotEmpty) {
      return;
    }

    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () => adapter.passwordRecovery?.sendPasswordResetEmail(email),
    );

    if (result?.isSuccess ?? false) {
      store.state = PasswordRecoveryStoreState.success(email);
    }
  }
}
