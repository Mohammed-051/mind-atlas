# Mind Atlas design system (Flutter build sheet)

This file supersedes the almanac contract where they differ.

Source of truth for values: `design/system/tokens.css`. Dark only. Android, Material 3 base, `ThemeData(useMaterial3: true, brightness: Brightness.dark)` with a custom `ColorScheme` and a `ThemeExtension<AtlasTokens>` for mood colours and the plate. No glass, no gradient text, no emoji.

## 1. Colour roles and contrast

| Role (token) | Hex | Flutter |
|---|---|---|
| sky-top / sky-mid / sky-base | #20246B / #151848 / #0F1137 | check-in zone gradient, then scaffold `backgroundColor` |
| plate | #0A0C28 | Observing Strip inset |
| nav | #141850 | `NavigationBarThemeData.backgroundColor` |
| surface / surface-high / surface-hover | #1F2568 / #252B75 / #2D3485 | `surfaceContainer` / `High` / `Highest`; tiles, fields, tonal buttons |
| outline / outline-soft / edge | #7A82D2 / #363C8E / #6F77CA | `outline` / `outlineVariant` / control edge (1 px edge on every control) |
| ink / ink-2 / ink-3 | #F1EEFA / #C4C7EE / #A5A9DC | `onSurface` / secondary / tertiary text |
| primary / on-primary | #A9A2E6 / #12143F | `primary` / `onPrimary`. Dimmed for dark rooms: less glare at night than the earlier pale lilac |
| disabled-fill / disabled-ink | #232970 / #858AC4 | disabled `FilledButton` |
| error / on-error | #FFB4AB / #3D0A12 | `error` / `onError`; always with icon and words |
| focus, caret, selection | #F1EEFA, #CFCBFA, #4B52B8 | focus ring, `cursorColor`, `selectionColor` |
| mood Great, Good, Okay, Low, Rough | #FFF4C2, #FFCF7A, #F8A987, #D67FB2, #7F72E0 | `AtlasTokens.mood[1..5]`, stars only |
| horizon / constellation | #F8A98729 / #C4C7EE8C | glow at page foot, strip line |

Contrast pairs (WCAG 2, computed):

| Pair | Ratio | Use |
|---|---|---|
| ink on sky-top | 12.02 | all body text |
| ink-2 on surface | 8.37 | secondary text |
| ink-3 on surface | 6.11 | hints, stamps (min 14 px) |
| ink-3 on surface-high | 5.54 | |
| ink on surface-hover / nav | 9.45 / 14.38 | |
| on-primary on primary | 7.51 | filled button |
| error on sky-top / surface | 8.10 / 8.12 | error text |
| mood Rough on plate | 4.91 | lowest star, always with its word |
| Rough on surface-high | 3.20 | selected tile border (3:1 non-text) |
| outline on sky-top / surface | 3.90 / 3.91 | field bottom bar, Get help border |
| edge on sky-top / surface | 3.39 | 1 px control edge (non-text 3:1 met; not decorative) |
| disabled-ink on disabled-fill | 3.96 | exempt (disabled) |

Note: `edge` is #6F77CA at 3.39:1, so the 1 px edge carries a control's boundary on its own. It is the edge of tiles, filled fields and the composer field. Buttons use `outline` (3.9:1).

## 2. Type (google_fonts)

`GoogleFonts.literata` (voice) and `GoogleFonts.sourceSans3` (UI). Every text style adds `fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()]`. Fixed sizes, no fluid scale; honour system text scale (layouts use min-height, never fixed height).

