import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/entities/auth_field_error_enum.dart';

class AuthTextsEntity {
  const AuthTextsEntity({
    required this.signIn,
    required this.createAccount,
    required this.email,
    required this.password,
    required this.newPassword,
    required this.confirmPassword,
    required this.showPassword,
    required this.hidePassword,
    required this.forgotPassword,
    required this.iDoNotHaveAnAccount,
    required this.iAlreadyHaveAnAccount,
    required this.signInWithACode,
    required this.continueWithoutAnAccount,
    required this.createAnAccountToKeepYourData,
    required this.recoverPassword,
    required this.enterYourEmailToReceiveAResetLink,
    required this.sendLink,
    required this.checkYourEmail,
    required this.backToSignIn,
    required this.createANewPassword,
    required this.saveNewPassword,
    required this.passwordChanged,
    required this.yourPasswordWasChanged,
    required this.invalidLink,
    required this.thisLinkIsInvalidOrHasExpired,
    required this.verifyYourEmail,
    required this.resendEmail,
    required this.emailSent,
    required this.iVerifiedMyEmail,
    required this.emailNotVerifiedYet,
    required this.emailVerified,
    required this.yourEmailIsVerified,
    required this.continueToTheApp,
    required this.signOut,
    required this.signInToVerifyYourEmail,
    required this.phoneNumber,
    required this.phoneNumberExample,
    required this.enterYourEmailToReceiveACode,
    required this.enterYourPhoneNumberToReceiveACode,
    required this.sendCode,
    required this.code,
    required this.verifyCode,
    required this.resendCode,
    required this.codeSent,
    required this.useAnotherEmail,
    required this.useAnotherPhoneNumber,
    required this.tryAgain,
    required this.continueWithProvider,
    required this.ifXHasAnAccountWeSentAResetLink,
    required this.openTheVerificationLinkSentToX,
    required this.enterTheCodeSentToX,
    required this.failure,
    required this.fieldError,
    this.rememberMe = 'Remember me',
  });

  final String signIn;
  final String createAccount;
  final String email;
  final String password;
  final String newPassword;
  final String confirmPassword;
  final String showPassword;
  final String hidePassword;
  final String forgotPassword;
  final String iDoNotHaveAnAccount;
  final String iAlreadyHaveAnAccount;
  final String signInWithACode;
  final String continueWithoutAnAccount;
  final String createAnAccountToKeepYourData;
  final String recoverPassword;
  final String enterYourEmailToReceiveAResetLink;
  final String sendLink;
  final String checkYourEmail;
  final String backToSignIn;
  final String createANewPassword;
  final String saveNewPassword;
  final String passwordChanged;
  final String yourPasswordWasChanged;
  final String invalidLink;
  final String thisLinkIsInvalidOrHasExpired;
  final String verifyYourEmail;
  final String resendEmail;
  final String emailSent;
  final String iVerifiedMyEmail;
  final String emailNotVerifiedYet;
  final String emailVerified;
  final String yourEmailIsVerified;
  final String continueToTheApp;
  final String signOut;
  final String signInToVerifyYourEmail;
  final String phoneNumber;
  final String phoneNumberExample;
  final String enterYourEmailToReceiveACode;
  final String enterYourPhoneNumberToReceiveACode;
  final String sendCode;
  final String code;
  final String verifyCode;
  final String resendCode;
  final String codeSent;
  final String useAnotherEmail;
  final String useAnotherPhoneNumber;
  final String tryAgain;
  final String Function(String providerName) continueWithProvider;
  final String Function(String email) ifXHasAnAccountWeSentAResetLink;
  final String Function(String email) openTheVerificationLinkSentToX;
  final String Function(String destination) enterTheCodeSentToX;
  final String Function(AuthFailureReasonEnum reason) failure;
  final String Function(AuthFieldErrorEnum error) fieldError;

  /// The sign-in checkbox that keeps the session after the app closes.
  final String rememberMe;
}
