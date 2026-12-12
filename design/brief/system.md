# Mind Atlas - current design system inventory (as in code)

Source state: repo `F:/Projects/MindMentor`, branch main, commit 14180b6. The app is still named MindMentor in code. All references are `file:line` under `lib/` unless stated otherwise. Usage counts are grep matches of the token name across all of `lib/`, so they include the theme file, `main.dart` and shared widgets. A count of 0 means the token is defined but never referenced.

Short version: one visual identity exists (dark, blue-primary, glass cards). It is defined once, in `lib/core/theme/app_theme.dart` (437 lines). The "light" theme is dark in practice. Every shared widget except one is used. Fonts come from google_fonts at runtime. No animation package is used.

---

## 1. Tokens in use

### 1.1 Colour constants (`AppColors`, `core/theme/app_theme.dart:8-79`)

| Constant | Hex | Line | Matches in lib/ (files) |
|---|---|---|---|
| primary | 0xFF9ECAFF | 12 | 52 (12) |
| primaryLight | 0xFFC6DEFF | 13 | 0 |
| primaryDark | 0xFF7AAEF3 | 14 | 0 |
| secondary | 0xFF8BC6A5 | 17 | 4 (3) |
| secondaryLight | 0xFFB5DEC8 | 18 | 0 |
| accent | 0xFFF4C27F | 19 | 1 (1) |
| background | 0xFF111417 | 22 | 11 (10) |
| surface | 0xFF1D2023 | 23 | 8 (5) |
| surfaceVariant | 0xFF23272B | 24 | 13 (9) |
| warmCream | 0xFF111417 | 25 | 0 |
| darkBackground | 0xFF111417 | 28 | 2 (1) |
| darkSurface | 0xFF1D2023 | 29 | 4 (2) |
| darkSurfaceVariant | 0xFF23272B | 30 | 3 (1) |
| darkElevated | 0xFF2A2F34 | 31 | 1 (1, theme only) |
| textPrimary | 0xFFE6E9EE | 34 | 7 (3) |
| textSecondary | 0xFFB3BAC2 | 35 | 13 (7) |
| textHint | 0xFF7C848D | 36 | 19 (12) |
| darkTextPrimary | 0xFFE6E9EE | 39 | 4 (1) |
| darkTextSecondary | 0xFFB3BAC2 | 40 | 1 (1) |
| darkTextHint | 0xFF7C848D | 41 | 2 (1) |
| moodGreat | 0xFF6BCB77 | 44 | 5 (3) |
| moodGood | 0xFF9DC4E8 | 45 | 5 (3) |
| moodOkay | 0xFFF4C27F | 46 | 6 (3) |
| moodBad | 0xFFE8A87C | 47 | 5 (3) |
| moodAwful | 0xFFD4726A | 48 | 5 (3) |
| emergency | 0xFFFFB4AB | 51 | 14 (6) |
| emergencyLight | 0xFFFDEDED | 52 | 1 (1, `features/chat/chat_screen.dart:197`) |
| emergencyDark | 0xFF3D1A1A | 53 | 0 |

Headline hexes: primary 9ECAFF, background 111417, surface 1D2023, text E6E9EE (secondary B3BAC2, hint 7C848D).

Hardcoded colours outside `AppColors`:
- 0xFF0F1215: on-primary / button foreground. `core/theme/app_theme.dart:169,171,203,272,274,307`; `shared/widgets/pill_button.dart:63`. Not a named token.
- 0xFF1D2023: default fill of GlassCard, duplicates `AppColors.surface` (`shared/widgets/glass_card.dart:49`).
- 0xFF2A2F34 to 0xFF111417: video-card gradient, `features/library/library_screen.dart:172`. First stop equals `darkElevated`, second equals `background`.
- `Colors.white` used as a solid colour: `features/auth/login_screen.dart:120`, `register_screen.dart:143`, `chat/chat_screen.dart:310`, `library/library_screen.dart:199,218,225`.
- `Colors.white` with alpha as glass borders and overlays: 0.04 (`chat_screen.dart:369`), 0.08 (`glass_bottom_nav.dart:43`, `chat_screen.dart:244`), 0.1 (`glass_card.dart:54`, `chat_bubbles.dart:35`, `chat_screen.dart:108,363,505`), 0.2 (`library_screen.dart:193`), 0.8 (`library_screen.dart:235`).
- `Colors.black` with alpha: `library_screen.dart:180` (0.2), and inside `AppShadows` (section 1.5).