| Role | Family | Size / line | Weight | Token |
|---|---|---|---|---|
| Hero (the question) | Literata | 24 / 30 | 600 | fs-hero |
| Figure (breathing count, averages) | Literata tabular | 40 / 44 | 600 | fs-figure |
| Greeting (top bar), section heading, avatar initial | Literata | 18 / 24 | 600 | fs-title |
| Prompt (the journal prompt) | Literata | 18 / 24 | 600 | fs-title |
| Reading text (journal, chat) | Literata | 16 / 24 | 400 | fs-read |
| Date numerals in strip | Literata | 15 / 20 | 600 | fs-body |
| Body, button, field, list title | Source Sans 3 | 15 / 22 | 400 to 700 | fs-body |
| Label, detail, legend, status | Source Sans 3 | 14 / 20 | 400 to 600 | fs-label |
| Strip words, weekdays, nav labels | Source Sans 3 | 12 / 16 | 500 to 700 | fs-meta |

Minimum 12 px anywhere, including chart text. The Prompt role sits at least `sp-6` (24) below the screen's Hero heading and the screen heading (24) always leads it.

## 3. Space, radii, elevation

Space (4 px base): 4, 8, 12, 16, 20, 24, 32, 40 (`sp-1..8`). System insets: 28 px top, 16 px bottom, left empty (no fake status bar). Screen side padding 16 (12 at 360 wide). Check-in zone and the content below are separated by at least 32 px plus a ground-tone change, never a card or border.

Radii: 8 (field), 14 (tile, row), 20 (plate), 999 (buttons, pills, avatar). Elevation: none, except sheets, menus, dialogs, snackbars: `0 4 16` at 40% black (`BoxShadow(offset: Offset(0,4), blurRadius: 16, color: Color(0x66000000))`).

Touch target 48 x 48 minimum (`MaterialTapTargetSize.padded`, `ConstrainedBox(minHeight: 48)`).

## 4. Components and Flutter mapping

