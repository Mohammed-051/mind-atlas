# Mind Atlas product truth: data, real capabilities, sample content

Scope: facts read from the repo on 2026-12-11. The app is still named MindMentor in code and docs. Every non-obvious claim carries a `file:line` reference. No designs or features are proposed here.

Scope note on what was read: all paths were within the allowed list except a few narrow reads, listed at the end under "Paths outside the list that were touched". `pubspec.yaml` was not read, so package presence is judged by `lib/` imports and searches only.

---

## 1. Data model

### 1.1 Two conflicting schemas exist in the repo

The Flutter code matches the older migration `001_mood_logs.sql`, not the newer `20260508000000_init_schema.sql`. They define `mood_logs` differently.

- `supabase/migrations/001_mood_logs.sql` creates `mood_logs(id, user_id, mood_type, note, created_at)` (001_mood_logs.sql:6-12). This is the shape the app reads and writes (`lib/core/models/mood_log.dart:18-31`, `lib/core/services/mood_repository.dart:17-21`).
- `supabase/migrations/20260508000000_init_schema.sql` creates `mood_logs(id, user_id, score, mood_label, note, logged_at, created_at)` with `score` 1-5 and `mood_label` limited to `awful, bad, okay, good, great` (init_schema.sql:60-68). The app never uses `score`, `mood_label` or `logged_at`.
- `backend/schema.sql` is byte-identical to the init migration (confirmed with a file diff).
- Ordering: Supabase applies migrations in version order, so `001` runs first. The init migration then uses `CREATE TABLE IF NOT EXISTS` (init_schema.sql:60), which skips the existing table. The next statement indexes `logged_at` (init_schema.sql:70), a column that would not exist, so that migration would error at that line on a fresh database. Not run; this follows from the SQL text.
- Which schema the hosted project actually has is not knowable from the repo. `SETUP_GUIDE.md:93` says "4 tables with RLS" and `deploy.ps1:73` lists `profiles, mood_logs, chat_sessions, messages`.
- No seed file exists: `config.toml:65` points at `./seed.sql`, which is absent from the `supabase/` listing.

### 1.2 Tables (init migration, applies to all tables except `mood_logs`, see 1.1)

**profiles** (init_schema.sql:14-22)
- `id` uuid, primary key, references `auth.users(id)` on delete cascade
- `display_name` text, not null, default `''`
- `avatar_url` text, nullable
- `timezone` text, default `'UTC'`
- `onboarding_completed` boolean, default false
- `created_at`, `updated_at` timestamptz, default now; `updated_at` maintained by trigger (init_schema.sql:159-161)
- Trigger `on_auth_user_created` inserts a profile row at sign-up with `display_name` from user metadata, or `'Friend'` if absent (init_schema.sql:40-54).
- The app never queries this table: a search of `lib/` for `'profiles'`, `onboarding_completed` and `avatar_url` returned nothing.
- RLS: select own row (:26-28); insert own row (:30-32); update own row (:34-37). No delete policy.

**mood_logs, as the app uses it (001)** (001_mood_logs.sql:6-12)
- `id` uuid, default `gen_random_uuid()`
- `user_id` uuid, not null, references `auth.users(id)` on delete cascade
- `mood_type` text, not null, no check constraint
- `note` text, nullable
- `created_at` timestamptz, not null, default now
- No unique constraint, so many rows per user per day are allowed.
- RLS (001): select own (:16-19); insert own (:21-24). No update policy, no delete policy.
- RLS (init variant): select own (:74-76); insert own (:78-80); update own (:82-85); delete own (:87-89).

**chat_sessions** (init_schema.sql:95-103)
- `id` uuid, `user_id` uuid, `title` text default `'New Session'`, `is_active` boolean default true, `is_locked` boolean default false, `created_at`, `updated_at`
- RLS: select own (:109-111); insert own (:113-115); update own (:117-120). No delete policy.
- The app never reads or writes `is_locked` (search of `lib/` for `is_locked` returned nothing).

**messages** (init_schema.sql:126-133)
- `id` uuid, `session_id` uuid references `chat_sessions(id)` on delete cascade, `user_id` uuid, `role` text check in `user, assistant, system` (:130), `content` text not null, `created_at`
- RLS: select own (:139-141); insert own (:143-145). No update, no delete.

