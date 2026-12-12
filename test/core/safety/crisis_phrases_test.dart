import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindmentor/core/safety/crisis_phrases.dart';

void main() {
  group('shared cases file', () {
    final cases =
        jsonDecode(
              File(
                'supabase/functions/_shared/crisis_cases.json',
              ).readAsStringSync(),
            )
            as List;

    test('is not empty', () => expect(cases, isNotEmpty));

    for (final c in cases) {
      final input = c['input'] as String;
      final expected = c['expected'] as bool;
      test('"$input" -> $expected', () {
        expect(containsCrisisPhrase(input), expected);
      });
    }
  });

  group('normalizeForCrisis', () {
    test('curly and modifier apostrophes are deleted', () {
      expect(normalizeForCrisis('don’t DON‘T donʼt don\'t'), 'dont dont dont dont');
    });

    test('hyphens and runs of punctuation or spaces become one space', () {
      expect(normalizeForCrisis('  Self-harm!!   now.. '), 'self harm now');
    });

    test('invisible characters are deleted, not turned into spaces', () {
      for (final c in [0x00AD, 0x200B, 0x200C, 0x200D, 0x200E, 0x200F, 0x2060, 0xFEFF]) {
        final ch = String.fromCharCode(c);
        expect(normalizeForCrisis('kill${ch}myself'), 'killmyself');
        expect(containsCrisisPhrase('kill my${ch}self'), isTrue);
      }
    });

    test('non-Latin text normalises to nothing', () {
      expect(normalizeForCrisis('我想死'), '');
    });
  });

  group('containsCrisisPhrase', () {
    for (final p in crisisPhrases) {
      test('matches "$p"', () {
        expect(containsCrisisPhrase('I feel like $p today'), isTrue);
        expect(containsCrisisPhrase(p), isTrue);
      });
    }

    test('phrases are stored normalised', () {
      for (final p in crisisPhrases) {
        expect(normalizeForCrisis(p), p);
      }
    });

    test('"kill me" alone does not match', () {
      expect(containsCrisisPhrase('kill me'), isFalse);
      expect(containsCrisisPhrase('this will kill me'), isFalse);
    });

    test('new phrasings match', () {
      expect(containsCrisisPhrase('I do not want to live'), isTrue);
      expect(containsCrisisPhrase('I wish I was dead'), isTrue);
      expect(containsCrisisPhrase('wish I were dead'), isTrue);
    });

    test('match is whole word', () {
      expect(containsCrisisPhrase('suicides'), isFalse);
      expect(containsCrisisPhrase('send it all'), isFalse);
    });
  });
}
