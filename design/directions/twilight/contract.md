# Mind Atlas, Home: direction "Twilight" (family: the light of the sky)

Mode: Operate. Surface: Home, 412 by 915 CSS px, also held at 360 by 800. Rendition: the pinned "Night atlas" world, derived from the blue hour and the order in which stars come out at dusk.

## a. Scene and the light or dark decision

Nadia sits on the sofa at 9:41 pm with the room lamp off, the phone is the only light, she is tired and holds it in one hand; the screen must not glare, so it is dark, and the only bright things on it are small and warm.

## b. Seven candidates (all from the light of the sky, ordered by resonance)

1. **Stars coming out at dusk, brightest first.** Resonates because "a brighter star is a better day" is how the sky already works: in a clear dusk the brightest stars appear in the first minutes, the faint ones only once the sky is fully dark. Carries the mechanism (check-ins as stars, brighter is better). Look: amber glow low on the horizon fading up through cobalt to ink, pale pinpoint stars with fine diffraction spikes as in a long-exposure photograph. Signature: the star that shows first is the brightest.
2. **The three twilights chart (civil, nautical, astronomical).** The sun's depth below the horizon as stepped bands. Resonates as an ordered scale a tired mind already understands (lighter is nearer the sun). Look: hard-edged bands from straw at the horizon through rose and violet to ink at the zenith. Signature: the steps.
3. **The Belt of Venus over Earth's shadow.** The pink band that rides above the blue-grey shadow on the side of the sky opposite the sunset. Resonates as a gentle, true colour pair. Look: rose over slate-blue, soft edge. Signature: the two-band horizon.
4. **Moon phases.** Fullness is the amount of light. Resonates strongly and everyone reads fuller as more. Look: ink blue ground, pale disc with a terminator. Signature: the shadow edge. Weakness: a row of moons reads as a calendar widget, and it does not draw constellations.
5. **A long-exposure star-trail photograph.** Concentric arcs of light around the pole. Resonates as time made visible. Look: black-indigo ground, fine curved lines in white and gold. Signature: arcs. Weakness: trails say "duration", not "how was this day".
6. **Lit windows of a block of flats at blue hour, seen from the street.** Lamplight from outside at night. Resonates with an evening audience and carries "someone is home". Look: cobalt façade, amber rectangles. Signature: a grid of lit and unlit windows. Weakness: reads as a calendar of squares and a cosy illustration.
7. **The observer's red torch at a star party.** Dim red light protects night vision. Resonates with "do not glare at tired eyes". Look: near-black with dull red-amber type. Signature: one colour at low power. Weakness: monochrome, cannot hold a five-step scale.

Chosen: 1. Borrowed disciplines, each named for its source: from candidate 2, the colour ladder follows the sky's own order from zenith to horizon (indigo, violet, orchid, apricot, straw), so lightness rises with the mood; from candidate 4, every symbol of fullness is printed with a word beside it, so no shape or colour stands alone.

## c. Colour strategy: Committed

One saturated colour, the blue-hour cobalt, owns the whole check-in region from the top edge of the screen to y 444 (about half the first viewport), because the check-in is the screen's one job and the field makes it the first thing the eye lands on in a dark room. Everything below sits on the ink ground. The only warm things are the one horizon glow (a source below the field's bottom edge, falloff upward and sideways), the amber action it matches, and the brightest stars. Light behaves like light: stars fade out as they approach the glow, and the glow never sits behind small text.

## d. Contract

**THESIS:** Home is the hour the first stars appear. One blue-hour field holds the check-in; the week below is the stars that came out, brighter on better days. Refuses the stat-card dashboard and the emoji mood row.

**OWN-WORLD:** Ink-indigo ground, cobalt field, one warm source (coral glow, amber action), starlight text, Urbanist only. Five stars ladder indigo to straw, dim to bright. Flat surfaces, hairlines, no shadows outside sheets.

**STORY:** Nadia, tired, sees one question, taps a labelled star, taps Log mood. Her week shows which nights were brighter and 8 days in a row. Chat, breathing, journal sit one tap below.

**FIRST VIEWPORT:** Full-bleed field, y 0 to 444: top bar, 30 px question, five labelled stars, note, 56 px amber Log mood. Then the seven-star week panel, the ways list, the 80 px nav.

**FORM:** Android large-top-bar shell with NavigationBar; candidate 1 of 7, stars appearing at dusk.

