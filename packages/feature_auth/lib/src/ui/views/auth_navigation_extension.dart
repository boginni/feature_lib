import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_destination_enum.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../entities/auth_navigator.dart';

extension AuthNavigationExtension on AuthNavigator {
  void openDestination(
    BuildContext context,
    AuthDestinationEnum destination,
    AuthUserEntity user,
  ) {
    switch (destination) {
      case AuthDestinationEnum.emailVerification:
        openEmailVerification(context);
      case AuthDestinationEnum.home:
        openHome(context, user);
    }
  }
}
