# Mind Atlas, Home: almanac direction ("The Observing Log")

Mode: Operate. Surface: Home, 412 by 915 CSS px (holds at 360 by 800). Pinned world: night atlas, deep indigo sky, soft starlight, constellation motifs, dark-first. Material family: the observer's and navigator's paperwork.

## a. Scene and light decision

Nadia, on a sofa at 9:41 pm in a dim room, one thumb free, tired, deciding whether to say how the day went. Dark is forced: a bright screen would glare and wake her, so the ground is deep indigo and every light value is kept soft.

## b. Seven candidates (almanac family, ordered by resonance)

1. **Amateur observer's logbook.** A paper log a person fills in each clear night: date, time, conditions on a five-step scale, a remarks line. It resonates because it is a private nightly ritual with no score, and it carries the mechanism as one dated line per night. Look: dark page, ink-pale type, ruled columns of tabular figures, red-lamp warmth. Signature: the dated remark line.
2. **Star atlas magnitude key.** Printed sky charts show brighter stars as larger dots and join them with constellation lines. It carries "constellation motifs that map your moods" literally. Look: black or deep blue ground, white dots in graded sizes, thin connecting lines. Signature: dot size equals brightness.
3. **Tide table.** A month of times and heights, day letter at the left, a small curve beside it. Rise and fall suit better and worse days. Look: blue and white, compact tabular sans, bold highs. Signature: heights in aligned figures against a time axis.
4. **Nautical Almanac daily page.** Hourly figures in blocks, rows grouped in threes with a gap. The same page each day, a place to find where you stand. Look: lining tabular serif figures, tinted bands, hairline rules. Signature: grouped rows.
5. **Moon phase table.** Twenty-nine discs showing how much of the moon is lit. Brightness stands for state. Look: black ground, silver discs, small serif day numbers. Signature: the lit fraction.
6. **Planisphere star-finder.** Two card discs turned until date meets time and a window shows tonight's sky. Look: navy card, printed degree ring, a cut-out window. Signature: the rotating window.
7. **Beaufort scale pocket card.** A sailor rates conditions by eye in plain words, one step at a time. It resonates as a plain-word scale. Look: laminated card, navy and white, one red band. Signature: numbered steps beside plain descriptions.

**Direction built:** candidate 1, the logbook, as the page organisation. Borrowed disciplines, named for their source: from candidate 2, size and brightness encode the value (structural honesty, not clothing); from candidate 3, figures aligned on a shared axis at the bottom of the plot.

## c. Colour strategy

Committed. Deep indigo owns the whole page; the plate that holds the chart is a darker inset of the same hue. One pale lilac fills the single primary action. The five mood colours (a pale-gold to violet ramp) exist only on stars, so colour never decorates and never appears without a star, a word and a position beside it. Warmth comes from a faint apricot horizon glow at the foot of the ground and from the gold and coral stars.

## d. Contract blocks

**THESIS:** Home is tonight's entry in an observing log, and every star on the screen is a real check-in. It refuses the category default of a mood-emoji card above a line chart.

**OWN-WORLD:** Indigo ground in three steps, darker chart plate, pale lilac action, five stars of falling brightness, Literata for the voice, Source Sans 3 for controls, tabular figures, dotted altitude lines, no decorative stars and no cards.

**STORY:** Nadia sees tonight's question, logs a mood and a note with one thumb, sees the last week as a constellation where higher and brighter was better, reads "8 days in a row" as a fact, and picks a small next step.

**FIRST VIEWPORT:** Top bar with greeting, date, labelled Get help and avatar. Under it the question with the time, five labelled star tiles, a note field, a full-width Log mood button. Then the week plate (stars, line, words, weekday and date columns) with the legend line. Then three list rows. Bottom navigation, five labelled destinations.

**FORM:** Candidate 1, the observer's logbook, first on the list, with the star-key and tide-axis disciplines borrowed.

**FINISH:** unreviewed is unfinished; this build ends with the finish review and its verdict.

## e. Type

| Role | Family | Size / line | Weight |
|---|---|---|---|
| Greeting | Literata | 20 / 26 | 600 |
| Section heading, avatar initial | Literata | 18 / 24 | 600 |
| Date numerals in the week strip | Literata, tabular lining figures | 15 / 20 | 600 |
| Body, button label, field | Source Sans 3 | 15 / 22 | 400 to 700 |
| Label, row detail, legend, nav helper | Source Sans 3 | 14 / 20 | 400 to 600 |
| Strip words, weekdays, nav labels | Source Sans 3 | 12 / 16 | 500 to 700 |