**Nothing else exists.** No tables for journal, exercises, streaks, reminders, devices, bookmarks, or library content.

### 1.3 Client models

**MoodLog** (`lib/core/models/mood_log.dart`)
- Fields: `id` String, `userId` String, `moodType` String, `note` String?, `createdAt` DateTime (:3-7). `toJson` sends only `user_id, mood_type, note` (:29-31).
- Mood scale, exactly as coded (score from `moodScore`, mood_log.dart:51-66, matched on `moodType.toLowerCase()`):

| Score | Key in model | Label written to DB by the UI |
|---|---|---|
| 5 | radiant | Radiant |
| 4 | calm | Calm |
| 3 | fluid | Fluid |
| 2 | restless | Restless |
| 1 | stormy | Stormy |

  Unknown strings score 3 (mood_log.dart:63-64).
- The picker defines the five items with labels `Radiant, Calm, Fluid, Restless, Stormy` and scores 5..1 (`lib/features/mood/home_screen.dart:239-265`). `_logMood` inserts `item.label`, capitalised (`home_screen.dart:45`). So stored values are capitalised, and scoring is case-insensitive.
- Insights uses a second vocabulary for display only: legend labels `Great, Good, Okay, Bad, Awful` with emoji and colour names `moodGreat, moodGood, moodOkay, moodBad, moodAwful` (`insights_screen.dart:123-151`). These map one to one to the scale above by position. The emoji per mood: radiant 😄, calm 😊, fluid 😐, restless 😟, stormy 😢, default 🙂 (`insights_screen.dart:272-287`).

**ChatMessage** (`lib/core/models/message.dart`)
- Fields: `id`, `sessionId?`, `userId?`, `role` ('user', 'assistant' or 'system', comment at :6), `content`, `createdAt` (:3-8).
- `ChatMessage.local` makes an id `local_<ms>` for messages not yet from the DB (:42-52). AI replies shown in the UI are always local objects; they are not reloaded with DB ids in the same session (chat_provider.dart:249).
- `toApiPayload` sends only `role` and `content` (:55-60).

**ChatState** (`chat_provider.dart:19-32`): `messages`, `isLoading`, `sessionId`, `error`, `isLocked`.

**AppAuthState** (`auth_provider.dart:17-24`): `user`, `isLoading`, `errorMessage`.

**Library items** are private Dart classes with no DB backing: `_RecommendedItem(title, category, duration)` and `_ArticleItem(title, subtitle, icon)` (`library_screen.dart:248-270`).

---

## 2. What each feature really does today

### 2.1 Mood logging

- The home screen shows five mood tiles. One tap calls `insertMood(item.label)` immediately (`home_screen.dart:42-45,146`). No confirmation step and no note is passed. The only call site of `insertMood` in `lib/` is `home_screen.dart:45`, with no `note` argument.
- Many entries per day: allowed. No uniqueness rule in schema or code.
- Notes: the column and model field exist and the recent list displays a note if non-empty (`home_screen.dart:343-345`), but the UI has no way to enter one. Notes can only come from a direct DB write.
- Edit: not implemented. The repository has insert and two reads only (`mood_repository.dart:11-50`). A search of `lib/` for `.update(`, `.delete(`, `.upsert(`, `Dismissible`, `onLongPress` found no mood write other than the insert. Under the 001 policies, update and delete would also be rejected by RLS (no such policies).
- Delete: not implemented, same reasons.
- Not signed in (guest): `insertMood` throws `Exception('User not authenticated')` (`mood_repository.dart:12-15`); the screen catches errors and shows a snackbar (`home_screen.dart:46-56`, wording not read).
- Reads: `recentMoodsProvider` is a live stream of the 10 most recent rows by `created_at` desc (`mood_repository.dart:24-34`, `core/providers/mood_provider.dart:10-12`). The home screen shows the first 5 under the heading "Recent Reflections", with the empty state "No reflections yet / Start by checking in above!" (`home_screen.dart:171-195,210-213`). "Reflections" here means mood rows, not journal entries.
- `monthlyMoodsProvider(month)` fetches all rows in the calendar month, newest first (`mood_repository.dart:36-50`). Server `max_rows` is 1000 in local config (`config.toml:18`).

### 2.2 Chat

