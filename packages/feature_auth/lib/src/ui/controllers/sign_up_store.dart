import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import 'auth_submission_store.dart';
import 'disposal_safe_notifier.dart';

class SignUpStore extends ChangeNotifier with DisposalSafeNotifier {
  SignUpStore();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmationController = TextEditingController();
  final submission = AuthSubmissionStore();

  Set<AuthFieldErrorEnum> _fieldErrors = const {};
  bool _isPasswordVisible = false;

  Set<AuthFieldErrorEnum> get fieldErrors => _fieldErrors;

  bool get isPasswordVisible => _isPasswordVisible;

  set fieldErrors(Set<AuthFieldErrorEnum> value) {
    _fieldErrors = value;
    notifyListeners();
  }

  set isPasswordVisible(bool value) {
    _isPasswordVisible = value;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmationController.dispose();
    submission.dispose();
    super.dispose();
  }
}
