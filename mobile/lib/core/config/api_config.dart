import 'package:flutter/foundation.dart';

/// Konfigurasi alamat dasar REST API CodeIgniter 4.
/// Untuk demo di HP fisik, berikan `--dart-define=API_BASE_URL=http://<IP-Laptop>:8080`.
class ApiConfig {
  ApiConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }

    return 'http://127.0.0.1:8080';
  }
}