- Entry points: `ChatNotifier` (`chat_provider.dart:56`). Not signed in: error "Please sign in to chat." For guest mode: "Chat is unavailable in guest mode. Please sign in." (:159-168).
- Sessions: `_ensureSession` looks for a `chat_sessions` row for this user with `is_active = true` and `created_at >=` start of the local day, newest first (:100-108). If found, it reuses it and loads its messages. If not, it inserts a row titled `Session M/D` with `is_active: true` (:120-128). So at most one visible session per calendar day, and one conversation thread per day. No session list or history browser exists in the provider. Nothing sets `is_active` to false (search found no such write).
- History loading: `messages` where `session_id` matches, `created_at` ascending, `limit(100)` (:139-144). Ascending with a limit returns the first 100 messages of that session, not the latest 100. Messages from earlier days are never loaded.
- Request: last 20 non-system messages go to the function as `{messages, sessionId}` (:224-238).
- Streaming: no. One request, one JSON reply `{message, sessionId}`; the whole text is appended at once (:241-254; function returns one JSON body, `supabase/functions/ai_proxy/index.ts:164-173`). A typing indicator exists per RELEASE_NOTES.md:26; the screen was not read.
- Model: `anthropic/claude-3-haiku` through OpenRouter, `max_tokens` 1024, `temperature` 0.7, `top_p` 0.9 (index.ts:116-122). Key is a Supabase secret `OPENROUTER_API_KEY` (index.ts:16; `.env.edge.example:13`).
- System prompt gist (index.ts:20-36): persona "MindMentor", warm and compassionate. Four duties: validate emotions; listen and ask gentle clarifying questions; suggest coping strategies (breathing, grounding, journaling prompts, mindfulness); encourage professional help when appropriate. Hard limits: never diagnose, never prescribe or suggest medication, never claim to be a therapist, never minimise feelings. If self-harm or suicide is expressed, it must reply with a fixed text pointing to the 988 Suicide & Crisis Lifeline by call or text. Tone: gentle, non-judgmental, simple language, end with a supportive affirmation or gentle question.
- Crisis redirect is client-side first: keywords `suicide`, `self-harm`, `kill myself`, `end my life`, `want to die` (substring, case-insensitive) (:61-74). The comment says the UI must call this before `sendMessage` (:70); `sendMessage` itself does not check keywords. `lockChat()` sets `isLocked` in memory only (:77-79); `sendMessage` returns early when locked (:193). The lock is not saved to `chat_sessions.is_locked`, and `clearChat()` resets state to default (:282-284). ARCHITECTURE.md:40 says the screen locks and routes to `/emergency`; a widget test asserts the redirect (`test/features/chat/chat_screen_test.dart:45`).
- Persistence: done by the Edge Function after the AI answers, inserting the last user message and the assistant reply into `messages` using the user's JWT client (index.ts:142-158). The insert result is not checked, so a failed insert still returns the reply. If the AI call fails (502), nothing is saved, including the user's message.
- Limits: client history cap 20; no server-side cap on message count, size or rate. The function never returns 429 (statuses it returns: 200, 400, 401, 500, 502). The client maps 429 anyway (chat_provider.dart:290).
- Server accepts any `role` string the client sends (index.ts:97-100), including `system`. No input validation beyond "non-empty array".
- Error handling, client text (chat_provider.dart:255-293): 401 "Session expired. Please sign in again."; 429 "Too many requests. Please wait a moment."; 502 "AI service is temporarily unavailable."; other function errors "Something went wrong. Please try again."; any other exception "Connection error. Please check your internet."; session creation failure "Unable to create chat session."; init failure "Unable to start chat session." Missing `message` field falls back to "I'm here for you. Could you tell me more?" (:245-247). Errors go to Sentry via `ErrorReporter`, which does nothing in debug builds (`error_reporter.dart:25`).
- Function deploy flag: `--no-verify-jwt`, with a manual `auth.getUser(token)` check inside (index.ts:5-6,63-78).

### 2.3 Insights

