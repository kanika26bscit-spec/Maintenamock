class AppConfig {
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Maintenance Scheduler',
  );

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String communityName = String.fromEnvironment(
    'COMMUNITY_NAME',
    defaultValue: 'Oakridge Community',
  );

  static const bool enableMockData = bool.fromEnvironment(
    'ENABLE_MOCK_DATA',
    defaultValue: true,
  );
}
