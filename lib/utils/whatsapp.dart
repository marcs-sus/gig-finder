import '../constants/whatsapp.dart';
import 'phone.dart';

/// Builds the prefilled WhatsApp message for [title].
String buildWhatsAppMessage(String? title) {
  final clean = title?.trim() ?? '';
  if (clean.isEmpty) {
    return whatsappMessageNoTitle;
  }

  return whatsappMessageTemplate.replaceAll('{title}', clean);
}

/// Builds the wa.me link for [phone], pre-filling the conversation with the
/// gig [title].
///
/// Returns `null` when [phone] is missing or not valid E.164.
Uri? buildWhatsAppUri(String? phone, {String? title}) {
  final digits = whatsAppDigits(phone);
  if (digits == null) {
    return null;
  }

  return Uri.https('wa.me', '/$digits', {'text': buildWhatsAppMessage(title)});
}
