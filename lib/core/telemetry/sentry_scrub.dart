import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Sentry `beforeSend`, allow-list: for every exception keep only the type
/// (plus code/status for Supabase errors) and drop the value text, which can
/// quote user or AI text. Message and breadcrumbs are dropped; request data is
/// always dropped.
SentryEvent scrub(SentryEvent event) {
  final t = event.throwable;
  final code = switch (t) {
    PostgrestException() => t.code,
    FunctionException() => '${t.status}',
    _ => null,
  };
  final exceptions = event.exceptions?.map((e) {
    final keepCode = e.type == 'PostgrestException' ||
        e.type == 'FunctionException';
    return e.copyWith(
      value: keepCode && code != null ? '${e.type}: $code' : e.type,
    );
  }).toList();
  // copyWith cannot null fields; empty values serialise to nothing.
  return event.copyWith(
    exceptions: exceptions,
    request: SentryRequest(),
    message: SentryMessage(''),
    breadcrumbs: const [],
  );
}
