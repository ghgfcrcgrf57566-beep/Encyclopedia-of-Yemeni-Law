class AppConfig {
  AppConfig._();

  // Public Vercel API URL. Provider keys remain on the server.
  static const vercelAiBaseUrl = String.fromEnvironment(
    'VERCEL_AI_BASE_URL',
    defaultValue: 'https://yemen-law-gemini-api-li-4e33.vercel.app',
  );

  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
}
