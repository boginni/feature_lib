abstract interface class PhoneVerificationTokenSource {
  Future<String> requestRecaptchaToken(String phoneNumber);
}
