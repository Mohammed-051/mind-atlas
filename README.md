# Mind Atlas

A mental wellness companion for Android and iOS, built with Flutter and Supabase. Log your mood, talk things through with an AI companion, look back at your patterns, and reach crisis support in one tap.

> **Not a medical service.** Mind Atlas does not diagnose or treat anything. If you are in danger, call or text 988 (US) or your local emergency number. Outside the US, see [findahelpline.com](https://findahelpline.com).

Formerly **MindMentor**; the Dart package is still named `mindmentor`.

## Features

- **Mood check-ins** with a history of recent reflections.
- **AI chat** through a Supabase Edge Function (`ai_proxy`) that calls OpenRouter (`anthropic/claude-3-haiku`). The API key never ships in the app.
- **Crisis protocol.** Crisis phrases are caught on the device before anything is sent, and again on the server. A match locks the chat and opens the help screen. The lock survives restarts and ends only when the user confirms they are safe.
- **Help screen**: call or text 988, text HOME to 741741, call 911, and findahelpline.com for other countries.
- **Insights, library and profile** screens, onboarding, and a guest mode (chat needs an account).
- **Privacy**: crash reports (Sentry, optional) keep only error types, never message text, and Android cloud backup is off.

## Tech stack

| Layer | Tools |
|---|---|
| App | Flutter (Dart 3.11+), Riverpod, go_router, flutter_secure_storage, url_launcher |
| Backend | Supabase (Postgres with row-level security, Auth, Edge Functions on Deno) |
| AI | OpenRouter, called only from the Edge Function |
| Monitoring | Sentry (optional, off unless `SENTRY_DSN` is set) |

## Getting started

You need the Flutter SDK (3.41 or newer), the Supabase CLI, and an Android emulator or iOS simulator. [SETUP_GUIDE.md](SETUP_GUIDE.md) walks through creating the Supabase project and the OpenRouter key.

1. Deploy the backend. The script links your project, pushes the schema, sets the OpenRouter secret, deploys `ai_proxy` and writes `.env`:

   ```bash
   ./deploy.sh        # macOS / Linux
   .\deploy.ps1       # Windows
   ```

2. Run the app. The script reads `SUPABASE_URL` and `SUPABASE_ANON_KEY` from `.env` and passes them in as `--dart-define` values:

   ```bash
   ./run.sh           # macOS / Linux
   .\run.ps1          # Windows
   ```

   Or by hand:

   ```bash
   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
   ```

`.env` holds secrets and is not committed.

### Deploying the Edge Function

Deploy `ai_proxy` from `supabase/functions` (it needs the shared code in `supabase/functions/_shared`). Never deploy from `backend/`, which is an old mirror.

```bash
supabase functions deploy ai_proxy --no-verify-jwt
```

`--no-verify-jwt` is intended: the function checks the user's token itself.

## Tests

```bash
flutter analyze
flutter test
deno test --allow-read=supabase/functions/_shared supabase/functions/_shared/
```

The Flutter suite covers the crisis check, the chat lock, the help screen, telemetry scrubbing, the Android manifest and the theme. The Deno tests cover the server's crisis check and request validation. A parity test keeps the app's and the server's crisis phrase lists identical. CI runs all three on pull requests into `main`.

## Project layout

```
lib/
  core/        constants, models, providers, routing, safety, services,
               storage, telemetry, theme
  features/    auth, chat, emergency, home, insights, library, mood,
               onboarding, profile
supabase/
  functions/   ai_proxy and _shared (crisis check, validation, test cases)
  migrations/  database schema
test/          unit and widget tests
design/        design system and screen mockups for the upcoming redesign
```

## Documentation

- [SETUP_GUIDE.md](SETUP_GUIDE.md): full setup, manual deployment and troubleshooting.
- [ARCHITECTURE.md](ARCHITECTURE.md): structure, chat data flow, auth, and the crisis protocol with its acceptance checklist.
- [RELEASE_NOTES.md](RELEASE_NOTES.md): what changed in each version.
- [LAUNCH_CHECKLIST.md](LAUNCH_CHECKLIST.md): steps before a store release.
- [TEST_REPORT.md](TEST_REPORT.md): earlier test results.

## Status

Version 1.0.1 (Release 1: safety). The crisis phrase list, lock behaviour and help-screen copy need sign-off from a mental-health reviewer before release. Release 2 brings the redesign in `design/`, plus guided exercises, a journal, and streaks and reminders.
