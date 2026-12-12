# Mind Atlas: current screen inventory (code is still named MindMentor)

Purpose: a faithful record of what the app does today, so a redesign keeps every piece of product truth. Facts only. Every non-obvious claim carries a `file:line` reference (paths relative to `F:/Projects/MindMentor`). Where a claim is an inference rather than something the code states, it is marked "(inference)".

Files read: everything under `lib/features/`, `lib/core/routing/app_router.dart`, everything under `lib/shared/widgets/`, `lib/main.dart`. Files NOT read, which supply data or styling and could change some statements: `lib/core/providers/auth_provider.dart` (auth, guest mode), `lib/core/providers/mood_provider.dart` and the mood repository, `lib/core/models/*`, `lib/core/theme/app_theme.dart` (AppColors, AppRadius, AppShadows, text styles). Colour values below are therefore named, not resolved.

The product name "MindMentor" is still user-visible in three places: `lib/main.dart:93` (MaterialApp title), `lib/features/onboarding/onboarding_screen.dart:46` (wordmark), `lib/features/chat/chat_screen.dart:125` (chat header).

---

## 1. Navigation model

### 1.1 Routes (go_router, `lib/core/routing/app_router.dart`)

| Path | Name | What renders | File | Transition | Navigator |
|---|---|---|---|---|---|
| `/onboarding` | onboarding | `OnboardingScreen` | `lib/features/onboarding/onboarding_screen.dart` | fade (`app_router.dart:136-146`) | root |
| `/login` | login | `LoginScreen` | `lib/features/auth/login_screen.dart` | fade (`:149-159`) | root |
| `/register` | register | `RegisterScreen` | `lib/features/auth/register_screen.dart` | fade (`:160-170`) | root |
| `/` | home | `AppShell(initialIndex: 0)` showing `HomeScreen` | `lib/features/home/app_shell.dart`, `lib/features/mood/home_screen.dart` | none (`:173-178`) | default |
| `/chat` | chat | `AppShell(initialIndex: 1)` showing `ChatScreen` | `lib/features/chat/chat_screen.dart` | none (`:179-184`) | default |
| `/library` | library | `AppShell(initialIndex: 2)` showing `LibraryScreen` | `lib/features/library/library_screen.dart` | none (`:185-190`) | default |
| `/support` | support | `AppShell(initialIndex: 3)` showing `EmergencyScreen` | `lib/features/emergency/emergency_screen.dart` | none (`:191-196`) | default |
| `/insights` | insights | `AppShell(initialIndex: 2)`, which shows `LibraryScreen`, NOT `InsightsScreen` | n/a | none (`:197-202`) | default |
| `/profile` | profile | `ProfileScreen` | `lib/features/profile/profile_screen.dart` | fade (`:203-213`) | root |
| `/emergency` | emergency | `EmergencyScreen` (full screen, no nav bar) | `lib/features/emergency/emergency_screen.dart` | fade with easeInOut curve (`:216-232`) | root |

Notes:
- `InsightsScreen` (`lib/features/insights/insights_screen.dart`) is not imported by the router and no other file references it (repo grep over `lib` and `test`: only its own definition). It is unreachable. The `/insights` route points at tab index 2, which is Library. The whole Insights screen (calendar, summary, legend) is therefore dead code in the shipped app. It is documented in section 2.8 anyway because designers may want to keep it.
- No `errorBuilder`, no unknown-route page, and no `ShellRoute` are defined in `app_router.dart`. The "shell" is a plain widget rebuilt per route.
- `initialLocation` is `/` (`app_router.dart:92`).
- Only one entry point to Profile: the avatar on Home (`lib/features/mood/home_screen.dart:105`). Emergency is reached from Chat (`chat_screen.dart:65`, `:217`) and from the Support tab. Nothing in auth or onboarding links to Emergency.

### 1.2 Bottom navigation (the shell that is actually used)

Used shell: `lib/features/home/app_shell.dart` (imported at `app_router.dart:13`, instantiated at `:177`, `:183`, `:189`, `:195`, `:201`). The other shell, `lib/shared/widgets/app_shell.dart`, is dead code: it is imported by nothing (repo grep for `app_shell.dart` returns only `app_router.dart:13`, which points at the `features/home` one). The dead one has a different design: 3 tabs Home (`Icons.home_rounded`), Chat (`Icons.chat_bubble_rounded`), Insights (`Icons.insights_rounded`), a flat bar with a top shadow, only the selected tab shows its label (`lib/shared/widgets/app_shell.dart:43-57`, `:104-114`). Insights as a tab existed in that earlier design.

Live bottom nav: floating frosted-glass pill bar, `GlassBottomNav` (`lib/shared/widgets/glass_bottom_nav.dart`). Four destinations, in order (`lib/features/home/app_shell.dart:28-36`, routes at `:17`):

| # | Label | Icon | Route |
|---|---|---|---|
| 0 | Home | `Icons.home_filled` | `/` |
| 1 | Chat | `Icons.chat_bubble_outline` | `/chat` |
| 2 | Library | `Icons.menu_book` | `/library` |
| 3 | Support | `Icons.medical_services_outlined` | `/support` |

Behaviour:
- Every tab shows icon plus label (11 px, `glass_bottom_nav.dart:80-89`). Active tab: icon and label in `AppColors.primary` on a pill tinted `primary` at 18% alpha (`:63-68`, `:72-77`). Inactive: `AppColors.textHint`. Active state is conveyed by colour and tint only; the icon does not change shape.
- Tap calls `context.go(route)` (`app_shell.dart:53`), which replaces the location. No back stack between tabs.
- Layout: `Scaffold` (`AppColors.background`) > `Stack` with the `IndexedStack` of all four screens padded at the bottom by `92 + system bottom inset` (`app_shell.dart:45`, `:46`), and the nav bar aligned bottom centre (`:48-54`). Nav padding: `SafeArea(minimum: 20,0,20,16)` (`glass_bottom_nav.dart:31-32`), blur 16, white 8% border.
- `IndexedStack` builds all four screens at once (`app_shell.dart:21-26`, `:46`), so `ChatScreen.initState` runs `initializeChat()` at app start, even before the user opens Chat (`chat_screen.dart:26-32`). Each route creates a new `AppShell` page, so widget-local state (Home selected mood, Library, scroll positions) most likely resets on a tab switch, while Riverpod state (chat messages) persists (inference from go_router page keys).
- Support tab hosts `EmergencyScreen` including its close (X) button (see 2.9), so a tab screen carries a dismiss control that targets a pushed route.

