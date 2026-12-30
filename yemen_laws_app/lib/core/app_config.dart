class AppConfig {
  AppConfig._();

  // عنوان خادم الوساطة على Render. مفتاح OpenRouter لا يوجد داخل التطبيق.
  static const legalAiBaseUrl = String.fromEnvironment(
    'LEGAL_AI_BASE_URL',
    defaultValue: 'https://yemen-law-openrouter-api.onrender.com',
  );

  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.2',
  );
}
