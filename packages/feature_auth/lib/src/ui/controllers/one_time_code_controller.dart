import '../../domain/entities/auth_adapter.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/entities/one_time_code_challenge_entity.dart';
import '../../domain/entities/one_time_code_channel_enum.dart';
import '../../domain/logic/auth_destination_settings.dart';
import '../../domain/logic/auth_fields_format.dart';
import 'auth_submission_controller.dart';
import 'one_time_code_store.dart';

class OneTimeCodeController {
  const OneTimeCodeController(
    this.adapter, {
    required this.store,
    this.fieldsFormat = const AuthFieldsFormat(),
    this.destinationSettings = const AuthDestinationSettings(),
  });

  final AuthAdapter adapter;
  final OneTimeCodeStore store;
  final AuthFieldsFormat fieldsFormat;
  final AuthDestinationSettings destinationSettings;

  OneTimeCodeChannelEnum get channel =>
      adapter.oneTimeCode?.channel ?? OneTimeCodeChannelEnum.email;

  Future<void> requestCode() async {
    final typedDestination = store.destinationController.text.trim();
    final destination = switch (channel) {
      OneTimeCodeChannelEnum.email => typedDestination,
      OneTimeCodeChannelEnum.phone => fieldsFormat.normalizePhoneNumber(
        typedDestination,
      ),
    };

    store.fieldErrors = switch (channel) {
      OneTimeCodeChannelEnum.email => fieldsFormat.validateEmail(destination),
      OneTimeCodeChannelEnum.phone => fieldsFormat.validatePhoneNumber(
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

    store.fieldErrors = fieldsFormat.validateCode(code);

    if (store.fieldErrors.isNotEmpty) {
      return null;
    }

    final submissionController = AuthSubmissionController(
      store: store.submission,
      isDebugMode: adapter.isDebugMode,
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
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () => adapter.oneTimeCode?.requestCode(destination),
    );
    final wasCodeSent = result?.isSuccess ?? false;
    final canShowCodeField = wasCodeSent && !store.isDisposed;

    if (canShowCodeField) {
      store.codeController.clear();
      store.state = OneTimeCodeStoreState.success(result!.success);
    }

    return wasCodeSent;
  }
}
