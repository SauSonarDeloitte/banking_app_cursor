/// Environment and app configuration.
class AppConfig {
  AppConfig({
    this.apiBaseUrl = 'https://api.example.com',
    this.environment = 'dev',
  });

  final String apiBaseUrl;
  final String environment;

  bool get isProduction => environment == 'prod';
}
