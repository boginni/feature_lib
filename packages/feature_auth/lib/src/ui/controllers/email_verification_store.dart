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

  /// Nobody is signed in when the link was opened on another device: [user] is
  /// null, and the email is verified anyway.
  const factory EmailVerificationStoreState.success(
    AuthUserEntity? user, {
    required bool isVerified,
  }) = EmailVerificationStoreSuccessState;

  const factory EmailVerificationStoreState.empty() =
      EmailVerificationStoreEmptyState;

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

class EmailVerificationStoreSuccessState extends EmailVerificationStoreState {
  const EmailVerificationStoreSuccessState(
    this.user, {
    required this.isVerified,
  });

  final AuthUserEntity? user;

  final bool isVerified;
}

class EmailVerificationStoreEmptyState extends EmailVerificationStoreState {
  const EmailVerificationStoreEmptyState();
}

class EmailVerificationStoreFailureState extends EmailVerificationStoreState {
  const EmailVerificationStoreFailureState(this.reason);

  final AuthFailureReasonEnum reason;
}
