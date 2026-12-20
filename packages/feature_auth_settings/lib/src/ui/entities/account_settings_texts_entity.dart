class AccountSettingsTextsEntity {
  const AccountSettingsTextsEntity({
    required this.account,
    required this.guest,
    required this.youAreNotSignedIn,
    required this.changePassword,
    required this.weWillSendALinkToX,
    required this.signOutAndLoseYourData,
    required this.createAnAccountBeforeSigningOut,
    required this.cancel,
    required this.deleteAccount,
    required this.deleteYourAccount,
    required this.yourAccountWillBeDeletedForGood,
    required this.name,
    required this.changeName,
    required this.nameCannotBeEmpty,
    required this.currentPassword,
    required this.save,
  });

  final String account;
  final String guest;
  final String youAreNotSignedIn;
  final String changePassword;
  final String Function(String email) weWillSendALinkToX;
  final String signOutAndLoseYourData;
  final String createAnAccountBeforeSigningOut;
  final String cancel;
  final String deleteAccount;
  final String deleteYourAccount;
  final String yourAccountWillBeDeletedForGood;
  final String name;
  final String changeName;
  final String nameCannotBeEmpty;
  final String currentPassword;
  final String save;
}
