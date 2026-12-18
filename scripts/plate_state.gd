extends RefCounted
## Pure, deterministic 7x7 nonogram rules for Hidden Ones: The Dark Room.
## Every plate is a 7x7 silver-gelatine grid with a unique solution for its
## row and column clues. A cell cycles UNKNOWN -> FILLED -> MARKED -> UNKNOWN.
## FILLED cells are exposed silver; MARKED cells are scratched crosses.
## A line lights gold when its pattern of FILLED runs exactly matches its clue.
## Every plate's clues are proven unique by tools/gen_levels.py; HINT reveals
## the next correct cell from the unique solution and is always safe.

const Data = preload("res://scripts/data.gd")

const GRID := 7
const CELLS := 49
const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const CHOICE_REQUIRED := 4
const UNKNOWN := 0
const FILLED := 1
const MARKED := 2

var cells: Array = []          # 49 ints: UNKNOWN / FILLED / MARKED
var solution: Array = []       # 49 ints: unique target (0/1)
var row_clues: Array = []
var col_clues: Array = []
var row_done: Array = []       # 7 bools
var col_done: Array = []       # 7 bools
var moves: int = 0
var par: int = 0
var filled_count: int = 0
var lines_done: int = 0
var hints_used: int = 0
var level_hints: int = 0
var score: int = 0
var clean_develop: bool = false
var chapter_complete: bool = false
var level_complete: bool = false
var chapter_index: int = 0
var level_index: int = 0
var choices: Array = []
var ending: String = ""
var history: Array = []
var stuck: bool = false


func _init() -> void:
	start_new_game()


func start_new_game() -> void:
	chapter_index = 0
	level_index = 0
	choices = []
	ending = ""
	hints_used = 0
	chapter_complete = false
	level_complete = false
	_load_level()


func start_chapter(ci: int) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = 0
	chapter_complete = false
	level_complete = false
	_load_level()


func start_level(ci: int, li: int) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(li, 0, LEVELS_PER_CHAPTER - 1)
	chapter_complete = false
	level_complete = false
	_load_level()


func _load_level() -> void:
	var lv: Dictionary = Data.level(chapter_index, level_index)
	par = int(lv["par"])
	row_clues = []
	for raw in lv["row_clues"]:
		var arr: Array = []
		for v in raw:
			arr.append(int(v))
		row_clues.append(arr)
	col_clues = []
	for raw in lv["col_clues"]:
		var arr2: Array = []
		for v in raw:
			arr2.append(int(v))
		col_clues.append(arr2)
	solution = []
	var sol := str(lv["solution"])
	for i in range(CELLS):
		solution.append(1 if sol.substr(i, 1) == "1" else 0)
	cells = []
	for i in range(CELLS):
		cells.append(UNKNOWN)
	history = []
	moves = 0
	hints_used = 0
	level_hints = 0
	score = 0
	clean_develop = false
	level_complete = false
	stuck = false
	_recompute()


func _clue_of(bits: Array) -> Array:
	var out: Array = []
	var run := 0
	for b in bits:
		if int(b) == 1:
			run += 1
		elif run > 0:
			out.append(run)
			run = 0
	if run > 0:
		out.append(run)
	return out


func _row_filled(r: int) -> Array:
	var out: Array = []
	for c in range(GRID):
		out.append(1 if int(cells[r * GRID + c]) == FILLED else 0)
	return out


func _col_filled(c: int) -> Array:
	var out: Array = []
	for r in range(GRID):
		out.append(1 if int(cells[r * GRID + c]) == FILLED else 0)
	return out


func _recompute() -> void:
	row_done = []
	col_done = []
	filled_count = 0
	for v in cells:
		if int(v) == FILLED:
			filled_count += 1
	for r in range(GRID):
		row_done.append(_clue_of(_row_filled(r)) == row_clues[r])
	for c in range(GRID):
		col_done.append(_clue_of(_col_filled(c)) == col_clues[c])
	lines_done = 0
	for r in range(GRID):
		if bool(row_done[r]):
			lines_done += 1
	for c in range(GRID):
		if bool(col_done[c]):
			lines_done += 1


