import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_user_entity.dart';

abstract interface class AuthNavigator {
  void openSignIn(BuildContext context);

  void openSignUp(BuildContext context);

  void openPasswordRecovery(BuildContext context);

  void openOneTimeCode(BuildContext context);

  void openEmailVerification(BuildContext context);

  void openHome(BuildContext context, AuthUserEntity user);
}
