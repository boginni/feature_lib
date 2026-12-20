import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';

const fakeAccountSettingsTexts = AccountSettingsTextsEntity(
  account: 'account',
  guest: 'guest',
  youAreNotSignedIn: 'youAreNotSignedIn',
  changePassword: 'changePassword',
  weWillSendALinkToX: _weWillSendALinkTo,
  signOutAndLoseYourData: 'signOutAndLoseYourData',
  createAnAccountBeforeSigningOut: 'createAnAccountBeforeSigningOut',
  cancel: 'cancel',
  deleteAccount: 'deleteAccount',
  deleteYourAccount: 'deleteYourAccount',
  yourAccountWillBeDeletedForGood: 'yourAccountWillBeDeletedForGood',
  name: 'name',
  changeName: 'changeName',
  nameCannotBeEmpty: 'nameCannotBeEmpty',
  currentPassword: 'currentPassword',
  save: 'save',
);

String _weWillSendALinkTo(String email) => 'link to $email';

class FakeAuthTexts implements AuthTextsEntity {
  const FakeAuthTexts();

  @override
  String get signIn => 'signIn';

  @override
  String get signOut => 'signOut';

  @override
  String get createAccount => 'createAccount';

  @override
  String get createAnAccountToKeepYourData => 'createAnAccountToKeepYourData';

  @override
  String get verifyYourEmail => 'verifyYourEmail';

  @override
  String get emailNotVerifiedYet => 'emailNotVerifiedYet';

  @override
  String get emailSent => 'emailSent';

  @override
  String get tryAgain => 'tryAgain';

  @override
  String Function(AuthFailureReasonEnum reason) get failure =>
      (reason) => 'failure ${reason.name}';

  @override
  String get newPassword => 'newPassword';

  @override
  String get confirmPassword => 'confirmPassword';

  @override
  String get showPassword => 'showPassword';

  @override
  String get hidePassword => 'hidePassword';

  @override
  String get saveNewPassword => 'saveNewPassword';

  @override
  String get yourPasswordWasChanged => 'yourPasswordWasChanged';

  @override
  String Function(AuthFieldErrorEnum error) get fieldError =>
      (error) => 'fieldError ${error.name}';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
