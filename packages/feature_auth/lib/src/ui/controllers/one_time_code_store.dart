import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../../domain/entities/one_time_code_challenge_entity.dart';
import 'auth_submission_store.dart';
import 'disposal_safe_notifier.dart';

class OneTimeCodeStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<OneTimeCodeStoreState> {
  OneTimeCodeStore();

  final destinationController = TextEditingController();
  final codeController = TextEditingController();
  final submission = AuthSubmissionStore();

  OneTimeCodeStoreState _state = const OneTimeCodeStoreState.initial();
  Set<AuthFieldErrorEnum> _fieldErrors = const {};

  OneTimeCodeStoreState get state => _state;

  Set<AuthFieldErrorEnum> get fieldErrors => _fieldErrors;

  @override
  OneTimeCodeStoreState get value => _state;

  set state(OneTimeCodeStoreState value) {
    _state = value;
    notifyListeners();
  }

  set fieldErrors(Set<AuthFieldErrorEnum> value) {
    _fieldErrors = value;
    notifyListeners();
  }

  @override
  void dispose() {
    destinationController.dispose();
    codeController.dispose();
    submission.dispose();
    super.dispose();
  }
}

sealed class OneTimeCodeStoreState {
  const OneTimeCodeStoreState();

  const factory OneTimeCodeStoreState.initial() = OneTimeCodeStoreInitialState;

  const factory OneTimeCodeStoreState.codeRequested(
    OneTimeCodeChallengeEntity challenge,
  ) = OneTimeCodeStoreCodeRequestedState;
}

class OneTimeCodeStoreInitialState extends OneTimeCodeStoreState {
  const OneTimeCodeStoreInitialState();
}

class OneTimeCodeStoreCodeRequestedState extends OneTimeCodeStoreState {
  const OneTimeCodeStoreCodeRequestedState(this.challenge);

  final OneTimeCodeChallengeEntity challenge;
}
