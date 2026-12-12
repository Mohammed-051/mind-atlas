// Pure request validation for ai_proxy. No Deno or network APIs, so it is
// testable in isolation. Anything unexpected is a plain failure: the caller
// returns a generic 400 and never echoes the input.
import { containsCrisisPhrase } from "./crisis.ts";

export const MAX_MESSAGES = 40;
export const MAX_CONTENT_CHARS = 4000;

export type ChatMessage = { role: "user" | "assistant"; content: string };

export type ParsedBody =
  | { ok: true; messages: ChatMessage[]; sessionId?: string; lastUser: ChatMessage }
  | { ok: false };

const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function isPlainObject(v: unknown): v is Record<string, unknown> {
  return typeof v === "object" && v !== null && !Array.isArray(v);
}

// body: { messages: [{role, content}] (1..40), sessionId?: uuid string }.
// Each message is exactly {role: "user"|"assistant", content: 1..4000 chars}.
// Needs at least one user message. Unknown top-level keys are ignored; the
// function never forwards them.
export function validateChatBody(body: unknown): ParsedBody {
  if (!isPlainObject(body)) return { ok: false };
  const { messages, sessionId } = body;

  if (!Array.isArray(messages)) return { ok: false };
  if (messages.length < 1 || messages.length > MAX_MESSAGES) return { ok: false };

  const clean: ChatMessage[] = [];
  for (const m of messages) {
    if (!isPlainObject(m)) return { ok: false };
    const keys = Object.keys(m);
    if (keys.length !== 2 || !("role" in m) || !("content" in m)) {
      return { ok: false };
    }
    if (m.role !== "user" && m.role !== "assistant") return { ok: false };
    if (typeof m.content !== "string") return { ok: false };
    if (m.content.length < 1 || m.content.length > MAX_CONTENT_CHARS) {
      return { ok: false };
    }
    clean.push({ role: m.role, content: m.content });
  }

  let sid: string | undefined;
  if (sessionId !== undefined && sessionId !== null) {
    if (typeof sessionId !== "string" || !UUID_RE.test(sessionId)) {
      return { ok: false };
    }
    sid = sessionId;
  }

  let lastUser: ChatMessage | undefined;
  for (let i = clean.length - 1; i >= 0; i--) {
    if (clean[i].role === "user") {
      lastUser = clean[i];
      break;
    }
  }
  if (!lastUser) return { ok: false };

  return { ok: true, messages: clean, sessionId: sid, lastUser };
}

// True if ANY user message in the (validated) array matches a crisis phrase.
export function anyUserMessageIsCrisis(messages: ChatMessage[]): boolean {
  return messages.some((m) => m.role === "user" && containsCrisisPhrase(m.content));
}