func row_satisfied(r: int) -> bool:
	return r >= 0 and r < GRID and bool(row_done[r])


func col_satisfied(c: int) -> bool:
	return c >= 0 and c < GRID and bool(col_done[c])


func matches_solution() -> bool:
	for i in range(CELLS):
		var on := int(cells[i]) == FILLED
		var want := int(solution[i]) == 1
		if on != want:
			return false
	return true


func tap(flat: int) -> Dictionary:
	if flat < 0 or flat >= CELLS or level_complete or chapter_complete or ending != "":
		return {"result": "invalid", "cell": flat}
	var prev := int(cells[flat])
	var next := UNKNOWN
	if prev == UNKNOWN:
		next = FILLED
	elif prev == FILLED:
		next = MARKED
	else:
		next = UNKNOWN
	history.append({"cell": flat, "prev": prev, "next": next})
	cells[flat] = next
	moves += 1
	_recompute()
	if matches_solution() and lines_done == 14:
		level_complete = true
		clean_develop = level_hints == 0
		score = 100 if clean_develop else maxi(50, 100 - level_hints * 8)
		return {"result": "level_complete", "cell": flat, "state": next, "filled": filled_count, "lines": lines_done, "clean": clean_develop}
	return {"result": "ok", "cell": flat, "state": next, "filled": filled_count, "lines": lines_done}


func rewind() -> bool:
	if history.is_empty() or level_complete or chapter_complete or ending != "":
		return false
	var last: Variant = history.pop_back()
	var flat := -1
	var prev := UNKNOWN
	if last is Dictionary:
		flat = int(last.get("cell", -1))
		prev = int(last.get("prev", UNKNOWN))
	elif last is int or last is float:
		flat = int(last)
	if flat < 0 or flat >= CELLS:
		return false
	if prev < UNKNOWN or prev > MARKED:
		prev = UNKNOWN
	cells[flat] = prev
	moves = maxi(0, moves - 1)
	level_complete = false
	clean_develop = false
	_recompute()
	return true


func reset_scene() -> void:
	_load_level()


func find_hint() -> Dictionary:
	if level_complete or chapter_complete or ending != "":
		return {"cell": -1, "state": 0, "remaining": 0}
	var remaining := 0
	var first := -1
	for i in range(CELLS):
		var want := FILLED if int(solution[i]) == 1 else MARKED
		if int(cells[i]) != want:
			remaining += 1
			if first < 0:
				first = i
	if first < 0:
		return {"cell": -1, "state": 0, "remaining": 0}
	return {"cell": first, "state": FILLED if int(solution[first]) == 1 else MARKED, "remaining": remaining}


func apply_hint(flat: int) -> Dictionary:
	if flat < 0 or flat >= CELLS or level_complete or chapter_complete or ending != "":
		return {"result": "invalid", "cell": flat}
	var want := FILLED if int(solution[flat]) == 1 else MARKED
	if int(cells[flat]) == want:
		return {"result": "invalid", "cell": flat}
	history.append({"cell": flat, "prev": int(cells[flat]), "next": want})
	cells[flat] = want
	level_hints += 1
	hints_used += 1
	moves += 1
	_recompute()
	if matches_solution() and lines_done == 14:
		level_complete = true
		clean_develop = false
		score = maxi(50, 100 - level_hints * 8)
		return {"result": "level_complete", "cell": flat, "state": want, "filled": filled_count, "lines": lines_done, "clean": false, "hinted": true}
	return {"result": "hinted", "cell": flat, "state": want, "filled": filled_count, "lines": lines_done}


func remaining_cells() -> int:
	return CELLS - filled_count


func advance_level() -> bool:
	if level_index < LEVELS_PER_CHAPTER - 1:
		level_index += 1
		chapter_complete = false
		_load_level()
		return false
	chapter_complete = true
	level_complete = false
	return true


