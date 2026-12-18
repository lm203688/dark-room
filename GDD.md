# Hidden Ones: The Dark Room — Game Design Document

## 1. High concept

A premium, offline, story-rich 7×7 nonogram picture-mystery for iPhone and iPad. The player restores smoked silver-gelatine glass negatives in a red-lit darkroom at Crosskeys Wharf, reading row and column clues to raise each hidden picture out of the silver bath. Across six chapters and twenty-four plates the pictures assemble into the true story of the Magdalen Ward fire of 5 November 1899 — and every fourth plate forces a choice to develop the evidence into the open or keep it dark.

The design deliberately fuses three proven engagement engines: the crystal-clear deduction loop of the nonogram (one of the most durable and broadly played picture-logic genres worldwide), the "just one more picture" reveal pull of the hidden-object / restoration genre, and the character-driven episodic mystery of premium narrative puzzle games. Progress is never gated by time, luck, payment or reflexes — only by insight, and every insight is rewarded within the same second.

## 2. Core loop and applied psychology

1. **Read** — scan the row/column clue bands. The 7×7 board is small enough to hold in working memory, so a first forced cell is almost always visible within seconds.
2. **Act** — tap a cell: once for silver, again for a cross. Every tap is animated with a ripple, silver sparks or copper cross-stroke and an immediate state change.
3. **Reward** — when a clue's runs become exact the whole row or column pulses gold with a rising chime. This is an immediate, contingent, competence-affirming reward for a single correct deduction.
4. **Near-completion pull** — the HUD counts SILVER n/par and LINES n/14; the goal strip shows a miniature 7×7 map filling with ivory; the tray shows fourteen pips lighting. Several simultaneous progress indicators create a strong goal-gradient effect.
5. **Reveal payoff** — completion triggers a plate-wide silver flash, particle burst, chime, the named plate title, the score and a story paragraph. The payoff is always narrative as well as mechanical: the player never solves for a number alone, but to find out what the picture shows and what it means.
6. **Decision and meaning** — after every four plates the chapter closes with a binary moral choice written from the cast's viewpoints. Six choices accumulate toward one of two endings, and the ending screen explicitly names the other reading as still waiting.

### Psychological levers used (and why)

- **Competence / mastery (Self-Determination Theory):** fixed, transparent rules; every clue is solvable by pure logic; gold-line feedback proves each partial deduction. The 7×7 grid is calibrated so that no plate requires guessing and every plate yields several "aha" moments.
- **Autonomy:** no timer, no move limit, no lives, no fail state. HINT, UNDO and RESTART are free and always available. Players choose whether to keep a CLEAN DEVELOP (no hints) or take a hint and accept the lower plate score; the choice is theirs, not a punishment.
- **Relatedness:** four fully written witnesses with unlockable biographies, alternating speaker portraits that brighten when they speak, and a live dialogue strip that gives each plate a human voice. The player is not a silent solver but Edith, being addressed by name.
- **Closure and Zeigarnik effect:** an unfinished plate is an open cognitive loop; the tray's unlit pips, the clue bands not yet gold and the tally of undeveloped plates all keep that loop visible. Chapter closings ("CHAPTER I CLOSES") deliberately leave the next room's question open, pulling the player into the next chapter.
- **Variable narrative reward:** every plate reveals a different picture and a different consequence; the 24 pictures range from symbolic objects (bell, key, locket) to human figures (raised hand, sister, boatman), so the next reveal is always unknown but always concrete.
- **Goal-gradient / endowed progress:** progress is visible in five places at once (band pips, mini map, tray pips, LINES n/14, chapter/plate counter), accelerating effort as the end of each plate and chapter approaches.
- **Loss aversion neutralised, not exploited:** undo is free, no mark is destructive, and hints never block completion. This removes churn from frustration while keeping stakes high in the story.
- **Narrative transportation:** a single continuous night (4:10 → 5:58 a.m.) gives the campaign a real-time clock, a spatial unity (darkroom → ward → cinder room → archive → cellar → Loading Arm), and a mystery structured as question → partial answer → deeper question.
- **Peak-end rule:** each chapter ends on its strongest beat (a human line from Gideon, Hester or Gorse), and the campaign ends on a full-paragraph resolution plus a deliberate "other ending" invitation, making the memory of the session disproportionately positive and prompting a second run.
- **Fresh start effect:** the title screen offers BEGIN AGAIN after an ending and marks both readings; discovering the second ending resets the 24-plate arc with different choices, extending retention at near-zero extra content cost.

