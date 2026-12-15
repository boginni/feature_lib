import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_provider_enum.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/logic/auth_destination_settings.dart';
import '../../domain/logic/auth_fields_format.dart';
import 'auth_submission_controller.dart';
import 'sign_in_store.dart';

class SignInController {
  const SignInController(
    this.adapter, {
    required this.store,
    this.fieldsFormat = const AuthFieldsFormat(),
    this.destinationSettings = const AuthDestinationSettings(),
  });

  final AuthAdapter adapter;
  final SignInStore store;
  final AuthFieldsFormat fieldsFormat;
  final AuthDestinationSettings destinationSettings;

  void togglePasswordVisibility() {
    store.isPasswordVisible = !store.isPasswordVisible;
  }

  void setRemembering(bool isRemembering) {
    store.isRemembering = isRemembering;
  }

  Future<AuthUserEntity?> signIn() async {
    final email = store.emailController.text.trim();
    final password = store.passwordController.text;

    store.fieldErrors = {
      ...fieldsFormat.validateEmail(email),
      ...fieldsFormat.validateExistingPassword(password),
    };

    if (store.fieldErrors.isNotEmpty) {
      return null;
    }

    await adapter.rememberSession?.setRemembering(store.isRemembering);

    return _authenticateWith(
      () => adapter.emailPassword?.signIn(email, password),
    );
  }

  Future<AuthUserEntity?> signInWithProvider(AuthProviderEnum provider) async {
    await adapter.rememberSession?.setRemembering(store.isRemembering);

    return _authenticateWith(
      () => adapter.provider?.signInWithProvider(provider),
    );
  }

  /// A guest's data lives only in its session, so it is always remembered.
  Future<AuthUserEntity?> continueAsGuest() async {
    await adapter.rememberSession?.setRemembering(true);

    return _authenticateWith(() => adapter.guest?.continueAsGuest());
  }

  Future<AuthUserEntity?> _authenticateWith(
    Future<Result<AuthUserEntity>>? Function() request,
  ) async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(request);
    final isAuthenticated = result?.isSuccess ?? false;

    return isAuthenticated ? result?.success : null;
  }
}