### 1.2 Gradients (`app_theme.dart:55-78`)

| Name | Direction | Stops | Matches |
|---|---|---|---|
| primaryGradient | topLeft to bottomRight | B8D8FF, 9ECAFF, 7FB6FF | 5 (login, register, chat) |
| calmGradient | topCenter to bottomCenter | 1D2023, 111417 | 1 (`shared/widgets/gradient_scaffold.dart:24`) |
| darkCalmGradient | same | 1D2023, 111417 (identical to calmGradient) | 0 |
| sunsetGradient | topLeft to bottomRight | F8E8D4, E8C4A8, D4A088 | 0 |

primaryGradient use sites: `auth/login_screen.dart:114,301`, `auth/register_screen.dart:137,287`, `chat/chat_screen.dart:305`.

### 1.3 Text styles

Defined in `_buildTextTheme` (`app_theme.dart:370-436`). Base is Inter, display/headline/title overrides come from Plus Jakarta Sans. Colour is textPrimary unless noted.

| Role | Family | Size | Weight | Line height | Letter spacing | Line |
|---|---|---|---|---|---|---|
| displayLarge | Plus Jakarta Sans | 34 | 700 | default | -0.6 | 381 |
| headlineLarge | Plus Jakarta Sans | 24 | 700 | default | -0.4 | 387 |
| headlineMedium | Plus Jakarta Sans | 20 | 600 | default | -0.3 | 393 |
| headlineSmall | Plus Jakarta Sans | 18 | 600 | default | -0.2 | 399 |
| titleLarge | Plus Jakarta Sans | 18 | 600 | default | -0.2 | 405 |
| bodyLarge | Inter | 16 | 400 | 1.6 | none | 411 |
| bodyMedium (textSecondary) | Inter | 14 | 400 | 1.6 | none | 417 |
| bodySmall (textSecondary) | Inter | 12 | 400 | 1.6 | none | 423 |
| labelLarge | Inter | 16 | 400 | 1.6 | none | 429 |
| AppBar title | Plus Jakarta Sans (headlineMedium copy) | 22 | 700 | default | -0.3 | 186, 290 |

Not overridden (library defaults on an Inter base): displayMedium, displaySmall, titleMedium, titleSmall, labelMedium, labelSmall. The screens still read `textTheme.titleMedium` 8 times and `textTheme.displayMedium` 2 times (see section 8).

Screen reads of the theme (matches): bodyMedium 10, titleMedium 8, bodyLarge 7, bodySmall 6, headlineLarge 5, titleLarge 4, headlineMedium 4, labelLarge 3, displayMedium 2, displayLarge 1.

Inline `TextStyle(` in 7 files (login 5, register 3, chat 2, insights 6, home 4, shared app_shell 1, mood_selector 2). Inline `fontSize:` literals: 16 x5, 15 x5, 14 x5, 13 x5, 22 x3, 12 x3, 20 x2, 18 x2, 11 x2, 40 x1, 34 x1, 28 x1, 24 x1. Sizes 11, 13, 15, 22, 28, 40 are not theme roles. `FontWeight` literals: w700 x19, w600 x16, w400 x5, w500 x3. Inline `letterSpacing` literals: -0.2 x3, -0.3 x3, -0.4 x1, -0.6 x1.

### 1.4 Radii

`AppRadius` (`app_theme.dart:92-106`): sm 8, md 16, lg 24, xl 32, pill 100, plus getters `smBorder` ... `pillBorder`.

Matches: smBorder 0, mdBorder 8, lgBorder 20, xlBorder 7, pillBorder 9. The raw doubles `AppRadius.sm/md/lg/xl/pill` have 0 external uses.

Literal radii outside the class: `Radius.circular(24)` x15, `Radius.circular(4)` x5 (chat bubble tail corners, `chat_bubbles.dart:17-20,29-32,63-66`, `chat_screen.dart`), `BorderRadius.circular(999)` x1, `BorderRadius.circular(10)` x1. `GlassCard.borderRadius` defaults to 24 (`glass_card.dart:27`).