## 3. Rule specification

- Board: 7×7, 49 cells; each cell is `UNKNOWN(0)`, `FILLED(1)` (exposed silver) or `MARKED(2)` (cross).
- Tap cycle: `UNKNOWN → FILLED → MARKED → UNKNOWN`; each tap appends `{cell, prev, next}` to history and increments `moves`.
- Gold lines: for every row/column, compute the sequence of lengths of consecutive `FILLED` runs; the line is satisfied iff that sequence equals its clue (empty sequence for an empty clue). `lines_done` counts satisfied rows + columns.
- Completion: `matches_solution()` (every cell's FILLED flag equals the unique solution bit) AND `lines_done == 14`. Then `level_complete = true`, `clean_develop = (level_hints == 0)`, `score = 100` if clean else `max(50, 100 - 8 * level_hints)`.
- Hint: `find_hint()` returns the lowest flat index whose cell differs from the required state (`FILLED` for solution 1, `MARKED` for solution 0); `apply_hint()` sets it correctly, records history, increments `moves`, `hints_used` and `level_hints`. Because the solution is unique, hints can never contradict a correct logical step.
- Undo: `rewind()` pops history and restores the previous state; prohibited while a plate is complete or the story is finished.
- Reset: `reset_scene()` reloads the current plate only (cells, history, moves, hint counters), keeping chapter/plate position and earlier choices.
- Progression: 4 plates per chapter. After the fourth, `advance_level()` sets `chapter_complete`; `choose("develop" | "dark")` is accepted once per chapter; `advance_after_choice()` moves to the next chapter or sets `ending = "develop"` iff `develop_count() >= 4`, else `"dark"`.
- Generator (`tools/gen_levels.py`, seed 20261223): for each of 24 tuned seeds, sample a 7×7 binary grid with the target silver density (par 14–37), compute row/column clues, enumerate all line patterns from the clues, and count complete solutions with line-domain propagation plus depth-first search (stop at 2). If more than one solution exists, flip single bits within the plate's 4-flip repair budget until the clue set has exactly one solution. Outputs `tools/levels.json` and `scripts/level_data.gd`. Verified independently inside `tests/test_rules.gd` with a separate domain-propagation counter, plus row/column clue recomputation from the stored solution.

## 4. Structure and narrative

- **Time and place:** Crosskeys Wharf, 5 November 1913, 4:10–5:58 a.m.; the Silverhouse darkroom, Magdalen Ward and the river.
- **True history:** the 1899 fire was no accident. Aurelian Gorse sold twenty-nine living infants from the Magdalen Ward under the name "stillborn" and forged private indentures. Photographer Thomas Marlow made twenty-four glass negatives; Gorse chained the nursery and tipped the lamp to destroy the evidence. Ward porter Gideon Sayre broke the chain with a coal hammer, carried one surviving infant — Edith's sister Nell — out through the ash chute and hid her in the plate vault under the darkroom for fourteen years. Dr. Hester Munden signed the false Stillborn Register under economic duress and has kept the true names in her own book ever since.
- **Chapters:** I The Red Lamp · II The Glass Ward · III The Cinder Room · IV The Silver Bath · V The Cellar · VI The Last Plate. Each has a four-line intro, four plates, a binary choice (UNHOOD/KEEP THE RED LAMP; RING/LEAVE THE WARD BELL; STRIKE A MATCH/KEEP THE EVIDENCE COLD; CUT THE WINCH CABLE/LEAVE THE WINCH READY; OPEN/KEEP THE CELLAR DOOR SHUT; DEVELOP/SMOTHER THE LAST PLATE) and two outro variants.
- **Plates:** 1 The Wharf Bell · 2 The Red Lamp · 3 The Brass Key · 4 The Locked Door · 5 The Ward Window · 6 The Chained Seal · 7 The Narrow Stair · 8 The Empty Crib · 9 The Tipped Lamp · 10 The Smoke Coil · 11 The Raised Hand · 12 The Fire Bucket · 13 The Bank Draft · 14 The Steamer Ticket · 15 The False Register · 16 The Two Locks · 17 The Hidden Room · 18 The Locket · 19 The Sister · 20 The Boatman · 21 The Bell at Dawn · 22 The Open Gate · 23 The Handcart · 24 The Last Plate.
- **Endings:** DEVELOP THE LAST PLATE — "The light remembers what the fire took." (4+ develops: Nell steps into the red light, the wharf witnesses the plates, the Silverhouse is spared). SMOTHER THE LAST PLATE — "Some negatives wait for a slower light." (fewer than 4: the plates go north, Nell stays hidden, the wharf believes its own blank walls).

## 5. Presentation

- **Plate board:** cast-iron frame, brass inner lip, four corner screws, smoked glass cells; ivory silver blocks with a cool inner heart and warm rim, copper-vermilion crosses, faint etched crosses on ruled-out cells; clue bands on the left and top that light gold and pulse on completion; row/column gold flashes; full-plate completion flash; silver sparks and rising dust; hint ring with target-state glyph.
- **Tray:** dark developing bath with slow ripples, red safelight glass, 14 pips for rows and columns, rule caption.
- **Crest:** brass plate ring with ten rivets and clock ticks, 7×7 glowing bell in silver, red safelight sweep, rising silver bubbles, enamel tray lip.
- **Backdrop:** procedural Crosskeys Wharf night — river sky, moon, opposite bank, bridge with paper lanterns, five-storey Silverhouse brick block with one red window, loading arm and winch, demolition notice, cobbles, moored barge, silver dust.
- **Scenes:** six chapter stages (red-lit darkroom with shelves and hanging plates; ruined ward with round cross window and empty crib; burnt nursery rafters with embers and smoke; archive with ledgers and silver bath trays; brick plate vault with iron door and warm leak; dawn Loading Arm with a line of glowing plates and lantern crowd) and four inked paper-cut portraits (Edith, Gideon, Hester, Aurelian) with per-character accessories and active-speaker spotlight.
- **Audio:** seamless darkroom drone, glassy expose tick, copper cross scratch, water-plip clear, rising line-complete arpeggio, two-note hint, descending undo, warm develop chord, low iron-thud dark sting, full bell-like plate chime.

## 6. Technical

- Godot 4.8, GL Compatibility, 360×640 base canvas (expand), portrait; iOS 16+, bundle `com.lixing.hiddenones.darkroom`, Xcode 27 archive workflow.
- Pure logic in `scripts/plate_state.gd`; deterministic rendering in `_draw()` views; no external image assets except the font and generated icon.
- Save file `user://dark_room_save.json` (JSON, local only); corrupt payloads degrade to a fresh state without crashing.
- Tests: `tests/test_rules.gd` covers data, independent uniqueness proof of all 24 plates, clue consistency, three-state taps, line completion, undo, reset, hints and scoring, both endings, save/load corruption, meta persistence. `tests/test_playthrough.gd` drives the real Main scene through title, overlays, settings propagation, hint/undo/restart, stuck recovery, menu, resume-from-choice, chapter restart, two full 24-plate campaigns and both endings.
- Screenshots: 720×1280, 1320×2868, 2064×2752; composed iPhone 6.7"/iPad 13" store frames.

## 7. Commercial

One-time $3.99, no ads/IAP/subscriptions, English only, offline, 174 App Store storefronts excluding mainland China. Privacy: no data collected. Rated 12+ (infant-trafficking and fire themes told without graphic content; no violence, no profanity, no gambling, no user-generated content, unrestricted web access).