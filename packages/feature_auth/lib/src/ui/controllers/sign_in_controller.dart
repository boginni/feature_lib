import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_provider_enum.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/logic/auth_destination_resolver.dart';
import '../../domain/logic/auth_fields_validator.dart';
import 'auth_submission_controller.dart';
import 'sign_in_store.dart';

class SignInController {
  const SignInController(
    this.adapter, {
    required this.store,
    this.validator = const AuthFieldsValidator(),
    this.destinationResolver = const AuthDestinationResolver(),
  });

  final AuthAdapter adapter;
  final SignInStore store;
  final AuthFieldsValidator validator;
  final AuthDestinationResolver destinationResolver;

  void togglePasswordVisibility() {
    store.isPasswordVisible = !store.isPasswordVisible;
  }

  Future<AuthUserEntity?> signIn() async {
    final email = store.emailController.text.trim();
    final password = store.passwordController.text;

    store.fieldErrors = {
      ...validator.validateEmail(email),
      ...validator.validateExistingPassword(password),
    };

    if (store.fieldErrors.isNotEmpty) {
      return null;
    }

    return _authenticate(() => adapter.emailPassword?.signIn(email, password));
  }

  Future<AuthUserEntity?> signInWithProvider(AuthProviderEnum provider) {
    return _authenticate(() => adapter.provider?.signInWithProvider(provider));
  }

  Future<AuthUserEntity?> continueAsGuest() {
    return _authenticate(() => adapter.guest?.continueAsGuest());
  }

  Future<AuthUserEntity?> _authenticate(
    Future<Result<AuthUserEntity>>? Function() request,
  ) async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
    );
    final result = await submissionController.submit(request);
    final isAuthenticated = result?.isSuccess ?? false;

    return isAuthenticated ? result?.success : null;
  }
}