### 1.5 Spacing

`AppSpacing` (`app_theme.dart:81-90`): xs 4, sm 8, md 16, lg 24, xl 32, xxl 48. Only `AppSpacing.lg` is referenced (2 matches, both divider space in the theme: `app_theme.dart:252` and `:356`). Screens use raw literals instead.

Recurring literals:
- `SizedBox(height: ...)`: 24 x13, 8 x11, 12 x8, 4 x7, 28 x6, 20 x6, 16 x5, 32 x4, 6 x3, 18 x3. `SizedBox(width: ...)`: 10 x5, 8 x4, 12 x4, 16 x3.
- `EdgeInsets`: all(16) x8, all(20) x5, symmetric(horizontal: 28) x3, fromLTRB(24,16,24,24) x3, symmetric(horizontal: 32, vertical: 16) x2, symmetric(horizontal: 24) x2, symmetric(horizontal: 18, vertical: 14) x2, symmetric(horizontal: 12, vertical: 10) x2, all(24) x2.
- Values 6, 10, 18, 20, 28 are off the 4/8/16/24/32/48 scale.

### 1.6 Shadows (`AppShadows`, `app_theme.dart:108-151`)

| Name | Colour | Blur | Offset | Matches |
|---|---|---|---|---|
| soft | black 0.04 | 12 | (0,4) | 1 (`glass_card.dart:40`, default) |
| medium | black 0.06 | 20 | (0,8) | 2 |
| elevated | black 0.08 | 32 | (0,12) | 0 |
| colorShadow(c) | c at 0.3 | 16 | (0,6) | 4 (`pill_button.dart:92`, `mood_selector.dart:122`, `login_screen.dart:116`, `register_screen.dart:139`) |
| darkSoft | black 0.2 | 16 | (0,4) | 0 |

Black shadows at alpha 0.04 to 0.08 on a near-black (111417) background are effectively invisible. They were tuned for a light background.

Blur filters: `ImageFilter.blur` sigma 16 (`glass_card.dart:45`, `glass_bottom_nav.dart:36`, one more), sigma 12 (`chat_bubbles.dart:23`, two chat_screen sites), sigma 100 (`ambient_background.dart:21,36`).

### 1.7 Durations and curves

| Duration | Curve | Where |
|---|---|---|
| 100 ms | easeInOut | pill_button press scale (`pill_button.dart:46,51`) |
| 200 ms | default linear | `features/mood/home_screen.dart:148` |
| 200 ms | easeOutCubic | `glass_bottom_nav.dart:57-58` |
| 250 ms | default linear | `features/onboarding/onboarding_screen.dart:111` |
| 250 ms | easeOutCubic | `shared/widgets/app_shell.dart:88-89` (unused file) |
| 300 ms | elasticOut | mood_selector scale (`mood_selector.dart:55,61`, unused widget) |
| 300 ms | easeOutCubic | `mood_selector.dart:104-105`; chat auto-scroll `chat_screen.dart:47-48` |
| 800 ms | easeOutCubic | login and register entrance (`login_screen.dart:34,38`, `register_screen.dart:37,41`) |
| 1200 ms | linear, repeating | chat typing indicator (`chat_screen.dart:455`) |
| default | default | route fade transitions (`core/routing/app_router.dart:140-230`) |

---

## 2. Shared widgets (`lib/shared/widgets/`)

Nine files, 9 public widget classes (plus a data class and a nav item class). Usage counts are screens that instantiate the widget (grep over `lib/` excluding the shared folder).

