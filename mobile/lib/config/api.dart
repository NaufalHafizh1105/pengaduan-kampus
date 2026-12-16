// =========================================================
//  Konfigurasi API
// =========================================================
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

class ApiConfig {
  // ── GANTI URL INI SAAT DOMAIN SERVER LAB IF SUDAH KELUAR ──
  // Contoh jika pakai domain: 'https://api-pengaduan.labif.ac.id'
  // Contoh jika pakai IP & port: 'http://103.xxx.xxx.xxx:3000'
  // Biarkan kosong ('') jika masih testing di lokal
  static const String productionUrl = '';

  // ── Atur IP komputer di sini (untuk testing lokal HP fisik) ──
  static const String ipKomputer = '192.168.1.10';

  static String get baseUrl {
    // Jika productionUrl sudah diisi, semua platform langsung pakai server Lab IF
    if (productionUrl.isNotEmpty) {
      return productionUrl;
    }

    // Mode development/lokal
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://$ipKomputer:3000';
  }

  // ── Endpoint ──
  static String get register => '$baseUrl/api/auth/register';
  static String get login => '$baseUrl/api/auth/login';
  static String get me => '$baseUrl/api/auth/me';
  static String get pengaduan => '$baseUrl/api/pengaduan';

  // URL lengkap untuk menampilkan foto yang di-upload
  static String fotoUrl(String filename) => '$baseUrl/uploads/$filename';
}
