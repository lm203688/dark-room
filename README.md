# Hidden Ones: The Dark Room

A story-rich 7×7 nonogram picture-mystery for iPhone and iPad, built with Godot 4.8 (GL Compatibility, iOS 16+).
Crosskeys Wharf, 5 November 1913. Glass-plate restorer Edith Marlow returns to the ruined Silverhouse darkroom and develops twenty-four smoked glass negatives to uncover what the Magdalen Ward fire of 1899 was meant to hide.

## The puzzle

- Each plate is a 7×7 grid of 49 cells. Row and column clues give the lengths of consecutive silver runs in that line, in order.
- Tap a cell to cycle **UNKNOWN → FILLED (exposed silver) → MARKED (copper cross) → UNKNOWN**.
- A row or column clue lights gold when its silver runs exactly match its clue. All 49 cells correct and all 14 lines gold develops the plate.
- Every plate is generated and verified to have **exactly one solution** by an independent line-domain constraint solver with exhaustive solution counting (capped at 2). `tools/gen_levels.py` (seed 20261223) repairs random seeds with ≤4 bit flips until unique; `tools/levels.json` stores the clue sets, solution, filled count (`par`) and repair log.
- No timer, no move limit, no fail state. HINT fills the next correct cell from the unique solution and is free and unlimited. UNDO and RESTART THIS PLATE are free.
- CLEAN DEVELOP = finish a plate with zero hints: score 100. Each hint lowers that plate's score by 8, floor 50.
- Six chapters × four plates = 24 plates; after each chapter a choice (**develop** / **dark**) shapes one of two endings: DEVELOP THE LAST PLATE (develop chosen 4+ times) or SMOTHER THE LAST PLATE (fewer than 4).

## Content

- Four characters with unlockable biographies: Edith Marlow, Gideon Sayre, Dr. Hester Munden, Aurelian Gorse.
- Six chapters: The Red Lamp, The Glass Ward, The Cinder Room, The Silver Bath, The Cellar, The Last Plate.
- 24 hand-titled plates, each with a spoken story line and an aftermath paragraph: The Wharf Bell → The Last Plate.
- Procedural visuals: iron-framed silver-gelatine plate with clue bands, gold line completion flashes, silver particles; safelight tray with 14 progress pips; six chapter stage scenes; four inked portrait busts; Crosskeys Wharf night backdrop; synthesized darkroom audio.
- Comfort settings: Reduce Motion, High Contrast, Large Text, Sound. English only, fully offline, no ads, no IAP, no tracking.

## Build and verify

```bash
python3 tools/gen_assets.py          # 1024 icon + synthesized WAVs
python3 tools/gen_levels.py          # deterministic 24 plates -> tools/levels.json + scripts/level_data.gd
godot --headless --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
xvfb-run -a -s "-screen 0 720x1280x24" godot --path . --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

Three deterministic screenshot tiers are produced: phone 720×1280 (`shots/`), tall iPhone 1320×2868 (`shots-tall/`), iPad 13" 2064×2752 (`shots-ipad/`), plus composed App Store frames (`store/`).

## Store facts

- Name: Hidden Ones: The Dark Room
- Bundle: `com.lixing.hiddenones.darkroom`
- SKU: `HIDDEN23DARKROOM`
- Price: $3.99 one-time purchase, 174 storefronts excluding mainland China
- Category: Games / Puzzle, English only, iOS 16+
- Privacy: no data collected
- Pages: https://lm203688.github.io/dark-room/ , `privacy.html` , `support.html`

## Layout

- `scripts/plate_state.gd` — pure rules (cell cycle, gold lines, completion, unique-solution hints, undo, reset, chapter choices, endings, save/load)
- `scripts/data.gd` — story, chapters, cast, endings, plate scripts and aftermath lines
- `scripts/level_data.gd` — 24 generated clue sets and solutions
- `scripts/board_view.gd`, `tray_view.gd`, `crest_view.gd`, `backdrop_view.gd`, `scene_view.gd` — procedural rendering
- `scripts/main.gd` — scene flow, overlays, input, audio
- `scripts/meta_state.gd` — settings, progress, characters, endings
- `tests/` — rules/uniqueness test and full Main-scene playthrough
- `tools/` — asset generation, deterministic unique nonogram generator, store screenshot composer