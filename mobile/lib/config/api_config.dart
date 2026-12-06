import 'package:flutter/foundation.dart';

class ApiConfig {
  static String _definedBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) {
      return _definedBaseUrl;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        _definedBaseUrl = 'http://10.0.2.2:8080/api';
        return _definedBaseUrl;

      case TargetPlatform.iOS:
        _definedBaseUrl = 'http://localhost:8080/api';
        return _definedBaseUrl;
      
      default:
        return 'http://localhost:8080/api';
    }
  }

  static const Duration connectTimeout = Duration(seconds: 15);
}