| Widget | File | Renders | Parameters | Used (count, screens) | Animation |
|---|---|---|---|---|---|
| AmbientBackground | `ambient_background.dart` | Stack with two blurred circles (320 px primary at 0.12 alpha top-left, 360 px secondary at 0.12 alpha bottom-right, sigma 100) behind a child | `child` | 8 screens: login, register, chat, emergency, library, home, onboarding, profile | none |
| GlassCard | `glass_card.dart` | Frosted card: blur 16, fill 1D2023 at 0.4 alpha, 1 px white 0.1 border, radius 24, soft shadow, 20 px padding | `child`, `padding`, `margin`, `color`, `gradient`, `onTap`, `shadow`, `borderRadius=24` | 18 instantiations in 9 files: login 1, register 1, emergency 1, insights 5, library 3, home 4, onboarding 1, profile 2 | none |
| PillButton | `pill_button.dart` | Pill button, height 52, optional leading and trailing icon, outlined mode, loading spinner (20 px), colour shadow | `label`, `onPressed`, `icon`, `trailingIcon`, `backgroundColor`, `textColor`, `gradient`, `isOutlined=false`, `isLoading=false`, `height=52` | 6 sites in 5 screens: login 2, register 1, library 1, onboarding 1, profile 1 | press scale 1.0 to 0.96, 100 ms easeInOut |
| GlassBottomNav + GlassBottomNavItem | `glass_bottom_nav.dart` | Floating blurred nav bar (sigma 16, surface at 0.7 alpha, radius 32), icon above 11 px label, active pill at primary 0.18 alpha | `currentIndex`, `items`, `onTap` (item: `icon`, `label`) | 1 site: `features/home/app_shell.dart:50` | AnimatedContainer 200 ms easeOutCubic |
| AiGlassBubble | `chat_bubbles.dart:5` | Assistant bubble: blur 12, surfaceContainerHighest at 0.5 alpha, white 0.1 border, top-left corner 4, others 24 | `text` | 1 site: `chat_screen.dart:433` | none |
| UserSolidBubble | `chat_bubbles.dart:49` | User bubble: surfaceContainerHigh fill, top-right corner 4, others 24 | `text` | 1 site: `chat_screen.dart:432` | none |
| GradientScaffold | `gradient_scaffold.dart` | Container with gradient (default calmGradient) around a transparent Scaffold | `body`, `appBar`, `bottomNavigationBar`, `gradient` | 1 site: `insights_screen.dart:46` | none |
| MoodSelector + MoodOption + `moodOptions` | `mood_selector.dart` | Wrap of five emoji tiles (30 px, 36 px selected), label, colour border and glow when selected | `selectedScore`, `onMoodSelected` | 0. Only `mood_selector.dart` itself references it (checked across `lib/` and `test/`) | per-tile scale 1.0 to 1.15, 300 ms elasticOut, plus 300 ms AnimatedContainer |
| AppShell (shared) | `app_shell.dart` | Bottom nav with 3 items (Home, Chat, Insights), solid surface bar | `child` | 0. The router uses a different `AppShell` in `features/home/app_shell.dart` | AnimatedContainer 250 ms easeOutCubic |

Notes:
- The live `AppShell` (`features/home/app_shell.dart`, outside the requested paths, read only 20 to 60) holds an `IndexedStack` of HomeScreen, ChatScreen, LibraryScreen, EmergencyScreen with a 92 px bottom inset, and nav items Home (`Icons.home_filled`), Chat (`Icons.chat_bubble_outline`), Library (`Icons.menu_book`), Support (`Icons.medical_services_outlined`).
- Three separate classes named `AnimatedBuilder` exist: `pill_button.dart:126`, `mood_selector.dart:157`, `chat_screen.dart:551`. Each shadows Flutter's built-in `AnimatedBuilder`.

---

## 3. Theme wiring

- Entry: `main.dart:92-98`. `MaterialApp.router` with `theme: AppTheme.lightTheme`, `darkTheme: AppTheme.darkTheme`, `themeMode: ThemeMode.system`. There is no in-app toggle (no use of `ThemeMode` outside `main.dart`).
- System UI overlay: set on every build from `MediaQuery.platformBrightnessOf` (`main.dart:76-90`). Status bar transparent, icon brightness flips, navigation bar colour is `darkSurface` in dark and `surface` in light. Both constants are 1D2023.
- Material 3: `useMaterial3: true` in both themes (`app_theme.dart:164,267`). Colour scheme is built by hand from `ColorScheme.light(...)` and `ColorScheme.dark(...)`, not `fromSeed`.
- ColorScheme fields set. Both themes: primary 9ECAFF, onPrimary 0F1215, secondary 8BC6A5, onSecondary 0F1215, surface 1D2023, onSurface E6E9EE, error FFB4AB. Dark adds `surfaceContainerHighest` 23272B (`:278`). Light does not set `surfaceContainerHighest`. Neither theme sets `surfaceContainerHigh`, which `UserSolidBubble` reads (`chat_bubbles.dart:57`), so it takes the Material default.
- Scaffold background: 111417 in both.
- Component themes in light: AppBar (flat, left title, Jakarta 22/700), BottomNavigationBar (surface fill, primary selected, hint unselected, fixed), ElevatedButton (primary fill, 0F1215 text, pill, padding 32x16, Inter labelLarge at 16), InputDecoration (filled 23272B, radius 24, no border, 1.5 px primary focus border, padding 20x16), Card (surface, radius 24, no elevation, no margin), Divider (23272B, 1 px, space 24).
- Component themes in dark: the same set plus `popupMenuTheme` (2A2F34, radius 24, `:358-363`). Light has no popupMenuTheme.
- Not defined in either theme: TextButton, OutlinedButton, FilledButton, NavigationBar, Dialog, BottomSheet, SnackBar, Switch (the Switch in `profile_screen.dart:230-231` is styled inline), Chip, ProgressIndicator, PageTransitions.

