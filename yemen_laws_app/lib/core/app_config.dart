class AppConfig {
  AppConfig._();

  // Public Netlify proxy URL. The provider API key remains on the server.
  static const netlifyAiBaseUrl = String.fromEnvironment(
    'NETLIFY_AI_BASE_URL',
    defaultValue: 'https://agent-6b34989088a223bb705fe2--yemen-law-ai-proxy.netlify.app',
  );


  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
}
