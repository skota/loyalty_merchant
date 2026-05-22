class AppConfig {
  static const String appName = 'Masa & Flame';
  static const String serverUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: 'http://localhost:4000',
  );
  static const String apiBearerToken = String.fromEnvironment(
    'API_BEARER_TOKEN',
    defaultValue: 'secret123',
  );

  static Uri apiUri(String path) => Uri.parse('$serverUrl$path');
}
