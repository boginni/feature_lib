import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'account_settings_store.dart';

class AccountSettingsController {
  const AccountSettingsController(
    this.adapter, {
    required this.store,
    this.fieldsFormat = const AuthFieldsFormat(),
  });

  final AuthAdapter adapter;
  final AccountSettingsStore store;
  final AuthFieldsFormat fieldsFormat;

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

  bool get canChangeDisplayName => adapter.profile != null;

  /// In the app, with the current password, in place of the reset link.
  bool canChangePasswordInApp(AuthUserEntity user) =>
      adapter.passwordChange != null && user.email.isNotEmpty;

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

  void startDisplayNameChange(AuthUserEntity user) {
    store.dialogSubmission.clearFailure();
    store.nameController.text = user.displayName;
  }

  Future<bool> changeDisplayName() async {
    final isFormValid = store.nameFormKey.currentState?.validate() ?? false;

    if (isFormValid == false) {
      return false;
    }

    final submissionController = AuthSubmissionController(
      store: store.dialogSubmission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () =>
          adapter.profile?.changeDisplayName(store.nameController.text.trim()),
    );

    return result?.isSuccess ?? false;
  }

  void startPasswordChange() {
    store.dialogSubmission.clearFailure();
    store.currentPasswordController.clear();
    store.newPasswordController.clear();
    store.confirmationController.clear();
    store.passwordFieldErrors = const {};
    store.isPasswordVisible = false;
  }

  void togglePasswordVisibility() {
    store.isPasswordVisible = !store.isPasswordVisible;
  }

  Future<bool> changePassword() async {
    final currentPassword = store.currentPasswordController.text;
    final newPassword = store.newPasswordController.text;

    store.passwordFieldErrors = {
      ...fieldsFormat.validateExistingPassword(currentPassword),
      ...fieldsFormat.validateNewPassword(
        newPassword,
        store.confirmationController.text,
      ),
    };

    if (store.passwordFieldErrors.isNotEmpty) {
      return false;
    }

    final submissionController = AuthSubmissionController(
      store: store.dialogSubmission,
      isDebugMode: adapter.isDebugMode,
    );
    final result = await submissionController.submit(
      () => adapter.passwordChange?.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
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
