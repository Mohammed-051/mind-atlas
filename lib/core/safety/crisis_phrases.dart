// Single source of the crisis phrase list (clinical artefact: changes need the
// reviewer's approval). The Edge Function mirrors it in
// supabase/functions/_shared/crisis.ts.

/// Phrases, stored already normalised.
const crisisPhrases = <String>[
  'suicide',
  'suicidal',
  'self harm',
  'kill myself',
  'killing myself',
  'end my life',
  'ending my life',
  'want to die',
  'wanna die',
  'take my own life',
  'hurt myself',
  'harm myself',
  'better off dead',
  'dont want to live',
  'no reason to live',
  'end it all',
  'do not want to live',
  'wish i was dead',
  'wish i were dead',
];

final _apostrophes = RegExp('[’‘ʼ]');
final _nonAlnum = RegExp(r'[^a-z0-9]+');
// Invisible characters that would split a word: soft hyphen, zero-width and
// directional marks, word joiner, BOM.
final _invisible = RegExp(r'[­​-‏⁠﻿]');

/// Delete invisible characters, lower-case, unify apostrophes then delete them,
/// collapse every other run of non a-z0-9 to one space, trim. Non-Latin text
/// becomes empty and never matches (recorded residual risk).
String normalizeForCrisis(String text) => text
    .replaceAll(_invisible, '')
    .toLowerCase()
    .replaceAll(_apostrophes, "'")
    .replaceAll("'", '')
    .replaceAll(_nonAlnum, ' ')
    .trim();

/// Whole-word, whole-phrase match on the normalised text.
bool containsCrisisPhrase(String text) {
  final padded = ' ${normalizeForCrisis(text)} ';
  return crisisPhrases.any((p) => padded.contains(' $p '));
}
