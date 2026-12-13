import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/entities/auth_field_error_enum.dart';
import 'auth_submission_store.dart';
import 'disposal_safe_notifier.dart';

class PasswordResetStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<PasswordResetStoreState> {
  PasswordResetStore();

  final passwordController = TextEditingController();
  final confirmationController = TextEditingController();
  final submission = AuthSubmissionStore();

  PasswordResetStoreState _state = const PasswordResetStoreState.initial();
  Set<AuthFieldErrorEnum> _fieldErrors = const {};
  bool _isPasswordVisible = false;

  PasswordResetStoreState get state => _state;

  Set<AuthFieldErrorEnum> get fieldErrors => _fieldErrors;

  bool get isPasswordVisible => _isPasswordVisible;

  @override
  PasswordResetStoreState get value => _state;

  set state(PasswordResetStoreState value) {
    _state = value;
    notifyListeners();
  }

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
    passwordController.dispose();
    confirmationController.dispose();
    submission.dispose();
    super.dispose();
  }
}

sealed class PasswordResetStoreState {
  const PasswordResetStoreState();

  const factory PasswordResetStoreState.initial() =
      PasswordResetStoreInitialState;

  const factory PasswordResetStoreState.failure(AuthFailureReasonEnum reason) =
      PasswordResetStoreFailureState;

  const factory PasswordResetStoreState.success() =
      PasswordResetStoreSuccessState;
}

class PasswordResetStoreInitialState extends PasswordResetStoreState {
  const PasswordResetStoreInitialState();
}

class PasswordResetStoreFailureState extends PasswordResetStoreState {
  const PasswordResetStoreFailureState(this.reason);

  final AuthFailureReasonEnum reason;
}

class PasswordResetStoreSuccessState extends PasswordResetStoreState {
  const PasswordResetStoreSuccessState();
}
