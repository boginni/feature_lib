import '../entities/auth_field_error_enum.dart';

class AuthFieldsFormat {
  const AuthFieldsFormat({this.minimumPasswordLength = 6});

  final int minimumPasswordLength;

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _internationalPhonePattern = RegExp(r'^\+[1-9]\d{6,14}$');
  static final _phoneSeparators = RegExp(r'[\s().-]');

  String normalizePhoneNumber(String phoneNumber) =>
      phoneNumber.replaceAll(_phoneSeparators, '');

  Set<AuthFieldErrorEnum> validateEmail(String email) {
    final isEmailMalformed = !_emailPattern.hasMatch(email);

    return {
      if (isEmailMalformed) AuthFieldErrorEnum.invalidEmail,
    };
  }

  Set<AuthFieldErrorEnum> validatePhoneNumber(String phoneNumber) {
    final isPhoneNumberMalformed = !_internationalPhonePattern.hasMatch(
      phoneNumber,
    );

    return {
      if (isPhoneNumberMalformed) AuthFieldErrorEnum.invalidPhoneNumber,
    };
  }

  Set<AuthFieldErrorEnum> validateExistingPassword(String password) {
    return {
      if (password.isEmpty) AuthFieldErrorEnum.passwordCannotBeEmpty,
    };
  }

  Set<AuthFieldErrorEnum> validateNewPassword(
    String password,
    String confirmation,
  ) {
    return {
      if (password.length < minimumPasswordLength)
        AuthFieldErrorEnum.passwordTooShort,
      if (password != confirmation) AuthFieldErrorEnum.passwordsDoNotMatch,
    };
  }

  Set<AuthFieldErrorEnum> validateCode(String code) {
    return {
      if (code.isEmpty) AuthFieldErrorEnum.codeCannotBeEmpty,
    };
  }
}