func choose(choice_id: String) -> String:
	if not (choice_id == "develop" or choice_id == "dark"):
		return "invalid"
	if not chapter_complete or choices.size() > chapter_index:
		return "invalid"
	choices.append(choice_id)
	return choice_id


func choice_made() -> bool:
	return choices.size() > chapter_index


func develop_count() -> int:
	var n := 0
	for c in choices:
		if str(c) == "develop":
			n += 1
	return n


func advance_after_choice() -> String:
	if ending != "" or not chapter_complete or not choice_made():
		return "invalid"
	if chapter_index >= Data.CHAPTERS.size() - 1:
		ending = "develop" if develop_count() >= CHOICE_REQUIRED else "dark"
		return "ending"
	chapter_index += 1
	level_index = 0
	chapter_complete = false
	level_complete = false
	_load_level()
	return "next_chapter"


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_level() -> Dictionary:
	return Data.level(chapter_index, level_index)


func current_level_number() -> int:
	return chapter_index * LEVELS_PER_CHAPTER + level_index + 1


func total_levels() -> int:
	return TOTAL_LEVELS


func is_finished() -> bool:
	return ending != ""


func is_last_chapter() -> bool:
	return chapter_index >= Data.CHAPTERS.size() - 1


func goal_progress_text() -> String:
	if level_complete:
		if clean_develop:
			return "CLEAN DEVELOP · 0 HINTS · %d SILVER" % par
		return "PLATE DEVELOPED · %d HINT%s" % [level_hints, "" if level_hints == 1 else "S"]
	if level_hints > 0:
		return "SILVER %d / PAR %d · LINES %d / 14 · %d HINT%s" % [filled_count, par, lines_done, level_hints, "" if level_hints == 1 else "S"]
	return "SILVER %d / PAR %d · LINES %d / 14" % [filled_count, par, lines_done]


func serialize() -> Dictionary:
	return {
		"chapter_index": chapter_index,
		"level_index": level_index,
		"history": history.duplicate(true),
		"choices": choices.duplicate(),
		"ending": ending,
		"level_hints": level_hints,
		"chapter_complete": chapter_complete,
		"level_complete": level_complete,
	}


func load_dict(d: Dictionary) -> void:
	chapter_index = clampi(int(d.get("chapter_index", 0)), 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(int(d.get("level_index", 0)), 0, LEVELS_PER_CHAPTER - 1)
	choices = []
	for c in d.get("choices", []):
		if str(c) == "develop" or str(c) == "dark":
			choices.append(str(c))
		if choices.size() > Data.CHAPTERS.size():
			break
	ending = str(d.get("ending", "")) if Data.ENDINGS.has(str(d.get("ending", ""))) else ""
	_load_level()
	level_hints = maxi(0, int(d.get("level_hints", 0)))
	hints_used = level_hints
	var saved_history: Array = d.get("history", [])
	for raw in saved_history:
		var flat := -1
		var prev := UNKNOWN
		var next := -1
		if raw is Dictionary:
			flat = int(raw.get("cell", -1))
			prev = int(raw.get("prev", UNKNOWN))
			next = int(raw.get("next", -1))
		elif raw is int or raw is float:
			flat = int(raw)
		if flat < 0 or flat >= CELLS:
			continue
		if prev < UNKNOWN or prev > MARKED:
			prev = UNKNOWN
		if next < UNKNOWN or next > MARKED:
			if prev == UNKNOWN:
				next = FILLED
			elif prev == FILLED:
				next = MARKED
			else:
				next = UNKNOWN
		history.append({"cell": flat, "prev": prev, "next": next})
		cells[flat] = next
	moves = history.size()
	_recompute()
	chapter_complete = bool(d.get("chapter_complete", false)) and choices.size() > chapter_index
	level_complete = bool(d.get("level_complete", false)) and matches_solution() and lines_done == 14
	clean_develop = level_complete and level_hints == 0
	score = 0
	if level_complete:
		score = 100 if clean_develop else maxi(50, 100 - level_hints * 8)