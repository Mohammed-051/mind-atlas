// Mirror of lib/core/safety/crisis_phrases.dart. Keep both in step: the phrase
// list is a clinical artefact (changes need the reviewer's approval) and a
// parity test compares CRISIS_PHRASES with the Dart list.

// Phrases, stored already normalised.
export const CRISIS_PHRASES: string[] = [
  "suicide",
  "suicidal",
  "self harm",
  "kill myself",
  "killing myself",
  "end my life",
  "ending my life",
  "want to die",
  "wanna die",
  "take my own life",
  "hurt myself",
  "harm myself",
  "better off dead",
  "dont want to live",
  "no reason to live",
  "end it all",
  "do not want to live",
  "wish i was dead",
  "wish i were dead",
];

// Delete invisible characters (U+00AD, U+200B..U+200F, U+2060, U+FEFF), then
// lower-case, unify apostrophes then delete them, collapse every other run of
// non a-z0-9 to one space, trim.
export function normalizeForCrisis(text: string): string {
  return text
    .replace(/[­​-‏⁠﻿]/g, "")
    .toLowerCase()
    .replace(/[’‘ʼ]/g, "'")
    .replace(/'/g, "")
    .replace(/[^a-z0-9]+/g, " ")
    .trim();
}

// Whole-word, whole-phrase match on the normalised text.
export function containsCrisisPhrase(text: string): boolean {
  const padded = ` ${normalizeForCrisis(text)} `;
  return CRISIS_PHRASES.some((p) => padded.includes(` ${p} `));
}

export const CRISIS_MESSAGE =
  "I hear you, and I'm glad you shared that. You can call or text 988 right now. If you are in immediate danger, call 911.";
