import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import 'auth_submission_store.dart';
import 'disposal_safe_notifier.dart';

class SignInStore extends ChangeNotifier with DisposalSafeNotifier {
  SignInStore();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final submission = AuthSubmissionStore();

  Set<AuthFieldErrorEnum> _fieldErrors = const {};
  bool _isPasswordVisible = false;
  bool _isRemembering = true;

  Set<AuthFieldErrorEnum> get fieldErrors => _fieldErrors;

  bool get isPasswordVisible => _isPasswordVisible;

  /// "Remember me": keep this sign-in after the app closes.
  bool get isRemembering => _isRemembering;

  set fieldErrors(Set<AuthFieldErrorEnum> value) {
    _fieldErrors = value;
    notifyListeners();
  }

  set isPasswordVisible(bool value) {
    _isPasswordVisible = value;
    notifyListeners();
  }

  set isRemembering(bool value) {
    _isRemembering = value;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    submission.dispose();
    super.dispose();
  }
}
