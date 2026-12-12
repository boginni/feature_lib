import '../contracts/auth_session.dart';
import '../contracts/email_password_auth.dart';
import '../contracts/email_verification_auth.dart';
import '../contracts/guest_auth.dart';
import '../contracts/one_time_code_auth.dart';
import '../contracts/password_recovery_auth.dart';
import '../contracts/provider_auth.dart';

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

  final AuthSession session;
  final EmailPasswordAuth? emailPassword;
  final GuestAuth? guest;
  final PasswordRecoveryAuth? passwordRecovery;
  final EmailVerificationAuth? emailVerification;
  final OneTimeCodeAuth? oneTimeCode;
  final ProviderAuth? provider;

  AuthAdapter copyWith({
    EmailPasswordAuth? emailPassword,
    GuestAuth? guest,
    PasswordRecoveryAuth? passwordRecovery,
    EmailVerificationAuth? emailVerification,
    OneTimeCodeAuth? oneTimeCode,
    ProviderAuth? provider,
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