**FINISH:** unreviewed is unfinished; this build ends with the finish review and its verdict

## e. Type

One family, Urbanist (Google Fonts; Flutter `GoogleFonts.urbanist`). Weights 400, 500, 600, 700.

Why this face: geometric but with open apertures and a generous x-height for its style, so it stays soft and legible light-on-dark at 14 px, and its 600 and 700 weights carry the 30 px question without a second display face (Operate: one family is often right). It is not on the exclusion list.

| Role | Size / line | Weight | Used for |
|---|---|---|---|
| caption | 13 / 18 | 500 | week day and mood words, nav labels |
| label | 14 / 20 | 600 | buttons secondary, mood option words, legend, row subtitles |
| body | 16 / 24 | 400 | field values, row titles (600), prose |
| title | 18 / 24 | 600 | greeting, section titles, primary button (700) |
| title-large | 22 / 28 | 600 | screen titles on other screens |
| headline | 30 / 34 | 600, tracking -0.01em | the check-in question |
| display | 36 / 40 | 600 | Insights summary figure, breathing phase word |

Scale steps are 13, 14, 16, 18, 22, 30, 36. Nothing is below 13 px. Dates and counts use Urbanist's default numerals.

## f. Palette

Ground and surfaces (dark, tinted toward indigo, never neutral grey):

| Role | Token | Hex |
|---|---|---|
| ground, the zenith | `--zenith` | #0A0C24 |
| nav surface, panel top | `--sky-1` | #11153A |
| panel bottom, avatar, icon discs | `--sky-2` | #1A2058 |
| selected indicator, pressed surface | `--sky-3` | #272F7C |
| dividers | `--hairline` | #2D3478 |
| committed field, top | `--dusk-top` | #151B66 |
| committed field, middle | `--dusk-mid` | #232E8A |
| committed field, bottom | `--dusk-bottom` | #3342A8 |
| glow (source colour, used at 30 % maximum) | `--glow` | #FF8C78 |
| plate under mood stars and the note field | `--night-plate` | zenith at 58 % |

Text and action:

| Role | Token | Hex |
|---|---|---|
| primary text | `--starlight` | #F2F0FF |
| secondary text | `--dusk-text` | #BDC1EE |
| captions, placeholders | `--dusk-dim` | #A3A8E0 |
| primary action fill | `--horizon` | #FFCB8A (hover #FFD9A8, pressed #EEB270) |
| text on the action | `--on-horizon` | #160F3A |
| focus ring | `--focus` | #FFF2D6 |
| field outline | `--outline` | #9CA2EC |
| error text | `--attention` | #FFA3B8 |
| selection | background #FFD9A8, text #160F3A | |

Five mood colours, one ladder in the sky's order, differing in lightness (CIE L*), not only hue:

| Mood | Hex | L* | Hue family |
|---|---|---|---|
| Great | #FFF0BF | 94.9 | straw |
| Good | #FFC196 | 82.7 | apricot |
| Okay | #EC9CCB | 73.5 | orchid |
| Low | #A48CEC | 63.9 | violet |
| Rough | #6872DE | 52.1 | periwinkle |

Steps of 9 to 12 L* between neighbours, so the ladder survives colour-blind viewing and greyscale. No red and green.

Contrast (WCAG 2.x ratios, computed):