Only a monthly calendar and one summary card. Computations (`insights_screen.dart`):
- Month selector: previous month always allowed; next month only up to the current month (:28-40).
- Calendar grid, 6 weeks of cells, Sunday first (:173-175,219). Per day, the shown mood is the entry with the highest `moodScore` that day (:178-185). Days are taken from `createdAt.day` with no conversion to local time (:180). By Dart behaviour, `DateTime.parse` of a timestamp with a UTC offset returns a UTC value, so the day is the UTC day. Inference, not run.
- A cell with a mood shows its emoji on a tinted tile; a cell without one shows the day number; today has an outline (:293-318).
- Summary card: average of `moodScore` over all entries in the month (not per-day), count of entries, text "`N entries this month • x.x/5.0`" (:344-346,394). Average label thresholds: >=4.5 Great, >=3.5 Good, >=2.5 Okay, >=1.5 Bad, else Awful (:350-365). Empty month text: "No mood data for this month" (:336).
- Legend card listing the five labels with emoji (:111-155).
- Not computed anywhere: streaks, trends over time, weekly averages, best or worst day, correlations with notes or chat, charts. RELEASE_NOTES.md:12 says "trend visualization"; the code has none.
- Month fetch errors show raw text "Error loading moods: $e" (:96).

### 2.4 Library

- Content source: hard-coded Dart constants in the screen file. No network, no table, no storage (`library_screen.dart:272-315`).
- Categories (pills): All, Meditation, Sleep, Focus, Stress, Breathwork (:272-279). "All" is always drawn as active; pill `onPressed` is an empty function (:58-61). "Stress" and "Breathwork" have no items.
- "Recommended for You" (horizontal cards, category + title + duration):
  1. Deep Sleep Journey, Sleep, 45 min
  2. Morning Clarity, Focus, 12 min
  3. Calm Reset, Meditation, 9 min
- "Recent Articles & Guides" (title, subtitle, icon):
  1. Understanding Mindfulness, "5 min read · Article", icon `self_improvement`
  2. Evening Wind Down, "12 min read · Exercise", icon `nightlight_round`
  3. The Science of Stress, "8 min read · Guide", icon `science`
- Heading "Resource Library", subtitle "Meditations, articles, and exercises" (:22-29).
- Interactivity: none works. The search field has no controller or handler (:38-45). "See all" has an empty handler (:77). Recommended cards show a play icon but have no tap handler (:153-246). Article rows show a bookmark icon but have no tap handler (:99-143). No audio, video or article body exists in the app.

### 2.5 Profile

Works:
- Display name: user metadata `display_name`, else the part of the email before `@`, else `Guest` (`profile_screen.dart:22-27`). The name is set at sign-up through `signUp(data: {display_name})` (`supabase_auth_service.dart:15-21`).
- "Member since <year>" from `user.createdAt`; falls back to "Member since 2024" (:29-36).
- Logout button calls `signOut` (:38-40,152-158).

Decorative or not wired:
- Stat tiles are literal strings: Days Streak `15`, Meditations `12`, Reflections `5` (:92-114). Not computed from data.
- Toggles Daily Reminders (default on), Dark Mode (default on), Focus Mode (default off) only change local `setState` fields (:18-20,125-141). They are not saved and do nothing else. The app theme follows the system setting regardless: `themeMode: ThemeMode.system` (`lib/main.dart:97`).
- Rows Privacy, Subscription, Help Center have a chevron and no tap handler (:143-147,238-253).
- Avatar is a fixed person icon (:65-73). No edit-profile, no avatar upload, no timezone setting.
- Guest users see the name "Guest" and "Member since 2024".

### 2.6 Other screens seen in the router
Routes: `/onboarding`, `/login`, `/register`, `/`, `/chat`, `/library`, `/support`, `/insights`, `/profile`, `/emergency` (`app_router.dart:137-217`). The `/support` and `/emergency` screens and the app shell were not read. ARCHITECTURE.md:19 describes emergency as "988 Lifeline resources"; `emergency_screen.dart:64` contains the heading text "Take a breath."

---

## 3. Auth