### 1.3 Guards (`app_router.dart:101-132`)

Inputs: `onboardingStatusProvider` (bool persisted in secure storage key `has_seen_onboarding`, `:42`, `:46-66`), `guestModeProvider`, `authStateProvider` session (`:85-88`). `_publicPaths = {/login, /register, /onboarding, /emergency}` (`:78`). Evaluated in this order:

1. Path is `/emergency`: no redirect, always (`:106`).
2. Not onboarded AND not (logged in or guest) AND path is not `/onboarding`: go to `/onboarding` (`:112-116`). This applies to `/login` and `/register` too.
3. Not (logged in or guest) AND path not public: go to `/login` (`:119-121`). Note `/support` and `/profile` are not public, so the Support tab is blocked when logged out, while `/emergency` is open.
4. Logged in or guest AND path is `/login`, `/register`, or `/onboarding`: go to `/` (`:124-129`).
5. Otherwise no redirect.

Other facts:
- The onboarding flag is only consulted for unauthenticated users. A logged-in user never sees onboarding.
- `routerProvider` watches onboarding, guest and auth state inside the provider body (`:85-88`), so it builds a NEW `GoRouter` (with `initialLocation: '/'`) every time any of them changes, in addition to `refreshListenable` on the auth stream (`:96-98`). Practical effect: successful sign-in, guest entry, sign-out and onboarding completion all land on the guard-determined route of a fresh router (inference).
- `OnboardingStatusNotifier` starts as `false` and loads asynchronously (`:47-58`). A returning, logged-out user may be redirected to `/onboarding` for a moment before the flag loads, then to `/login` (inference from `:47-49`, `:112-116`).
- Sign-in and sign-up screens do not navigate themselves; they rely on the guard to leave `/login` or `/register` once a session exists (`login_screen.dart:55-65`, `register_screen.dart:60-73`). Guest entry calls `context.go('/')` (`login_screen.dart:70`).
- Sign-out (Profile) likewise only calls `signOut()`; the guard sends the user to `/login` (`profile_screen.dart:38-40`). Whether guest mode is cleared on logout lives in `auth_provider.dart`, not read.

### 1.4 Back behaviour

- Tabs use `go`, so Android back on a tab leaves the app (no tab history) (inference).
- Profile is opened with `context.push('/profile')` (`home_screen.dart:105`); it has no app bar and no on-screen back or close control; only system back returns (`profile_screen.dart:46-163`).
- Emergency pushed from Chat is dismissed by the X, which calls `context.pop()` (`emergency_screen.dart:47`), or system back. When Emergency is shown as the Support tab (reached by `go`), there is nothing to pop; the X may do nothing or error (inference).
- Login to Register and back use `go` (`login_screen.dart:340`, `register_screen.dart:312`); neither has an app bar or back arrow.
- Onboarding "Skip" and "Get Started" both go to `/login` (`onboarding_screen.dart:20-26`).

### 1.5 App-level facts (`lib/main.dart`)

- Portrait only (`main.dart:18-21`). Theme follows system (`ThemeMode.system`, `:97`); status and nav bar colours are set from platform brightness (`:75-89`).
- Missing `SUPABASE_URL` or `SUPABASE_ANON_KEY` throws an `Exception` before the app runs (`:29-36`); there is no user-facing screen for it.
- Sentry only when `SENTRY_DSN` is set (`:42-52`).

---

## 2. Screens

Shared building blocks referenced below (all in `lib/shared/widgets/`):
- `AmbientBackground`: two blurred (sigma 100) colour blobs, top-left 320 px `colorScheme.primary` at 12% and bottom-right 360 px `colorScheme.secondary` at 12%, behind content (`ambient_background.dart:15-48`). Static, not animated.
- `GlassCard`: frosted card, radius 24, blur 16, fill `0xFF1D2023` at 40% (hard-coded, `glass_card.dart:49-51`), white 10% border, default padding 20, optional `onTap` (`:8-72`). No ripple, no semantics.
- `PillButton`: 52 px tall pill, horizontal padding 28; filled (`primary` background or gradient, dark `0xFF0F1215` text, coloured shadow) or outlined (`isOutlined`: transparent, 1.5 px border, text in the accent colour); optional leading `icon` or `trailingIcon`; `isLoading` swaps the content for a 20 px spinner; press animation scales to 0.96 over 100 ms (`pill_button.dart:36-122`). Quirks: icons always use the dark `fgColor`, even on outlined buttons (`:108`, `:114`); `isLoading` does not block taps (`:70-74`); `onPressed: null` has no disabled look (`:73`).
- `GradientScaffold`: gradient background `AppColors.calmGradient`; used only by Insights (`gradient_scaffold.dart`).
- `MoodSelector` (`mood_selector.dart`): a labelled emoji mood picker (Awful, Bad, Okay, Good, Great; elastic scale 1.0 to 1.15 over 300 ms). Not used by any screen (repo grep). Home uses its own private icon picker.
- `AiGlassBubble` / `UserSolidBubble` (`chat_bubbles.dart`): used by Chat only.

### 2.1 Onboarding (`/onboarding`)

Purpose: one-screen welcome; marks onboarding complete and goes to login.

