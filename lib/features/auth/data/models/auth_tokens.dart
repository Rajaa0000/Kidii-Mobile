class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final body = data is Map<String, dynamic> ? data : json;
    final tokens = body['tokens'];
    final values = tokens is Map<String, dynamic> ? tokens : body;
    return AuthTokens(
      accessToken:
          (values['access'] ?? values['access_token'] ?? values['accessToken'])
              as String,
      refreshToken:
          (values['refresh'] ??
                  values['refresh_token'] ??
                  values['refreshToken'])
              as String,
    );
  }
}
