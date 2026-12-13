import 'package:url_launcher/url_launcher.dart';

/// Mở link ngoài (gọi điện, Zalo, Google Maps) an toàn trên cả web và mobile.
Future<void> openExternal(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Trình duyệt chặn popup hoặc thiết bị không hỗ trợ: bỏ qua.
  }
}