Layout, top to bottom (`onboarding_screen.dart:33-134`; padding 24 horizontal, 20 vertical, on `AmbientBackground`):
1. Header row: wordmark text "MindMentor" (`titleLarge`, `primary`, bold, `:45-52`) left; text button "Skip" right (`:53-62`).
2. Spacer.
3. `GlassCard` (padding 24/28) centred: 96 px circle (`primary` at 15%) with `Icons.favorite` 48 px (`:74-86`); heading "A Safe Space" (`headlineLarge`, centred); body "A non-judgmental AI space designed for your well-being and absolute privacy." (`bodyLarge`, `onSurfaceVariant`).
4. Spacer.
5. Three page-indicator dots (first is a 24 px primary pill, others 8 px hint-colour dots; `AnimatedContainer` 250 ms, `:106-123`).
6. 24 px gap, then `PillButton` "Get Started" with trailing `Icons.arrow_forward_rounded` (`:125-129`).

All visible strings, in order: "MindMentor", "Skip", "A Safe Space", "A non-judgmental AI space designed for your well-being and absolute privacy.", "Get Started".

Actions: "Skip" and "Get Started" do the same thing: `onboardingStatusProvider.complete()` (writes `has_seen_onboarding=true` to secure storage), then `context.go('/login')` (`:20-26`).

States: none (no loading, error, or disabled state). Data: none; the only provider is `onboardingStatusProvider`.

Animation: only the indicator dot `AnimatedContainer`, which never changes because the active index is hard-coded to 0 (`:113`, `:116`). Route-level fade.

### 2.2 Login (`/login`)

Purpose: email/password sign-in, with guest entry and a link to register.

Layout (`login_screen.dart:95-361`; scrollable, 28 px side padding, `AmbientBackground`):
1. Top gap 8% of screen height.
2. 80 px rounded square with the primary gradient and glow shadow, white `Icons.psychology_rounded` 42 px (`:110-123`).
3. Title "Welcome Back" (`displayMedium`, bold); subtitle "Sign in to continue your journey" (`bodyLarge`, secondary).
4. `GlassCard` (padding 24, medium shadow) with a `Form`:
   - Label "Email"; field, hint "you@example.com", leading `Icons.mail_outline_rounded`, email keyboard, autocorrect off, "next" action.
   - Label "Password"; field, hint "••••••••", leading `Icons.lock_outline_rounded`, trailing eye toggle (`visibility_off_rounded` / `visibility_rounded`), "done" action submits the form (`:212`).
   - Conditional inline error box (red tinted, `Icons.info_outline_rounded`, message text 13 px) (`:257-294`).
   - `PillButton` "Sign In" (primary gradient, leading `Icons.arrow_forward_rounded`, loading spinner while `authState.isLoading`) (`:297-307`).
   - `PillButton` "Continue as Guest" (outlined, `primary`, `Icons.person_outline_rounded`) (`:311-320`).
5. Footer row: "Don't have an account? " plus tappable text "Sign Up" (primary, bold) (`:329-351`).

Strings, in order: "Welcome Back", "Sign in to continue your journey", "Email", "you@example.com", "Password", "••••••••", validation "Please enter your email", "Please enter a valid email", "Please enter your password", "Sign In", "Continue as Guest", "Don't have an account? ", "Sign Up". Server error text comes from `authNotifierProvider.errorMessage` (string defined in `auth_provider.dart`, not read).

Validation: email must be non-empty and contain `@` and `.` (`:185-193`); password must be non-empty (`:246-251`). Email is not trimmed when submitted (`:62`).

Actions:
- Sign In: validate, clear error, `authNotifier.signIn(email, password)` (`:55-65`). Success navigation is by the guard (section 1.3).
- Continue as Guest: `guestModeProvider.enable()` then `context.go('/')` (`:67-72`).
- Sign Up: `context.go('/register')` (`:340`).
- Eye icon toggles obscure (`:220-231`).

States:
- Loading: spinner inside Sign In button (the button still accepts taps, `pill_button.dart:70-74`).
- Error: shown twice. A floating red snackbar with the message (`:76-90`), and an inline red box (`:257-294`). The listener clears the error immediately after showing the snackbar (`:88`), so the inline box is removed almost at once (inference from `:88` and `:257`).
- Validation error: standard Material inline field error.
- Empty/disabled: none.

Data: `authNotifierProvider` (`AppAuthState` with `isLoading`, `errorMessage`). No model.

Animation: whole content fades in over 800 ms (easeOutCubic) while sliding up 5% (`:32-44`, `:101-105`); `PillButton` press scale; route fade.

### 2.3 Register (`/register`)

Purpose: create an account (email, password, optional display name).

Layout (`register_screen.dart:118-333`): same structure as Login with a 72 px icon `Icons.favorite_rounded` (not the `psychology` icon used on Login, `:141-145`), top gap 5% of screen height.
1. Title "Create Account"; subtitle "Begin your well-being journey".
2. `GlassCard` form:
   - Label "Display Name (optional)"; hint "How should we call you?"; `Icons.person_outline_rounded`; words capitalised.
   - Label "Email"; hint "you@example.com".
   - Label "Password"; hint "At least 6 characters"; eye toggle.
   - Label "Confirm Password"; hint "Re-enter your password"; eye toggle; "done" submits (`:255`).
   - `PillButton` "Create Account" (gradient, `Icons.arrow_forward_rounded`, loading state).
3. Footer: "Already have an account? " plus "Sign In".

Strings, in order: "Create Account", "Begin your well-being journey", "Display Name (optional)", "How should we call you?", "Email", "you@example.com", "Password", "At least 6 characters", "Confirm Password", "Re-enter your password", validation "Please enter your email", "Please enter a valid email", "Please enter a password", "Must be at least 6 characters", "Passwords do not match", "Create Account", "Already have an account? ", "Sign In".

Actions: Create Account validates then `authNotifier.signUp(email, password, displayName or null)` (`:60-73`); "Sign In" link `context.go('/login')` (`:312`). No guest button here.

States: same as Login (spinner in button; error as floating red snackbar with the same listener, `:99-113`; there is no inline error box on this screen). No success state is shown on this screen: no "check your email" copy and no confirmation message; whether the account needs email confirmation is decided by Supabase config and `auth_provider.dart` (not read).

