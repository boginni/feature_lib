abstract interface class PhoneVerificationTokenDatasource {
  Future<String> requestRecaptchaToken(String phoneNumber);
}