- Methods: email and password sign-up and sign-in only (`supabase_auth_service.dart:10-26`). A search of `lib/` for `signInWithOAuth`, `signInWithOtp`, `signInAnonymously` and `resetPasswordForEmail` found nothing. No password reset.
- Guest mode: "Continue as Guest" on the login screen sets a flag (`login_screen.dart:67-68,310-315`). The flag is stored in secure storage under key `is_guest_mode` (`auth_provider.dart:202,218-220`). The router treats guest like logged-in for navigation (`app_router.dart:102,123-124`). Guests cannot chat (chat_provider.dart:159-168) or log moods (see 2.1). Guest flag is cleared on sign-in, sign-up and sign-out (auth_provider.dart:92,120,144).
- Email confirmation: local `config.toml` has `enable_confirmations = false` (:221). SETUP_GUIDE.md:157 says to turn it off for development. LAUNCH_CHECKLIST.md:38 lists confirming the confirmation flow as an unchecked item. The hosted project's setting is unknown. The client maps "Email not confirmed" to "Please check your email and confirm your account." (auth_provider.dart:176-178). `signUp` relies on the auth stream to change state (:127); with confirmation on, no session would be issued. The register screen's handling was not read.
- Other friendly messages: invalid credentials "Incorrect email or password. Please try again."; existing user "An account with this email already exists."; any message containing "password" "Password must be at least 6 characters."; rate limit "Too many attempts. Please wait a moment and try again."; network "Network error. Please check your connection." (:172-191). Local config minimum password length is 6 (`config.toml:177`).
- Sign-out: Profile logout only. On failure "Failed to sign out. Please try again." (auth_provider.dart:156-159).
- Account deletion: not implemented. A search of `lib/` for `Delete account`, `deleteUser`, `delete_user` and `admin.deleteUser` found nothing, and no Edge Function exists for it (only `ai_proxy`). All data tables cascade on `auth.users` deletion (init_schema.sql:15,62,97,129; 001_mood_logs.sql:8), so a deletion done in the dashboard removes user data.
- Onboarding flag: stored on the device only, in `flutter_secure_storage`, key `has_seen_onboarding`, value `'true'` (`app_router.dart:42,51-67`). It is not in the database; `profiles.onboarding_completed` exists but is unused. A new install or a second device shows onboarding again. Per ARCHITECTURE.md:22 onboarding is 3 slides.
- Session: Supabase client persists and refreshes the session; the app listens for `signedIn`, `tokenRefreshed`, `userUpdated`, `signedOut` (auth_provider.dart:69-80). Local JWT expiry 3600 s with refresh-token rotation (`config.toml:160,166`).
- `authStateProvider` is declared twice, in `supabase_provider.dart:17` and `auth_provider.dart:259`.

---

## 4. Notifications, reminders, streaks, journaling, guided exercises

Searches run from `F:/Projects/MindMentor`, case-insensitive, over `lib/` Dart files.

| Search pattern | Result |
|---|---|
| `notification\|reminder\|schedule\|alarm\|workmanager\|timezone\|fcm\|firebase` | Only `profile_screen.dart:18,126-128`: the Daily Reminders toggle. No package import, no scheduling code, no permission request. |
| `streak` | Only `profile_screen.dart:93`: the literal label "Days Streak", with the literal value `15` at :94. |
| `journal\|diary\|reflection` | No "journal" or "diary" anywhere. "Reflection" appears at `home_screen.dart:171,185` (the recent moods list heading and empty state) and `profile_screen.dart:110` (literal `5`). |
| `breath\|grounding\|guided\|inhale\|exhale\|pomodoro\|timer` | Only `emergency_screen.dart:64` ("Take a breath." heading text) and `library_screen.dart:278` (the "Breathwork" category pill, with no items). |
| `sqflite\|hive\|shared_preferences\|isar\|drift\|cache\|offline\|connectivity` | No matches. |
| `SharedPreferences\|SecureStorage\|secure_storage` | Only `auth_provider.dart:5,209` and `app_router.dart:5,51` (two boolean flags). |
| `Delete account\|deleteUser\|signInWithOAuth\|resetPasswordForEmail\|signInAnonymously` | No matches, apart from guest-mode hits. |
| `'profiles'\|onboarding_completed\|avatar_url` | No matches. |
| `is_locked` | No matches in `lib/`. |
| `.update(\|.delete(\|.upsert(` | No matches for tables; only the secure-storage delete at `auth_provider.dart:226`. |

Conclusions, from those results:
- Notifications and reminders: do not exist. One non-functional toggle. RELEASE_NOTES.md:121 and SETUP_GUIDE.md:261 list push notifications as future work.
- Streaks: do not exist. The profile number is a hard-coded string.
- Journaling: does not exist. No table, screen, model or provider. The chat system prompt only tells the AI it may suggest journaling prompts (index.ts:24).
- Guided exercises (breathing, grounding): do not exist. RELEASE_NOTES.md:125 and LAUNCH_CHECKLIST.md:70 list breathing exercises as future work. The library "Evening Wind Down" is labelled "Exercise" but is a static row with no content behind it.
- Meditations: library cards show a play icon, but no player or media exists.