Data: `authNotifierProvider`. Animation: same fade and slide as Login.

### 2.4 App shell (`lib/features/home/app_shell.dart`)

See 1.2 for contents. It has no strings of its own other than the four labels. No loading or error state. Animation: nav active pill `AnimatedContainer` 200 ms easeOutCubic (`glass_bottom_nav.dart:56-58`).

### 2.5 Home / mood check-in (`/`, tab 0, `HomeScreen`)

Purpose: greet the user, let them log a mood with one tap, show the five latest entries.

Layout (`lib/features/mood/home_screen.dart:81-221`; `ListView`, padding 24/16/24/24, `AmbientBackground`):
1. Header row: left column with greeting `"{Good morning|Good afternoon|Good evening}, {name}."` (`headlineLarge`) and today's date formatted "EEEE, MMMM d" (e.g. "Friday, December 11") (`bodyMedium`); right: circular avatar button (`Icons.person_rounded` in `primary`, ring `primary` 60%) (`:88-125`).
   - Greeting buckets: before 12:00 morning, before 17:00 afternoon, otherwise evening (`:24-29`).
   - Name: `display_name` user metadata, else the email local part, else "there" (`:31-40`). Read once via `ref.read`, so it does not update live (inference).
2. `GlassCard` "How are you feeling today?" (`titleLarge`, bold) with a `Wrap` of five 46 px circular icon buttons, spacing 12 (`:127-169`). Icon only; NO text labels are visible. In order (`:237-268`):
   1. Radiant: `Icons.wb_sunny`, score 5, `AppColors.moodGreat`
   2. Calm: `Icons.cloud_queue`, score 4, `moodGood`
   3. Fluid: `Icons.water_drop`, score 3, `moodOkay`
   4. Restless: `Icons.air`, score 2, `moodBad`
   5. Stormy: `Icons.thunderstorm`, score 1, `moodAwful`

   Selected state: circle filled with the mood colour at 25% and a 1.5 px mood-colour border; 200 ms `AnimatedContainer` (`:147-163`).
3. Heading "Recent Reflections" (`headlineMedium`).
4. Async list from `recentMoodsProvider` (`:173-216`): up to 5 `_RecentMoodTile` cards (`.take(5)`, `:201`).

Recent tile (`:271-371`): 44 px rounded square tinted with the mood colour at 15% holding an EMOJI (Radiant 😄, Calm 😊, Fluid 😐, Restless 😟, Stormy 😢, unknown 😐; `:276-291`); mood type text (15 px, semibold) and, if present, a one-line note; right-aligned relative time in 12 px `textHint`: "Just now", "{n}m ago", "{n}h ago", "{n}d ago" (up to 6 days), then "MMM d" (`:363-370`).

Strings, in order: "Good morning/afternoon/evening, {name}.", date, "How are you feeling today?", (no visible mood labels), "Recent Reflections", empty state "🌱" / "No reflections yet" / "Start by checking in above!", error "Unable to load moods: {exception}", snackbars "Please sign in to log your mood." and "{Mood label} saved", tile times above.

Actions:
- Avatar: `context.push('/profile')` (`:105`).
- Mood icon tap: sets it selected, calls `moodRepositoryProvider.insertMood(item.label)` immediately; no confirmation, no note field, no undo (`:42-72`). The label string is what is stored; the score field of `_MoodItem` is defined (`:227`) but not passed in this screen.
  - Success: floating snackbar "{label} saved" coloured with the mood colour (`:61-71`).
  - Any exception: floating red snackbar "Please sign in to log your mood." (`:47-58`); the icon stays selected (`:43` sets it before the call) and the message is shown for any failure, not only for signed-out users.

States: loading = centred `CircularProgressIndicator` in `primary` (`:206-211`); empty = card with the seedling emoji (`:176-198`); error = card with raw exception text (`:212-215`); data = tile list. After a successful save the list refreshes only if the provider invalidates itself (provider not read).

Data: `recentMoodsProvider` (async list of `MoodLog` with `moodType`, `note`, `createdAt`, `moodScore`), `moodRepositoryProvider`, `authNotifierProvider` (user, display name). Guests have no user, so logging fails with the sign-in snackbar; the screen does not otherwise explain guest limits.

Animation: mood circle 200 ms colour/border change; no entrance animation.

### 2.6 Chat (`/chat`, tab 1, `ChatScreen`)

Purpose: empathetic AI conversation via the Supabase Edge Function `ai_proxy`, with a client-side crisis redirect.

Layout (`lib/features/chat/chat_screen.dart:85-228`; transparent app bar; body on `AmbientBackground`):
1. App bar: 40 px frosted circle with `Icons.psychology_rounded` (`:97-119`); title "MindMentor" (`titleLarge`, bold) with a status line under it: "Thinking..." (`AppColors.accent`) while loading, else "Online" (`AppColors.secondary`) (`:124-137`). The status is "Online" in every non-loading state, including guest/error states (`:131`). Right action: refresh icon button, tooltip "New conversation" (`:144-148`).
2. Message area (expanded): empty state when there are no messages, else a `ListView` of bubbles plus a typing indicator row while loading (`:155-175`).
3. Error strip (when `chatState.error != null`): full-width, red-tinted, centred 13 px red text (`:176-192`). Not dismissible, no retry button.
4. Locked strip (when `isLocked`): `AppColors.emergencyLight` background, lock icon, text "Chat locked — crisis resources available", and text button "Get Help" (`:193-222`).
5. Input bar (only when NOT locked): frosted pill with an add button (`Icons.add_circle`, `primary`), multi-line `TextField` (1 to 4 lines, sentence caps, hint "Share what's on your mind..."), and send button (`Icons.send_rounded`, grey while loading, `primary` otherwise) (`:230-287`).

