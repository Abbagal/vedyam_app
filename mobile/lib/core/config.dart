/// App-wide configuration.
///
/// Override the API base URL at build/run time with:
///   flutter run --dart-define=API_BASE_URL=https://your-api.onrender.com
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Android emulator reaches host machine via 10.0.2.2.
    // For web/desktop use http://127.0.0.1:8077.
    defaultValue: 'http://10.0.2.2:8077',
  );
}
