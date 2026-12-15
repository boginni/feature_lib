import 'package:feature_auth/feature_auth.dart';

class SandboxAccountEntity {
  const SandboxAccountEntity({required this.user, this.password = ''});

  final AuthUserEntity user;
  final String password;
}
