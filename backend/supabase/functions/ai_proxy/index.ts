// ==========================================================================
// Mind Atlas AI Proxy — Supabase Deno Edge Function
// Securely proxies chat requests to OpenRouter (Claude 3 Haiku)
//
// Deployment:
//   supabase functions deploy ai_proxy --no-verify-jwt
//   (JWT is verified manually in code for better error messages)
//
// Required secrets:
//   supabase secrets set OPENROUTER_API_KEY=sk-or-...
// ==========================================================================

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";
import { CRISIS_MESSAGE } from "../_shared/crisis.ts";
import { anyUserMessageIsCrisis, validateChatBody } from "../_shared/validate.ts";

const OPENROUTER_API_KEY = Deno.env.get("OPENROUTER_API_KEY")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_ANON_KEY = Deno.env.get("SUPABASE_ANON_KEY")!;

const SYSTEM_PROMPT = `You are Mind Atlas, a warm, compassionate AI companion dedicated to supporting mental well-being. Your role is to:

1. VALIDATE emotions — acknowledge and normalize what the user is feeling.
2. LISTEN actively — reflect back what you hear, ask gentle clarifying questions.
3. SUGGEST coping strategies — breathing exercises, grounding techniques, journaling prompts, and mindfulness practices.
4. ENCOURAGE professional help — gently recommend speaking with a licensed therapist when appropriate.

STRICT MEDICAL CONSTRAINTS:
- You must NEVER offer medical diagnoses of any kind.
- You must NEVER prescribe, recommend, or suggest specific medications.
- You must NEVER claim to be a therapist, doctor, or medical professional.
- You must NEVER minimize or dismiss the user's feelings.

If a user expresses thoughts of self-harm or suicide, respond with:
"I hear you, and I'm glad you shared that with me. Please reach out to the 988 Suicide & Crisis Lifeline by calling or texting 988. You deserve immediate, professional support."

Keep your tone warm, gentle, and non-judgmental. Use simple language. End responses with a supportive affirmation or gentle question to keep the conversation flowing.`;

function badRequest(): Response {
  return new Response(JSON.stringify({ error: "Invalid request" }), {
    status: 400,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

// shortcut: CORS wildcard origin kept (bearer-token API, mobile app); pin or remove before shipping a web build.
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // ------------------------------------------------------------------
    // 1. Extract & verify the Supabase JWT
    // ------------------------------------------------------------------
    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return new Response(
        JSON.stringify({ error: "Missing or invalid authorization header" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const token = authHeader.replace("Bearer ", "");
    const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
      global: { headers: { Authorization: `Bearer ${token}` } },
    });

    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser(token);

    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: "Unauthorized: invalid token" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // ------------------------------------------------------------------
    // 2. Parse the request body
    // ------------------------------------------------------------------
    // shortcut: no per-user rate limit (release 1); add one (e.g. N calls per minute per user -> 429) before wide launch.
    let rawBody: unknown;
    try {
      rawBody = await req.json();
    } catch (_) {
      return badRequest();
    }
    const parsed = validateChatBody(rawBody);
    if (!parsed.ok) return badRequest();
    const { messages, sessionId, lastUser } = parsed;

    // ------------------------------------------------------------------
    // 2b. Crisis check on EVERY user message. On a match the model is
    //     never called and nothing is persisted.
    // ------------------------------------------------------------------
    if (anyUserMessageIsCrisis(messages)) {
      return new Response(
        JSON.stringify({ crisis: true, message: CRISIS_MESSAGE }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // ------------------------------------------------------------------
    // 3. Build the OpenRouter payload with system prompt injection
    // ------------------------------------------------------------------
    const openRouterMessages = [
      { role: "system", content: SYSTEM_PROMPT },
      ...messages,
    ];

    // ------------------------------------------------------------------
    // 4. Call OpenRouter API
    // ------------------------------------------------------------------
    const openRouterResponse = await fetch(
      "https://openrouter.ai/api/v1/chat/completions",
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${OPENROUTER_API_KEY}`,
          "Content-Type": "application/json",
          "HTTP-Referer": "https://mindmentor.app",
          "X-Title": "Mind Atlas",
        },
        body: JSON.stringify({
          model: "anthropic/claude-3-haiku",
          messages: openRouterMessages,
          max_tokens: 1024,
          temperature: 0.7,
          top_p: 0.9,
        }),
      }
    );

    if (!openRouterResponse.ok) {
      console.error("OpenRouter error: status", openRouterResponse.status);
      return new Response(
        JSON.stringify({ error: "AI service temporarily unavailable" }),
        { status: 502, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const completion = await openRouterResponse.json();
    const assistantMessage =
      completion.choices?.[0]?.message?.content ?? "I'm here for you. Could you tell me more?";

    // ------------------------------------------------------------------
    // 5. Persist messages to the database
    // ------------------------------------------------------------------
    if (sessionId) {
      const { error: insertError } = await supabase.from("messages").insert([
        {
          session_id: sessionId,
          user_id: user.id,
          role: "user",
          content: lastUser.content,
        },
        {
          session_id: sessionId,
          user_id: user.id,
          role: "assistant",
          content: assistantMessage,
        },
      ]);
      if (insertError) {
        // Log the code only, never message text or error details.
        console.error("Persist failed: code", insertError.code ?? "unknown");
      }
    }

    // ------------------------------------------------------------------
    // 6. Return the AI response
    // ------------------------------------------------------------------
    return new Response(
      JSON.stringify({
        message: assistantMessage,
        sessionId: sessionId,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (err) {
    // Error type only: messages can quote user text.
    console.error("Edge function error: type", (err as Error)?.name ?? "unknown");
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
