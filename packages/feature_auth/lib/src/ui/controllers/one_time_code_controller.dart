import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/entities/one_time_code_challenge_entity.dart';
import '../../domain/entities/one_time_code_channel_enum.dart';
import '../../domain/logic/auth_destination_resolver.dart';
import '../../domain/logic/auth_fields_validator.dart';
import 'auth_submission_controller.dart';
import 'one_time_code_store.dart';

class OneTimeCodeController {
  const OneTimeCodeController(
    this.adapter, {
    required this.store,
    this.validator = const AuthFieldsValidator(),
    this.destinationResolver = const AuthDestinationResolver(),
  });

  final AuthAdapter adapter;
  final OneTimeCodeStore store;
  final AuthFieldsValidator validator;
  final AuthDestinationResolver destinationResolver;

  OneTimeCodeChannelEnum get channel =>
      adapter.oneTimeCode?.channel ?? OneTimeCodeChannelEnum.email;

  Future<void> requestCode() async {
    final typedDestination = store.destinationController.text.trim();
    final destination = switch (channel) {
      OneTimeCodeChannelEnum.email => typedDestination,
      OneTimeCodeChannelEnum.phone => validator.normalizePhoneNumber(
        typedDestination,
      ),
    };

    store.fieldErrors = switch (channel) {
      OneTimeCodeChannelEnum.email => validator.validateEmail(destination),
      OneTimeCodeChannelEnum.phone => validator.validatePhoneNumber(
        destination,
      ),
    };

    if (store.fieldErrors.isNotEmpty) {
      return;
    }

    await _requestCodeFor(destination);
  }

  Future<bool> resendCode(OneTimeCodeChallengeEntity challenge) {
    return _requestCodeFor(challenge.destination);
  }

  Future<AuthUserEntity?> verifyCode(
    OneTimeCodeChallengeEntity challenge,
  ) async {
    final code = store.codeController.text.trim();
    store.fieldErrors = validator.validateCode(code);

    if (store.fieldErrors.isNotEmpty) {
      return null;
    }

    final submissionController = AuthSubmissionController(
      store: store.submission,
    );
    final result = await submissionController.submit(
      () => adapter.oneTimeCode?.verifyCode(challenge.id, code),
    );
    final isAuthenticated = result?.isSuccess ?? false;

    return isAuthenticated ? result?.success : null;
  }

  void changeDestination() {
    store.submission.clearFailure();
    store.fieldErrors = const {};
    store.state = const OneTimeCodeStoreState.initial();
  }

  Future<bool> _requestCodeFor(String destination) async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
    );
    final result = await submissionController.submit(
      () => adapter.oneTimeCode?.requestCode(destination),
    );
    final wasCodeSent = result?.isSuccess ?? false;
    final canShowCodeField = wasCodeSent && !store.isDisposed;

    if (canShowCodeField) {
      store.codeController.clear();
      store.state = OneTimeCodeStoreState.codeRequested(result!.success);
    }

    return wasCodeSent;
  }
}
