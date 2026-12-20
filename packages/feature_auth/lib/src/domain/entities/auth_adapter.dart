import '../contracts/account_deletion_auth_repository.dart';
import '../contracts/auth_session_repository.dart';
import '../contracts/email_password_auth_repository.dart';
import '../contracts/email_verification_auth_repository.dart';
import '../contracts/guest_auth_repository.dart';
import '../contracts/one_time_code_auth_repository.dart';
import '../contracts/password_change_auth_repository.dart';
import '../contracts/password_recovery_auth_repository.dart';
import '../contracts/profile_auth_repository.dart';
import '../contracts/provider_auth_repository.dart';
import '../contracts/remember_session_auth_repository.dart';

class AuthAdapter {
  const AuthAdapter({
    required this.session,
    this.emailPassword,
    this.guest,
    this.passwordRecovery,
    this.emailVerification,
    this.oneTimeCode,
    this.provider,
    this.accountDeletion,
    this.profile,
    this.passwordChange,
    this.rememberSession,
    this.isDebugMode = false,
  });

  final AuthSessionRepository session;
  final EmailPasswordAuthRepository? emailPassword;
  final GuestAuthRepository? guest;
  final PasswordRecoveryAuthRepository? passwordRecovery;
  final EmailVerificationAuthRepository? emailVerification;
  final OneTimeCodeAuthRepository? oneTimeCode;
  final ProviderAuthRepository? provider;
  final AccountDeletionAuthRepository? accountDeletion;

  /// Lets the user change their name; null hides the row in the settings.
  final ProfileAuthRepository? profile;

  /// Changes the password in the app; null makes the settings send the reset
  /// link instead.
  final PasswordChangeAuthRepository? passwordChange;

  /// Offers "Remember me" on the sign-in screen; null hides it, and every session is kept.
  final RememberSessionAuthRepository? rememberSession;

  /// Shows every failure's full detail under the auth screens' error message, and logs it with its stack
  /// trace. For setting a project up; keep it off in releases, where users see only the friendly text.
  final bool isDebugMode;

  AuthAdapter copyWith({
    EmailPasswordAuthRepository? emailPassword,
    GuestAuthRepository? guest,
    PasswordRecoveryAuthRepository? passwordRecovery,
    EmailVerificationAuthRepository? emailVerification,
    OneTimeCodeAuthRepository? oneTimeCode,
    ProviderAuthRepository? provider,
    AccountDeletionAuthRepository? accountDeletion,
    ProfileAuthRepository? profile,
    PasswordChangeAuthRepository? passwordChange,
    RememberSessionAuthRepository? rememberSession,
    bool? isDebugMode,
  }) {
    return AuthAdapter(
      session: session,
      emailPassword: emailPassword ?? this.emailPassword,
      guest: guest ?? this.guest,
      passwordRecovery: passwordRecovery ?? this.passwordRecovery,
      emailVerification: emailVerification ?? this.emailVerification,
      oneTimeCode: oneTimeCode ?? this.oneTimeCode,
      provider: provider ?? this.provider,
      accountDeletion: accountDeletion ?? this.accountDeletion,
      profile: profile ?? this.profile,
      passwordChange: passwordChange ?? this.passwordChange,
      rememberSession: rememberSession ?? this.rememberSession,
      isDebugMode: isDebugMode ?? this.isDebugMode,
    );
  }
}
