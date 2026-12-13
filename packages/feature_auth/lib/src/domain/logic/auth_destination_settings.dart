import '../entities/auth_destination_enum.dart';
import '../entities/auth_user_entity.dart';

class AuthDestinationSettings {
  const AuthDestinationSettings({this.requiresVerifiedEmail = false});

  final bool requiresVerifiedEmail;

  AuthDestinationEnum destinationFor(AuthUserEntity user) {
    final mustVerifyEmail = requiresVerifiedEmail && user.hasUnverifiedEmail;

    return mustVerifyEmail
        ? AuthDestinationEnum.emailVerification
        : AuthDestinationEnum.home;
  }
}
