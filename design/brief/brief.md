# Mind Atlas redesign: the brief for stage 1 (design direction and mockups)

This is the Manager's brief. It holds the owner's request, his confirmed answers, the decisions already made for the mockups, and one canonical set of sample data so every screen agrees. The detailed inventories sit beside it: `screens.md` (current screens and copy), `system.md` (current tokens and widgets), `data.md` (what the product really does, sample content), `lookup.md` (dataset recommendations). Where this file and an inventory disagree, this file wins.

## 1. The request

The owner's words: "I want this project to be complete. It's still on the base level. So focus on use design skills to create a nice looking UI UX." He also asked for "smooth motion graphics". Generated illustrations, the app icon and ambient video loops come in a later stage and are out of scope here.

## 2. Confirmed answers

- Scope of the whole project: redesign every existing screen, and add three features: guided exercises (breathing, 5-4-3-2-1 grounding, short meditations), a journal, and check-in streaks with gentle reminders.
- The look is pinned by the owner: "Night atlas: deep indigo night sky, soft starlight gradients, constellation motifs that map your moods. Fits the 'Atlas' name. Dark-first."
- Platform: an Android phone app built in Flutter. He reviews on a Pixel 10 Pro XL emulator.
- Visible name: Mind Atlas. The code still says MindMentor; ignore that name.

## 3. What stage 1 delivers

A design system and HTML mockups of five key screens: Home, Chat, one breathing exercise in progress, Journal, Insights. The owner approves the mockups before any Flutter code is written. The mockups are the visual contract for the Flutter build, so everything in them must be buildable in Flutter.

## 4. Product truth in short

- Audience and scene: adults managing everyday stress and low mood. Typical use is in the evening or at night, in bed or on a sofa, in a dim room, winding down or struggling. Some users arrive in real distress. The screen must not glare, must be calm, and must be usable with a tired mind and one thumb.
- It must never feel like a game (no points, no flames, no pressure) and never like a clinical or medical tool.
- Mood check-in: one tap on a five-step scale, optional short note. Several check-ins a day are allowed. Charts use the best check-in of each day.
- Chat: an AI companion that validates, reflects, asks one gentle question and suggests a small coping step. Replies arrive whole after a few seconds (no streaming). It never diagnoses. Certain crisis phrases lock the chat and open the emergency help screen.
- Emergency help must be one tap away from every main screen.
- Library today: three guided sessions and three articles (see `data.md` 5.3). Exercises and the journal do not exist yet.
- Guest mode exists: guests cannot chat or log moods.

## 5. Decisions made for the mockups (the owner will confirm or change these)

1. **Navigation.** A bottom navigation bar with five destinations, in this order: Home, Chat, Journal, Library, Insights. Each has an icon and a text label. Profile opens from an avatar button in the Home top bar. Support is no longer a tab: every main screen's top bar carries the same quiet, labelled "Get help" control in the same place, and it opens the emergency screen. (Today the tabs are Home, Chat, Library, Support, and Insights cannot be reached at all.)
2. **Mood labels.** One vocabulary everywhere, in plain words: Great (5), Good (4), Okay (3), Low (2), Rough (1). Every place a mood is shown gives the word, never colour or shape alone. (Today Home stores Radiant, Calm, Fluid, Restless, Stormy with no visible labels, and Insights says Great to Awful.)
3. **Chat header.** Title "Mind Atlas". No "Online" status. While a reply is being written, the status line says "Writing a reply".
4. **Copy.** Plain, calm, second person, short. Labels and buttons use everyday words: "Log mood", "Start breathing", "Write an entry". No metaphors, coined terms or poetry in controls, headings or labels. The night-sky world lives in the visuals. One plain legend line may explain the chart, for example "Each star is a check-in. Brighter means a better day." Buttons are a verb plus an object. No exclamation marks.
5. **Streaks.** A run of check-ins is stated as a fact, "8 days in a row", with no trophy, flame or loss language. A missed day shows nothing negative.
6. **System areas.** The app draws edge to edge. Leave a 28 px inset at the top and a 16 px inset at the bottom empty. Do not draw a fake status bar, clock or battery.

## 6. Canonical sample data (SYNTHETIC; use these exact values on every screen)

The user is **Nadia**. The moment is **Friday, December 11, 2026, 9:41 pm**. She has not checked in yet today.

Best check-in per day (label, score), with her notes where she wrote one:

| Date | Mood | Note |
|---|---|---|
| Thu Nov 12 | Good 4 | |
| Fri Nov 13 | Okay 3 | |
| Sat Nov 14 | Good 4 | Good walk after lunch. |
| Sun Nov 15 | Great 5 | |
| Mon Nov 16 | Good 4 | |
| Tue Nov 17 | Okay 3 | |
| Wed Nov 18 | Okay 3 | Long day, tired but okay. |
| Thu Nov 19 | Low 2 | |
| Fri Nov 20 | Low 2 | Deadline pressure, couldn't switch off. |
| Sat Nov 21 | Rough 1 | Barely slept. Everything felt heavy. |
| Sun Nov 22 | Rough 1 | |
| Mon Nov 23 | Low 2 | Talked to my sister. Helped a little. |
| Tue Nov 24 | Low 2 | |
| Wed Nov 25 | Okay 3 | |
| Thu Nov 26 | Okay 3 | (two check-ins: Low in the morning, Okay at night) |
| Fri Nov 27 | Rough 1 | Argument at work. Replaying it all night. |
| Sat Nov 28 | Low 2 | |
| Sun Nov 29 | no check-in | |
| Mon Nov 30 | Okay 3 | Slept 7 hours for the first time in a week. |
| Tue Dec 1 | Good 4 | |
| Wed Dec 2 | no check-in | |
| Thu Dec 3 | Good 4 | Went outside before work. |
| Fri Dec 4 | Good 4 | |
| Sat Dec 5 | Good 4 | |
| Sun Dec 6 | Great 5 | Long phone call with a friend. |
| Mon Dec 7 | Good 4 | |
| Tue Dec 8 | Okay 3 | |
| Wed Dec 9 | Good 4 | |
| Thu Dec 10 | Great 5 | Finished the thing I'd been avoiding. (two check-ins: Great in the morning, Good at 9:30 pm) |
| Fri Dec 11 | not yet today | |

