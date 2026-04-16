import 'dart:io' show Platform;

class EnvConfig {
  /// Base URL of the API depending on the platform.
  /// Android Emulator proxies 10.0.2.2 to the host's localhost.
  /// iOS Simulator uses localhost (127.0.0.1) directly.
  static String get apiBaseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api/v1'; // Default Django Local URL for Android Emulator
    } else {
      return 'http://127.0.0.1:8000/api/v1'; // Default Local URL for iOS / Web
    }
  }
}
