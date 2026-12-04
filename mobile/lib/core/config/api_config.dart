import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  static const _override = String.fromEnvironment('API_BASE_URL');

  static Uri get baseUri {
    final defaultUrl =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://localhost:8080';
    return Uri.parse(_override.isEmpty ? defaultUrl : _override);
  }
}
