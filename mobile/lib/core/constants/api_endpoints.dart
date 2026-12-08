import 'package:flutter/foundation.dart';

class ApiEndpoints {
  // Ganti baseUrl sesuai platform:
  // - Chrome Web / Desktop: 127.0.0.1:8000
  // - Android Emulator: 10.0.2.2:8000
  // - Real Device: IP LAN (misal 192.168.1.xxx:8000)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/v1';
    }
    return 'http://10.0.2.2:8000/api/v1';
  }

  static String get predictHarvest => '$baseUrl/predict/harvest';
  static String get consultChat => '$baseUrl/consultation/chat';
  static String get syncData => '$baseUrl/sync/records';
  static String get articles => '$baseUrl/veterinary/guidelines';
}

