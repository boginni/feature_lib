import 'dart:async';

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AccountSettingsStore extends ChangeNotifier
    implements ValueListenable<AccountSettingsStoreState> {
  AccountSettingsStore();

  final submission = AuthSubmissionStore();

  /// The name and password dialogs' own sending, so their failures show in
  /// the dialog and not under the rows.
  final dialogSubmission = AuthSubmissionStore();

  final nameFormKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmationController = TextEditingController();

  Set<AuthFieldErrorEnum> _passwordFieldErrors = const {};
  bool _isPasswordVisible = false;

  Set<AuthFieldErrorEnum> get passwordFieldErrors => _passwordFieldErrors;

  set passwordFieldErrors(Set<AuthFieldErrorEnum> value) {
    _passwordFieldErrors = value;
    notifyListeners();
  }

  bool get isPasswordVisible => _isPasswordVisible;

  set isPasswordVisible(bool value) {
    _isPasswordVisible = value;
    notifyListeners();
  }

  AccountSettingsStoreState _state = const AccountSettingsStoreState.initial();
  StreamSubscription<AuthUserEntity?>? _userSubscription;

  AccountSettingsStoreState get state => _state;

  StreamSubscription<AuthUserEntity?>? get userSubscription =>
      _userSubscription;

  @override
  AccountSettingsStoreState get value => _state;

  set state(AccountSettingsStoreState value) {
    _state = value;
    notifyListeners();
  }

  set userSubscription(StreamSubscription<AuthUserEntity?>? value) {
    unawaited(_userSubscription?.cancel());
    _userSubscription = value;
  }

  @override
  void dispose() {
    userSubscription = null;
    submission.dispose();
    dialogSubmission.dispose();
    nameController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmationController.dispose();
    super.dispose();
  }
}

sealed class AccountSettingsStoreState {
  const AccountSettingsStoreState();

  const factory AccountSettingsStoreState.initial() =
      AccountSettingsStoreInitialState;

  const factory AccountSettingsStoreState.loading() =
      AccountSettingsStoreLoadingState;

  const factory AccountSettingsStoreState.empty() =
      AccountSettingsStoreEmptyState;

  const factory AccountSettingsStoreState.success(AuthUserEntity user) =
      AccountSettingsStoreSuccessState;

  const factory AccountSettingsStoreState.failure(
    AuthFailureReasonEnum reason,
  ) = AccountSettingsStoreFailureState;
}

class AccountSettingsStoreInitialState extends AccountSettingsStoreState {
  const AccountSettingsStoreInitialState();
}

class AccountSettingsStoreLoadingState extends AccountSettingsStoreState {
  const AccountSettingsStoreLoadingState();
}

class AccountSettingsStoreEmptyState extends AccountSettingsStoreState {
  const AccountSettingsStoreEmptyState();
}

class AccountSettingsStoreSuccessState extends AccountSettingsStoreState {
  const AccountSettingsStoreSuccessState(this.user);

  final AuthUserEntity user;
}

class AccountSettingsStoreFailureState extends AccountSettingsStoreState {
  const AccountSettingsStoreFailureState(this.reason);

  final AuthFailureReasonEnum reason;
}