Empty state (`:290-346`): 88 px gradient rounded square with `Icons.psychology_rounded`; "Hello. I'm here."; "How are you feeling right now?"; four suggestion chips in a wrapping row: "Yes, let's try it" (emphasised), "Not right now", "I need to vent" (emphasised), "Help me relax". Emphasised chips use a `primary` border and tint; others a white 10% border (`:348-392`).

Bubbles: assistant = left, 30 px `primary` circle avatar with psychology icon, frosted glass bubble with a 4 px top-left corner; user = right, solid `surfaceContainerHigh` bubble with a 4 px top-right corner; 48 px opposite margin; body text `bodyLarge` at 1.6 line height (`:394-439`, `chat_bubbles.dart`). No timestamps, no sender names, no per-message state (a message that failed to send still looks sent).

Typing indicator: avatar plus a glass bubble holding three 8 px dots whose opacity pulses 0.3 to 1.0 with a 0.3 phase offset, 1200 ms loop (`:441-549`).

Strings, in order: "MindMentor", "Thinking..." / "Online", tooltip "New conversation", "Hello. I'm here.", "How are you feeling right now?", the four chips above, "Share what's on your mind...", "Chat locked — crisis resources available", "Get Help". Error strings from `chat_provider.dart`: "Chat is unavailable in guest mode. Please sign in." (`:164`), "Please sign in to chat." (`:165`, `:201`), "Unable to start chat session." (`:178`), "Unable to create chat session." (`:210`), "Session expired. Please sign in again." (401), "Too many requests. Please wait a moment." (429), "AI service is temporarily unavailable." (502), "Something went wrong. Please try again." (other function errors) (`:289-292`), "Connection error. Please check your internet." (any other exception, `:274`). AI fallback text when the function returns no `message`: "I'm here for you. Could you tell me more?" (`:245-247`).

Actions:
- Send (button or keyboard submit): `_handleSubmit` (`chat_screen.dart:55-72`): ignore blank; crisis check (section 3); else `sendMessage` then clear the field and scroll.
- Suggestion chip tap: `sendMessage(label)` directly, no crisis check (`:372-374`).
- Refresh: `clearChat()` resets all chat state (`:144-148`, `chat_provider.dart:282-284`).
- Get Help: `context.push('/emergency')` (`:217`).
- Add button: does nothing (`onPressed: () {}`, `:250-254`).

