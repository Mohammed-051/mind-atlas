# Mind Atlas, Home: chart direction ("Night observing chart")

Family: the printed star chart. Surface: Home, Operate mode, 412 x 915 CSS px, dark.

## a. Scene and light decision

Nadia sits on a sofa at 9:41 pm with the room lamp off and the phone as the only light, tired, one thumb free, wanting to see how her week has gone before she says how tonight feels; that scene forces dark, with no pure-white surfaces and the brightest pixels reserved for the stars that mean a good day.

## b. Seven candidates (all inside the chart family, ordered by resonance)

1. **Modern sky-atlas magnitude legend** (Norton's, Sky Atlas 2000.0). Resonates because it already solves "brighter means more": one scale, dots graded by size. Looks like: dots of five graded diameters, labelled with plain numerals, on a near-black ground; the signature is the graded dot ladder with larger stars drawn with spikes.
2. **Observer's seeing scale** (Antoniadi I to V, the five-step rating observers log each night). Resonates because a person rates a night on five steps and logs it, which is a mood check-in in another language. Looks like: a handwritten log column of Roman numerals beside notes; signature is the five-step rating tied to a date.
3. **Bayer's Uranometria plates** (1603). Resonates because stars are ranked within a figure by brightness and joined into a pattern you can read at a glance. Looks like: engraved figures on cream paper, italic labels, thin figure lines; signature is the line that joins stars into a figure.
4. **Coordinate graticule and neatline** (RA/Dec ticks on a chart border). Resonates because it makes a drawing measurable: you can read a value off the edge. Looks like: hairline grid, fine ticks on the left and bottom edges, tiny numerals; signature is the tick-marked border.
5. **Planisphere face** (the rotating sky disc with a date ring). Resonates because it is a calendar you hold up to the sky. Looks like: a disc with a ring of dates and an hours scale, printed in two inks on dark blue card; signature is the date ring with tonight marked.
6. **Photographic survey plate** (Palomar and Harvard plates, the Bonner catalogue). Resonates because it shows what actually was there on a given night, unedited. Looks like: grey negative fields of dots in many sizes, a margin of plate number and date in small type; signature is the dated margin note.
7. **Hevelius, Firmamentum Sobiescianum** (1690). Resonates because the figure is drawn from the stars' real positions and the picture is the pattern. Looks like: engraved figures mirrored as seen from outside the sphere, constellation names in letterspaced capitals; signature is the letterspaced name across the figure.

## c. Colour strategy

**Committed.** Deep indigo carries about 70 percent of the surface (sky ground, plate, field fills, navigation). Starlight gold, periwinkle and violet appear only as the five mood marks; the primary action is one pale blue-white. Why: the owner pinned a deep indigo night sky, and the palette needs star colours that carry data without any neon on near-black.

## d. Contract blocks

**THESIS.** Home is an observing chart of the week: seven check-ins as stars on a labelled grid, joined into a figure, read before tonight's question. It refuses a mood picker first under a greeting card and streak badge.

**OWN-WORLD.** Indigo sky, a darker chart plate with hairline grid and tick-marked edges, five star marks (spiked cream, gold disc, periwinkle disc, violet dot, rose ring), serif headings over a grotesque, standard Material controls.

**STORY.** Nadia sees which days were better, sees the recent run, picks tonight's star, logs it.

**FIRST VIEWPORT.** Top bar; chart plate (about 255 px tall, "8 days in a row" top right); directly under it the question, five labelled tiles, note field, one "Log mood" button; three list rows; bottom navigation.

**FORM.** Top app bar, chart plate, form, list rows, bottom navigation; chart merges candidates 1, 3 and 4 (first on the list).

**FINISH.** unreviewed is unfinished; this build ends with the finish review and its verdict

## e. Type

| Role | Family | Size / line (px) | Weight | Why |
|---|---|---|---|---|
| Greeting and section headings | Source Serif 4 | 22/28, 18/24 | 600 | Atlas titling was serif; an opsz-aware serif keeps 18 px headings crisp on a dim screen. Not on the avoid list. |
| Body, list titles | Hanken Grotesk | 16/24 | 400, 500 | A neutral grotesque with open apertures, like atlas legend type, quiet for tired eyes. |
| Supporting text, field | Hanken Grotesk | 14/20 | 400 | Same family. |
| Button, tile word, nav | Hanken Grotesk | 14/20, 12/16 (nav) | 600, 500 | Labels stay in the UI voice. |
| Legend sentence | Hanken Grotesk | 13/18 | 400 | One extra step for a one-line legend. |
| Chart labels | Hanken Grotesk | 11 to 12 (chart units) | 500, 600 | Small precise labels; tabular numerals. |

Scale for a 412 px phone: 11, 12, 13, 14, 16, 18, 22. Both families exist on Google Fonts and load through `google_fonts` (`sourceSerif4`, `hankenGrotesk`). Not used: any face on the avoid list; no monospace.

## f. Palette and contrast

Ground gradient runs from zenith to horizon, top to bottom. Ratios are WCAG against the lighter end of the gradient where a gradient sits behind.

| Role | Hex |
|---|---|
| sky zenith | #0B0D2E |
| sky horizon | #131842 |
| chart plate | #080A24 |
| navigation bar | #10143B |
| raised (field, tile selected) | #171C4D |
| raised strong (disabled fill, nav indicator) | #222968 |
| text 1 | #EEF0FF |
| text 2 | #B9BFEA |
| text 3 | #9AA2D8 |
| stroke (control borders) | #6670BA |
| hairline (dividers) | #2A3175 |
| chart grid | #232A6B |
| chart line | #8791D6 |
| primary / on primary | #E1E6FF / #0B0D2E |
| focus ring | #C9D1FF |
| selection | #3A4398 with white text |
| mood 5 Great | #FFF3CF |
| mood 4 Good | #F2D27F |
| mood 3 Okay | #A3B3FA |
| mood 2 Low | #8B74DC |
| mood 1 Rough | #C0517F |

Pairs in use:

| Pair | Ratio |
|---|---|
| text 1 on horizon | 14.99 |
| text 2 on horizon | 9.46 |
| text 3 on horizon | 6.90 |
| text 1 on plate | 17.18 |
| text 3 on plate | 7.91 |
| text 2 on raised | 8.94 |
| text 3 on raised | 6.52 |
| text 1 on raised strong | 11.70 |
| text 2 on raised strong (disabled button) | 7.38 |
| on primary on primary | 15.27 |
| white on selection | 8.62 |
| text 2 on nav | 9.87 |
| stroke on horizon | 3.71 (3:1 UI boundary) |
| stroke on plate | 4.25 |
| focus ring on horizon | 11.36 |
| chart line on plate | 6.53 |
| mood 5 on plate | 17.58 |
| mood 4 on plate | 13.25 |
| mood 3 on plate | 9.62 |
| mood 2 on plate | 5.22 |
| mood 1 on plate | 4.38 |
| mood 2 on raised | 4.30 |
| mood 1 on raised | 3.61 |

The five mood marks fall in lightness order (near-white cream, gold, periwinkle, violet, rose), so the ranking survives greyscale. The chart grid at 1.5:1 is decoration; every value is also stated in words.

## g. Signature move: the week constellation

**What.** The last seven days drawn as a constellation chart: one star per day, joined by a fine line into a figure.

**Mapping.** x = day (oldest left, today right, one column per day, tick marks on the baseline). y = mood on five labelled rows (Great top, Rough bottom). Each star is graded by shape, size and lightness: Great a spiked cream star, Good a gold disc, Okay a periwinkle disc, Low a small violet dot, Rough a small rose ring. The best check-in of the day is plotted. Each column carries the day and the mood word under the axis, so nothing relies on colour or shape alone. A day without a check-in has no star and no line to it; today shows a dashed marker and "Not yet". A short stub entering from the left edge shows that the run continues before the window. Choosing a tile in the check-in draws a preview star with a dashed ring in today's column.

**7 days.** All seven columns are labelled, stars carry a 26 px mark. **30 days.** Columns shrink to 10 px; stars become marks of 8 to 12 px; labels drop to week boundaries (every Monday) and mood words move off the columns to the row labels; the line remains; tapping a column opens its day. Missed days are gaps in the line, never zeroes.

**Text alternative.** `Semantics` label on the whole chart: "Mood check-ins, last seven days. Saturday December 5: Good. Sunday December 6: Great. Monday December 7: Good. Tuesday December 8: Okay. Wednesday December 9: Good. Thursday December 10: Great. Friday December 11: not yet. 8 days in a row." Each day is also a focusable child `Semantics` node when the 30-day view is used.

**Flutter.** One `CustomPainter` inside `RepaintBoundary`, driven by `List<DayMood>`: grid and ticks with `Canvas.drawLine`, row and day labels with `TextPainter`, constellation with a `Path` stroked at 1 px, star marks drawn as a four-point `Path` plus `drawCircle`. Wrapped in `Semantics` with the label above. Preview star: an `AnimatedBuilder` over one `AnimationController`.

## h. Motion thesis

- **Focal moment.** Logging a mood: the new star appears in today's column at its row, grows from a point (700 ms, exponential ease-out) while the constellation line draws from yesterday's star to it. The chart changes by the user's own action and the figure grows by one point. Nothing else on the screen is choreographed.
- **Continuity.** Choosing a tile moves the preview star between rows (200 ms) so the user sees where tonight's star will land. Bottom navigation switches with a 200 ms fade of the indicator; no slide.
- **Feedback.** Tiles, buttons and rows get a 100 to 150 ms pressed tone change; the Log mood button turns from tonal to filled when a mood is chosen.
- **Budget.** One transform-and-stroke animation per check-in, no loops, no twinkle, no blur, no animated gradients; all of it collapses to an instant state under reduced motion.

## i. Component vocabulary

- **Top bar.** Standard small top app bar, transparent over the sky: title and date left, a labelled outlined "Get help" button with icon, then a 48 px avatar button for Profile. Same Get help control in the same place on every main screen.
- **Bottom navigation.** Material 3 `NavigationBar`, 80 px plus a 16 px empty inset: five destinations with icon and label, a filled indicator pill and a filled icon for the current one.
- **Primary and secondary buttons.** Primary: full-width `FilledButton`, pale blue-white fill, dark label, disabled until a mood is chosen (tonal fill). Secondary: `OutlinedButton` with the stroke colour. One primary per screen.
- **Chips.** `ChoiceChip`-style for filters elsewhere (Library); on Home the five mood options are a radio group of equal tiles (star mark plus word).
- **List rows.** `ListTile`: leading icon, title, supporting line, trailing chevron, hairline dividers, no card.
- **Text field.** Filled `TextField` (raised fill, bottom rule, floating label "Note (optional)").
- **Raised surfaces.** Only bottom sheets, menus and dialogs, with a 0 -4 px 16 px shadow; the chart plate is a flat darker surface with a hairline, not a raised card.
- **Icons.** Material Symbols Outlined at weight 400, one family, fill on for the current navigation item only. Flutter source: built-in `Icons.*` (outlined variants: `home`, `chat_bubble`, `edit_note`, `menu_book`, `insights`, `support`, `person`, `air`, `chevron_right`) or `material_symbols_icons`. Star marks are data marks, not icons, and are painted.

## j. How the system carries

- **Chat.** Same sky ground and serif title "Mind Atlas"; user messages on the raised fill, replies on the plate with text 1. A thin constellation line joins the day's messages in the margin only if it earns its place; otherwise none.
- **Breathing exercise.** The mood star becomes the pacing mark: a single disc that grows over the 4-second in-phase and shrinks on the out-phase on a ring graticule with four ticks for the box sides; words "Breathe in", "Hold" carry the phase.
- **Journal.** Entries as list rows with date, a small mood mark and the first line in text 1; the prompt in serif on the plate; the compose field is the same filled text field.
- **Insights.** Month constellation grid (the 30-day form) plus a per-day list; mood proportions as a stacked bar with direct labels, never a pie; same five marks and rows throughout.

## k. Honest risk

Fine linework and 11 to 12 px chart labels are the least forgiving thing on a small dim screen for a tired reader, and the chart is a plain plot dressed in atlas conventions: if the user reads it as a generic line chart the world is only a palette. The risk is bounded by redundant word labels under every day, by the five legible rows, and by keeping all chart conventions inside the plate rather than around standard controls.
