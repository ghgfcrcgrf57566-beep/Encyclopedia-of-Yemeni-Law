class AppConfig {
  AppConfig._();

  // Public Netlify proxy URL. The provider API key remains on the server.
  static const netlifyAiBaseUrl = String.fromEnvironment(
    'NETLIFY_AI_BASE_URL',
    defaultValue: 'https://6b348f102b15d533efa334eb--yemen-law-ai-proxy.netlify.app',
  );

  // Retained for backward-compatible build configurations; not used by the
  // legal assistant after migration to the server-side proxy.
  static const geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.8-flash',
  );

  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
}