Do light and dark really differ? No, by constants. Every `dark*` colour equals its light twin hex for hex: background = darkBackground = warmCream (111417), surface = darkSurface (1D2023), surfaceVariant = darkSurfaceVariant (23272B), textPrimary = darkTextPrimary (E6E9EE), textSecondary = darkTextSecondary (B3BAC2), textHint = darkTextHint (7C848D), calmGradient = darkCalmGradient. The only differences between the two `ThemeData` objects: `Brightness` and the base `ColorScheme` defaults (`ColorScheme.light` vs `.dark` supply different values for every field not set explicitly), the text-theme base (`ThemeData.dark().textTheme` in dark, default in light; `:261-264` vs `:160-161`), `surfaceContainerHighest`, and `popupMenuTheme`. The app is effectively dark-only: the splash and web are the only light-looking surfaces (section 5).

Most screens bypass the theme and use `AppColors.*` statics directly (section 1.1 counts), so the active ThemeMode does not change what they show.

---

## 4. Fonts and icons

- Families: Inter (body, labels, and the base of the text theme) and Plus Jakarta Sans (display, headline, title, AppBar title). Nowhere else in `lib/` does a `fontFamily` or `GoogleFonts` call appear; the only four `GoogleFonts` calls are `app_theme.dart:160,161,261,262`.
- Loading: google_fonts ^6.2.1 at runtime. The package default fetches font files over the network on first use and caches them. `pubspec.yaml` declares no `fonts:` section, and `assets/fonts/` exists but is empty (0 files, and `flutter.assets` lists only `assets/images/`, `pubspec.yaml:54-55`). No `GoogleFonts.config` or bundled-font override was found in `lib/`.
- Icon sets: Material `Icons.*` only. `cupertino_icons` is in `pubspec.yaml:12` but `CupertinoIcons` is never referenced (0 matches). No icon-font or SVG package. Mixed styles are used: rounded (`_rounded`), outline (`_outline`) and filled variants side by side.
- Icons by frequency: psychology_rounded 5, visibility_rounded 3, visibility_off_rounded 3, lock_outline_rounded 3, chevron_right_rounded 3, arrow_forward_rounded 3, person_rounded 2, person_outline_rounded 2, mail_outline_rounded 2, plus 28 single-use icons (home_rounded, home_filled, chat_bubble_rounded, chat_bubble_outline, menu_book, medical_services_outlined, insights_rounded, wb_sunny, cloud_queue, water_drop, air, thunderstorm, self_improvement, nightlight_round, science, play_arrow, search, send_rounded, and others).
- Icons not matching the nav in the live shell: the dead shared `app_shell.dart` uses `home_rounded`, `chat_bubble_rounded`, `insights_rounded`; the live one uses `home_filled`, `chat_bubble_outline`, `menu_book`, `medical_services_outlined`.

Emoji standing in for icons:

| File:line | Emoji | Role |
|---|---|---|
| `features/mood/home_screen.dart:182` | seedling | empty-state illustration, 40 px |
| `features/mood/home_screen.dart:279-289` | 5 mood faces (laugh, smile, neutral, worried, cry), neutral again as fallback | recent-mood tile avatar |
| `features/insights/insights_screen.dart:127,132,137,142,147` | 5 mood faces | distribution rows |
| `features/insights/insights_screen.dart:275-285` | 5 faces plus slight smile fallback | day-cell faces |
| `features/insights/insights_screen.dart:352-364` | 5 faces | average-mood card |
| `shared/widgets/mood_selector.dart:22-26` | 5 faces | unused MoodSelector |