Scale: 12, 14, 15, 18, 20. Why Literata: a serif drawn for reading on screens at small sizes, with an optical-size axis and tabular lining figures that look like printed almanac columns, and it is not on the overused list. Why Source Sans 3: a humanist workhorse with tabular figures, quiet beside the serif and readable at 12 px on dark. Both load through `google_fonts` in Flutter (`GoogleFonts.literata`, `GoogleFonts.sourceSans3`) with `FontFeature.tabularFigures()`.

## f. Palette and contrast

| Role | Hex |
|---|---|
| sky-top / sky-mid / sky-base (ground gradient) | #20246B / #151848 / #0F1137 |
| plate (chart inset) | #0A0C28 |
| nav | #141850 |
| surface / surface-high / surface-hover | #1F2568 / #252B75 / #2D3485 |
| outline / outline-soft | #7A82D2 / #363C8E |
| ink / ink-2 / ink-3 | #F1EEFA / #C4C7EE / #A5A9DC |
| primary / on-primary | #CFCBFA / #12143F |
| horizon glow | #F8A98729 |
| mood Great / Good / Okay / Low / Rough | #FFF4C2 / #FFCF7A / #F8A987 / #D67FB2 / #7F72E0 |

Mood lightness (CIE L*): Great 96, Good 86, Okay 76, Low 64, Rough 54, so the ramp differs in lightness by about 10 per step, not only in hue.

Contrast ratios (WCAG 2, computed):

