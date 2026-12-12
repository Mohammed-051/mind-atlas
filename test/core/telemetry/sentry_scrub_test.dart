import 'package:flutter_test/flutter_test.dart';
import 'package:mindmentor/core/telemetry/sentry_scrub.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('PostgrestException is reduced to type and code', () {
    const row = 'Key (user_id)=(abc) {"mood":"very private note"}';
    final event = SentryEvent(
      throwable: const PostgrestException(
        message: 'duplicate',
        code: '23505',
        details: row,
        hint: row,
      ),
      exceptions: [
        SentryException(
          type: 'PostgrestException',
          value: 'PostgrestException(message: duplicate, details: $row)',
        ),
      ],
    );
    final out = scrub(event);
    expect(out.exceptions!.single.type, 'PostgrestException');
    expect(out.exceptions!.single.value, 'PostgrestException: 23505');
    expect(out.exceptions!.single.value, isNot(contains('private')));
  });

  test('FunctionException keeps only status', () {
    final out = scrub(SentryEvent(
      throwable: const FunctionException(status: 500, details: 'body text'),
      exceptions: [
        SentryException(type: 'FunctionException', value: 'body text'),
      ],
    ));
    expect(out.exceptions!.single.value, 'FunctionException: 500');
  });

  test('any other exception keeps only its type', () {
    final event = SentryEvent(
      throwable: const FormatException('Unexpected char in "I feel so low"'),
      exceptions: [
        SentryException(
          type: 'FormatException',
          value: 'FormatException: Unexpected char in "I feel so low"',
        ),
      ],
    );
    final out = scrub(event);
    expect(out.exceptions!.single.type, 'FormatException');
    expect(out.exceptions!.single.value, 'FormatException');
    expect(out.exceptions!.single.value, isNot(contains('low')));
  });

  test('message is dropped', () {
    final out = scrub(SentryEvent(message: SentryMessage('user said private')));
    expect(out.message?.formatted ?? '', isEmpty);
  });

  test('breadcrumbs are dropped', () {
    final out = scrub(SentryEvent(
      breadcrumbs: [
        Breadcrumb(message: 'GET /rest/v1/moods?user_id=eq.abc'),
      ],
    ));
    expect(out.breadcrumbs ?? [], isEmpty);
  });

  test('event.request data is dropped', () {
    final out = scrub(SentryEvent(
      request: SentryRequest(
        url: 'https://x.supabase.co/rest/v1/moods',
        data: {'note': 'private'},
      ),
    ));
    expect(out.request?.toJson() ?? {}, isEmpty);
  });
}