Note the mood UI is inconsistent: the home screen's mood picker uses Material icons with weather names (`home_screen.dart:236-272`: Radiant wb_sunny, Calm cloud_queue, Fluid water_drop, Restless air, Stormy thunderstorm), while history, insights and the unused MoodSelector use emoji faces and labels Great/Good/Okay/Bad/Awful.

---

## 5. Assets

`assets/` contains two folders:

| File | Size | Purpose |
|---|---|---|
| `assets/images/icon.png` | 344,889 bytes | Source for `flutter_launcher_icons` (`pubspec.yaml:61`). Image: a light-blue brain with a heart cut-out on a navy (about 1A1D2E) rounded square, 1024 px square when viewed. |
| `assets/images/icon_foreground.png` | 344,889 bytes | Adaptive-icon foreground (`pubspec.yaml:63`). Byte-identical to `icon.png` (`cmp` reported identical). |
| `assets/images/.gitkeep` | 2 bytes | placeholder |
| `assets/fonts/` | empty | no files, not declared in pubspec |

App icon and splash state:
- Launcher icon config (`pubspec.yaml:58-64`): android and ios true, background `#1A1D2E`, foreground = the same full-bleed icon. Because the foreground already contains the navy square and rounded corners, the adaptive mask would show a navy tile inside a navy tile. This is an inference from the identical bytes and the render, not a device check.
- Splash config (`pubspec.yaml:67-73`): colour `#FAF8F5` (light cream), `color_dark` `#1A1D2E`, `android_12` colour `#FAF8F5`. No `image:` key, so no logo on the splash. Generated Android resources exist (`android/app/src/main/res/` has `drawable`, `drawable-night`, `drawable-night-v21`, `values-night`, `values-night-v31`, mipmap-* folders); their contents were not opened.
- Splash colours do not match the app: light splash cream `#FAF8F5` vs scaffold `#111417`; dark splash `#1A1D2E` vs scaffold `#111417`. `#FAF8F5` and `#1A1D2E` appear nowhere in `lib/`.
- Android manifest: `android:label="MindMentor"` (line 3), `android:icon="@mipmap/ic_launcher"` (line 5).
- Web: `web/manifest.json` name and short_name `mindmentor`, `background_color` and `theme_color` `#0175C2` (the Flutter template default), description "A new Flutter project."; `web/index.html:19` description "A new Flutter project.", `:24` apple title `mindmentor`, `:30` title `mindmentor`. Web icons referenced are `icons/Icon-192.png`, `Icon-512.png`, and maskable variants (files not opened).
- `title: 'MindMentor'` at `main.dart:93`; pubspec `description` "MindMentor - A premium AI-powered mental well-being companion." (`pubspec.yaml:2`).

---

## 6. Motion

Every animation site:

| Site | API | Effect | Duration, curve |
|---|---|---|---|
| `core/routing/app_router.dart:140-147,153-160,164-171,207-214` | `CustomTransitionPage` + `FadeTransition` | fade for onboarding, login, register, profile | route default duration, linear |
| `core/routing/app_router.dart:220-231` | `CustomTransitionPage` + `FadeTransition` + `CurvedAnimation` | fade for emergency | default duration, easeInOut |
| `core/routing/app_router.dart:177-201` | `NoTransitionPage` | no transition between the 5 shell routes | none |
| `features/auth/login_screen.dart:32-43,101-104` | `AnimationController`, `FadeTransition`, `SlideTransition` | fade plus 5% upward slide on entry | 800 ms, easeOutCubic |
| `features/auth/register_screen.dart:35-46,124-127` | same | same | 800 ms, easeOutCubic |
| `features/chat/chat_screen.dart:44-48` | `Future.delayed` + scroll animate | auto-scroll to latest message | 100 ms delay, 300 ms easeOutCubic |
| `features/chat/chat_screen.dart:448-537` | `AnimationController.repeat`, `Opacity` | three-dot typing indicator, 0.3 to 1.0 opacity, 0.3 phase offset per dot | 1200 ms, linear |
| `features/mood/home_screen.dart:147-148` | `AnimatedContainer` | mood tile selection | 200 ms, linear |
| `features/onboarding/onboarding_screen.dart:110-111` | `AnimatedContainer` | page-indicator dots | 250 ms, linear |
| `shared/widgets/glass_bottom_nav.dart:56-58` | `AnimatedContainer` | active-tab pill | 200 ms, easeOutCubic |
| `shared/widgets/pill_button.dart:44-51,70-79` | `AnimationController` + `Transform.scale` | press scale 0.96 | 100 ms, easeInOut |
| `shared/widgets/mood_selector.dart:53-61,103-105` | `AnimationController` + `AnimatedContainer` | selection scale 1.15, border and glow | 300 ms elasticOut / easeOutCubic (unused widget) |
| `shared/widgets/app_shell.dart:87-89` | `AnimatedContainer` | nav item expand | 250 ms, easeOutCubic (unused file) |

