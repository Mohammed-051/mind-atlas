# Mind Atlas design lookup (ui-ux-pro-max)

Reference for designers. Every row below is a recommendation from the ui-ux-pro-max data files, not a decision. The owner's pinned look ("Night atlas": deep indigo sky, soft starlight, constellation motifs, dark-first, calm, smooth motion, WCAG AA, never a game or a clinical tool) wins over any row where they conflict. Conflicts are called out where they occur.

## How to read the citations

- Source folder: `F:/Agents/Second Brain/Skills/design/ui-ux-pro-max/data/`. A citation such as `products.csv No 22` means the row whose `No` column is 22. The physical file line is `No + 1` because of the header row.
- Brief mode: dark (the task fixes it; the owner also says dark-first).
- Stack, read from `F:/Projects/MindMentor/pubspec.yaml`: Flutter, Dart `sdk: ^3.11.0` (line 7), `flutter_riverpod` (15), `go_router` (19), `supabase_flutter` (22), `google_fonts` (28), `flutter_animate` (29), `shimmer` (31), `url_launcher` (37, comment says "emergency 988 calls"), `uses-material-design: true` (53). Icon packages: only `cupertino_icons` (12). No charting package is listed in the dependencies (lines 9 to 40). The project does not use GSAP.
- The dataset is web-first (CSS imports, Chart.js, Phosphor for React, GSAP). It has no Flutter rows for UI guidance: `flutter` appears only in 4 rows of `styles.csv`. Where the dataset gives a web or React Native tip, it is quoted as guidance only.

## 1. Compact spec (the lookup's output format)

### Step 1: brief read

- Product: mental-wellness companion (mood log, AI chat with crisis redirect, journal, breathing, grounding, short meditation, streaks with reminders, insights).
- Audience and context: adults with everyday stress or low mood, evening and night use in a dim room, sometimes in distress.
- Style words: night, calm, soft, dark-first, smooth motion. Platform: Android phone. Stack: Flutter (see above).
- Trigger words found for Decision_Rules: "meditation" (fires `if_meditation`). No match for dashboard, luxury, mobile-rule words in the chosen row, checkout, health-rule words, children, or light-mode words in the chosen row.

### Step 2: category

- Category: **Mental Health App** (`products.csv No 22`). Keywords "app, health, mental". It is the closest single row.
- Near rows read for context: Mood Tracker (`products.csv No 138`), Meditation & Mindfulness (`No 98`), Diary & Journal App (`No 100`), Anonymous Community / Confession (`No 148`, dark and "Mental health resources link"), Yoga & Stretching Guide (`No 141`).
- Row content, `products.csv No 22`: Primary Style Neumorphism + Accessible & Ethical; Secondary Claymorphism, Soft UI Evolution; Landing pattern Social Proof-Focused; Dashboard style Healthcare Analytics; Palette focus "Calm Pastels + Trust colors"; Key considerations "Calming aesthetics. Privacy-first. Crisis resources. Progress tracking. Accessibility mandatory."; rtl_level full.
- Row content, `products.csv No 138` (Mood Tracker): Primary Style Soft UI Evolution + Minimalism & Swiss Style; Secondary Aurora UI, Neumorphism; Palette "Emotion gradient (blue sad to yellow happy) + pastel per mood + insight accent"; Key considerations "One-tap daily check-in. Emotion wheel selector. Mood calendar heatmap. Pattern insights. Export and share."; rtl_level partial.

### Step 3: reasoning rule (`ui-reasoning.csv No 22`, UI_Category Mental Health App)

- Recommended_Pattern: Social Proof-Focused.
- Style_Priority: Neumorphism + Accessible & Ethical.
- Color_Mood: Calm Pastels + Trust colors.
- Typography_Mood: Calming + Readable typography.
- Key_Effects: Soft press + Breathing animations.
- Anti_Patterns: **Bright neon + Motion overload**.
- Severity: HIGH. Reasoning and Confidence columns are empty in this row.
- Decision_Rules: `must_have: constraint:privacy-first`; `if_meditation: constraint:add-breathing-animation`.
- Cross-check rows: `ui-reasoning.csv No 98` (Meditation: Neumorphism + Soft UI Evolution; anti-patterns "Inconsistent styling + Poor contrast ratios"), `No 138` (Mood Tracker: Soft UI Evolution + Minimalism & Swiss Style; anti-pattern "Excessive decoration"), `No 100` (Diary: Soft UI Evolution + Minimalism; anti-pattern "Excessive decoration").

### Step 4: decision rules applied

- `must_have` fires: constraint `privacy-first`.
- `if_meditation` fires (brief says meditation): constraint `add-breathing-animation`.
- No `style:` ids, no `pattern:` swap and no `mode:` value in this row, so the order of styles is not changed by rules.
- `ui-reasoning.csv No 138` has `if_trust_needed: constraint:add-testimonials`. The brief does not use the word "trust" for the product, so it does not fire. Note for designers: a testimonial constraint would also sit badly with a privacy-first mental-health product.

### Step 5: style

- Mechanical result (top of Style_Priority): **Neumorphism** (`styles.csv No 2`, Style ID `neumorphism`, active). Why the row fits: Best For lists "Health/wellness apps, meditation platforms"; effects "Soft box-shadow (multiple: -5px -5px 15px, 5px 5px 15px), smooth press (150ms), inner subtle shadow"; radius 12 to 16 px.
- **Conflicts with the brief in the same row:**
  - Do Not Use For: "Complex apps, critical accessibility, data-heavy dashboards, high-contrast required".
  - Accessibility tag: `risk:high` with `requires:contrast-text-4.5,keyboard,visible-focus,reduced-motion`.
  - Dark Mode column: `conditional` (Light Mode: supported).
  - The mobile variant `styles.csv No 85` (Neumorphism Mobile, supplemental, parent `neumorphism`) has Dark Mode `not-recommended` and Do Not Use For "dark-mode-only products".
  - The brief is dark-first, WCAG AA and has an insights screen with charts. Designers should treat Neumorphism as a surface-softness reference only (soft depth, 12 to 16 px radii, 150 ms press), not as the whole style.
