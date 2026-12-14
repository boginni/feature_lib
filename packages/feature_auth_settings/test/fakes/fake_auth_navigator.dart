import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

class FakeAuthNavigator implements AuthNavigator {
  final openedPages = <String>[];

  @override
  void openSignIn(BuildContext context) => openedPages.add('signIn');

  @override
  void openSignUp(BuildContext context) => openedPages.add('signUp');

  @override
  void openPasswordRecovery(BuildContext context) =>
      openedPages.add('passwordRecovery');

  @override
  void openOneTimeCode(BuildContext context) => openedPages.add('oneTimeCode');

  @override
  void openEmailVerification(BuildContext context) =>
      openedPages.add('emailVerification');

  @override
  void openHome(BuildContext context, AuthUserEntity user) =>
      openedPages.add('home');
}
