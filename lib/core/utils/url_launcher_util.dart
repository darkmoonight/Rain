import 'package:rain/core/utils/debug_log.dart';
import 'package:url_launcher/url_launcher.dart';

bool isSafeHttpsUrl(String? uri) {
  final value = uri?.trim() ?? '';
  if (value.isEmpty) return false;
  final url = Uri.tryParse(value);
  return url != null && url.scheme == 'https' && url.host.isNotEmpty;
}

/// Only https URLs with a host are opened.
Future<void> openUrl(String uri) async {
  final trimmed = uri.trim();
  if (!isSafeHttpsUrl(trimmed)) {
    debugLogError(
      'openUrl',
      ArgumentError('Unsupported URL scheme or missing host'),
    );
    return;
  }
  final url = Uri.parse(trimmed);
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch $url');
  }
}
