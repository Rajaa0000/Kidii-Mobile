import 'package:dio/dio.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/features/auth/data/models/auth_tokens.dart';

/// Talks to the API only. No state, no error mapping (the repository does that).
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> login(
    String email,
    String password,
    String deviceId,
  ) async {
    final res = await _dio.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password, 'device_id': deviceId},
    );
    final response = res.data as Map<String, dynamic>;
    return response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response;
  }

  Future<void> signup(String email, String password, String deviceId) async {
    await _dio.post(
      ApiEndpoints.signup,
      data: {
        'email': email,
        'password': password,
        'accept_terms': true,
        'device_id': deviceId,
      },
    );
  }

  Future<AuthTokens> verifySignup(
    String email,
    String code,
    String deviceId,
  ) async {
    final res = await _dio.post(
      ApiEndpoints.signupVerify,
      data: {'email': email, 'code': code, 'device_id': deviceId},
    );
    return AuthTokens.fromJson(res.data as Map<String, dynamic>);
  }

  Future<AuthTokens> verifyLogin(
    String email,
    String code,
    String deviceId,
  ) async {
    final res = await _dio.post(
      ApiEndpoints.loginVerify,
      data: {'email': email, 'code': code, 'device_id': deviceId},
    );
    return AuthTokens.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> resendCode(String email, String purpose) async {
    await _dio.post(
      ApiEndpoints.resendCode,
      data: {'email': email, 'purpose': purpose},
    );
  }

  Future<SessionCheck> checkSession(String access, String? refresh) async {
    final res = await _dio.get(
      ApiEndpoints.session,
      options: Options(
        headers: {
          'Authorization': 'Bearer $access',
          if (refresh != null) 'X-Refresh-Token': refresh,
        },
      ),
    );
    final response = res.data as Map<String, dynamic>;
    final data = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response;
    final tokenBody =
        response.containsKey('tokens') ||
            response.containsKey('access') ||
            response.containsKey('access_token')
        ? response
        : data;
    final tokens =
        tokenBody.containsKey('tokens') ||
            tokenBody.containsKey('access') ||
            tokenBody.containsKey('access_token')
        ? AuthTokens.fromJson(tokenBody)
        : null;
    return SessionCheck(session: ParentSession.fromJson(data), tokens: tokens);
  }

  Future<void> setLanguage(String language) async {
    await _dio.patch(ApiEndpoints.me, data: {'language': language});
  }

  Future<ParentSession> fetchProfile() async {
    final response = await _dio.get(ApiEndpoints.me);
    final body = response.data as Map<String, dynamic>;
    final profile = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    return ParentSession.fromJson(profile);
  }

  Future<void> logout(String? refresh) async {
    await _dio.post(
      ApiEndpoints.logout,
      data: {if (refresh != null) 'refresh': refresh},
    );
  }
}

class SessionCheck {
  const SessionCheck({required this.session, this.tokens});

  final ParentSession session;
  final AuthTokens? tokens;
}

class ParentSession {
  const ParentSession({
    this.userId,
    this.email,
    this.phoneNumber,
    this.language,
    this.kindergartenName,
    this.kindergartenPhone,
    this.breakfast = false,
    this.lunch = false,
    this.dinner = false,
    this.workDays = const {},
    this.startWorkTime,
    this.endWorkTime,
    this.isActive = true,
    this.kindergartenIsActive = true,
  });

  final String? userId;
  final String? email;
  final String? phoneNumber;
  final String? language;
  final String? kindergartenName;
  final String? kindergartenPhone;
  final bool breakfast;
  final bool lunch;
  final bool dinner;
  final Set<int> workDays;
  final String? startWorkTime;
  final String? endWorkTime;
  final bool isActive;
  final bool kindergartenIsActive;

  factory ParentSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json['parent'] is Map<String, dynamic>
        ? json['parent'] as Map<String, dynamic>
        : json['profile'] is Map<String, dynamic>
        ? json['profile'] as Map<String, dynamic>
        : json;
    final kindergarten = json['kindergarten'] is Map<String, dynamic>
        ? json['kindergarten'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final workDaysJson = kindergarten['work_days'];
    final enabledMeals = kindergarten['enabled_meals'];
    final workDays = workDaysJson is List
        ? workDaysJson.map(_weekdayNumber).whereType<int>().toSet()
        : _workDaysFromFields(kindergarten);
    return ParentSession(
      userId: user['id']?.toString(),
      email: user['email'] as String?,
      phoneNumber: (user['phone_number'] ?? user['phone']) as String?,
      language: user['language'] as String?,
      kindergartenName: kindergarten['name'] as String?,
      kindergartenPhone: kindergarten['phone'] as String?,
      breakfast:
          kindergarten['breakfast'] == true ||
          (enabledMeals is List && enabledMeals.contains('breakfast')),
      lunch:
          kindergarten['lunch'] == true ||
          (enabledMeals is List && enabledMeals.contains('lunch')),
      dinner:
          kindergarten['dinner'] == true ||
          (enabledMeals is List && enabledMeals.contains('dinner')),
      workDays: workDays,
      startWorkTime: kindergarten['start_work_time'] as String?,
      endWorkTime: kindergarten['end_work_time'] as String?,
      isActive: _isActive(user['is_active'] ?? user['status']),
      kindergartenIsActive: _isActive(
        kindergarten['is_active'] ?? kindergarten['status'],
      ),
    );
  }

  static bool _isActive(Object? value) {
    if (value == false) return false;
    if (value is String) return value.toLowerCase() == 'active';
    return true;
  }

  static int? _weekdayNumber(Object? value) {
    if (value is int && value >= 0 && value <= 6) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static Set<int> _workDaysFromFields(Map<String, dynamic> kindergarten) {
    const names = [
      'work_sunday',
      'work_monday',
      'work_tuesday',
      'work_wednesday',
      'work_thursday',
      'work_friday',
      'work_saturday',
    ];
    return {
      for (var index = 0; index < names.length; index++)
        if (kindergarten[names[index]] == true) index,
    };
  }
}