| Pair | Ratio |
|---|---|
| ink on sky-top / sky-base | 12.02 / 15.88 |
| ink-2 on sky-top / sky-base | 8.36 / 11.03 |
| ink-3 on sky-top / sky-base | 6.10 / 8.05 |
| ink / ink-2 / ink-3 on plate | 16.74 / 11.63 / 8.49 |
| ink on surface (earlier #1B2060 value) | 12.90 |
| ink-3 on surface (earlier #1B2060 value) | 6.55 |
| ink / ink-2 on surface-high | 10.92 / 7.59 |
| ink / ink-2 / ink-3 on nav | 14.38 / 9.99 / 7.29 |
| on-primary on primary | 11.34 |
| outline on sky-base / surface-high | 5.15 / 3.54 |
| Great / Good / Okay / Low / Rough on plate | 17.31 / 13.19 / 10.05 / 6.88 / 4.91 |
| Rough on surface-high (selected tile) | 3.20 |
| Rough on sky-top | 3.53 |

Surface was lightened after those measurements from #1B2060 to #1F2568; ink on it only rises in contrast at the stated pairs, which stay above 12 and 6.5. The shot tool audit reports 0 contrast failures across 69 text nodes at 412 px.

## g. Signature move: the Observing Strip

**What it is.** The last seven nights drawn as an observer's star chart. One star per day, joined in date order by a thin constellation line.

**Mapping from data to marks.**
- x: one column per day, oldest at left, today at right. Text columns (word, weekday, date) share the same seven equal columns, so figures align on one axis.
- y: five fixed altitude lines, Great top, Rough bottom. A day's star sits on the line of its best check-in.
- Size: star core radius = 1.6 + 0.9 × score; spike half-length = 4 + 2.2 × (score − 1); halo radius = 3.4 × core. Great is the largest, Rough the smallest.
- Colour: the five-step ramp above, redundant with position, size and the printed word.
- Line: joins consecutive checked-in days. It breaks at a day with no check-in.
- Today without a check-in: no star, a dashed empty slot and the word "Not yet".
- Two check-ins in a day: the best one is drawn, as the product charts do.

**7 days (built).** 412 px: column 52 px wide, words at 12 px, stars 24 to 42 px across with spikes. The legend line reads "Each star is a check-in. Higher and brighter means a better day."

**30 days (Insights).** Columns narrow to about 12 px. Halos and spikes shrink to scale (core 1.2 to 3 px), the word row is replaced by date ticks at Nov 12, Nov 19, Nov 26, Dec 3, Dec 10, and the line breaks at Nov 29 and Dec 2. The rough patch of Nov 19 to Nov 28 reads as a dip of small, low stars; the recovery after Nov 30 reads as a rise. Tapping or focusing a star opens a one-line popover, for example "Sat Nov 21, Rough. Barely slept. Everything felt heavy.", so the word and the note are never lost at small size.

**Text alternative.** The drawing is hidden from assistive tech. The list carries one item per day with full date and word ("Saturday, December 5: Good", last item "Friday, December 11: not yet today"), the heading names the range, and "8 days in a row" is plain text. In Flutter: `Semantics(label: 'Last seven days. Saturday, December 5: Good. ... Friday, December 11: not yet today. 8 days in a row.', child: ExcludeSemantics(child: ...))`.

**Flutter build.** A `CustomPaint` with one `CustomPainter` (`ObservingStripPainter`) over a `Row` of seven `Expanded` text columns of the same width, so alignment is structural. Dotted lines are `drawLine` with a dash `PathEffect` replacement (short segments); the constellation line is a `Path` of `moveTo` and `lineTo` with `moveTo` at gaps; stars are `drawPath` (sparkle from four `quadraticBezierTo` curves), `drawCircle` for the core, and `drawCircle` with a `RadialGradient` shader for the halo. No blur filter is used.

## h. Motion thesis

- **Focal moment:** logging tonight's mood. The constellation line draws from last night's star to tonight's slot (360 ms, exponential ease-out), then the star ignites from a point to its size (620 ms, starting 220 ms in), the empty slot fades, "Not yet" becomes the mood word, and "8 days in a row" becomes "9 days in a row". This is the product's own mechanism, a day joining the map.
- **Continuity:** the navigation indicator pill eases to its new tab (220 ms); screens change with a short fade-through and an 8 px rise (220 ms); from the strip, Insights opens with the same stars at the 30-day scale.
- **Feedback:** tile selection changes border, fill and glyph scale in 160 ms; every control has a 100 ms press scale of 0.97 to 0.985 and a state-layer change.
- **Budget:** the ignite sequence runs once a day. Everything else is 100 to 220 ms and transform, opacity or colour only. Nothing loops on Home, and nothing blurs or animates a gradient. Reduced motion shows the final state with no animation.

## i. Component vocabulary

- **Top bar:** transparent over the sky, greeting in Literata, date below, a tonal pill "Get help" with a lifebuoy icon, a 48 px avatar with the initial. Flutter: `AppBar`, `TextButton.icon`, `IconButton`.
- **Bottom navigation:** Material 3 `NavigationBar`, 80 px plus a 16 px empty inset, always-visible labels, a 64 by 32 indicator, a filled icon and bold label for the current tab.
- **Primary button:** pale lilac `FilledButton`, stadium shape, 48 px high, one per screen. **Secondary button:** tonal `FilledButton.tonal` on surface, same shape; text button for quiet actions.
- **Chips:** `ChoiceChip`-like mood tiles, 66 px tall, star glyph over the word, selected state is a 2 px border in the mood colour, a higher surface and bold text.
- **List rows:** `ListTile`, 52 px or more, leading icon, title, detail line, optional right-aligned figure, trailing chevron, a 1 px divider; no card.
- **Text field:** Material filled `TextField` with a floating label, 2 px bottom indicator, caret in lilac.
- **Raised surfaces:** none on Home. Elevation (`0 4px 16px` at 40% black) is allowed only for bottom sheets, menus, dialogs and snackbars. The chart plate is an inset tone with a 1 px outline, not a card.
- **Icons:** Material Symbols Rounded, 24 px, weight 400, fill 0 and fill 1 for the current tab. Flutter source: the `material_symbols_icons` package (`Symbols.home_rounded` and so on, with `fill: 1` for the active tab).

## j. How the system carries

- **Chat:** same indigo ground. Assistant messages sit on surface, user messages on surface-high, both flat with no glass; a date header in Literata and times in tabular figures read like log entries. Header "Mind Atlas" with the status line "Writing a reply".
- **Breathing exercise:** one star is the whole picture. It swells on "Breathe in", holds, shrinks on "Breathe out" and holds, using the same size scale (small to Great), with the phase word in Literata and the second count in tabular figures. It is the only looping motion, and under reduced motion it shows the word and the count with no scale.
- **Journal:** entries as a log, newest first, a left column of day and time in tabular figures, the mood word with its small star, the text in Literata 16 on 24 for reading. Tonight's prompt is the top entry, and the composer is a plain filled field.
- **Insights:** the 30-night Observing Strip full width, then a plain list of five rows (one per mood) each with its star, word and count, then average figures for December and November in aligned tabular columns.

## k. Honest risk

The star scale makes a Rough day the smallest and dimmest mark on the chart. For a person in a bad stretch the picture may seem to shrink her worst days, which are the heaviest ones. The guards are a minimum size, a contrast of at least 3:1 on every surface, and a printed word beside every star, but the risk is in the idea and stays. A second risk is density: the strip carries a word, a weekday and a date in 12 to 15 px type, and at 360 px the legend wraps to two lines and the page needs scrolling to reach the last list row. Two typefaces and a chart plate also add up to more setup than a single-family screen.
