class AppConfig {
  AppConfig._();

  // Public Netlify proxy URL. The provider API key remains on the server.
  static const netlifyAiBaseUrl = String.fromEnvironment(
    'NETLIFY_AI_BASE_URL',
    defaultValue: 'https://6b348f102b15d533efa334eb--yemen-law-ai-proxy.netlify.app',
  );


  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
}