Stubs list (UI present, no working behaviour): Daily Reminders toggle, Dark Mode toggle, Focus Mode toggle, Privacy row, Subscription row, Help Center row, profile stat tiles, library search, library category filter, "See all", recommended cards, article rows, bookmark icons.

---

## 5. Sample data for mockups

All of the following is **SYNTHETIC**. It follows the real schema and vocabulary but describes no real person.

### 5.1 Thirty days of mood logs (SYNTHETIC)

Schema: `mood_logs(id, user_id, mood_type, note, created_at)` as in section 1.2 (001 variant). `mood_type` is capitalised, as the app writes it. `user_id` is one fake value: `00000000-0000-4000-8000-000000000001`. Timestamps are UTC (`Z`). `id` is a fake sequential UUID, `00000000-0000-4000-9000-0000000000NN`, shown as NN. Rows are newest-last. Score is derived by the app, shown for reference only.

There are 32 rows across 30 days (Nov 12 to Dec 11, 2026): two days have a second entry, which the app allows. Pattern: steady and mostly calm, a rough patch from Nov 19 to Nov 28, a first better night on Nov 30, then recovery to mostly Calm with a few Radiant days.

| NN | created_at | mood_type | score | note |
|---|---|---|---|---|
| 01 | 2026-11-12T08:14:00Z | Calm | 4 | null |
| 02 | 2026-11-13T07:50:00Z | Fluid | 3 | null |
| 03 | 2026-11-14T18:02:00Z | Calm | 4 | Good walk after lunch. |
| 04 | 2026-11-15T09:30:00Z | Radiant | 5 | null |
| 05 | 2026-11-16T08:05:00Z | Calm | 4 | null |
| 06 | 2026-11-17T21:10:00Z | Fluid | 3 | null |
| 07 | 2026-11-18T19:45:00Z | Fluid | 3 | Long day, tired but okay. |
| 08 | 2026-11-19T08:20:00Z | Restless | 2 | null |
| 09 | 2026-11-20T22:15:00Z | Restless | 2 | Deadline pressure, couldn't switch off. |
| 10 | 2026-11-21T07:40:00Z | Stormy | 1 | Barely slept. Everything felt heavy. |
| 11 | 2026-11-22T10:05:00Z | Stormy | 1 | null |
| 12 | 2026-11-23T20:30:00Z | Restless | 2 | Talked to my sister. Helped a little. |
| 13 | 2026-11-24T09:12:00Z | Restless | 2 | null |
| 14 | 2026-11-25T08:48:00Z | Fluid | 3 | null |
| 15 | 2026-11-26T08:33:00Z | Restless | 2 | null |
| 16 | 2026-11-26T22:05:00Z | Fluid | 3 | null |
| 17 | 2026-11-27T21:40:00Z | Stormy | 1 | Argument at work. Replaying it all night. |
| 18 | 2026-11-28T09:25:00Z | Restless | 2 | null |
| 19 | 2026-11-29T11:00:00Z | Fluid | 3 | null |
| 20 | 2026-11-30T08:10:00Z | Fluid | 3 | Slept 7 hours for the first time in a week. |
| 21 | 2026-12-01T08:02:00Z | Calm | 4 | null |
| 22 | 2026-12-02T12:30:00Z | Fluid | 3 | null |
| 23 | 2026-12-03T07:55:00Z | Calm | 4 | Went outside before work. |
| 24 | 2026-12-04T18:20:00Z | Calm | 4 | null |
| 25 | 2026-12-05T09:00:00Z | Calm | 4 | null |
| 26 | 2026-12-06T16:45:00Z | Radiant | 5 | Long phone call with a friend. |
| 27 | 2026-12-07T08:15:00Z | Calm | 4 | null |
| 28 | 2026-12-08T20:05:00Z | Fluid | 3 | null |
| 29 | 2026-12-09T08:40:00Z | Calm | 4 | null |
| 30 | 2026-12-10T10:20:00Z | Radiant | 5 | Finished the thing I'd been avoiding. |
| 31 | 2026-12-10T21:30:00Z | Calm | 4 | null |
| 32 | 2026-12-11T08:00:00Z | Calm | 4 | null |

