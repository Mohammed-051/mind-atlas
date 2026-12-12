# MindMentor Architecture

Welcome to the MindMentor codebase. This document maps out the architecture, data flow, and key integration points to ensure consistent development.

## 📁 Directory Structure

```text
MindMentor/
├── lib/
│   ├── main.dart                 # App entry point, Sentry init, Theme configuration
│   ├── core/                     # Foundational architecture
│   │   ├── models/               # Immutable data models (MoodLog, ChatMessage)
│   │   ├── providers/            # Global providers (AuthNotifier, ErrorReporter, Supabase)
│   │   ├── routing/              # GoRouter configuration & guards
│   │   └── theme/                # AppTheme, AppColors (Light/Dark mode)
│   ├── features/                 # Feature-based modular structure
│   │   ├── auth/                 # Login & Registration screens
│   │   ├── chat/                 # AI Chat UI, Crisis Protocol, ChatNotifier
│   │   ├── emergency/            # 988 Lifeline resources screen
│   │   ├── insights/             # Monthly mood calendar and trends
│   │   ├── mood/                 # Home screen and MoodLogsNotifier
│   │   └── onboarding/           # First-time user 3-slide flow
│   └── shared/                   # Reusable UI components
│       └── widgets/              # GlassCard, PillButton, AppShell (Bottom Nav)
├── supabase/
│   ├── functions/                # Edge Functions
│   │   └── ai_proxy/             # Deno proxy for OpenRouter API
│   └── migrations/               # PostgreSQL schema & RLS policies
└── test/                         # Unit and Widget tests
    ├── helpers/                  # test_helpers.dart (Mock definitions & Riverpod overrides)
    ├── core/models/              # Serialization tests
    ├── features/                 # Provider logic tests (ChatNotifier, Crisis Protocol)
    └── shared/widgets/           # Component rendering tests (PillButton, etc.)
```

## 🔄 Data Flow Diagram: Chat Message Lifecycle

The chat feature uses an optimistic UI update pattern combined with Edge Function persistence.

1. **User Input & Crisis Check**: User types a message or taps a chip. `ChatNotifier.sendMessage()` runs the crisis check first, before any network call. If detected, it locks the chat and the screen routes to `/emergency`. See "Crisis protocol (Release 1)".
2. **Optimistic UI Update**: If safe, `ChatNotifier.sendMessage()` creates a local `ChatMessage` and immediately adds it to the UI state.
3. **Edge Function Invocation**: The client calls `Supabase.functions.invoke('ai_proxy')`, passing the message history and session ID. The Supabase SDK automatically attaches the user's JWT.
4. **Backend Processing (Deno proxy)**: 
   - Verifies the user's JWT, validates the body, then runs the crisis check on every user message (see "Crisis protocol (Release 1)").
   - Saves the user's message to the `messages` table in PostgreSQL.
   - Forwards the conversation to OpenRouter/Claude 3 Haiku.
   - Receives the AI response and saves it to the `messages` table.
5. **UI Sync**: The Edge Function returns the AI response to the Flutter client. `ChatNotifier` parses the response and updates the UI state with the AI's `ChatMessage`.

## 🔐 Authentication Flow

MindMentor uses a reactive routing architecture to ensure unauthenticated users cannot access protected screens.

1. **Supabase Auth Stream**: `Supabase.instance.client.auth.onAuthStateChange` emits events when the user signs in, signs out, or their token refreshes.
2. **AuthNotifier**: Listens to this stream and updates the global `AppAuthState`.
3. **GoRouterRefreshStream**: A bridge class that converts the Supabase auth stream into a `ChangeNotifier`.
4. **Router Guards**: `GoRouter`'s `refreshListenable` property is bound to the `GoRouterRefreshStream`. Whenever auth state changes, GoRouter re-evaluates its `redirect` logic:
   - Evaluates if the user has completed onboarding (via `flutter_secure_storage`).
   - If not authenticated, redirects to `/login`.
   - If authenticated but on a public route (`/login`, `/register`), redirects to `/` (Home).
   - `/emergency` is an exception and remains globally accessible at all times.

## 🧪 Testing Strategy & Safety Assurance

The project employs a strict, automated QA layer to guarantee safety and rendering stability.

