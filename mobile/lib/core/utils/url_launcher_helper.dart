import 'url_launcher_stub.dart'
    if (dart.library.html) 'url_launcher_web.dart';

class UrlHelper {
  static void openUrl(String url) {
    try {
      openBrowserUrl(url);
    } catch (_) {}
  }

  static void openWhatsApp({
    required String phone,
    required String message,
  }) {
    // Normalisasi nomor telepon (hapus +, -, spasi, dll)
    String cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }
    final encodedMsg = Uri.encodeComponent(message);
    final url = 'https://wa.me/$cleanPhone?text=$encodedMsg';
    openUrl(url);
  }
}
