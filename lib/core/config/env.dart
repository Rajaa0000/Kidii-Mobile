/// Values come from `--dart-define-from-file=env/<flavor>.json` (no secrets in the app).
enum Flavor { dev, staging, prod }

class Env {
  static const _flavorName = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'dev',
  );
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://kidii-api.onrender.com/api/v1',
  );
  static const enableLogs = bool.fromEnvironment(
    'ENABLE_LOGS',
    defaultValue: true,
  );

  static Flavor get flavor => Flavor.values.firstWhere(
    (f) => f.name == _flavorName,
    orElse: () => Flavor.dev,
  );
  static bool get isProd => flavor == Flavor.prod;
}
