/// Every backend path in one place. Keep in sync with docs/API_CONTRACT.md and the kidii-api repository.
abstract final class ApiEndpoints {
  static const login = '/auth/login/';
  static const session = '/auth/session/';
  static const refresh = '/auth/token/refresh/';
  static const logout = '/auth/logout/';
  static const me = '/me/';
  static const devices = '/devices';
  static const parentChildren = '/parent/children/';
  static const authPrefix = '/auth/';

  static String childHome(String childId) => '/parent/children/$childId/home/';
  static String childAttendance(String childId) =>
      '/parent/children/$childId/attendance/';
  static String childMeals(String childId) =>
      '/parent/children/$childId/meals/';
  static String childTimetable(String childId) =>
      '/parent/children/$childId/timetable/';
  static String childRestrictions(String childId) =>
      '/parent/children/$childId/restrictions/';
  static String restriction(String childId, String restrictionId) =>
      '${childRestrictions(childId)}$restrictionId/';
}