No `flutter_animate` call, no `shimmer` call, no `Hero`, no `TweenAnimationBuilder`, no implicit-animation widget other than `AnimatedContainer`. No haptics found in the grep of animation APIs. Reduced-motion is not handled anywhere (no `disableAnimations` match in the searches run; not searched explicitly).

---

## 7. UI-relevant dependencies and gaps

Declared in `pubspec.yaml` (version constraints):
- `flutter` sdk, `sdk: ^3.11.0` (`:7`)
- `cupertino_icons ^1.0.8` (declared, not referenced in code)
- `google_fonts ^6.2.1` (used, `app_theme.dart` only)
- `flutter_animate ^4.5.2` (declared, zero imports)
- `shimmer ^3.0.0` (declared, zero imports)
- `intl ^0.20.2` (2 imports)
- `go_router ^14.8.1` (9 imports)
- `flutter_riverpod ^2.6.1`, `riverpod_annotation ^2.6.1` (state; 14 imports of flutter_riverpod)
- `url_launcher ^6.3.1` (emergency call)
- `sentry_flutter ^8.14.2` (`options.attachScreenshot = true`, `main.dart:51`)
- dev: `flutter_launcher_icons ^0.14.3`, `flutter_native_splash ^2.4.5`, `flutter_lints ^5.0.0`
- `uses-material-design: true` (`:53`)

Package imports counted across `lib/`: flutter 25, flutter_riverpod 14, go_router 9, supabase_flutter 7, sentry_flutter 2, intl 2, flutter_secure_storage 2, url_launcher 1, google_fonts 1. No import of flutter_animate, shimmer or cupertino_icons.

Absent (not in `pubspec.yaml`, no code for it):
- chart package (the insights screen draws without one)
- icon package (Lucide, Phosphor, Font Awesome, Iconsax, or similar) and SVG support (`flutter_svg`)
- video playback (`video_player`, `chewie`); the library "video" card is a gradient container with a play icon (`library_screen.dart:172-218`)
- local notifications (`flutter_local_notifications`) and timezone support
- Lottie, Rive
- fragment shaders (no `shaders:` key under `flutter:`), `flutter_shaders`
- audio (`just_audio`, `audioplayers`)
- haptics beyond the built-in `HapticFeedback` (no use of it found in the searches run)
- cached or network image package, `image_picker`
- local font files (no `fonts:` section)
- page-indicator, carousel, or bottom-sheet packages
- adaptive-theme persistence (no shared_preferences)

---

## 8. Inconsistencies and dead code in the UI layer

