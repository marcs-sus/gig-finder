/// App name used in outbound links and messages.
const String appName = 'BicoLocal';

/// Template for the prefilled WhatsApp message.
///
/// `{title}` is replaced with the gig title at runtime.
const String whatsappMessageTemplate =
    'Hi! I saw your gig "{title}" on $appName and I\'m interested. '
    'Can we talk?';

/// Fallback used when a gig has no title.
const String whatsappMessageNoTitle =
    'Hi! I saw your gig on $appName and I\'m interested. Can we talk?';
