/// Emergency contacts shown on the emergency screen (United States).
///
/// The URIs are safety-critical: tests pin them exactly.
class EmergencyContact {
  final String id;
  final String title;
  final String subtitle;
  final Uri uri;

  /// The number to show as selectable text when the phone cannot open [uri].
  final String number;

  /// Shown when the launch returns false or throws.
  final String fallbackMessage;

  const EmergencyContact({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.uri,
    required this.number,
    required this.fallbackMessage,
  });
}

class EmergencyContacts {
  const EmergencyContacts._();

  static final call988 = EmergencyContact(
    id: 'call988',
    title: 'Call 988',
    subtitle: 'Suicide and Crisis Lifeline, free, 24/7',
    uri: Uri.parse('tel:988'),
    number: '988',
    fallbackMessage: 'This phone could not open the call. Dial 988.',
  );

  static final text988 = EmergencyContact(
    id: 'text988',
    title: 'Text 988',
    subtitle: 'Message the Lifeline, free, 24/7',
    uri: Uri.parse('sms:988'),
    number: '988',
    fallbackMessage: 'This phone could not open messages. Text 988.',
  );

  static final text741741 = EmergencyContact(
    id: 'text741741',
    title: 'Text HOME to 741741',
    subtitle: 'Crisis Text Line counselor, free, 24/7',
    uri: Uri.parse('sms:741741?body=HOME'),
    number: '741741',
    fallbackMessage:
        'This phone could not open messages. Text HOME to 741741.',
  );

  static final call911 = EmergencyContact(
    id: 'call911',
    title: 'Call 911',
    subtitle: 'If you are in immediate danger',
    uri: Uri.parse('tel:911'),
    number: '911',
    fallbackMessage: 'This phone could not open the call. Dial 911.',
  );

  /// Display order on the screen.
  static final all = <EmergencyContact>[
    call988,
    text988,
    text741741,
    call911,
  ];

  static const usLabel = 'These numbers are for the United States.';
  static const helplineLinkLabel = 'Outside the US: findahelpline.com';
  static const helplineHost = 'findahelpline.com';
  static final helplineUri = Uri.parse('https://findahelpline.com');
  static const helplineFallbackMessage =
      'This phone could not open the link. Go to findahelpline.com.';
}
