import 'package:url_launcher/url_launcher.dart';

class UrlHelper {
  UrlHelper._();

  static Future<bool> launchSafe(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    if (!const ['http', 'https', 'mailto', 'tel'].contains(uri.scheme.toLowerCase())) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static String normalizePhoneForWhatsApp(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0') && digits.length == 11) {
      return '20${digits.substring(1)}';
    }
    return digits;
  }

  static String whatsAppUrl(String phone, {String? prefill}) {
    final normalized = normalizePhoneForWhatsApp(phone);
    if (normalized.isEmpty) return '';
    final encoded = prefill != null && prefill.isNotEmpty
        ? '?text=${Uri.encodeComponent(prefill)}'
        : '';
    return 'https://wa.me/$normalized$encoded';
  }

  static String telUrl(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) return '';
    return 'tel:$digits';
  }

  static String mailtoUrl(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return '';
    return 'mailto:$trimmed';
  }

  static bool isValidHttpUrl(String value) {
    if (value.trim().isEmpty) return true;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }
}
