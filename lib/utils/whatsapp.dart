import 'phone.dart';

/// Builds the wa.me link for [phone].
///
/// The link intentionally has no pre-filled text.
/// Returns `null` when [phone] is missing or not valid E.164.
Uri? buildWhatsAppUri(String? phone) {
  final digits = whatsAppDigits(phone);
  if (digits == null) {
    return null;
  }

  return Uri.https('wa.me', '/$digits');
}
