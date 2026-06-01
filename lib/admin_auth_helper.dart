import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Shared secret between Flutter app and web dashboard.
/// Must match ADMIN_HMAC_SECRET in js/config.js
const _secret = 'pahlawan-malang-admin-2025';

/// Generates a signed URL for the admin dashboard.
/// The signature is HMAC-SHA256(email + ':' + timestamp, secret).
String buildAdminDashboardUrl(String baseUrl, String email) {
  final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final message = '$email:$ts';
  final key = utf8.encode(_secret);
  final msg = utf8.encode(message);
  final sig = Hmac(sha256, key).convert(msg).toString();

  final base = baseUrl.replaceAll(RegExp(r'/$'), '');
  return '$base/?email=${Uri.encodeComponent(email)}&ts=$ts&sig=$sig';
}
