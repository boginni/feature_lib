import 'package:feature_auth/feature_auth.dart';

import 'data/custom_email_password_auth.dart';
import 'data/custom_email_verification_auth.dart';
import 'data/custom_guest_auth.dart';
import 'data/custom_one_time_code_auth.dart';
import 'data/custom_password_recovery_auth.dart';
import 'data/custom_provider_auth.dart';
import 'domain/contracts/custom_email_password_backend.dart';
import 'domain/contracts/custom_email_verification_backend.dart';
import 'domain/contracts/custom_guest_backend.dart';
import 'domain/contracts/custom_one_time_code_backend.dart';
import 'domain/contracts/custom_password_recovery_backend.dart';
import 'domain/contracts/custom_provider_backend.dart';

abstract final class CustomAuthAdapter {
  static AuthAdapter create(
    AuthSessionStorage storage,
    AuthTokensSource tokensSource, {
    CustomEmailPasswordBackend? emailPassword,
    CustomGuestBackend? guest,
    CustomPasswordRecoveryBackend? passwordRecovery,
    CustomEmailVerificationBackend? emailVerification,
    CustomOneTimeCodeBackend? oneTimeCode,
    CustomProviderBackend? provider,
  }) {
    final session = StoredAuthSession(storage, tokensSource);

    return AuthAdapter(
      session: session,
      emailPassword: emailPassword == null
          ? null
          : CustomEmailPasswordAuth(emailPassword, session),
      guest: guest == null ? null : CustomGuestAuth(guest, session),
      passwordRecovery: passwordRecovery == null
          ? null
          : CustomPasswordRecoveryAuth(passwordRecovery),
      emailVerification: emailVerification == null
          ? null
          : CustomEmailVerificationAuth(emailVerification, session),
      oneTimeCode: oneTimeCode == null
          ? null
          : CustomOneTimeCodeAuth(oneTimeCode, session),
      provider: provider == null ? null : CustomProviderAuth(provider, session),
    );
  }
}
