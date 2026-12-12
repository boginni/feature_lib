import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/entities/auth_user_entity.dart';
import 'auth_submission_store.dart';
import 'disposal_safe_notifier.dart';

class EmailVerificationStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<EmailVerificationStoreState> {
  EmailVerificationStore();

  final submission = AuthSubmissionStore();

  EmailVerificationStoreState _state =
      const EmailVerificationStoreState.initial();

  EmailVerificationStoreState get state => _state;

  @override
  EmailVerificationStoreState get value => _state;

  set state(EmailVerificationStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    submission.dispose();
    super.dispose();
  }
}

sealed class EmailVerificationStoreState {
  const EmailVerificationStoreState();

  const factory EmailVerificationStoreState.initial() =
      EmailVerificationStoreInitialState;

  const factory EmailVerificationStoreState.loading() =
      EmailVerificationStoreLoadingState;

  const factory EmailVerificationStoreState.waiting(String email) =
      EmailVerificationStoreWaitingState;

  const factory EmailVerificationStoreState.success(AuthUserEntity? user) =
      EmailVerificationStoreSuccessState;

  const factory EmailVerificationStoreState.signedOut() =
      EmailVerificationStoreSignedOutState;

  const factory EmailVerificationStoreState.failure(
    AuthFailureReasonEnum reason,
  ) = EmailVerificationStoreFailureState;
}

class EmailVerificationStoreInitialState extends EmailVerificationStoreState {
  const EmailVerificationStoreInitialState();
}

class EmailVerificationStoreLoadingState extends EmailVerificationStoreState {
  const EmailVerificationStoreLoadingState();
}

class EmailVerificationStoreWaitingState extends EmailVerificationStoreState {
  const EmailVerificationStoreWaitingState(this.email);

  final String email;
}

class EmailVerificationStoreSuccessState extends EmailVerificationStoreState {
  const EmailVerificationStoreSuccessState(this.user);

  final AuthUserEntity? user;
}

class EmailVerificationStoreSignedOutState extends EmailVerificationStoreState {
  const EmailVerificationStoreSignedOutState();
}

class EmailVerificationStoreFailureState extends EmailVerificationStoreState {
  const EmailVerificationStoreFailureState(this.reason);

  final AuthFailureReasonEnum reason;
}