- Runner-up 1: **Accessible & Ethical** (`styles.csv No 8`, id `accessible-and-ethical`, active). Light and Dark both supported; risk:low; Do Not Use For "None - accessibility universal". Effects: focus rings 3 to 4 px, reduced motion, 44x44 px touch targets. It is the second term in the row's own Style_Priority.
- Runner-up 2: **Soft UI Evolution** (`styles.csv No 19`, id `soft-ui-evolution`, active). It is the primary style for Mood Tracker and Diary rows (`products.csv No 138`, `No 100`) and the secondary style for Mental Health (`No 22`). Dark supported; risk:low; Best For includes health/wellness; effects "Improved shadows (softer than flat, clearer than neumorphism), modern (200-300ms)"; radius 8 to 12 px; contrast 4.5:1+.
- Also read, not chosen as runners-up: Dark Mode (OLED) (`styles.csv No 7`: Midnight Blue #0A0E27 in its primary colours, "Night-mode apps ... low-light", Light mode not-recommended, risk:low, checklist asks text contrast 7:1+ and "Vibrant neon accents", which the Mental Health anti-pattern forbids); Aurora UI (`No 10`: dark supported, "subtle 8-12s animations", but Do Not Use For "critical accessibility", risk:conditional).
- Search for celestial words ("constellation", "starlight", "celestial", "cosmic") across all CSV files returned **nothing**. There is no style, icon or chart row for constellation motifs. The Night atlas motif comes from the owner, not from the data. Nearest chart row is Network Graph (`charts.csv No 16`, see section 3), which the data marks "mobile context" under When NOT to Use and `risk:high`.

### Step 6: page pattern

- Pattern name from `ui-reasoning.csv No 22`: Social Proof-Focused. `landing.csv` has no row named exactly that. The best resolved row is `landing.csv No 2` Hero + Testimonials + CTA (Keywords include "social-proof-focused"). Section Order: Hero > Problem statement > Solution overview > Testimonials carousel > CTA. CTA placement: Hero (sticky) + post-testimonials. Colour strategy: "Hero: Brand color. Testimonials: Light bg #F5F5F5 ... CTA: Vibrant". Conversion note: verified testimonials only; carousels need previous/next and pause controls and must stop under reduced motion.
- The dataset's landing patterns describe marketing pages. The brief has no landing page, so this pattern applies only if a store listing, onboarding or marketing page is designed. In-app screen order is not covered by this row.
- Mood Tracker uses Storytelling-Driven (`products.csv No 138`), which resolves to `landing.csv No 10` Scroll-Triggered Storytelling (Intro hook > Chapter 1 > Chapter 2 > Chapter 3 > Climax CTA). Its note says keep the narrative understandable without scroll-driven effects and render each chapter in its final state under reduced motion.

### Step 7: mode

- **Dark.** Reason: the brief says dark-first. No `mode:` rule fired. The mechanical style (Neumorphism) is not dark-first (Preferred Mode auto, Dark Mode conditional), so dark comes from the brief alone.

### Step 8: palette (colour tokens, 16 semantic tokens, dark)

The category row is `colors.csv No 22` (Mental Health App). It is a light palette (Background #FAF5FF), so step 8 says keep its brand colours and swap surfaces to the derived dark set. Ring rule: the row's Ring #8B5CF6 reaches 3:1 on #0F172A (4.22:1), so it stays.

| Token | Value | Source |
|---|---|---|
| `--color-primary` | #8B5CF6 | `colors.csv No 22` Primary |
| `--color-on-primary` | #000000 | No 22 On Primary |
| `--color-secondary` | #C4B5FD | No 22 Secondary |
| `--color-on-secondary` | #0F172A | No 22 On Secondary |
| `--color-accent` | #059669 | No 22 Accent (note: "Accent adjusted from #10B981") |
| `--color-on-accent` | #000000 | No 22 On Accent |
| `--color-background` | #0F172A | step 8 derived dark set |
| `--color-foreground` | #F8FAFC | derived |
| `--color-card` | #111827 | derived |
| `--color-card-foreground` | #F8FAFC | derived |
| `--color-muted` | #1E293B | derived |
| `--color-muted-foreground` | #CBD5E1 | derived |
| `--color-border` | #334155 | derived |
| `--color-destructive` | #DC2626 | No 22 Destructive |
| `--color-on-destructive` | #FFFFFF | No 22 On Destructive |
| `--color-ring` | #8B5CF6 | No 22 Ring (passes the 3:1 test) |

Findings the designer should know (measured in section 8):

- The derived ground #0F172A is a slate navy, not a deep indigo. If the owner wants indigo, the dataset has indigo-ground rows: `colors.csv No 142` Sleep Tracker (Background #0F172A with Primary #4338CA, "Night indigo + dream violet on dark"), `No 27` Podcast Platform (Background #0F0F23, Primary #1E1B4B) and `No 117` Alarm & World Clock ("night indigo"). Candidates are compared in section 8.
- The derived Card (#111827) against the Background (#0F172A) is 1.01:1, so cards would not read as separate surfaces without a border or a lighter card colour. The derived Border #334155 is 1.72:1 on the ground, below the 3:1 line for UI boundaries.
- Destructive #DC2626 as text on #0F172A is 3.70:1, which fails 4.5:1 for normal text. It passes as a fill with white text (4.83:1).

### Step 9: typography

- Typography_Mood from `ui-reasoning.csv No 22`: "Calming + Readable typography". Search words used: calm, wellness, soft, modern, night, accessible. "night" matched 0 rows in `typography.csv`; "calm" matched 1 row (`No 8`).
- Top row by mood: `typography.csv No 8` Wellness Calm = Lora + Raleway. **Lora is on the exclusion list**, so this pairing needs a reason no other face could satisfy before use.
- Top non-excluded rows: `No 19` Soft Rounded (Varela Round + Nunito Sans) and `No 30` Medical Clean (Figtree + Noto Sans). Full list of six in section 6.
- For `No 19`: Google Fonts URL `https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;500;600;700&family=Varela+Round&display=swap`; Tailwind config `fontFamily: { heading: ['Varela Round', 'sans-serif'], body: ['Nunito Sans', 'sans-serif'] }`. The project is Flutter, so the CSS and Tailwind fields do not apply; `google_fonts` (pubspec line 28) loads fonts by family name. Varela Round ships one weight (the URL requests none), so a heading weight hierarchy is not available from that face.

### Step 10: contrast check

Done by calculation, section 8. All On-X pairs of the candidate palettes pass 4.5:1; the failures are listed in the findings above and in section 8.

### Step 11: effects and Avoid list

- Effects (from `styles.csv No 2` and `No 8`, fallback `ui-reasoning.csv No 22` Key_Effects): soft press at 150 ms; soft multi-layer shadow; visible focus rings 3 to 4 px; reduced-motion support; 44x44 px (iOS) or 48 dp (Android) targets. Constraint from the rule: a breathing animation.
- Avoid (from `ui-reasoning.csv No 22`, `No 98`, `No 138`, `styles.csv No 2` and `No 7`):
  - Bright neon.
  - Motion overload.
  - Inconsistent styling.
  - Poor contrast ratios.
  - Excessive decoration.
  - Neumorphism where accessibility is critical (its own Do Not Use For).
  - Neon accents from the Dark Mode (OLED) checklist.
- Step 8 says to drop an anti-pattern clause that forbids dark mode. The chosen row (`No 22`) has no such clause. `ui-reasoning.csv No 32` (Beauty/Spa/Wellness) lists "Dark mode" as an anti-pattern, but that row is not the chosen category.

### Step 12: dials (judgement, not data)

- Variance: low (centred, minimal, bias to Minimalism). Motion: low, Subtle tier in `motion.csv` (see section 5). Density: standard, spacing scale 4/8/16/24/32/48/64 px (xs to 3xl).

### Step 13: checks against the 10 priority rules

- Accessibility and touch (CRITICAL): the chosen style row marks Neumorphism `risk:high`; the 4.5:1 text and 3:1 boundary measurements are in section 8; targets are in section 2.
- Navigation (HIGH): `app-interface.csv No 10` allows at most 5 tabs. The brief names six destinations (home, chat, journal, library or exercises, insights, profile). Designers must decide which move out of the tab bar; the dataset does not choose.
- Charts (LOW priority in the lookup, but central here): `charts.csv` rows in section 3; colour must never be the only carrier of mood.
- Not checkable from data: Android predictive back, Flutter text-scale behaviour, haptics.

### Row index (every choice and its source)

| Choice | File and No |
|---|---|
| Category | `products.csv No 22` |
| Style order, pattern, mood, effects, anti-patterns, rules | `ui-reasoning.csv No 22` |
| Style lead | `styles.csv No 2` |
| Runner-ups | `styles.csv No 8`, `No 19` |
| Page pattern | `landing.csv No 2` (and `No 10` for the Mood Tracker variant) |
| Palette | `colors.csv No 22` plus derived dark set from the step 8 rule |
| Fonts | `typography.csv No 19`, `No 30` (non-excluded leaders), `No 8` (mood match, Lora excluded) |

## 2. UX guidelines and app interface rows

Source: `ux-guidelines.csv` (120 rows) and `app-interface.csv` (32 rows). `app-interface.csv` names iOS, Android and React Native in its Platform column; Flutter is not named in either file. Platform words in the Do column (accessibilityLabel, SafeAreaView, allowFontScaling, ActivityIndicator) are React Native names. The principle carries; the API names do not.

| Topic | Row | Do | Don't | Severity |
|---|---|---|---|---|
| Bottom navigation | `app-interface No 10` Bottom Tabs | Use 3 to 5 tabs and move extras to More/Settings | Overloaded tab bar with many icons | Medium |
| Active tab state | `ux-guidelines No 3` Active State | Highlight the active nav item with colour or underline | No visual feedback on current location | Medium |
| Back behaviour | `app-interface No 9` Back Behavior; `ux No 4` | Use goBack and keep screen state | Reset the stack or exit the app unexpectedly | Critical / High |
| Screen state | `app-interface No 12` Preserve Screen State | Keep components mounted or persist state | Reset scroll and form inputs on every visit | Medium |
| Touch targets | `app-interface No 6` Touch Target Size; `ux No 22` | 44 pt on iOS and 48 dp on Android; choose at runtime | Collapse iOS, Android and web minimums into one number | Critical / High |
| Touch spacing | `app-interface No 7`; `ux No 23` | At least 8 dp between touchables | Cluster many buttons with no gap | Medium |
| Safe areas | `app-interface No 28` Safe Area Insets | Wrap screens in SafeAreaView or apply insets | Place tappable content under system bars | High |
| Dark-mode contrast | `app-interface No 29` Light/Dark Contrast | Use semantic tokens and test both themes | Reuse light-theme greys directly in dark mode | High |
| Text contrast | `ux No 36` Color Contrast | Minimum 4.5:1 for normal text | Low-contrast text | High |
| Colour alone | `ux No 37` Color Only | Icons or text in addition to colour | Red/green only for error/success | High |
| Reduced motion | `app-interface No 24`; `ux No 9`, `No 99` | Check the OS reduce-motion setting and simplify animations; render the final readable state | Ignore motion preferences; force scroll effects | Critical / High |
| Looping motion | `app-interface No 25`; `ux No 12`, `No 7` | Loop only loaders and live data; animate 1 to 2 key elements per view | Keep decorative elements looping forever; animate everything | Medium / High |
| Duration and easing | `app-interface No 23`; `ux No 8`, `No 14` | 150 to 300 ms micro-interactions; ease-out for enter, ease-in for exit; shared motion tokens | Long or linear animation for core UI; one cutoff treated as universal | Medium |
| Text size | `app-interface No 26` Base Font Size | At least 14 to 16 pt base | Critical text below 12 pt | High |
| Text scaling | `app-interface No 27` Dynamic Type Support | Support system text scaling; test large text | Disable scaling on all text | High |
| Essential text | `ux No 113` Essential Text Truncation | Wrap, stack, resize or give a visible full-detail path for headings, actions, errors and safety text | Clamp essential meaning to keep cards uniform | Critical |
| Chat input and form labels | `app-interface No 2`; `ux No 54` Input Labels | Visible label plus accessibility label | Placeholder as the only label | Critical / High |
| Form errors | `ux No 55`; `app-interface No 15`, `No 16` | Specific error near the field; input-level error plus summary; validate on blur or submit | Border-colour-only errors; validate on every keystroke | High / Medium |
| Keyboards | `app-interface No 17`, `No 18`; `ux No 63` | Match keyboard and return key to input type; Next/Done flow | Default keyboard everywhere | Medium / Low |
| AI chat labelling | `ux No 92` AI Interaction Disclaimer | Clearly label AI-generated content | Present AI as human | High |
| AI streaming | `ux No 93` Streaming | Stream the reply token by token | A spinner for 10 s or more | Medium |
| Loading | `app-interface No 13`; `ux No 78` | Skeleton or indicator for waits over 300 ms; match feedback to the expected wait | Frozen screen; unexplained long waits | High |
| Empty states | `ux No 79` Empty States | Helpful message and an action | Blank empty screens | Medium |
| Error recovery | `ux No 80` | Clear next steps | Error without a recovery path | Medium |
| Modals and sheets | `app-interface No 11` Modal Escape | Close button and swipe-down where the platform expects it | Trap users with no obvious exit | High |
| Hidden gestures | `app-interface No 30` | Visible buttons beside gestures | Swipe-only or shake-only actions | Critical |
| Icon labels | `app-interface No 1`, `No 5` | Label icon-only buttons; hide decorative icons from screen readers | Unnamed icon buttons | Critical / Medium |
| Confirmations | `ux No 35`; `ux No 82` Toast | Confirm irreversible actions; auto-dismiss non-critical toasts in 3 to 5 s | Delete without confirmation; toasts that never go away | High / Medium |
| Onboarding | `ux No 88` User Freedom | Skip and Back buttons | Forced unskippable tour | Medium |

**Searches that returned nothing.** Searching `ux-guidelines.csv` and `app-interface.csv` for "crisis", "emergency", "suicid", "hotline", "mental", "breath", "composer" and "keyboard avoid" returned no rows. The only "chat" hits are `ux No 100` (a WCAG focus rule) and `ux No 120` (IME Enter, web), neither about a chat composer. So the dataset has no row for the crisis redirect, an emergency-help control, a chat message composer, or keyboard avoidance. The chat and crisis rows above are the nearest general ones (AI disclaimer, essential text, hidden gestures, confirmations). The general default is: keep the crisis route visible, never gesture-only, never truncated. That sentence is a general default, not a data match.

## 3. Charts (`charts.csv`, 25 rows)

Shared caveat: the Library Recommendation column names web libraries (Chart.js, Recharts, ApexCharts, D3.js). The dataset names no Flutter charting library, and the project has none in `pubspec.yaml`. The Accessibility Grade column is deprecated and was ignored.

### Mood over time (a time series of a 5-point scale)

- Row: `charts.csv No 1` Trend Over Time. Best chart: Line Chart. Secondary: Area Chart, Smooth Area.
- When NOT to use: fewer than 4 data points (use a stat card); more than 6 series; no time axis.
- Volume: under 1000 points SVG; 1000 or more Canvas plus downsampling; over 10000 aggregate to intervals.
- Colour: "Primary: #0080FF. Multiple series: distinct colors + distinct line styles. Fill: 20% opacity". The #0080FF value is a generic suggestion; it is not on the palette in section 1.
- Accessibility risk: low. Notes: solid, dashed and dotted line styles plus direct series labels; never hue alone.
- A11y fallback: visible data table plus a short trend summary; focus reveals values; zoom buttons and Reset.
- Gap: the dataset has no row for a 5-level ordinal scale as such. It treats the series as continuous. Fewer than 4 entries means a stat card, which matters for new users with little history (also see Empty states in section 2).

### Month calendar or heatmap of moods

- Row: `charts.csv No 5` Heatmap / Intensity. Best chart: Heat Map. Secondary: Grid Heat Map, Bubble Heat.
- When to use: time-based patterns on a 2D grid. When NOT to use: fewer than 20 cells (use a bar); readers needing exact values; colour-blind users without a pattern fallback.
- Volume: calendar heatmap up to 365 cells per SVG.
- Colour: "Gradient: Cool (blue) to Hot (red). Divergent scale for +/- data. Always include numeric color legend". The blue-to-red scale is a dataset default; whether it suits mood is for the designer (it also matches the red-green caution in `ux No 37`).
- Accessibility risk: conditional. Notes: print values or symbols in cells and use texture or labels beside the colour scale.
- A11y fallback: grid data table plus an intensity summary.
- Product hint: `products.csv No 138` and `No 100` list a mood calendar heatmap and calendar month-view entry.

### Proportion of each mood

- Row: `charts.csv No 3` Part-to-Whole. Best chart: Pie or Donut. Secondary: Stacked Bar, Waffle.
- When NOT to use: more than 5 categories; slice differences under 5 percent; readers needing exact values; "accessibility-first context". The brief has 5 mood levels, which sits exactly at the limit, and it demands WCAG AA.
- Accessibility risk: **high**. Notes: unlabelled colour-only slices are inaccessible; use direct labels and patterns with a non-pie fallback.
- Alternatives in the same file: `charts.csv No 19` Waffle Chart (risk:low; 3 to 5 categories max; 10x10 grid; "Label each category and percentage and add patterns or symbols"; fallback percentage table) and the stacked 100 percent bar named as a secondary option in `No 3` and `No 19`.
- A11y fallback (No 3): percentage table plus a part-to-whole summary; offer a stacked bar view.

### Other rows read

- `charts.csv No 16` Network Graph: relevant only because of the constellation idea. When NOT to use: "mobile context", more than 500 nodes without clustering. Risk:high. "The adjacency view is the accessible source of truth". Keyboard replacement for drag: move buttons.
- `charts.csv No 24` Sentiment / Emotion (word cloud): risk:high, "Avoid on mobile", needs 50 or more terms. Not a fit for a short mood log.
- Mobile-chart rules in `lookup.md` (responsive reflow, 44 pt chart tap areas, aggregate over 1000 points) come from the lookup's quick-reference list, not from a CSV row.

## 4. Icons (`icons.csv`, 105 rows)

The data file uses the Phosphor family (React import strings; `Library` column: Phosphor). The project's `pubspec.yaml` lists no Phosphor package (only `cupertino_icons`, line 12, and Material, line 53). Icon Name below is the Phosphor name from the row. Semantic Role and Allowed Contexts come from each row (all rows allow decorative, meaningful and interactive uses).

| Need | Candidate rows | Notes |
|---|---|---|
| Home | `icons.csv No 6` house | Role: meaningful. |
| Chat | `No 30` chat-circle; send: `No 32` paper-plane-tilt | Role: meaningful. |
| Journal | `No 60` file-text; write: `No 12` pencil-simple | The file has no diary or notebook glyph. `No 59` file is the plain alternative. |
| Library or exercises | `No 61` folder; `No 76` bookmark (save for later) | Weak match. Search for "book" found only the `No 103` style config and unrelated rows. No row for a library, book or lotus. |
| Insights | `No 53` chart-bar; `No 55` trend-up; `No 57` pulse | `No 55` is keyed "growth increase positive", `No 56` trend-down "negative". Mood is not a growth metric, so a trend arrow may read as a score. Designer call. |
| Profile | `No 34` user | Role: meaningful. |
| Breathing | **None** | Searches for breath, wind, lung, cloud, leaf returned 0 rows. |
| Meditation | **None** | Searches for meditat, lotus, moon, sun, sparkle returned 0 rows. |
| Streak | **None** for flame or fire (0 rows). Weak: `No 93` calendar, `No 28` clock | |
| Reminder | `No 33` bell (keywords include "reminder"); `No 28` clock; `No 93` calendar | Good match. |
| Emergency help | `No 31` phone; `No 85` shield; `No 24` warning (caution, not distress); `No 25` warning-circle (info notice) | Searches for emergency, sos, lifebuoy, siren, ambulance, hotline returned 0 rows. The pubspec comment (line 36) says the app places an emergency call through `url_launcher`; `No 31` phone is the nearest data row. |
| Five mood levels | **None** | Searches for smile, face, mood, emoji returned 0 mood-face rows (the single "face" hit is not a face icon). Rows `No 72` heart, `No 73` star, `No 74` thumbs-up and `No 75` thumbs-down are keyed like/rating, not mood. |

Rules attached to these rows: `icons.csv No 105` (icon-context guideline): decorative icons beside visible text are hidden from assistive tech; meaningful icons need a text alternative; icon controls get an accessible name and state. `lookup.md` adds: no emoji as structural icons; one icon family and one stroke weight per layer; 24 as the md size token; meaningful icons need 3:1 contrast. The brief's mood levels cannot be sourced from this dataset, and emoji are ruled out as structural icons by the lookup, so mood glyphs have no data-backed candidate.

## 5. Motion (`motion.csv`, 17 rows; guidance only, GSAP not used)

Tiers: Subtle, Standard, Complex. Durations and easings below are the GSAP presets' numbers, listed as guidance. The GSAP easing names (power1.out and so on) have no Flutter mapping in the dataset.

| Use | Row (tier) | Duration | Easing | Do | Don't |
|---|---|---|---|---|---|
| Press or hover feedback | `No 1` Hover (Subtle) | 150 to 200 ms | power1.out | Keep displacement under 2 px | Animate layout-affecting properties |
| Card feedback | `No 2` Hover (Standard) | 200 to 300 ms | power2.out | Pair with a matching reverse | Leave the state stuck |
| Fade-in reveal | `No 4` Scroll Reveal (Subtle) | 300 to 400 ms | power1.out | Y offset 8 to 16 px so it reads as a fade | Hide needed content with no fallback |
| List entrance | `No 7` Stagger List (Subtle) | 250 to 350 ms | power1.out | Per-item delay 0.02 to 0.04 s on lists over 10 | Stagger over 0.1 s per item |
| Route change | `No 10` Page Transition (Subtle) | 200 to 300 ms | power1.inOut | Preload destination assets | Block navigation; cap exit near 250 ms |
| Shared element | `No 12` (Complex) | 500 to 800 ms | expo.inOut | Check the element exists in both states | More than one pair per navigation |
| Skeleton loop | `No 15` Loading (Subtle) | 1200 to 1600 ms loop | sine.inOut | Gradient sweep, one loop per group | More than one shimmer loop per group |
| Spinner or progress loop | `No 16` Loading (Standard) | 800 to 1200 ms loop | power1.inOut | Cap loop under about 1.5 s | Elaborate loaders for waits under 300 ms |

Other rows to read for the "never a game" constraint:

- `No 13`, `No 14` Parallax: "Don't parallax body copy; it hurts reading comfort and can trigger motion sickness".
- `No 3` Magnetic hover (Complex, elastic.out): "Don't apply magnetic effect to more than 1-2 focal elements"; elastic overshoot is the kind of playful motion the brief rules out. `No 8` uses back.out(1.4), noted as "sloppy on informational UI".
- `No 6` Scroll pin and scrub: "Don't pin more than 1-2 sections per page".
- `No 17` Carousel auto-rotation: needs visible pause and stop under reduced motion.

Searches that returned nothing: "breath", "ambient", "meditat" in `motion.csv` returned 0 rows. There is **no breathing-circle preset**. The rule constraint `add-breathing-animation` (section 1, step 4) has no motion row. Nearest data: the 800 to 1600 ms sine.inOut or power1.inOut loops (`No 15`, `No 16`), which are loader loops; `products.csv No 98` says "Breathing circle animation ... Slow easing transitions only" and `ui-reasoning.csv No 98` says "Soft press 150ms". Reduced-motion handling for a breathing exercise (static final state, or text-only cue) is covered only by the general rows in section 2 (`app-interface No 24`, `ux No 9`).

General guidance in `ux-guidelines.csv No 8`: do not treat 150 to 300 ms as universal; define shared motion tokens and test responsiveness.

## 6. Typography: six strongest pairings for "calm, wellness, soft, modern, night"

Search note: "night" matched 0 rows, "calm" matched 1 row, "soft" matched `No 19`, `No 71` and `No 74`, "wellness" matched `No 8` and `No 19` in the Mood/Best For columns, "modern" matched many generic rows. Ranking below weighs the calm-wellness-soft mood words, the brief's accessibility need (WCAG AA, often distressed readers) and an Android context. Exclusion list checked against every heading and body font.

| # | Row | Pairing (heading + body) | Category | Mood keywords in row | Excluded font? |
|---|---|---|---|---|---|
| 1 | `typography.csv No 19` Soft Rounded | Varela Round + Nunito Sans | Sans + Sans | soft, rounded, friendly, approachable, warm, gentle; Best For includes "wellness, soft UI" | No |
| 2 | `typography.csv No 8` Wellness Calm | Lora + Raleway | Serif + Sans | calm, wellness, health, relaxing, natural, organic; Best For includes meditation, yoga | **Yes: Lora.** Needs a reason no other face could satisfy. |
| 3 | `typography.csv No 30` Medical Clean | Figtree + Noto Sans | Sans + Sans | medical, clean, accessible, professional, healthcare, trustworthy | No. Mood is clinical: the brief says never clinical. |
| 4 | `typography.csv No 48` Accessibility First | Atkinson Hyperlegible + Atkinson Hyperlegible | Sans + Sans | accessible, readable, inclusive, WCAG, dyslexia-friendly, clear | No. Only weights 400 and 700 in the URL. |
| 5 | `typography.csv No 16` Corporate Trust | Lexend + Source Sans 3 | Sans + Sans | corporate, trustworthy, accessible, readable, professional | No. Note: "Lexend designed for readability". Mood is corporate. |
| 6 | `typography.csv No 65` Material You MD3 (Roboto System) | Roboto + Roboto | Sans (system default) | material design 3, android, friendly, rounded, accessible, adaptive | No. Includes an MD3 type scale in Notes (Display Large 56/400, Headline Large 32/500, Title Large 22/500, Body Large 16/400, Label Medium 12/500). Not calm or soft by keyword. |

Pairings that matched some words but were left out:

- `No 71` Claymorphism Mobile (Nunito + DM Sans): soft, but keywords say playful, candy, children, and it uses DM Sans (excluded).
- `No 20` DM Sans, `No 11` and `No 39` and `No 58` Outfit, `No 13` and `No 72` and `No 74` Plus Jakarta Sans: excluded fonts.
- `No 60` Modern Dark Cinema (Inter + Inter): matches "dark" (other dark-themed rows are `No 62`, `No 69`, `No 70`, all technical or neon), but it uses Inter as the display face (excluded), and its mood is technical and developer.
- `No 14` Newsreader, `No 4` and `No 12` and `No 68` Cormorant, `No 41` and `No 54` and `No 68` Crimson, `No 1` and `No 33` and `No 59` Playfair Display, `No 3`, `No 44`, `No 63`, `No 66` and `No 70` Space Grotesk, `No 17` and `No 56` Space Mono, `No 18` Syne, `No 9` and `No 31` IBM Plex Sans: excluded fonts. (Lists are the ones met while scanning, not a full audit of every row.)
- `No 6` Playful Creative (Fredoka + Nunito) and `No 45` Kids/Education: playful, which the brief calls game-like.

For fonts outside this table (for example a rounded or humanist face chosen for the night look), the dataset gives no evidence; any such choice would come from general knowledge and is not checked against a dataset.

## 7. Palette candidates (`colors.csv`, 192 rows)

Mood searched: "calm, night, trust, wellness". Searches ran over Product Type and Notes for calm, night, trust, wellness, sleep, meditation, mental, mindful, dark, midnight and indigo. Five candidates were chosen to cover: the category row, a native dark indigo night row, a protective dark row, an ambient dark row and a deep-indigo cinema row.

| Candidate | Row | Product Type | Notes in row | Native mode | How used here |
|---|---|---|---|---|---|
| A | `colors.csv No 22` | Mental Health App | "Calming lavender + wellness green" | Light | Brand colours kept; surfaces swapped to the derived dark set (section 1, step 8) |
| B | `colors.csv No 142` | Sleep Tracker | "Night indigo + dream violet on dark" | Dark | As is |
| C | `colors.csv No 148` | Anonymous Community / Confession | "Protective grey + subtle teal on dark" | Dark | As is. Its product row also lists "Mental health resources link" |
| D | `colors.csv No 160` | White Noise & Ambient Sound | "Ambient grey + deep indigo on dark" | Dark | As is |
| E | `colors.csv No 27` | Podcast Platform | "Dark audio + warm accent" | Dark | As is (deepest indigo ground, #0F0F23) |

Values:

| | Primary / On | Secondary / On | Accent / On | Background | Foreground | Card / Card FG | Muted / Muted FG | Border | Destructive / On | Ring |
|---|---|---|---|---|---|---|---|---|---|---|
| A (derived) | #8B5CF6 / #000000 | #C4B5FD / #0F172A | #059669 / #000000 | #0F172A | #F8FAFC | #111827 / #F8FAFC | #1E293B / #CBD5E1 | #334155 | #DC2626 / #FFFFFF | #8B5CF6 |
| B | #4338CA / #FFFFFF | #6366F1 / #000000 | #7C3AED / #FFFFFF | #0F172A | #FFFFFF | #192134 / #FFFFFF | #131936 / #94A3B8 | rgba(255,255,255,0.08) | #DC2626 / #FFFFFF | #FFFFFF |
| C | #475569 / #FFFFFF | #334155 / #FFFFFF | #0891B2 / #000000 | #0F172A | #FFFFFF | #192134 / #FFFFFF | #131B2F / #94A3B8 | rgba(255,255,255,0.08) | #DC2626 / #FFFFFF | #FFFFFF |
| D | #475569 / #FFFFFF | #334155 / #FFFFFF | #4338CA / #FFFFFF | #0F172A | #FFFFFF | #192134 / #FFFFFF | #131B2F / #94A3B8 | rgba(255,255,255,0.08) | #DC2626 / #FFFFFF | #FFFFFF |
| E | #1E1B4B / #FFFFFF | #312E81 / #FFFFFF | #F97316 / #0F172A | #0F0F23 | #F8FAFC | #1B1B30 / #F8FAFC | #27273B / #94A3B8 | #4338CA | #EF4444 / #000000 | #FFFFFF |

The Border for B, C and D is a translucent white; contrast was computed after compositing it over the Background.

## 8. Contrast, computed (WCAG 2.x relative luminance, ratio = (L1 + 0.05) / (L2 + 0.05))

Thresholds: normal text 4.5:1; large text and UI boundaries 3:1. "ground" is each candidate's own Background. Ratios are rounded to two places. Mark: ok means it meets the threshold for its role; FAIL means it does not.

### A: `colors.csv No 22`, dark set, ground #0F172A

| Pair | Ratio | Role and result |
|---|---|---|
| Foreground #F8FAFC on Background | 17.06 | text, ok |
| Card Foreground #F8FAFC on Card #111827 | 16.96 | text, ok |
| Muted Foreground #CBD5E1 on Muted #1E293B | 9.85 | text, ok |
| Muted Foreground on Background | 12.02 | text, ok |
| Muted Foreground on Card | 11.95 | text, ok |
| On Primary #000000 on Primary #8B5CF6 | 4.96 | text on fill, ok |
| On Secondary #0F172A on Secondary #C4B5FD | 9.67 | text on fill, ok |
| On Accent #000000 on Accent #059669 | 5.57 | text on fill, ok |
| On Destructive #FFFFFF on Destructive #DC2626 | 4.83 | text on fill, ok |
| Primary #8B5CF6 on Background | 4.22 | text and UI, ok |
| Secondary #C4B5FD on Background | 9.67 | text and UI, ok |
| Accent #059669 on Background | 4.74 | text and UI, ok |
| Ring #8B5CF6 on Background | 4.22 | UI (3:1), ok |
| Destructive #DC2626 on Background | 3.70 | as text FAIL (4.5), UI ok |
| Border #334155 on Background | 1.72 | UI boundary (3:1) FAIL |
| Card #111827 vs Background | 1.01 | surface separation, FAIL (no visible step) |

Extra measurements on A. Primary #8B5CF6 on Card #111827 is 4.19; on Muted #1E293B is 3.45. Accent #059669 on Muted is 3.88 (below 4.5 as text there). Possible fixes, computed but not part of the data: Destructive text lightened to #F87171 gives 6.45 on the ground and 5.29 on Muted; #FCA5A5 gives 9.41 and 7.71. A border of #64748B gives 3.75 on the ground. A Card of #1E293B is only 1.22 against the ground, so a visible card edge needs a border or a larger lightness step, not only the fill.

### B: `colors.csv No 142` Sleep Tracker, ground #0F172A

| Pair | Ratio | Result |
|---|---|---|
| Foreground #FFFFFF on Background | 17.85 | ok |
| Card Foreground #FFFFFF on Card #192134 | 16.05 | ok |
| Muted Foreground #94A3B8 on Muted #131936 | 6.71 | ok |
| Muted Foreground on Background / on Card | 6.96 / 6.26 | ok |
| On Primary #FFFFFF on Primary #4338CA | 7.90 | ok |
| On Secondary #000000 on Secondary #6366F1 | 4.70 | ok |
| On Accent #FFFFFF on Accent #7C3AED | 5.70 | ok |
| On Destructive #FFFFFF on #DC2626 | 4.83 | ok |
| Primary #4338CA on Background | 2.26 | FAIL as text and UI (fill only, needs an outline) |
| Secondary #6366F1 on Background | 4.00 | UI ok, text FAIL |
| Accent #7C3AED on Background | 3.13 | UI ok, text FAIL |
| Destructive #DC2626 on Background | 3.70 | text FAIL |
| Ring #FFFFFF on Background | 17.85 | ok |
| Border rgba(255,255,255,0.08) composited on Background | 1.24 | FAIL as a visible boundary |
| Card vs Background | 1.11 | no visible step |

### C: `colors.csv No 148` Anonymous Community / Confession, ground #0F172A

| Pair | Ratio | Result |
|---|---|---|
| Foreground on Background | 17.85 | ok |
| Card Foreground on Card #192134 | 16.05 | ok |
| Muted Foreground #94A3B8 on Muted #131B2F | 6.68 | ok |
| Muted Foreground on Background / on Card | 6.96 / 6.26 | ok |
| On Primary #FFFFFF on Primary #475569 | 7.58 | ok |
| On Secondary #FFFFFF on Secondary #334155 | 10.35 | ok |
| On Accent #000000 on Accent #0891B2 | 5.70 | ok |
| On Destructive #FFFFFF on #DC2626 | 4.83 | ok |
| Primary #475569 on Background | 2.36 | FAIL as text and UI |
| Secondary #334155 on Background | 1.72 | FAIL |
| Accent #0891B2 on Background | 4.85 | ok |
| Destructive #DC2626 on Background | 3.70 | text FAIL |
| Ring #FFFFFF on Background | 17.85 | ok |
| Border (translucent) on Background | 1.24 | FAIL |
| Card vs Background | 1.11 | no visible step |

### D: `colors.csv No 160` White Noise & Ambient Sound, ground #0F172A

| Pair | Ratio | Result |
|---|---|---|
| Foreground on Background | 17.85 | ok |
| Card Foreground on Card #192134 | 16.05 | ok |
| Muted Foreground #94A3B8 on Muted #131B2F | 6.68 | ok |
| On Primary #FFFFFF on #475569 | 7.58 | ok |
| On Secondary #FFFFFF on #334155 | 10.35 | ok |
| On Accent #FFFFFF on Accent #4338CA | 7.90 | ok |
| On Destructive #FFFFFF on #DC2626 | 4.83 | ok |
| Primary #475569 on Background | 2.36 | FAIL |
| Secondary #334155 on Background | 1.72 | FAIL |
| Accent #4338CA on Background | 2.26 | FAIL as text and UI |
| Destructive #DC2626 on Background | 3.70 | text FAIL |
| Ring #FFFFFF on Background | 17.85 | ok |
| Border (translucent) on Background | 1.24 | FAIL |

### E: `colors.csv No 27` Podcast Platform, ground #0F0F23

| Pair | Ratio | Result |
|---|---|---|
| Foreground #F8FAFC on Background | 18.03 | ok |
| Card Foreground #F8FAFC on Card #1B1B30 | 16.11 | ok |
| Muted Foreground #94A3B8 on Muted #27273B | 5.69 | ok |
| Muted Foreground on Background / on Card | 7.36 / 6.57 | ok |
| On Primary #FFFFFF on Primary #1E1B4B | 15.99 | ok |
| On Secondary #FFFFFF on Secondary #312E81 | 11.42 | ok |
| On Accent #0F172A on Accent #F97316 | 6.37 | ok |
| On Destructive #000000 on Destructive #EF4444 | 5.58 | ok |
| Primary #1E1B4B on Background | 1.18 | FAIL (fill identical in effect to the ground) |
| Secondary #312E81 on Background | 1.65 | FAIL |
| Accent #F97316 on Background | 6.73 | ok. On Card #1B1B30: 6.01 |
| Destructive #EF4444 on Background | 5.01 | ok |
| Ring #FFFFFF on Background | 18.87 | ok |
| Border #4338CA on Background | 2.39 | FAIL for a 3:1 boundary |
| Card vs Background | 1.12 | no visible step |

### What the measurements say

- Every text-on-own-fill pair in all five candidates passes 4.5:1, which is how the dataset builds "On X" columns.
- Body text, muted text and foreground text pass on the ground in all five (muted text 5.69 to 12.02).
- No candidate gives a visible card step or a 3:1 border on the ground out of the box. Candidate A's derived card is the weakest (1.01); the rows' own card values give 1.11 to 1.12.
- The indigo primaries in B, D and E (#4338CA 2.26, #1E1B4B 1.18) are too dark to act as text, icon or outline colour on a dark ground. They work as button fills carrying white text.
- Destructive #DC2626 fails as text on #0F172A in A to D (3.70). Only E's #EF4444 passes (5.01).
- Candidate A is the only one whose Primary (4.22) and Accent (4.74) pass as text or UI on the ground. Lavender and green on slate navy is calm, but the ground is not indigo (see section 1, step 8).
- None of these rows has a star, glow or "starlight" token. A soft light colour for starlight is not in the data; the closest light tokens are Foreground (#F8FAFC) and Secondary #C4B5FD (A, 9.67 on ground).

## 9. Where searches returned nothing, in one place

- Style rows for constellation, starlight, celestial, cosmic: none (`styles.csv`, and a grep across all CSV files).
- UX or app rows for crisis, emergency, hotline, chat composer, keyboard avoidance: none.
- Icon rows for breathing, meditation, streak (flame), emergency help, lifebuoy, mood faces, moon, sun, sparkle, leaf, cloud, lotus, library or book: none.
- Motion row for breathing or ambient loops: none.
- Typography rows matching "night": none.
- Flutter-specific UI rules and Flutter chart libraries: none (`flutter` occurs only in 4 `styles.csv` rows).
- Where the file says "no row", the general advice in this reference is a default, not a data match.

## 10. Items a designer must decide (the data does not)

- Whether to drop Neumorphism as the style lead, given its own row says critical accessibility is a do-not-use and dark mode is conditional.
- Which of the six app destinations leave the bottom bar (limit 5, `app-interface.csv No 10`).
- Whether the ground is slate navy (#0F172A) or a deeper indigo (#0F0F23 or an owner-chosen value).
- Border and card steps that reach the contrast the rows do not give (section 8).
- How mood level is shown without colour alone, with no icon rows to lean on.
- The breathing-exercise motion and its reduced-motion form.
- Font choice, given Wellness Calm uses an excluded font and the others are not calm or soft by their own keywords except Soft Rounded.
