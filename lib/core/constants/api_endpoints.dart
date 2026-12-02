/// Every backend path in one place. Keep in sync with docs/API_CONTRACT.md and the kidii-api repository.
abstract final class ApiEndpoints {
  static const register = '/auth/register';
  static const verifyCode = '/auth/verify-code';
  static const resendCode = '/auth/resend-code';
  static const login = '/auth/login';
  static const refresh = '/auth/refresh';
  static const logout = '/auth/logout';
  static const authPrefix = '/auth/'; // calls under this prefix never get the access token or a refresh retry
  static const myChildren = '/parents/me/children';
  static const devices = '/devices';
}