Numbers derived from this table (do not recompute differently):

- Current run: 8 days in a row (Dec 3 to Dec 10).
- The last seven days shown on Home: Sat Dec 5 Good, Sun Dec 6 Great, Mon Dec 7 Good, Tue Dec 8 Okay, Wed Dec 9 Good, Thu Dec 10 Great, Fri Dec 11 not yet.
- December so far: 10 check-ins on 9 of 10 days, average 4.1 out of 5.
- November 12 to 30: 19 check-ins on 18 of 19 days, average 2.6 out of 5.
- All 29 check-ins since Nov 12 by mood: Great 3, Good 10, Okay 7, Low 6, Rough 3.

Chat: use the six messages in `data.md` section 5.2 word for word, shown as today's conversation. A phone screen holds about four of them; the earlier ones are scrolled out of view.

Breathing exercise: Box breathing. Breathe in 4 seconds, hold 4, breathe out 4, hold 4. Eight rounds, about 2 minutes. The mockup shows round 3 of 8, the "Breathe in" phase, second 2 of 4. Controls: Pause, End session. Settings shown: Sound off, Vibration on.

Journal (SYNTHETIC entries, newest first), plus tonight's prompt "What took up the most space in your head today?":

- Thu Dec 10, 9:34 pm, Good: "Finished the thing I'd been avoiding. It took forty minutes once I started. I spent two weeks dreading forty minutes."
- Sun Dec 6, 10:12 pm, Great: "Long phone call with a friend. We talked about nothing important and I laughed properly for the first time in a while."
- Mon Nov 30, 8:15 am, Okay: "Slept 7 hours for the first time in a week. Nothing is fixed, but my head is quieter."
- Fri Nov 27, 11:48 pm, Rough: "Argument at work. I keep replaying what I should have said."

Library: reuse the real items in `data.md` 5.3.

## 7. Constraints for every mockup

- Viewport: 412 by 915 CSS px, device pixel ratio 2. The layout must also hold at 360 by 800. Every page needs `<meta name="viewport" content="width=device-width, initial-scale=1">`.
- This is an Operate surface (a tool people use to get something done). The visual world may lend four things only: type, palette, density, and one signature move. Layout, navigation and controls are standard Android patterns: a top app bar, a bottom navigation bar, buttons, chips, text fields, lists, sheets.
- Semantic HTML with real controls (`button`, `a`, `input`, `label`, `nav`). Touch targets at least 48 by 48 px. Text contrast at least 4.5:1 (3:1 for large text). Colour is never the only signal.
- All values come from CSS custom properties. No raw hex inside component rules.
- Fonts: families that exist on Google Fonts (the Flutter app loads them with the `google_fonts` package), loaded with a `<link>`. Avoid these overused defaults unless you can give a reason no other face could satisfy: Fraunces, Playfair Display, Cormorant, Lora, Crimson, Newsreader, Syne, Space Grotesk, Space Mono, IBM Plex, Inter as a display face, DM Sans, DM Serif, Outfit, Plus Jakarta Sans, Instrument Sans. The current app uses Inter and Plus Jakarta Sans; the redesign replaces that look.
- Icons: one family, one weight. Either Material Symbols (a variable icon font on Google Fonts; in Flutter it maps to the built-in `Icons` or the `material_symbols_icons` package) or your own inline SVG drawn on a 24 px grid with one stroke width. Name the Flutter source for the family you pick. No emoji anywhere.
- Motion: CSS only. Every animation has a `prefers-reduced-motion: reduce` path. Screenshots are taken with reduced motion on, so the still state must be complete and meaningful. Routine transitions 150 to 250 ms. No page-load choreography.
- No JavaScript libraries, no images loaded from the network. Charts and the star motif are drawn from the data as inline SVG or CSS.
- Flutter feasibility: every element must map to a standard widget, a `CustomPainter` or a simple animation. Avoid stacked `backdrop-filter`, `mix-blend-mode`, complex CSS masks and animated blur on large areas. Gradient text is banned. Glass and blur as decoration are out: the current app's "frosted glass" look is what this redesign leaves behind.
- Not allowed in the design: an eyebrow or kicker above a heading, same-size icon-heading-text card grids as the page structure, nested cards, progress rings or sparklines standing in for content, a neon accent with glowing edges on near-black, monospace as a costume.
- No invented statistics, reviews or claims. Sample data is the table above.

## 8. Known problems the redesign must not carry forward

Icon-only mood picker with no labels; emoji used as icons; two mood vocabularies; a light theme that paints dark colours; "Online" shown in error states; dead buttons in Library and Profile; hard-coded profile stats; text links around 15 px tall; almost no accessibility labels. Details in `screens.md` section 4.

## 9. Open questions already raised with the owner (do not solve them in the mockups)

- The emergency screen is US-only (988, 741741). Which countries must it serve?
- Which mood words should be stored in the database.
- Which icon package the Flutter app adds.
