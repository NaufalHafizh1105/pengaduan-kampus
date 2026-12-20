
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

class ApiConfig {
  // URL backend production
  static const String productionUrl =
      'https://api.pengaduan-kampus.xyz';

  // IP komputer untuk testing lokal
  static const String ipKomputer = '192.168.1.10';

  static String get baseUrl {
    if (productionUrl.isNotEmpty) {
      return productionUrl;
    }

    if (kIsWeb) return 'http://localhost:3000';

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }

    return 'http://$ipKomputer:3000';
  }

  // Endpoint API
  static String get register => '$baseUrl/api/auth/register';
  static String get login => '$baseUrl/api/auth/login';
  static String get me => '$baseUrl/api/auth/me';
  static String get pengaduan => '$baseUrl/api/pengaduan';

  // URL foto
  static String fotoUrl(String filename) =>
      '$baseUrl/uploads/$filename';
}
