final RegExp _e164Pattern = RegExp(r'^\+[1-9]\d{7,14}$');

/// Whether [value] is a valid E.164 phone number (for example, +5547999999999).
bool isE164Phone(String value) => _e164Pattern.hasMatch(value.trim());

/// Returns the digits of an E.164 phone number for use in wa.me links.
///
/// Returns `null` when [phone] is missing or not valid E.164.
String? whatsAppDigits(String? phone) {
  if (phone == null) {
    return null;
  }

  final value = phone.trim();
  if (!_e164Pattern.hasMatch(value)) {
    return null;
  }

  return value.substring(1);
}
