import '../entities/auth_destination_enum.dart';
import '../entities/auth_user_entity.dart';

class AuthDestinationSettings {
  const AuthDestinationSettings({this.requiresVerifiedEmail = false});

  final bool requiresVerifiedEmail;

  AuthDestinationEnum destinationFor(AuthUserEntity user) {
    final needsEmailVerification = requiresVerifiedEmail && user.hasUnverifiedEmail;

    return needsEmailVerification
        ? AuthDestinationEnum.emailVerification
        : AuthDestinationEnum.home;
  }
}
