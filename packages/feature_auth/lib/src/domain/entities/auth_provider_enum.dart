enum AuthProviderEnum {
  google('Google'),
  apple('Apple'),
  facebook('Facebook'),
  github('GitHub'),
  microsoft('Microsoft');

  const AuthProviderEnum(this.brandName);

  final String brandName;
}