1. Duplicate `AppShell`. `shared/widgets/app_shell.dart` (124 lines, solid surface bar, 3 items, `child` param) is referenced nowhere. The router uses `features/home/app_shell.dart` (`initialIndex` param, glass nav, 4 items). The dead file also has a nav shadow at `Colors.black` 0.04.
2. Unused widget `MoodSelector`, with `MoodOption` and `moodOptions` (`mood_selector.dart`). Zero references. It duplicates the faces and labels that `insights_screen.dart` and `home_screen.dart` redefine inline, with different mood labels (Great/Good/Okay/Bad/Awful vs Radiant/Calm/Fluid/Restless/Stormy).
3. Three `AnimatedBuilder` classes that shadow Flutter's own (`pill_button.dart:126`, `mood_selector.dart:157`, `chat_screen.dart:551`).
4. Light-named tokens hold dark values: `background`, `surface`, `surfaceVariant`, `warmCream` (name says cream, hex is 111417, `:25`), `textPrimary`, `textSecondary`, `textHint`. The comments say "(Light)" at `:21` and `:33`. `lightTheme` therefore paints a dark UI. The `AppColors` doc comment (`:4-7`) still describes a pastel, whitespace, soft-shadow system.
5. Every `dark*` token is a hex-for-hex copy of its light twin (section 3). `darkCalmGradient` duplicates `calmGradient` and is unused. `darkElevated` is used only by the dark popup menu.
6. Unused tokens: `primaryLight`, `primaryDark`, `secondaryLight`, `warmCream`, `emergencyDark`, `darkCalmGradient`, `sunsetGradient`, `AppShadows.elevated`, `AppShadows.darkSoft`, all raw `AppRadius.sm/md/lg/xl/pill`, `AppSpacing.xs/sm/md/xl/xxl`. `emergencyLight` (FDEDED, a light pink) is used once at `chat_screen.dart:197` on a dark surface.
7. Light mode has a likely legibility problem (inference from Flutter defaults, not verified on device): `_buildTextTheme` leaves titleMedium, displayMedium and other roles at the library default, which in light mode is dark text on the 111417 background. Screens read `titleMedium` 8 times and `displayMedium` 2 times. Likewise `main.dart:80-82` gives dark status-bar icons in light mode over a dark background.
8. Hardcoded values that duplicate tokens: GlassCard fill `0xFF1D2023` (`glass_card.dart:49`), button foreground `0xFF0F1215` in 7 places, library gradient stops (`library_screen.dart:172`), `Colors.white` alphas for borders (0.04, 0.08, 0.1, 0.2) instead of a token. Glass nav and bubbles each repeat their own blur and border values.
9. Tokens bypassed by screens: `AppSpacing` (1 reference), `AppRadius` raw values (0), and `AppShadows.medium` and `soft` barely used. Spacing and radii are literals; off-scale values 6, 10, 18, 20, 28.
10. `InputDecoration` is rebuilt by hand in `register_screen.dart:82-92` and `login_screen.dart:172-241` (fill surfaceVariant, 1.5 px primary border) instead of relying on `inputDecorationTheme`, which defines the same thing.
11. Text styles bypass the theme: sizes 11, 13, 15, 22, 28, 40 appear inline.
12. Inconsistent icon styles (rounded vs sharp vs outline vs filled) and a duplicated nav icon set between the dead and live shells.
13. Gradient scaffold is used once (`insights_screen.dart:46`) while every other screen sets `AppColors.background` and wraps with `AmbientBackground`; insights is the only screen without ambient glow. Its gradient 1D2023 to 111417 is lighter at the top.
14. Route inconsistency: `/insights` and `/library` both map to `AppShell(initialIndex: 2)` (`app_router.dart:189,201`), and the nav has no Insights tab or Profile tab (items are Home, Chat, Library, Support). Insights and Profile are reachable only by route. This is routing, listed because it shapes the nav design.
15. Branding: "MindMentor" remains in `main.dart:60,68,93`, `pubspec.yaml:1-2`, `AndroidManifest.xml:3`, and web files. Web `theme_color` and `background_color` are the Flutter template blue `#0175C2`, and web description is "A new Flutter project."
16. Unused packages: `flutter_animate`, `shimmer`, `cupertino_icons`.
17. Launcher icon: `icon_foreground.png` is byte-identical to `icon.png` (full navy rounded square), so the adaptive foreground is not a transparent mark. Splash colours (#FAF8F5, #1A1D2E) match neither each other nor the app scaffold (#111417).
18. Test folder has `test/shared` (listing only; contents not opened). It may hold widget tests for the shared widgets.

---

## Paths I would need but did not open

- `lib/features/home/app_shell.dart` fully, `lib/core/routing/app_router.dart` beyond the transition lines, and each screen file, to describe layouts. Reason: this brief covers tokens and shared widgets only.
- `android/app/src/main/res/` contents and `web/icons/`, to see what the generated splash and icons actually look like.
- `test/shared/`, to check which shared widgets have tests.