Send pipeline (`chat_provider.dart:192-277`): blank, loading or locked: return silently. No session: error "Please sign in to chat." Otherwise ensure a session (reuse today's active `chat_sessions` row or insert one titled "Session {month}/{day}", `:84-133`), append the user message optimistically, send the last 20 non-system messages to `ai_proxy` with `sessionId`, append the reply. Persistence of messages is server-side (`:187-191`); history of up to 100 messages is loaded when an existing session is found (`:136-151`).

States: initial load (`isLoading` true while `initializeChat`): header shows "Thinking...", but the body still shows the empty state because the typing indicator lives in the list branch only (`:156-175`); empty; messages; sending (typing indicator, grey send icon, send still tappable but ignored); error strip; locked. Guest: error strip with the guest message, but the input bar stays visible and sending produces "Please sign in to chat." (`chat_provider.dart:157-168`, `:201`).

Data: `chatProvider` (`ChatState`: messages, isLoading, sessionId, error, isLocked), `ChatMessage` model (`core/models/message.dart`, not read), Supabase tables `chat_sessions`, `messages`, function `ai_proxy`.

Animation: typing dots; auto-scroll to bottom 300 ms easeOutCubic after a 100 ms delay when message count grows (`:42-52`, `:79-87`); glass blurs (sigma 12 to 16) on avatar, bubbles and input.

### 2.7 Library (`/library`, tab 2, `LibraryScreen`)

Purpose: browse meditations, articles and exercises. Currently a static mock; nothing is interactive.

Layout (`lib/features/library/library_screen.dart:15-150`; `ListView`, padding 24/16/24/24):
1. Title "Resource Library" (`headlineLarge`); subtitle "Meditations, articles, and exercises".
2. Search `GlassCard`: `Icons.search` plus a `TextField`, hint "Search meditations, articles, exercises" (`:31-48`). The field has no controller or callbacks.
3. Horizontal category pills (44 px row): "All" (active, filled), "Meditation", "Sleep", "Focus", "Stress", "Breathwork" (outlined) (`:50-68`, `:272-279`). Index 0 is hard-coded active (`:58`); tapping does nothing (`onPressed: () {}`, `:61`).
4. Section row: "Recommended for You" (`headlineMedium`) and text button "See all" (no-op, `:77`).
5. Horizontal list (220 px tall) of 220 px wide cards (`:81-92`, `:153-246`): dark vertical gradient (`0xFF2A2F34` to `0xFF111417`, hard-coded) plus a 20% black overlay; top-left white-tinted category chip; bottom row with a 36 px `primary` circle (`Icons.play_arrow`), title (white, max 2 lines) and duration. Items (`:281-297`): "Deep Sleep Journey" / Sleep / "45 min"; "Morning Clarity" / Focus / "12 min"; "Calm Reset" / Meditation / "9 min".
6. Heading "Recent Articles & Guides", then three list cards (`:99-144`): 56 px square with a `primary` icon, title, subtitle, trailing `Icons.bookmark_border_rounded` (`:299-314`): "Understanding Mindfulness" / "5 min read · Article" (`Icons.self_improvement`); "Evening Wind Down" / "12 min read · Exercise" (`Icons.nightlight_round`); "The Science of Stress" / "8 min read · Guide" (`Icons.science`).

Actions: none work. Cards, play button, bookmark, search, category pills, "See all" are all non-functional. States: none (no loading, empty, error). Data: hard-coded constants in the file (`_categories`, `_recommended`, `_articles`); no provider or model. Animation: none. The same screen is also what `/insights` renders (1.1).

### 2.8 Insights (`InsightsScreen`; unreachable, see 1.1)

Purpose: monthly mood calendar with an average summary. Kept here because it is the only screen that visualises history.

Layout (`lib/features/insights/insights_screen.dart:46-162`; `GradientScaffold` with `AppColors.calmGradient`, transparent app bar titled "Insights", scrollable, 24 px side padding):
1. Month selector `GlassCard`: left chevron, centred month title formatted "MMMM yyyy" (e.g. "December 2026"), right chevron (`:59-82`). Previous month is unbounded; next month is a silent no-op once the current month is reached (`:34-41`), with no disabled styling.
2. Calendar `GlassCard` (`:165-246`): header row "S M T W T F S" (Sunday first, `:198`), then always six week rows of 36 px cells, so five-week months leave an empty row. Days with a log show an emoji in place of the day number; days without show the number; today has a 1.5 px `primary` border; cell fill is the mood colour at 20% (logged) or `primary` at 10% (none) (`:248-322`). When a day has several logs the highest score wins (`:178-186`). Cells are not tappable.
3. Summary card (`:324-404`): if no data "No mood data for this month"; else a 56 px tile with the average emoji, "Average Mood: {Great|Good|Okay|Bad|Awful}" (thresholds 4.5, 3.5, 2.5, 1.5) and "{count} entries this month • {avg to 1 decimal}/5.0".
4. "Mood Legend" card: 😄 Great, 😊 Good, 😐 Okay, 😟 Bad, 😢 Awful (`:116-152`).

Strings: "Insights", month title, "S","M","T","W","T","F","S", "No mood data for this month", "Average Mood: ...", "{n} entries this month • {x.x}/5.0", "Mood Legend", "Great", "Good", "Okay", "Bad", "Awful", error "Error loading moods: {exception}" (`:96`).

States: loading = centred spinner (summary hidden); error = raw exception text, summary hidden; empty = summary message while the calendar still renders blank. Data: `monthlyMoodsProvider(month)` (family, `core/providers/mood_provider.dart`, not read). Animation: none.

Copy conflict: this screen and `MoodSelector` call the five moods Great/Good/Okay/Bad/Awful, while Home stores and shows Radiant/Calm/Fluid/Restless/Stormy. The calendar maps the stored Home labels to the emoji at `:255-287`, so the legend labels never match what Home logged.

### 2.9 Emergency / Support (`/emergency` pushed, `/support` tab 3; `EmergencyScreen`)

Purpose: immediate crisis help. Always reachable by route.

Layout (`lib/features/emergency/emergency_screen.dart:34-107`; scrollable, 24 px side padding, `AmbientBackground`):
1. Top-right close button (`Icons.close_rounded` 20 px in a `surfaceVariant` rounded square, `:44-61`).
2. Heading "Take a breath." (`displayLarge`, bold, centred).
3. Body "We are here for you. You don't have to face this alone. Help is available right now." (`bodyLarge`, 1.6 line height, centred).
4. Card 1: `Icons.phone_rounded` in a circle, title "Call 988 Lifeline", subtitle "Free, confidential support 24/7", chevron.
5. Card 2: `Icons.sms_rounded` in a circle, title "Text HOME to 741741", subtitle "Connect with a crisis counselor", chevron.

Actions: close = `context.pop()` (`:47`). Card 1 launches `tel:988` if `canLaunchUrl` (`:16-21`). Card 2 launches `sms:988` (NOT 741741) (`:23-28`, `:98`). See section 3.

States: none. If `canLaunchUrl` is false (for example a device without telephony) nothing happens and no message is shown. Data: none (static). Animation: route fade with easeInOut (`app_router.dart:223-228`). Source comment calls it "Emergency 988 Crisis Intervention Screen" (`:9`).

### 2.10 Profile (`/profile`)

Purpose: identity, stats, preferences, logout.

Layout (`lib/features/profile/profile_screen.dart:46-163`; `ListView`, padding 24/16/24/24; no app bar, no back control):
1. Centred avatar (radius 40 circle, `Icons.person_rounded`, primary ring), display name (`headlineLarge`), "Member since {year}" (`bodyMedium`) (`:53-86`). Name: `display_name` metadata, else email local part, else "Guest" (`:22-27`). Year from `createdAt`; fallback "Member since 2024" when unknown (`:29-36`).
2. Stats `GlassCard`: a full-width tile "15" / "Days Streak", then two tiles "12" / "Meditations" and "5" / "Reflections" (`:88-119`). These are hard-coded literals (`:94`, `:103`, `:111`).
3. Settings `GlassCard`: switches "Daily Reminders" (default on), "Dark Mode" (default on), "Focus Mode" (default off); then chevron rows "Privacy", "Subscription", "Help Center", separated by dividers (`:121-150`).
4. Outlined red `PillButton` "Logout" with `Icons.logout_rounded` (`:152-158`).

Actions: switches only flip local `setState` booleans (`:18-20`, `:128`, `:134`, `:140`): nothing is persisted, scheduled, or applied (the app theme is `ThemeMode.system`, `main.dart:97`, so "Dark Mode" has no effect). Chevron rows have no tap handler (`_NavRow`, `:238-253`). Logout calls `authNotifier.signOut()` (`:38-40`) with no confirmation; the guard then moves to login.

States: none (no loading, error, empty). Data: `authNotifierProvider` user metadata only; stats are not backed by data.

Animation: none beyond the route fade.

---

## 3. Crisis flow

Keyword list (`lib/features/chat/chat_provider.dart:61-67`), exactly five lowercase strings:
1. `suicide`
2. `self-harm`
3. `kill myself`
4. `end my life`
5. `want to die`

Matching: lowercased input, plain substring `contains` (`:71-74`). No normalisation of punctuation, apostrophes, spaces or hyphen variants, no word boundaries, no other languages. For example "self harm" (no hyphen) does not match; "suicidal" does not match "suicide".

Where the check runs: only in the UI submit handler `_ChatScreenState._handleSubmit` (`chat_screen.dart:55-72`, check at `:61`). The provider doc says it "MUST be called BEFORE sendMessage in the UI layer" (`chat_provider.dart:69-70`), but `sendMessage` itself does not check (`:192-277`). The empty-state suggestion chips call `sendMessage` directly (`chat_screen.dart:372-374`), bypassing the check (their four fixed labels contain no keywords). The AI reply is not scanned. Whether the Edge Function `ai_proxy` has its own crisis logic is outside the files read.

What happens on a match (`chat_screen.dart:61-67`):
1. `lockChat()` sets `isLocked = true` (`chat_provider.dart:77-79`).
2. The text field is cleared.
3. `context.push('/emergency')`: full-screen Emergency route over the shell.
4. The message is NOT added to the transcript, NOT sent to the AI, and NOT saved by this code path. It silently disappears.

Chat afterwards: input bar is removed (`chat_screen.dart:223`); a locked strip shows "Chat locked — crisis resources available" with a "Get Help" button that pushes `/emergency` again (`:193-222`). Earlier messages remain visible. The refresh action stays in the app bar (`:144-148`) and `clearChat()` resets the whole state to `const ChatState()` (`chat_provider.dart:282-284`), which sets `isLocked` back to false. So the "permanent for this session" lock (`:76`) can be undone by one tap on "New conversation". The lock is not persisted: a process restart (or any recreation of `chatProvider`) clears it (inference: `chatProvider` is a plain `StateNotifierProvider`, `:300-302`).

Emergency screen offers (`emergency_screen.dart`):
- Heading "Take a breath."; body "We are here for you. You don't have to face this alone. Help is available right now."
- Card "Call 988 Lifeline" / "Free, confidential support 24/7": opens the dialer with `tel:988` (`:16-21`).
- Card "Text HOME to 741741" / "Connect with a crisis counselor": the label says text HOME to 741741 but the tap opens `sms:988`, with no 741741 recipient and no pre-filled body (`:23-28`, `:98`). The user is sent to the wrong number.
- Close (X). No links, no web resources, no other numbers, no "I'm safe" or return-to-chat option beyond close.

Country assumption: entirely US. 988 Suicide & Crisis Lifeline (named in the doc comment `:9-12` and the card title), and 741741 (the US Crisis Text Line short code). There is no locale detection, no country switch, and no non-US fallback. The Emergency text is hard-coded English. The route is exempt from all guards (`app_router.dart:106`), and `/emergency` is in `_publicPaths` (`:78`), but no UI outside Chat links to it (not Login, Register, Onboarding, Home, Profile).

---

## 4. Gaps and rough edges

Dead or stub controls
- Chat attach button `Icons.add_circle` does nothing (`chat_screen.dart:250-254`).
- Library: search field, six category pills, "See all", recommended cards, play buttons, article rows and bookmark icons are all inert (`library_screen.dart:38-44`, `:61`, `:77`, `:136-139`, `:153-246`).
- Profile: Daily Reminders, Dark Mode and Focus Mode switches change local state only and are lost on leaving the screen (`profile_screen.dart:18-20`); Privacy, Subscription, Help Center rows have no handler (`:143-147`, `:238-253`).
- Onboarding page dots imply 3 pages but there is 1, and "Skip" equals "Get Started" (`onboarding_screen.dart:108-123`, `:20-26`, `:53`, `:125-129`).
- `InsightsScreen`, `lib/shared/widgets/app_shell.dart`, `MoodSelector` and (beyond Insights) `GradientScaffold` are unused code. The `/insights` route shows Library (`app_router.dart:197-202`).

Wrong behaviour that affects users
- "Text HOME to 741741" opens `sms:988` (`emergency_screen.dart:23-28`, `:98`).
- Crisis message is dropped silently (not shown, not stored), and the lock is removable via "New conversation" (`chat_screen.dart:61-67`, `:144-148`, `chat_provider.dart:282-284`).
- "New conversation" does not start a new session: `sessionId` is cleared, and the next send finds today's active session and reloads its history (`chat_provider.dart:282-284`, `:100-117`) (inference).
- Chat input is cleared even when the send is ignored (loading, no session) so the text is lost (`chat_screen.dart:69-70`, `chat_provider.dart:193`, `:200-204`).
- Send button looks disabled while loading (grey) but is still tappable and silently ignored (`chat_screen.dart:271-279`).
- Header says "Online" when chat is actually unavailable (guest, error) (`chat_screen.dart:131`).
- Guest users: chat error appears but input stays; mood logging fails with "Please sign in to log your mood."; nothing on Login explains what guest mode can and cannot do (`login_screen.dart:311-320`, `chat_provider.dart:157-168`, `home_screen.dart:47-58`).
- Home mood failure message is wrong for non-auth errors, and the tapped mood stays highlighted after a failure (`home_screen.dart:43`, `:47-58`).
- Home mood taps save immediately with no undo; repeat taps insert repeat entries (`home_screen.dart:42-72`).
- Login shows each server error twice and clears it at once, so the inline box is nearly invisible (`login_screen.dart:76-90`, `:257-294`).
- `PillButton` keeps accepting taps while `isLoading`, so double sign-in or sign-up submits are possible (`pill_button.dart:70-74`).
- Emergency close uses `pop()` even when shown as the Support tab (`emergency_screen.dart:47`).
- Router rebuilds a new `GoRouter` on auth, guest and onboarding changes, and `OnboardingStatusNotifier` starts `false`, so logged-out returning users may flash onboarding (`app_router.dart:47-49`, `:85-88`) (inference).
- Chat session is initialised at app start for every user, guests included, because the shell builds all tabs (`app_shell.dart:21-26`, `chat_screen.dart:26-32`).

Placeholder and fake data
- Profile stats "15 Days Streak", "12 Meditations", "5 Reflections" are literals (`profile_screen.dart:94`, `:103`, `:111`); "Member since 2024" fallback (`:32`, `:34`).
- All Library content is invented (`library_screen.dart:272-314`).
- No profile editing, no avatar upload, no account deletion, no privacy or data controls, despite onboarding promising "absolute privacy".

Inconsistent copy and naming
- Product name: "MindMentor" appears in the UI (see top).
- Two mood vocabularies: Home Radiant/Calm/Fluid/Restless/Stormy vs Insights and `MoodSelector` Great/Good/Okay/Bad/Awful (`home_screen.dart:237-268`, `insights_screen.dart:123-152`, `mood_selector.dart:21-27`). Home shows no labels at all until after a tap.
- Logo icon differs: Login `psychology_rounded`, Register `favorite_rounded`, Onboarding `favorite`, Chat `psychology_rounded` (`login_screen.dart:118`, `register_screen.dart:141`, `onboarding_screen.dart:81`, `chat_screen.dart:112`).
- Chat chips "Yes, let's try it" and "Not right now" answer a question the screen never asked (the prompt is "How are you feeling right now?") (`chat_screen.dart:316-338`).
- The nav tab is "Support" but the screen it opens is called Emergency in code and route, and has the heading "Take a breath." with no title.
- Raw exception text is shown to users: "Unable to load moods: $e" and "Error loading moods: $e" (`home_screen.dart:213`, `insights_screen.dart:96`).
- Vocabulary drift: Library says "Resource Library", Home says "Reflections" for mood entries, Profile says "Reflections" and "Meditations" (a count with no feature behind it).

Missing states
- Home and Library have no pull-to-refresh or retry on error. Chat error strip has no retry or dismiss (`chat_screen.dart:176-192`).
- Chat has no initial-loading skeleton (empty state shows while loading, `chat_screen.dart:156-175`), no failed-message marker, no timestamps.
- Register has no success or "verify your email" state (`register_screen.dart:60-73`).
- No offline state anywhere. No unknown-route page (`app_router.dart`). Startup config failure throws with no screen (`main.dart:29-36`).
- No forgot-password flow on Login.
- Insights: no disabled style for the forward chevron, always six calendar rows, no tap to see a day's entries.

Emoji used as icons or content
- Home empty state "🌱" (`home_screen.dart:182`); Home recent tiles 😄 😊 😐 😟 😢 (`:276-291`).
- Insights day cells, summary and legend (`insights_screen.dart:127-148`, `:272-287`, `:350-365`); `MoodSelector` (`mood_selector.dart:22-26`).
- Emoji render with the platform font, so they differ per device and do not follow the app palette. The rest of the app uses Material icons, and Home's picker uses different icons from Home's recent list for the same moods (sun, cloud, drop, wind, storm vs emoji faces).

Accessibility
- Almost no semantics: the only accessible name set in all inspected files is the chat refresh tooltip (`chat_screen.dart:147`). No `Semantics`, `semanticLabel` or other tooltips (grep over features, shared, router, main).
- Icon-only controls with no label: five Home mood buttons, Home avatar, password eye toggles, Chat add and send buttons, Emergency close, Insights month chevrons.
- Tappable `GestureDetector` surfaces with no role or ripple: nav items (`glass_bottom_nav.dart:53-55`), `GlassCard` with `onTap` (`glass_card.dart:34`), `PillButton` (`pill_button.dart:69`), suggestion chips (`chat_screen.dart:371`), text links "Sign Up" and "Sign In" (`login_screen.dart:339-349`, `register_screen.dart:311-321`).
- Small touch targets: "Sign Up" / "Sign In" links are about 15 px text; Home mood circles about 46 px and avatar about 44 px (under the 48 dp Android guideline); suggestion chips about 38 px tall (`chat_screen.dart:376`); Library category pills 40 px.
- Colour-only meaning: selected mood (tint and border in mood colour), active nav tab (colour and faint tint), emphasised vs plain suggestion chips, Home tile and Insights cell colour, chat status "Online" (green) vs "Thinking..." (accent), error vs normal (red).
- Small, low-emphasis text on dark glass: 11 px nav labels, 12 px timestamps and 13 px error text in `textHint` or red tints. Contrast not verifiable without the theme file.
- Text scaling: many fixed `fontSize` values (11 to 16) and fixed-size boxes (Library cards 220x220, calendar cells 36x36) (inference: may clip at large font scales).
- Motion: no reduced-motion handling for the 800 ms entrance, looping typing dots or press scales.
- Password fields: no `autofillHints`, so no password-manager hints (`login_screen.dart:208-252`).

Hard-coded values and theming
- `GlassCard` fill `0xFF1D2023`, Library card gradient `0xFF2A2F34`/`0xFF111417` and `PillButton` text colour `0xFF0F1215` are fixed dark colours, regardless of theme (`glass_card.dart:49`, `library_screen.dart:172`, `pill_button.dart:63`). Screens read `AppColors.*` constants (background, surface, text) directly rather than `Theme` colours, and `main.dart` branches `AppColors.darkSurface` vs `surface` only for the system bar (`:79-81`); how light mode renders depends on `core/theme/app_theme.dart` (not read) (inference).
- Layout magic numbers: bottom nav reserve `92 + inset` (`app_shell.dart:45`); the Chat input bar also wraps in `SafeArea` (`chat_screen.dart:231`), so the bottom inset may be applied twice (inference). Keyboard behaviour of the floating nav over the chat input has not been verified.
- Fixed strings and values: Edge Function name `ai_proxy` (`chat_provider.dart:236`), history window 20 (`:228`), loaded messages 100 (`:144`), "Session {m}/{d}" titles (`:124`), onboarding storage key (`app_router.dart:42`), numbers 988 and 741741 (`emergency_screen.dart:17`, `:24`, `:92`).
- Hard-coded English only: no localisation layer.
- Date and time formats are fixed English patterns (`DateFormat('EEEE, MMMM d')`, `'MMM d'`, `'MMMM yyyy'`).
- Three separate private re-definitions of a class named `AnimatedBuilder` shadow Flutter's own (`chat_screen.dart:551`, `mood_selector.dart:157`, `pill_button.dart:126`).
- Portrait lock (`main.dart:18-21`).