| Pair | Ratio | Need |
|---|---|---|
| starlight on zenith | 17.13 | 4.5 |
| starlight on sky-1 / sky-2 | 15.67 / 13.43 | 4.5 |
| starlight on dusk-top / mid / bottom | 13.53 / 10.21 / 7.52 | 4.5 |
| starlight on the worst glow blend (#6C579B) | 5.38 | 4.5 |
| starlight on sky-3 | 10.47 | 4.5 |
| starlight on night-plate over dusk-bottom (#1B235B) | 12.99 | 4.5 |
| dusk-text on zenith / sky-1 / sky-2 | 11.02 / 10.09 / 8.64 | 4.5 |
| dusk-text on dusk-top / mid | 8.71 / 6.57 | 4.5 |
| dusk-text on dusk-bottom | 4.84 | 4.5 (never placed on the glow) |
| dusk-text on night-plate | 8.36 | 4.5 |
| dusk-dim on zenith / sky-1 / sky-2 | 8.46 / 7.75 / 6.64 | 4.5 |
| dusk-dim on night-plate | 6.42 | 4.5 (placeholder) |
| dusk-dim on sky-3 | 5.18 | 4.5 |
| on-horizon on horizon / hover / pressed | 12.17 / 13.53 / 9.66 | 4.5 |
| horizon on zenith | 12.98 | 3 |
| horizon button on dusk-bottom / worst glow | 5.70 / 4.08 | 3 (non-text) |
| outline on night-plate | 6.11 | 3 |
| focus on zenith / dusk-bottom / glow | 17.35 / 7.61 / 5.45 | 3 |
| attention on night-plate | 7.78 | 4.5 |
| mood stars on night-plate (Great, Good, Okay, Low, Rough) | 12.84, 9.26, 7.08, 5.24, 3.51 | 3 |
| mood stars on week panel middle (#141A50) | 14.28, 10.30, 7.87, 5.83, 3.90 | 3 |

## g. Signature move: "Stars that came out"

What it is: the last seven days drawn as a small constellation. Each check-in is a star. The better the day, the higher, larger, brighter and more finely spiked its star. Fine lines join the stars in date order. Every star has its weekday and its mood word under it, so no shape or colour stands alone. A plain legend line reads "Each star is a check-in. Brighter means a better day." The picker in the check-in uses the same five stars, so the legend is learned before it is needed.

Exact mapping (one check-in per day, the best of that day):

- x: the day, seven equal columns, oldest left, today right.
- y: `0.16 + (5 - score) / 4 * 0.68` of the plot height, Great at the top. Plot height 96 px.
- Mood score to star (drawn in a 40-unit box, centre 0): Great 5: core radius 6, halo 15, four spikes of length 19. Good 4: core 5, halo 12, four spikes of 13. Okay 3: core 4.4, halo 9, no spikes. Low 2: core 3.6, halo 7. Rough 1: core 3, halo 6. Colour from the ladder above.
- Line: 1.25 px, `--dusk-dim` at 70 %, centre to centre, only between days that have a check-in. A missed day leaves an empty slot with a label "No check-in" and the line passes over it without a break or a mark. Nothing negative is drawn.
- Today with no check-in yet: a dashed ring (radius 9, `--dusk-text`) at mid height with the label "Not yet"; no line joins it.
- A day with two check-ins shows the better one.

With 7 days (Home, 380 px wide): all seven stars with spikes, halos and both label lines. The sample week reads: Sat Good, Sun Great, Mon Good, Tue Okay, Wed Good, Thu Great, today not yet; an eye sees two high bright stars (Sunday, Thursday) and one lower one (Tuesday).

With 30 days (Insights, scrolls sideways, 22 px per day, 660 px wide): spikes and halos shrink to 55 %, labels drop to a weekly tick ("Nov 16", "Nov 23", "Nov 30", "Dec 7"), the line stays. The rough patch of Nov 19 to Nov 28 shows as a run of small violet and periwinkle stars in the lower third, with Nov 21, 22 and 27 lowest; Nov 30 begins a climb that ends in a high run of apricot and straw stars with Dec 6 and Dec 10 brightest. Touch or focus on any star opens a bottom sheet with the date, the mood word and the note.

Text alternative (screen reader): the list is a real `<ol>` named "Last 7 days of check-ins" whose items read "Saturday, Good", "Sunday, Great", ... "Friday, not yet today". The fact "8 days in a row" is plain text beside the heading. The 30-day version reads one summary sentence ("30 days: lower from November 19 to 28, Rough on 21, 22 and 27, then Good or better from December 1; Great on December 6 and 10") followed by the same list.

Flutter: a `CustomPainter` inside a `LayoutBuilder`. Positions come from the formulas above. The star is a `RadialGradient` shader circle for the halo, a filled circle for the core and `canvas.drawLine` for spikes. The line is a `Path`, animated through `PathMetric.extractPath`. The weekday and mood labels are real `Text` widgets in a `Row` of seven `Expanded` columns, so text scaling and screen readers work. The painter is wrapped in `ExcludeSemantics`; each column is a `Semantics(label: 'Saturday, Good')`.

## h. Motion thesis

- Focal moment: the ignition. On Log mood, the chosen star lifts off its plate and travels in a short arc to today's dashed ring (420 ms, exponential ease-out), the ring closes into that star with a halo bloom (260 ms), the line draws from Thursday's star to it (300 ms), and the check-in field folds down to a one-line "Logged: Good" row (240 ms). It happens once per check-in and nothing else on the screen moves.
- Continuity: the nav indicator pill grows from its centre and tab content cross-fades (200 ms); Profile opens with a 220 ms shared-axis slide from the avatar; the folded check-in row can unfold again to add another check-in.
- Feedback: selecting a mood lights that star (scale 0.9 to 1, halo opacity up, 180 ms) and fixes the plate ring; buttons press to 0.98 with a tone shift (120 ms); list rows show a Material ripple.
- Budget: transform, opacity and stroke-dash offset only, no animated blur, no loops, no ambient twinkle. The ignition costs four short tweens, runs one to three times a day. With reduced motion all of it collapses to an instant state change: the star simply appears in place and the line is already drawn.

## i. Component vocabulary

- Top bar: transparent on the field, no elevation. Greeting (18 / 600) and date (14) at left; "Get help" as a quiet outlined text button with the `support` icon, 48 px tall, and a 48 px avatar button with the initial. Same two controls, same place, on every main screen. Other screens use the same bar on the ink ground.
- Bottom navigation: Material 3 `NavigationBar`, 80 px, sky-1, five destinations with icon and label always visible. Selected: a 64 by 32 pill in sky-3, label 700, icon in starlight. Unselected: dusk-dim.
- Primary button: `FilledButton`, 56 px, full pill, horizon amber, label 18 / 700 in on-horizon. One per screen. Secondary: `OutlinedButton`, 48 px, 1 px outline in dusk-text at 50 %. Tertiary: `TextButton`, 48 px, dusk-text.
- Chips: `FilterChip`, 48 px touch height, radius 12; selected adds a check icon, sky-3 fill and a 1.5 px starlight outline.
- List rows: `ListTile`, 72 px with subtitle or 56 px without, 40 px icon disc in sky-2, hairline dividers, no card behind them.
- Text field: outlined `TextField`, 56 px, fill night-plate, 1.5 px outline, label above the value inside the box, helper text below. Focus: 2 px focus ring outside the box.
- Raised surfaces: only things that float above content (bottom sheet, dialog, menu, snackbar): fill sky-2, elevation token 2 (a soft offset shadow, 0 6 16 at 45 % ink). Nothing on a screen is a raised card.
- Icons: Material Symbols Outlined, weight 400, grade 0, size 24. Flutter source: the `material_symbols_icons` package (`Symbols.home`, `Symbols.chat_bubble`, `Symbols.edit_note`, `Symbols.menu_book`, `Symbols.timeline`, `Symbols.support`, `Symbols.air`, `Symbols.chevron_right`); if the package is not added, the closest `Icons.*_outlined`. The comp draws stand-ins for the same glyphs as inline SVG on a 24 px grid at one stroke width of 1.75; the comp loads nothing from the network except the font.

## j. How the system carries

- **Chat.** Ink ground; the assistant's bubbles sit on sky-2 with a small unlit star mark, the user's bubbles are cobalt (dusk-mid) with starlight text, the header reads "Mind Atlas" and "Writing a reply". The composer sits on sky-1 and its send button is the one amber control.
- **Breathing exercise.** The whole screen becomes the blue-hour field. The breathing shape is the horizon glow made into a disc: it swells over 4 s on breathe in, stays on hold, shrinks on breathe out; the phase word at 36 px and the second count sit beside it. Eight small stars under it light one by one for rounds 1 to 8 (round 3 of 8 shows two lit and one lighting).
- **Journal.** Entries are rows on the ink ground, each with its mood star and mood word beside the date. Writing opens on the dusk field with tonight's prompt at 30 px and a text area on a night plate; Save entry is the amber button.
- **Insights.** The signature move at full width: the 30-day sky with sideways scroll, then the December and November summaries as plain sentences ("10 check-ins on 9 of 10 days, average 4.1 out of 5") over the five stars as a legend with counts.

## k. The honest risk

The sky read can sink to a generic dusk gradient with stars on it if the glow is turned up or the stars are decorated beyond what the data says. The cost of the honest mapping is that a Rough day is the smallest, dimmest mark on the screen; on a hard week the panel will look sparse, and some users may read the small star as being ignored. The words under every star, the 3:1 floor on the dimmest star and a kind legend line are the mitigation, not a cure. Fine spikes and halos also merge at 30 days, so there lightness and height must carry the meaning alone.
