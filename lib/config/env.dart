class Env {
  static Future<void> init() async {
    // No-op in test/simulator environment
  }

  static String get webBaseUrl => 'http://localhost:3000';

  static bool hasEnv(String key) => false;

  static String getEnv(String key, {String defaultValue = ''}) => defaultValue;
}
