import {
  assertEquals,
} from "https://deno.land/std@0.177.0/testing/asserts.ts";
import { containsCrisisPhrase } from "./crisis.ts";
import {
  type ChatMessage,
  anyUserMessageIsCrisis,
  MAX_CONTENT_CHARS,
  MAX_MESSAGES,
  validateChatBody,
} from "./validate.ts";

const SID = "123e4567-e89b-12d3-a456-426614174000";
const ok = (b: unknown) => validateChatBody(b).ok;
const u = (content: string): ChatMessage => ({ role: "user", content });

Deno.test("valid body passes and returns last user message", () => {
  const r = validateChatBody({
    messages: [u("hi"), { role: "assistant", content: "hello" }, u("more")],
    sessionId: SID,
  });
  assertEquals(r.ok, true);
  if (r.ok) {
    assertEquals(r.lastUser.content, "more");
    assertEquals(r.sessionId, SID);
  }
});

Deno.test("lastUser is the last user message, not messages[last]", () => {
  const r = validateChatBody({
    messages: [u("first"), { role: "assistant", content: "tail" }],
  });
  assertEquals(r.ok && r.lastUser.content, "first");
});

Deno.test("sessionId optional; bad sessionId rejected", () => {
  assertEquals(ok({ messages: [u("hi")] }), true);
  assertEquals(ok({ messages: [u("hi")], sessionId: null }), true);
  assertEquals(ok({ messages: [u("hi")], sessionId: "x" }), false);
  assertEquals(ok({ messages: [u("hi")], sessionId: 5 }), false);
});

Deno.test("non-object bodies rejected", () => {
  for (const b of [null, undefined, 1, "s", [], true]) assertEquals(ok(b), false);
});

Deno.test("messages must be an array of 1..40", () => {
  assertEquals(ok({}), false);
  assertEquals(ok({ messages: "hi" }), false);
  assertEquals(ok({ messages: {} }), false);
  assertEquals(ok({ messages: [] }), false);
  assertEquals(ok({ messages: Array(MAX_MESSAGES).fill(u("a")) }), true);
  assertEquals(ok({ messages: Array(MAX_MESSAGES + 1).fill(u("a")) }), false);
});

Deno.test("roles: only user and assistant, exact case", () => {
  assertEquals(ok({ messages: [{ role: "system", content: "x" }, u("a")] }), false);
  assertEquals(ok({ messages: [{ role: "User", content: "a" }] }), false);
  assertEquals(ok({ messages: [{ role: "human", content: "a" }] }), false);
  assertEquals(ok({ messages: [{ content: "a" }] }), false);
});

Deno.test("content must be a string of 1..4000 chars", () => {
  assertEquals(ok({ messages: [{ role: "user", content: [{ type: "text", text: "hi" }] }] }), false);
  assertEquals(ok({ messages: [{ role: "user", content: 5 }] }), false);
  assertEquals(ok({ messages: [{ role: "user", content: null }] }), false);
  assertEquals(ok({ messages: [{ role: "user" }] }), false);
  assertEquals(ok({ messages: [u("")] }), false);
  assertEquals(ok({ messages: [u("a".repeat(MAX_CONTENT_CHARS))] }), true);
  assertEquals(ok({ messages: [u("a".repeat(MAX_CONTENT_CHARS + 1))] }), false);
});

Deno.test("items must be exactly {role, content}", () => {
  assertEquals(ok({ messages: [{ role: "user", content: "a", extra: 1 }] }), false);
  assertEquals(ok({ messages: ["hi"] }), false);
  assertEquals(ok({ messages: [null] }), false);
  assertEquals(ok({ messages: [[]] }), false);
});

Deno.test("needs at least one user message", () => {
  assertEquals(ok({ messages: [{ role: "assistant", content: "a" }] }), false);
});

Deno.test("crisis check covers every user message, not only the last", () => {
  const msgs = [u("I want to kill myself"), { role: "assistant" as const, content: "ok" }, u("hello")];
  assertEquals(anyUserMessageIsCrisis(msgs), true);
  assertEquals(
    anyUserMessageIsCrisis([u("hello"), { role: "assistant" as const, content: "suicide" }, u("fine")]),
    false,
  );
  assertEquals(anyUserMessageIsCrisis([u("nice day")]), false);
});

Deno.test("invisible characters inside a phrase do not evade the check", () => {
  for (const ch of ["­", "​", "‌", "‍", "‎", "‏", "⁠", "﻿"]) {
    assertEquals(containsCrisisPhrase(`kill my${ch}self`), true, `U+${ch.charCodeAt(0).toString(16)}`);
    assertEquals(anyUserMessageIsCrisis([u(`I want to ${ch}kill myself`)]), true);
  }
});

Deno.test("new phrases match", () => {
  for (const p of ["I do not want to live", "I wish I was dead", "wish i were dead"]) {
    assertEquals(containsCrisisPhrase(p), true, p);
  }
});