What the real Insights logic would show for this data (computed by hand from the rules in 2.3):
- November view: 20 entries (rows 01-20), average 2.65, label "Okay", text "20 entries this month • 2.7/5.0" (`toStringAsFixed(1)` rounds 2.65 to 2.7 or 2.6 depending on floating point; treat as about 2.7).
- December view: 12 entries (rows 21-32), average 4.0, label "Good", text "12 entries this month • 4.0/5.0".
- Calendar cells show the highest-score entry per day; Dec 10 shows Radiant, Nov 26 shows Fluid.
- Home "Recent Reflections" would list rows 32, 31, 30, 29, 28 (newest first, first five of the ten streamed).

### 5.2 Six chat messages (SYNTHETIC)

Real roles are `user` and `assistant`. The assistant replies follow the system prompt's intent: validate, reflect, ask a gentle question, suggest a coping step, mention professional support softly, close with an affirmation or question, never diagnose. Session title in the app's format: `Session 11/21`.

1. user, 2026-11-21T07:52:00Z: "I barely slept and I feel like everything is piling up. I don't even know where to start."
2. assistant, 2026-11-21T07:52:20Z: "That sounds exhausting. When sleep goes missing, everything can feel heavier than it really is, and it makes sense that you feel overwhelmed. What feels like the biggest weight on you right now?"
3. user, 2026-11-21T07:54:00Z: "Work, mostly. There's a deadline and I keep going over it in my head at night."
4. assistant, 2026-11-21T07:54:25Z: "Thank you for telling me. Going over things at night is something a lot of people do when they are under pressure, and it isn't a sign that you are failing. One small thing you could try tonight is writing the three things on your mind on paper before bed, so your head doesn't have to hold them. Would that feel doable?"
5. user, 2026-11-21T07:57:00Z: "Maybe. I just feel like I'm not coping very well."
6. assistant, 2026-11-21T07:57:30Z: "I hear you, and it takes honesty to say that. Having a hard stretch doesn't mean you are not coping; it means you're carrying a lot. If it keeps feeling this heavy, talking with a licensed therapist could be a real support. For now, you showed up today, and that counts. What would one kind thing for yourself look like this afternoon?"

### 5.3 Library items

Real, taken from `library_screen.dart:272-315`; listed in 2.4. Reuse exactly: categories All, Meditation, Sleep, Focus, Stress, Breathwork; recommended Deep Sleep Journey (Sleep, 45 min), Morning Clarity (Focus, 12 min), Calm Reset (Meditation, 9 min); articles Understanding Mindfulness (5 min read · Article), Evening Wind Down (12 min read · Exercise), The Science of Stress (8 min read · Guide).

---

## 6. Constraints for the three planned features

Facts only.

### 6.1 Journal
- No table, model, provider or screen exists.
- `mood_logs.note` exists (text, nullable) but the UI never writes it (home_screen.dart:45) and the 001 policies give no update, so a note cannot be added to an existing row.
- Existing tables have this RLS shape: all policies are `auth.uid() = user_id` (or `= id` for profiles). A new table would need its own select, insert, update and delete policies; none exists. The pattern is in init_schema.sql:74-89.
- Deployed `mood_logs` may have no update or delete policy (001), so any edit-or-delete flow on moods fails until a policy is added. Whether the hosted DB runs 001 or the init variant is unknown (see 1.1).
- Migrations: any new SQL file must apply after both existing ones; the init migration's conflict with 001 (see 1.1) is unresolved in the repo.
- AI chat does not read mood or journal data: the function receives only message history (index.ts:83) and has no database read except the final insert.
- Sentry reports exceptions only in release builds (error_reporter.dart:25); the privacy checklist says Sentry, mood data, chat and email must be disclosed (LAUNCH_CHECKLIST.md:102).

### 6.2 Guided breathing and grounding exercises
- No exercise content, timer, animation or player exists. The library lists 'Breathwork' as a category with zero items (library_screen.dart:278).
- No table for exercises or completions; no storage bucket in use (a `[storage]` section is enabled in `config.toml:109-112` but no code references storage).
- Content could only come from constants (current library pattern) because there is no content table.
- Offline: static constants work with no network. Completions could not be saved or shown in stats without a network write; the profile "Meditations: 12" tile is a literal (profile_screen.dart:102-103).
- Crisis flow: the emergency route is public and reachable without login (`app_router.dart:78`). Its content was not read.

