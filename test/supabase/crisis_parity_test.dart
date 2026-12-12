import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('crisis.ts phrase array equals the Dart list', () {
    final src = File('supabase/functions/_shared/crisis.ts').readAsStringSync();
    final block = RegExp(
      r'CRISIS_PHRASES[^=]*=\s*\[(.*?)\]\s*;',
      dotAll: true,
    ).firstMatch(src);
    expect(block, isNotNull, reason: 'CRISIS_PHRASES array not found');
    final ts = RegExp(
      r'"([^"]*)"',
    ).allMatches(block!.group(1)!).map((m) => m.group(1)!).toList();

    final dartSrc = File('lib/core/safety/crisis_phrases.dart')
        .readAsStringSync();
    final dartBlock = RegExp(
      r'crisisPhrases\s*=\s*<String>\[(.*?)\];',
      dotAll: true,
    ).firstMatch(dartSrc);
    expect(dartBlock, isNotNull);
    final dart = RegExp(
      r"'([^']*)'",
    ).allMatches(dartBlock!.group(1)!).map((m) => m.group(1)!).toList();

    expect(ts, isNotEmpty);
    expect(ts, dart);
  });

  test('the two ai_proxy/index.ts copies are byte-identical', () {
    final a = File('supabase/functions/ai_proxy/index.ts').readAsBytesSync();
    final b = File(
      'backend/supabase/functions/ai_proxy/index.ts',
    ).readAsBytesSync();
    expect(b, a);
  });
}
