import '../contracts/auth_session_repository.dart';
import '../contracts/email_password_auth_repository.dart';
import '../contracts/email_verification_auth_repository.dart';
import '../contracts/guest_auth_repository.dart';
import '../contracts/one_time_code_auth_repository.dart';
import '../contracts/password_recovery_auth_repository.dart';
import '../contracts/provider_auth_repository.dart';

class AuthAdapter {
  const AuthAdapter({
    required this.session,
    this.emailPassword,
    this.guest,
    this.passwordRecovery,
    this.emailVerification,
    this.oneTimeCode,
    this.provider,
  });

  final AuthSessionRepository session;
  final EmailPasswordAuthRepository? emailPassword;
  final GuestAuthRepository? guest;
  final PasswordRecoveryAuthRepository? passwordRecovery;
  final EmailVerificationAuthRepository? emailVerification;
  final OneTimeCodeAuthRepository? oneTimeCode;
  final ProviderAuthRepository? provider;

  AuthAdapter copyWith({
    EmailPasswordAuthRepository? emailPassword,
    GuestAuthRepository? guest,
    PasswordRecoveryAuthRepository? passwordRecovery,
    EmailVerificationAuthRepository? emailVerification,
    OneTimeCodeAuthRepository? oneTimeCode,
    ProviderAuthRepository? provider,
  }) {
    return AuthAdapter(
      session: session,
      emailPassword: emailPassword ?? this.emailPassword,
      guest: guest ?? this.guest,
      passwordRecovery: passwordRecovery ?? this.passwordRecovery,
      emailVerification: emailVerification ?? this.emailVerification,
      oneTimeCode: oneTimeCode ?? this.oneTimeCode,
      provider: provider ?? this.provider,
    );
  }
}
