import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import 'auth_submission_store.dart';
import 'disposal_safe_notifier.dart';

class PasswordRecoveryStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<PasswordRecoveryStoreState> {
  PasswordRecoveryStore();

  final emailController = TextEditingController();
  final submission = AuthSubmissionStore();

  PasswordRecoveryStoreState _state =
      const PasswordRecoveryStoreState.initial();
  Set<AuthFieldErrorEnum> _fieldErrors = const {};

  PasswordRecoveryStoreState get state => _state;

  Set<AuthFieldErrorEnum> get fieldErrors => _fieldErrors;

  @override
  PasswordRecoveryStoreState get value => _state;

  set state(PasswordRecoveryStoreState value) {
    _state = value;
    notifyListeners();
  }

  set fieldErrors(Set<AuthFieldErrorEnum> value) {
    _fieldErrors = value;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    submission.dispose();
    super.dispose();
  }
}

sealed class PasswordRecoveryStoreState {
  const PasswordRecoveryStoreState();

  const factory PasswordRecoveryStoreState.initial() =
      PasswordRecoveryStoreInitialState;

  const factory PasswordRecoveryStoreState.success(String email) =
      PasswordRecoveryStoreSuccessState;
}

class PasswordRecoveryStoreInitialState extends PasswordRecoveryStoreState {
  const PasswordRecoveryStoreInitialState();
}

class PasswordRecoveryStoreSuccessState extends PasswordRecoveryStoreState {
  const PasswordRecoveryStoreSuccessState(this.email);

  final String email;
}
