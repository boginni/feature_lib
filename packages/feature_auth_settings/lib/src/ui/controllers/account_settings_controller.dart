import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'account_settings_store.dart';

class AccountSettingsController {
  const AccountSettingsController(this.adapter, {required this.store});

  final AuthAdapter adapter;
  final AccountSettingsStore store;

  void init() {
    store.state = const AccountSettingsStoreState.loading();
    store.userSubscription = adapter.session.watchUser().listen(
      _showUser,
      onError: _showFailure,
    );
  }

  bool canVerifyEmail(AuthUserEntity user) =>
      adapter.emailVerification != null && user.hasUnverifiedEmail;

  bool canChangePassword(AuthUserEntity user) {
    final hasPasswords =
        adapter.emailPassword != null && adapter.passwordRecovery != null;

    return hasPasswords && user.email.isNotEmpty;
  }

  bool get canDeleteAccount => adapter.accountDeletion != null;

  bool canUpgradeGuest(AuthUserEntity user) =>
      adapter.guest != null && user.isGuest;

  Future<bool> sendPasswordResetEmail(String email) async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
    );
    final result = await submissionController.submit(
      () => adapter.passwordRecovery?.sendPasswordResetEmail(email),
    );

    return result?.isSuccess ?? false;
  }

  Future<bool> signOut() async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
    );
    final result = await submissionController.submit(adapter.session.signOut);

    return result?.isSuccess ?? false;
  }

  Future<bool> deleteAccount() async {
    final submissionController = AuthSubmissionController(
      store: store.submission,
    );
    final result = await submissionController.submit(
      () => adapter.accountDeletion?.deleteAccount(),
    );

    return result?.isSuccess ?? false;
  }

  void _showUser(AuthUserEntity? user) {
    store.submission.clearFailure();
    store.state = user == null
        ? const AccountSettingsStoreState.empty()
        : AccountSettingsStoreState.success(user);
  }

  void _showFailure(Object error, StackTrace stackTrace) {
    final failure = Result<void>.failureFromCatch(error, stackTrace).failure;

    store.state = AccountSettingsStoreState.failure(
      failure is AuthFailure ? failure.reason : AuthFailureReasonEnum.unknown,
    );

    if (failure.isFatal) {
      failure.throwError();
    }
  }
}
