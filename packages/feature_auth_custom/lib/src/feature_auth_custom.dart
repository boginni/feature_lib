import 'package:feature_auth/feature_auth.dart';

import 'data/custom_account_deletion_auth_repository.dart';
import 'data/custom_email_password_auth_repository.dart';
import 'data/custom_email_verification_auth_repository.dart';
import 'data/custom_guest_auth_repository.dart';
import 'data/custom_one_time_code_auth_repository.dart';
import 'data/custom_password_change_auth_repository.dart';
import 'data/custom_password_recovery_auth_repository.dart';
import 'data/custom_profile_auth_repository.dart';
import 'data/custom_provider_auth_repository.dart';
import 'domain/contracts/custom_account_deletion_datasource.dart';
import 'domain/contracts/custom_email_password_datasource.dart';
import 'domain/contracts/custom_email_verification_datasource.dart';
import 'domain/contracts/custom_guest_datasource.dart';
import 'domain/contracts/custom_one_time_code_datasource.dart';
import 'domain/contracts/custom_password_change_datasource.dart';
import 'domain/contracts/custom_password_recovery_datasource.dart';
import 'domain/contracts/custom_profile_datasource.dart';
import 'domain/contracts/custom_provider_datasource.dart';

AuthAdapter createCustomAuthAdapter(
  AuthSessionDatasource storage,
  AuthTokensDatasource tokensDatasource, {
  CustomEmailPasswordDatasource? emailPassword,
  CustomGuestDatasource? guest,
  CustomPasswordRecoveryDatasource? passwordRecovery,
  CustomEmailVerificationDatasource? emailVerification,
  CustomOneTimeCodeDatasource? oneTimeCode,
  CustomProviderDatasource? provider,
  CustomAccountDeletionDatasource? accountDeletion,
  CustomProfileDatasource? profile,
  CustomPasswordChangeDatasource? passwordChange,
}) {
  final session = AuthSessionStore(storage, tokensDatasource);

  return AuthAdapter(
    session: session,
    emailPassword: emailPassword == null
        ? null
        : CustomEmailPasswordAuthRepository(emailPassword, session),
    guest: guest == null ? null : CustomGuestAuthRepository(guest, session),
    passwordRecovery: passwordRecovery == null
        ? null
        : CustomPasswordRecoveryAuthRepository(passwordRecovery),
    emailVerification: emailVerification == null
        ? null
        : CustomEmailVerificationAuthRepository(emailVerification, session),
    oneTimeCode: oneTimeCode == null
        ? null
        : CustomOneTimeCodeAuthRepository(oneTimeCode, session),
    provider: provider == null
        ? null
        : CustomProviderAuthRepository(provider, session),
    accountDeletion: accountDeletion == null
        ? null
        : CustomAccountDeletionAuthRepository(accountDeletion, session),
    profile: profile == null
        ? null
        : CustomProfileAuthRepository(profile, session),
    passwordChange: passwordChange == null
        ? null
        : CustomPasswordChangeAuthRepository(passwordChange, session),
  );
}