### 6.3 Streaks and gentle reminders
- No notification, scheduling or timezone code in `lib/` (searches in section 4). Package list was not read (pubspec outside the allowed paths).
- Backend has one Edge Function (`ai_proxy`), no cron or scheduler, no device-token table, no push provider config. `config.toml` has no `[functions.*]` entries and no cron config. Edge function code has no service-role key, only the user's JWT and anon key (index.ts:16-18).
- Streak data would be derived from `mood_logs.created_at`. Insights currently takes the day with no local-time conversion (insights_screen.dart:180), so the day boundary in use is the UTC day by Dart behaviour. `profiles.timezone` exists (init_schema.sql:18) but is never read or written by the app.
- Multiple entries per day are allowed, so a streak rule would need a per-day dedupe; the calendar already collapses to the best score per day (insights_screen.dart:178-185).
- The Daily Reminders toggle and the Days Streak tile exist as UI but hold no state beyond a local boolean and a literal.
- Guests cannot write mood rows (mood_repository.dart:12-15), so no streak for guests.

### 6.4 Offline behaviour today (applies to all three)
- No local database or cache package referenced (search of `lib/` for `sqflite|hive|shared_preferences|isar|drift|cache|offline|connectivity` found nothing). Local storage is limited to two secure-storage booleans: `is_guest_mode` and `has_seen_onboarding`.
- Mood insert needs the network and fails with an error snackbar. No queue and no retry.
- Home recent list is a Supabase realtime stream; Insights month is a one-shot fetch that shows the raw error text on failure (insights_screen.dart:96). Neither shows cached data.
- Chat needs the network at start and per message. Failure text "Connection error. Please check your internet." (chat_provider.dart:274). The user's message stays on screen locally; it is not persisted if the call failed.
- Library, onboarding, profile layout and the emergency route render from local code with no network. The emergency screen content was not read.
- Backend limits relevant to any of the three: `max_rows` 1000 per request in local config (`config.toml:18`); local auth rate limit `email_sent = 2` (`config.toml:194`, unit not stated in the file lines read); Edge Function has no rate limit and one external dependency (OpenRouter).

### 6.5 Tests present
`test/` holds model tests for `MoodLog` and `ChatMessage` (parse, serialise, score, equality), crisis keyword detection and chat lock tests, one widget test for the crisis redirect, and `PillButton` render tests. No tests for insights, library, profile, auth, repositories or the Edge Function.

---

## Doc drift worth knowing
- README.md is the unedited Flutter template with the title `mindatlas` (README.md:1-3).
- RELEASE_NOTES.md:12 promises "trend visualization" and :18 says RLS enforces `auth.uid() = user_id` on all tables, but the `profiles` policy uses `auth.uid() = id` (init_schema.sql:28).
- RELEASE_NOTES.md:126 lists Sentry as a next step, but Sentry is already initialised (`lib/main.dart:10-12,43`).
- SETUP_GUIDE.md:260 lists "Add Auth Screens" as a next step, but the screens exist.

## Paths outside the list that were touched
Read via narrow greps and short line ranges, not whole files, because the answers were not available from the allowed files:
- `lib/features/mood/home_screen.dart` (mood tile labels and scores at 237-300; insert call at 42-56; recent list at 165-215; note display near 343). Needed for the exact scale labels and for what mood logging does.
- `lib/core/routing/app_router.dart` (lines 36-76 and the route paths). Needed for the onboarding flag key and route list.
- `lib/main.dart` (theme mode and Sentry init lines only), `lib/features/auth/login_screen.dart` (guest button lines only).
- Not opened but needed for a complete picture: `lib/features/chat/chat_screen.dart` (crisis routing and typing indicator), `lib/features/emergency/emergency_screen.dart` (crisis content), `lib/features/auth/register_screen.dart` (behaviour when email confirmation is on), `lib/features/home/app_shell.dart` and `lib/shared/widgets/app_shell.dart` (navigation tabs; two files with the same role), the `/support` screen, and `pubspec.yaml` (package list).