| Component | Spec | Flutter |
|---|---|---|
| Top bar | one shared `AppBar`, 64 high, transparent over sky. Home: greeting Literata 18/24 + date 14, Get help, avatar. Other screens: Hero title (24) + Get help. Get help is pinned top-right, 8 px from the bar top, identical on every screen (CSS: `.topbar{min-height:64px;align-items:flex-start}`, Get help and avatar `margin-top:8px`) | `AppBar(toolbarHeight: 64, backgroundColor: transparent, elevation: 0)`; title in `title`; `actions` aligned top with 8 px top padding |
| Get help | OUTLINED pill: 1 px `outline`, `surface` fill, lifebuoy icon + label, 48 high | `OutlinedButton.icon(style: OutlinedButton.styleFrom(backgroundColor: surface, side: BorderSide(color: outline), shape: StadiumBorder(), minimumSize: Size(0, 48)))` |
| Avatar | 48 circle, 1 px outline, `surface-high`, initial in Literata | `IconButton` with `CircleAvatar` child, `tooltip: 'Open profile'` |
| Bottom navigation | 5 destinations, always-visible labels, 64x32 indicator, filled icon when current | `NavigationBar(labelBehavior: alwaysShow, indicatorColor: surfaceHover)` |
| Primary button | dimmed lilac (`primary` #A9A2E6), stadium, min 48, at most one per screen; none on Breathing | `FilledButton` |
| Chat message, assistant | unboxed: Literata 16/24 on the sky, left-aligned, no bubble, meta line under it ("Mind Atlas, 9:33 pm"); typing indicator is the same: three dots, no bubble, left | `Align(left)` + `Text`, no `DecoratedBox` |
| Chat message, user | bubble: `surface-high`, 14 radius (8 at the bottom-right corner), right side, meta "You, 9:31 pm" under it | `Container(decoration: BoxDecoration(color: surfaceHigh, borderRadius))` |
| Crisis line (Chat footer) | one centred line above the composer: "If you need someone right now" + text button "Get help" (48 high, ink, underlined, opens the emergency screen). No exclamation marks, no disclaimer wording | `Row(Text, TextButton(minimumSize: Size(0, 48)))` |
| Secondary button | outlined stadium, 1 px `outline`, transparent fill, min 48 | `OutlinedButton(style: side: BorderSide(color: outline), shape: StadiumBorder())` |
| Tonal / quiet button | `surface` fill / text only | `FilledButton.tonal` / `TextButton` |
| Mood tile | star above word, min 66, 1 px edge, selected: 2 px mood-colour border, `surface-high`, bold word | `ChoiceChip`-like: `InkWell` + `AnimatedContainer`, wrapped in `Semantics(inMutuallyExclusiveGroup: true, selected:)`; star is a `CustomPaint` |
| Text field (standard, Home note) | filled, 1 px `edge`, 2 px `outline` bottom bar, floating label, lilac caret | `TextField(decoration: InputDecoration(filled: true, border: OutlineInputBorder(), labelText:))` |
| Composer (text field variant, Chat) | outlined pill field (1 px `edge`, `surface` fill, no floating label, hint text) + 48 round send button beside it | `TextField(decoration: InputDecoration(filled: true, border: OutlineInputBorder(borderRadius: StadiumBorder-like 999)))` + `IconButton.filled(iconSize: 24, minimumSize: Size(48, 48))` |
| Settings row | divider row, no box: regular-weight title, detail, switch, 12 px side padding | `SwitchListTile` inside `Column` with `Divider(height: 1)` |
| List row | min 52, leading icon, title, detail, optional figure, chevron, 1 px divider, no card | `ListTile` inside `Column` with `Divider(height: 1)` |
| Observing Strip | plate with stars, line, words, weekdays, dates | `CustomPaint(painter: ObservingStripPainter)` over `Row` of 7 `Expanded` text columns |
| Status / error text | icon + words, `error` colour, `role=status` | `Semantics(liveRegion: true)` |
| Sheets, menus, dialogs | only elevated surfaces | `showModalBottomSheet`, `MenuAnchor`, `AlertDialog` |

States every interactive component has: rest, hover/pressed (state layer to `surface-hover`; press scale 0.97 to 0.985), selected, disabled (`disabled-fill`/`disabled-ink`, or 45% opacity for tiles and fields), focus (2 px `focus` ring, 2 px offset), error (`error` text with icon; field bar turns `error`).

## 5. Icons

Material Symbols Rounded, 24 px, weight 400, fill 0 (fill 1 for the current nav tab). Flutter: `material_symbols_icons` package (`Symbols.home_rounded`, `Symbols.support_rounded`, `Symbols.chat_bubble_rounded`, `Symbols.edit_note_rounded`, `Symbols.auto_stories_rounded`, `Symbols.insights_rounded`, `Symbols.air_rounded`, `Symbols.chevron_right_rounded`; `fill: 1` for active). Icons are decorative (`ExcludeSemantics`) when a visible label sits beside them.

## 6. Motion

| Token | Value | Use |
|---|---|---|
| dur-press | 100 ms | press scale |
| dur-fast | 160 ms | tile and field state, colour changes |
| dur-base | 220 ms | nav indicator, screen fade-through with 8 px rise |
| dur-line | 360 ms | constellation line draws |
| dur-star | 620 ms | star ignites (starts 220 ms in) |
| dur-breath | 4000 ms | one box-breathing phase |
| ease-out | cubic-bezier(0.16, 1, 0.3, 1) | `Cubic(0.16, 1, 0.3, 1)` |
| ease-std | cubic-bezier(0.2, 0, 0, 1) | `Curves.easeInOutCubicEmphasized` approx. or `Cubic(0.2,0,0,1)` |
| ease-breath | cubic-bezier(0.45, 0, 0.55, 1) | `Curves.easeInOut` |

Transform, opacity and colour only. No blur, no animated gradients, no page-load choreography. The ignite sequence (line, then star, "Tonight" becomes the mood word, "8 days in a row" becomes "9 days in a row") runs once per day. The breathing star is the only loop. Reduced motion: `MediaQuery.of(context).disableAnimations` true gives the final state with no animation (breathing shows the word and count, no scale).

## 7. Observing Strip formulas (7-day, viewBox 350 wide)

- x: 7 equal columns of 50 units; day i centre = 25 + 50 i; oldest left, today right. Text columns share the same 7 equal widths.
- y: five altitude lines at 15, 34, 53, 72, 91 for Great, Good, Okay, Low, Rough (1 = bottom). Best check-in of the day.
- core radius r = 1.6 + 0.9 x score; spike half-length s = 4 + 2.2 x (score - 1); halo radius = 3.4 x r.
- Sparkle path: `M x,y-s Q x,y x+s,y Q x,y x,y+s Q x,y x-s,y Q x,y x,y-s Z`. Core `drawCircle`; halo `drawCircle` with `RadialGradient` (mood colour at 0.38 alpha to 0). No blur filter.
- Altitude lines: dotted, 1.5 stroke, 1 on / 7 off, round caps, `outline-soft`. Constellation line 1.25 stroke, `constellation` colour, joins consecutive checked-in days, `moveTo` at gaps.
- Today not logged: dashed rounded slot (3 on / 4 off, `outline`), word "Tonight", no star.
- Rough floor (applies in every context, see section 9): core radius at least 2.5 px and spike half-length at least 2.4 x core radius, so score 1 keeps its four-point shape. Where the formula gives less, use the floor.
- 30-day variant: columns about 12 px, core 1.2 to 3 px, date ticks replace the word row, tap or focus opens a one-line popover with date, word and note.
- Semantics: `Semantics(label: 'Last seven days. Saturday, December 5: Good. ... Friday, December 11: not yet today. 8 days in a row.', child: ExcludeSemantics(child: strip))`.

## 8. Copy rules in the UI

Plain, second person, short. Buttons are a verb plus an object ("Log mood", "Start breathing", "Write an entry"). Moods are always the words Great, Good, Okay, Low, Rough, never colour or shape alone. Streak is a fact ("8 days in a row"). No exclamation marks, no emoji, no metaphors in controls.

## 9. Mood star and horizon glow

One painter: `MoodStarPainter(score, size)` draws halo, four-point sparkle and core from the formulas in section 7 scaled to `size`, with the Rough floor (core radius >= 2.5 px, spike half-length >= 2.4 x core radius). Every screen uses it; no per-screen star drawing.

| Context | Size (px) | Rough core / spike (px) | Note |
|---|---|---|---|
| Mood tile (Home) | 36 | 2.7 / 6.6 | selected scales 1.08 |
| 7-day strip (Home) | viewBox 350 wide, about 0.92 to 0.99 px per unit | 2.7 to 2.9 / 6.4 to 7.2 | spike stays inside the 19-unit altitude step |
| 30-day strip | column about 12 | 2.5 / 6.0 | floor beats the 1.2 px formula core |
| Journal row | 28 | 2.7 / 6.6 | beside the mood word |
| Insights list | 24 (confirm on the Insights screen) | 2.5 / 6.0 | |
| Breathing | 160 or larger | formula (above floor) | the only looping star |

Horizon glow: one fixed layer at the viewport bottom, behind the nav (`Positioned.fill` in a `Stack` under the `NavigationBar`, 160 high, `RadialGradient` centred at the bottom edge from `horizon` to transparent, `IgnorePointer`). Not part of the scroll content or the page background, so short pages show no band.

## 10. Screen rules

- Home check-in, progressive disclosure: with no tile chosen, the zone shows the question and the five tiles only. Choosing a tile reveals the note field and Log mood button (220 ms fade and height, `ease-std`; reduced motion: instant; hidden controls are not focusable). All three "More for tonight" rows sit above the nav at 412 x 915 in the resting state. Flutter: `AnimatedSize` + `AnimatedOpacity` (or `AnimatedCrossFade`) driven by `selectedMood != null`; wrap hidden children in `Visibility(maintainState: true)` or `ExcludeFocus`.
- Chat: assistant messages are unboxed text, user messages are bubbles (see components). Crisis line replaces any "not a crisis service" disclaimer.
- Breathing: no filled primary. Pause is the secondary (outlined stadium), End session is a text button, so the star leads. Settings rows keep 12 px side padding.
- Primary is dimmed (#A9A2E6) because the app is used in dark rooms.