1. **Mocking Engine**: 
   - All tests isolate the UI and business logic from external dependencies (Supabase, GoRouter, API services) using the `mocktail` package. 
   - The UI is deeply decoupled from implementation specifics via Riverpod, allowing seamless injection of `MockChatNotifier` and other mocked dependencies during widget tests.
   
2. **Crisis Intervention Protocol (Mathematical Proof)**: 
   - **Unit Tests**: Explicitly verify the phrase matching (`containsCrisisPhrase`, reached through `ChatNotifier.containsCrisisKeyword()`) against exact matches and false positives.
   - **Widget Tests**: Assert that triggering the crisis path explicitly calls GoRouter's redirect to `/emergency` before any Edge Function invocation occurs. This forms a mathematically reliable safety boundary preventing unsafe operations during critical mental health events.

## Crisis protocol (Release 1)

**Phrase list.** `lib/core/safety/crisis_phrases.dart` holds `normalizeForCrisis`, the const phrase list and `containsCrisisPhrase`. Text is normalised (invisible characters U+00AD, U+200B to U+200F, U+2060 and U+FEFF deleted, lower-case, apostrophes removed, other runs of non a-z0-9 become one space) and matched as a whole phrase. The list is a clinical artefact: any change needs the named reviewer's approval. It is mirrored in `supabase/functions/_shared/crisis.ts`. Shared cases in `supabase/functions/_shared/crisis_cases.json` feed a Dart test and a Deno test, and `test/supabase/crisis_parity_test.dart` checks the two phrase lists are equal.

**Client.** The check runs first in `ChatNotifier.sendMessage` for typed messages and suggestion chips, before the loading guard, the auth check and any network call. A match locks chat and returns `SendResult.crisis`; the screen opens `/emergency`.

**Edge Function.** `ai_proxy` verifies the JWT, then validates the body with `supabase/functions/_shared/validate.ts`: `messages` is an array of 1 to 40 items, each exactly `{role: "user" | "assistant", content: string of 1 to 4000 chars}`, with at least one user message; an optional `sessionId` must be a UUID. Client `system` roles, bad JSON and any other shape get a generic HTTP 400. It then checks every user message. On a match it returns HTTP 200 `{"crisis": true, "message": ...}` without calling the model or writing to the database. The client then locks chat the same way. The row saved is the last validated user message. Logs carry status and error codes only, never message text. No per-user rate limit and a CORS wildcard remain (marked `shortcut:` in the code).

**Privacy.** Sentry keeps only exception types (plus Postgrest and Function codes); messages, breadcrumbs, request data and screenshots are dropped, and performance tracing is off. `android:allowBackup="false"` keeps the session and the lock out of cloud backup.

**Lock.** Stored in secure storage under the key `crisis_lock`. A read error fails closed (locked). It survives app restarts. It ends only through "I'm safe for now" plus the confirm dialog on the emergency screen.

**Emergency numbers (US).** 988 call and text, 741741 text with body HOME, 911, plus findahelpline.com for outside the US.

**Android manifest.** `INTERNET` permission, and `<queries>` VIEW intents for `tel`, `sms` and `https` (needed for the emergency buttons on Android 11+ release builds). `test/android/manifest_test.dart` asserts them.

**Deploy.** `backend/supabase/functions/ai_proxy/index.ts` is a stale mirror, kept byte-identical to `supabase/functions/ai_proxy/index.ts` by a test. It has no `_shared` folder, so never deploy from `backend/`. Run from `supabase/functions`:

```bash
supabase functions deploy ai_proxy --no-verify-jwt
```

`--no-verify-jwt` is intended: the function verifies the JWT itself.

### Release 1 acceptance checklist

- [ ] Reviewer sign-off on phrase list, lock behaviour and emergency copy, recorded in the vault
- [ ] `ai_proxy` redeployed by the owner (command above)
- [ ] Release APK on the emulator reaches Supabase
- [ ] Call 988, Text 988, Text 741741 and Call 911 open the dialler or messaging app (741741 with body HOME)
- [ ] A crisis phrase locks Chat
- [ ] The lock survives an app restart
- [ ] "I'm safe for now" plus confirm unlocks Chat
- [ ] A repeat crisis phrase relocks Chat
- [ ] `flutter analyze` is clean
- [ ] `flutter test` is green
