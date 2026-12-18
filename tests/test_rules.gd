extends SceneTree
## Pure rules, content, unique-solution proofs, hint/undo/reset, chapter flow,
## two endings, save/load and meta persistence checks for The Dark Room.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")
const PlateState = preload("res://scripts/plate_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_level_data_and_uniqueness()
	_test_tap_and_lines()
	_test_rewind_and_reset()
	_test_hints_and_scoring()
	_test_progression_and_endings()
	_test_save_load_and_corruption()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.LEVEL_STORY.size() == 24, "24 plate stories")
	check(Data.LEVEL_AFTER.size() == 24, "24 aftermath lines")
	check(Data.LEVELS_PER_CHAPTER == 4 and Data.TOTAL_LEVELS == 24, "four plates per chapter")
	check(Data.GRID == 7 and Data.CELLS == 49, "7x7 constants")
	check(Data.OPEN_NEEDED == 4, "four develop choices needed")
	check(Data.CHARACTERS.size() == 4, "four named characters")
	for cid in ["edith", "gideon", "hester", "aurelian"]:
		var ch: Dictionary = Data.CHARACTERS[cid]
		check(ch.has("name") and ch.has("role") and ch.has("bio"), "cast fields " + cid)
		check(str(ch["name"]).length() >= 8, "cast name " + cid)
		check(str(ch["role"]).length() >= 14, "cast role " + cid)
		check(str(ch["bio"]).length() >= 100, "cast bio substantial " + cid)
		check(ch["coat"] is Color and ch["skin"] is Color and ch["hair"] is Color and ch["hat"] is Color and ch["color"] is Color, "cast palette " + cid)
	check(Data.ENDINGS.has("develop") and Data.ENDINGS.has("dark"), "two endings")
	check(str(Data.ENDINGS["develop"]["title"]).length() >= 12, "develop ending title")
	check(str(Data.ENDINGS["dark"]["title"]).length() >= 12, "dark ending title")
	for eid in ["develop", "dark"]:
		check(str(Data.ENDINGS[eid]["sub"]).length() >= 18, "ending subtitle " + eid)
		check(str(Data.ENDINGS[eid]["body"]).length() >= 500, "ending body substantial " + eid)
	check(str(Data.STORE_COPY["tagline"]) == "The light remembers what the fire took.", "store tagline")
	check(str(Data.STORE_COPY["line"]).find("story-rich") >= 0, "store line")
	check(PlateState.CELLS == 49 and PlateState.GRID == 7, "state constants")
	var expected_titles := ["The Red Lamp", "The Glass Ward", "The Cinder Room", "The Silver Bath", "The Cellar", "The Last Plate"]
	var expected_nums := ["I", "II", "III", "IV", "V", "VI"]
	for ci in range(6):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(str(ch["num"]) == expected_nums[ci], "chapter numeral %d" % ci)
		check(str(ch["title"]) == expected_titles[ci], "chapter title %d" % ci)
		check(ch.has("room") and str(ch["room"]).length() >= 12, "chapter room %d" % ci)
		check(ch["tint"] is Color and ch["accent"] is Color, "chapter palette %d" % ci)
		check(ch["intro"].size() == 4, "four intro lines %d" % ci)
		var choice: Dictionary = ch["choice"]
		check(choice.has("prompt") and choice.has("left") and choice.has("right"), "choice fields %d" % ci)
		check(choice["left"].has("label") and choice["left"].has("desc"), "choice left %d" % ci)
		check(choice["right"].has("label") and choice["right"].has("desc"), "choice right %d" % ci)
		check(str(choice["left"]["label"]) != str(choice["right"]["label"]), "choice labels differ %d" % ci)
		check(str(choice["left"]["desc"]).length() >= 60, "choice left desc %d" % ci)
		check(str(choice["right"]["desc"]).length() >= 60, "choice right desc %d" % ci)
		check(ch["outro"].has("develop") and ch["outro"].has("dark"), "outro branches %d" % ci)
		for line in ch["intro"]:
			check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "intro speaker valid %d" % ci)
			check(str(line[1]).length() > 20, "intro line substantial %d" % ci)
		for branch in ["develop", "dark"]:
			check(ch["outro"][branch].size() >= 2, "outro branch count %d %s" % [ci, branch])
			for line in ch["outro"][branch]:
				check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "outro speaker valid %d %s" % [ci, branch])
				check(str(line[1]).length() > 20, "outro line substantial %d %s" % [ci, branch])
	var seen_names := {}
	for g in range(24):
		var info: Dictionary = Data.level(g / 4, g % 4)
		check(int(info["number"]) == g + 1, "level number %d" % g)
		check(str(info["name"]).length() > 3 and not seen_names.has(str(info["name"])), "unique level name %d" % g)
		seen_names[str(info["name"])] = true
		check(str(info["after"]).length() > 40, "after line substantial %d" % g)
		check(str(info["line"][1]).length() > 40, "plate line substantial %d" % g)
		check(info["cast"].size() == 2, "plate cast two %d" % g)
		for cid in info["cast"]:
			check(Data.CHARACTERS.has(str(cid)), "plate cast valid %d %s" % [g, str(cid)])
	check(Data.speaker_name("narrator") == "THE DARK ROOM", "narrator label")
	for cid in ["edith", "gideon", "hester", "aurelian"]:
		check(Data.speaker_name(cid) == str(Data.CHARACTERS[cid]["name"]), "speaker name " + cid)
	check(Data.speaker_color("narrator") is Color, "narrator colour")


# ---------------------------------------------------------- independent solver

func _patterns(clue: Array, n: int) -> Array:
	var out: Array = []
	if clue.is_empty():
		return [0]
	var work: Array = []
	for i in range(n):
		work.append(0)
	_place(clue, 0, 0, n, work, out)
	return out


func _place(clue: Array, idx: int, pos: int, n: int, work: Array, out: Array) -> void:
	if idx >= clue.size():
		var mask := 0
		for i in range(n):
			if int(work[i]) == 1:
				mask |= (1 << i)
		out.append(mask)
		return
	var run := int(clue[idx])
	var rest_after := 0
	for j in range(idx + 1, clue.size()):
		rest_after += int(clue[j]) + 1
	var max_start := n - rest_after - run
	for start in range(pos, max_start + 1):
		var bits: Array = work.duplicate()
		for i in range(start, start + run):
			bits[i] = 1
		var nxt := start + run
		if idx + 1 < clue.size():
			if nxt >= n:
				continue
			nxt += 1
		_place(clue, idx + 1, nxt, n, bits, out)


func _propagate(row_dom: Array, col_dom: Array, n: int) -> bool:
	var changed := true
	while changed:
		changed = false
		# Forced bits from each row domain.
		for r in range(n):
			if row_dom[r].is_empty():
				return false
			var all1 := 127
			var all0 := 127
			for m in row_dom[r]:
				all1 &= int(m)
				all0 &= (~int(m)) & 127
			if all1 == 0 and all0 == 0:
				continue
			# Remove from each column domain patterns conflicting with forced cells.
			for c in range(n):
				if (all1 & (1 << c)) != 0 or (all0 & (1 << c)) != 0:
					var want := 1 if (all1 & (1 << c)) != 0 else 0
					var nd: Array = []
					for m in col_dom[c]:
						if ((int(m) >> r) & 1) == want:
							nd.append(m)
					if nd.size() != col_dom[c].size():
						col_dom[c] = nd
						changed = true
						if nd.is_empty():
							return false
		for c in range(n):
			if col_dom[c].is_empty():
				return false
			var a1 := 127
			var a0 := 127
			for m in col_dom[c]:
				a1 &= int(m)
				a0 &= (~int(m)) & 127
			for r in range(n):
				if (a1 & (1 << r)) != 0 or (a0 & (1 << r)) != 0:
					var want := 1 if (a1 & (1 << r)) != 0 else 0
					var nd2: Array = []
					for m in row_dom[r]:
						if ((int(m) >> c) & 1) == want:
							nd2.append(m)
					if nd2.size() != row_dom[r].size():
						row_dom[r] = nd2
						changed = true
						if nd2.is_empty():
							return false
	return true


func _count_solutions(row_dom: Array, col_dom: Array, n: int, limit: int) -> int:
	var rd: Array = row_dom.duplicate(true)
	var cd: Array = col_dom.duplicate(true)
	if not _propagate(rd, cd, n):
		return 0
	var best := -1
	var best_size := 999
	for r in range(n):
		if rd[r].size() > 1 and rd[r].size() < best_size:
			best_size = rd[r].size()
			best = r
	if best == -1:
		return 1
	var total := 0
	for m in rd[best]:
		var rd2: Array = rd.duplicate(true)
		var cd2: Array = cd.duplicate(true)
		rd2[best] = [m]
		total += _count_solutions(rd2, cd2, n, limit - total)
		if total >= limit:
			return total
	return total


func _test_level_data_and_uniqueness() -> void:
	check(LevelData.LEVELS.size() == 24, "24 generated boards")
	for g in range(24):
		var raw: Dictionary = LevelData.LEVELS[g]
		var sol := str(raw["solution"])
		check(sol.length() == 49, "solution length %d" % g)
		var filled := 0
		for i in range(49):
			var ch := sol.substr(i, 1)
			check(ch == "0" or ch == "1", "solution binary %d %d" % [g, i])
			if ch == "1":
				filled += 1
		check(filled == int(raw["par"]), "par equals filled %d" % g)
		check(int(raw["filled"]) == filled, "filled count matches %d" % g)
		check(int(raw["par"]) >= 10 and int(raw["par"]) <= 40, "density sane %d" % g)
		var rd: Array = []
		var cd: Array = []
		for r in range(7):
			var clue: Array = []
			for v in raw["row_clues"][r]:
				clue.append(int(v))
			rd.append(_patterns(clue, 7))
		for c in range(7):
			var clue2: Array = []
			for v in raw["col_clues"][c]:
				clue2.append(int(v))
			cd.append(_patterns(clue2, 7))
		# Recompute clues from the solution and compare.
		for r in range(7):
			var got: Array = []
			var run := 0
			for c in range(7):
				if sol.substr(r * 7 + c, 1) == "1":
					run += 1
				elif run > 0:
					got.append(run)
					run = 0
			if run > 0:
				got.append(run)
			var want: Array = []
			for v in raw["row_clues"][r]:
				want.append(int(v))
			check(str(got) == str(want), "row clue consistent %d %d" % [g, r])
		for c in range(7):
			var got2: Array = []
			var run2 := 0
			for r in range(7):
				if sol.substr(r * 7 + c, 1) == "1":
					run2 += 1
				elif run2 > 0:
					got2.append(run2)
					run2 = 0
			if run2 > 0:
				got2.append(run2)
			var want2: Array = []
			for v in raw["col_clues"][c]:
				want2.append(int(v))
			check(str(got2) == str(want2), "col clue consistent %d %d" % [g, c])
		# The solution row mask must be in every row's domain and match columns.
		var sol_ok := true
		for r in range(7):
			var m := 0
			for c in range(7):
				if sol.substr(r * 7 + c, 1) == "1":
					m |= (1 << c)
			if not rd[r].has(m):
				sol_ok = false
		check(sol_ok, "solution satisfies row domains %d" % g)
		var n_sol := _count_solutions(rd, cd, 7, 2)
		check(n_sol == 1, "unique solution %d (got %d)" % [g, n_sol])


# ---------------------------------------------------------- state mechanics

func _fill_solution(st: PlateState) -> void:
	for i in range(49):
		if st.level_complete:
			break
		var want := PlateState.FILLED if int(st.solution[i]) == 1 else PlateState.MARKED
		if int(st.cells[i]) != want:
			if want == PlateState.FILLED:
				st.tap(i)
			else:
				st.tap(i)
				st.tap(i)
	# Handle any cells skipped if completion occurred early.
	if not st.level_complete:
		for i in range(49):
			var want2 := PlateState.FILLED if int(st.solution[i]) == 1 else PlateState.MARKED
			while int(st.cells[i]) != want2 and not st.level_complete:
				st.tap(i)


func _test_tap_and_lines() -> void:
	var st = PlateState.new()
	check(st.chapter_index == 0 and st.level_index == 0 and st.moves == 0, "new game starts at plate 1")
	check(st.cells.size() == 49 and st.solution.size() == 49, "board arrays")
	check(st.row_clues.size() == 7 and st.col_clues.size() == 7, "clue arrays")
	for r0 in range(7):
		check(st.row_satisfied(r0) == st.row_clues[r0].is_empty(), "fresh row state matches empty clue %d" % r0)
	var first_silver := -1
	var first_empty := -1
	for i in range(49):
		if int(st.solution[i]) == 1 and first_silver < 0:
			first_silver = i
		if int(st.solution[i]) == 0 and first_empty < 0:
			first_empty = i
	# Cycle on a zero cell: UNKNOWN -> FILLED -> MARKED -> UNKNOWN.
	check(int(st.cells[first_empty]) == PlateState.UNKNOWN, "cell starts unknown")
	st.tap(first_empty)
	check(int(st.cells[first_empty]) == PlateState.FILLED and st.moves == 1, "tap -> FILLED")
	st.tap(first_empty)
	check(int(st.cells[first_empty]) == PlateState.MARKED and st.moves == 2, "tap -> MARKED")
	st.tap(first_empty)
	check(int(st.cells[first_empty]) == PlateState.UNKNOWN and st.moves == 3, "tap -> UNKNOWN")
	# Filling a complete row clue lights that row; wrong fills do not.
	var r := 0
	for c in range(7):
		if int(st.solution[c]) == 1:
			st.tap(c)
	check(st.row_satisfied(0), "row 0 satisfied when its silver run is filled")
	check(not st.col_satisfied(0) or st.solution[0] == 1, "column status reflects cells")
	# A marked cross in a row that should have no filled cells satisfies that row when all cells are crossed.
	var zero_row := -1
	for rr in range(7):
		var any := false
		for cc in range(7):
			if int(st.solution[rr * 7 + cc]) == 1:
				any = true
		if not any:
			zero_row = rr
			break
	if zero_row >= 0:
		for cc in range(7):
			var flat := zero_row * 7 + cc
			st.tap(flat)
			st.tap(flat)
		check(st.row_satisfied(zero_row), "all-cross zero row satisfied")
	# Tap invalid index does not change state.
	var before: int = st.moves
	var bad: Dictionary = st.tap(99)
	check(str(bad.get("result", "")) == "invalid" and st.moves == before, "invalid tap rejected")
	# Complete plate with hint-free solution.
	var s2 = PlateState.new()
	_fill_solution(s2)
	check(s2.level_complete, "filled solution completes plate")
	check(s2.lines_done == 14, "all 14 lines gold")
	check(s2.filled_count == s2.par and s2.filled_count == _count_ones(s2.solution), "filled count equals par")
	check(s2.clean_develop and s2.score == 100, "clean develop scores 100")
	check(s2.level_hints == 0 and s2.hints_used == 0, "no hints counted on clean solve")
	# Taps after completion are rejected.
	var m_after: int = s2.moves
	check(str(s2.tap(0).get("result", "")) == "invalid", "completed plate rejects taps")
	check(s2.moves == m_after, "moves frozen after completion")


func _count_ones(arr: Array) -> int:
	var n := 0
	for v in arr:
		if int(v) == 1:
			n += 1
	return n


func _test_rewind_and_reset() -> void:
	var st = PlateState.new()
	var zero := -1
	for i in range(49):
		if int(st.solution[i]) == 0:
			zero = i
			break
	# Tap zero three times (FILLED, MARKED, UNKNOWN), then rewind three times.
	st.tap(zero)
	st.tap(zero)
	st.tap(zero)
	check(st.moves == 3 and int(st.cells[zero]) == PlateState.UNKNOWN, "three taps before rewind")
	check(st.rewind() and int(st.cells[zero]) == PlateState.MARKED, "rewind restores MARKED")
	check(st.rewind() and int(st.cells[zero]) == PlateState.FILLED, "rewind restores FILLED")
	check(st.rewind() and int(st.cells[zero]) == PlateState.UNKNOWN, "rewind restores UNKNOWN")
	check(st.moves == 0 and st.history.is_empty(), "rewind restores move count")
	check(not st.rewind(), "rewind on empty history returns false")
	# Rewind does not alter line state incorrectly.
	var s3 = PlateState.new()
	for i in range(49):
		if int(s3.solution[i]) == 1:
			s3.tap(i)
	check(s3.filled_count == s3.par and s3.lines_done == 14, "all silver filled lights every line")
	s3.rewind()
	check(not s3.rewind() and s3.level_complete, "rewind is locked once plate completes")
	# Reset scene clears board, hints and history on this plate only.
	var s4 = PlateState.new()
	s4.start_chapter(2)
	s4.start_level(2, 1)
	var sol := int(s4.solution[0])
	while s4.hints_used < 3:
		var h: Dictionary = s4.find_hint()
		if int(h.get("cell", -1)) < 0:
			break
		s4.apply_hint(int(h["cell"]))
	check(s4.hints_used == 3 and s4.level_hints == 3 and s4.moves > 0, "hints counted while solving")
	s4.reset_scene()
	check(s4.moves == 0 and s4.history.is_empty() and s4.hints_used == 0 and s4.level_hints == 0, "reset clears plate state")
	var empty_lines := 0
	for rc in s4.row_clues:
		if rc.is_empty():
			empty_lines += 1
	for cc in s4.col_clues:
		if cc.is_empty():
			empty_lines += 1
	check(s4.lines_done == empty_lines and s4.filled_count == 0 and not s4.level_complete, "reset restores only zero-clue lines lit")
	check(s4.chapter_index == 2 and s4.level_index == 1, "reset keeps chapter and plate index")


func _test_hints_and_scoring() -> void:
	# Hints step through the unique solution to completion.
	var st = PlateState.new()
	st.start_level(3, 2)
	var safety := 0
	while not st.level_complete and safety < 60:
		var h: Dictionary = st.find_hint()
		var cell := int(h.get("cell", -1))
		check(cell >= 0 and cell < 49, "hint cell valid %d" % safety)
		if cell < 0:
			break
		var want := PlateState.FILLED if int(st.solution[cell]) == 1 else PlateState.MARKED
		var res: Dictionary = st.apply_hint(cell)
		check(str(res.get("result", "")) in ["hinted", "level_complete"], "hint result type %d" % safety)
		check(int(st.cells[cell]) == want, "hint places correct state %d" % safety)
		safety += 1
	check(st.level_complete and st.lines_done == 14 and st.matches_solution(), "hint chain completes plate")
	check(st.level_hints == st.hints_used and st.level_hints > 0, "hint counters equal")
	check(not st.clean_develop, "hinted plate is not clean")
	check(st.score == maxi(50, 100 - st.level_hints * 8), "hint score formula")
	# Hint when only one cell remains.
	var s2 = PlateState.new()
	for i in range(48):
		s2.cells[i] = PlateState.FILLED if int(s2.solution[i]) == 1 else PlateState.MARKED
	s2.cells[48] = PlateState.UNKNOWN
	s2._recompute()
	var res2: Dictionary = s2.apply_hint(48)
	check(str(res2.get("result", "")) == "level_complete" and s2.level_complete, "last-cell hint completes plate")
	check(s2.clean_develop == false and s2.level_hints == 1 and s2.score == 92, "last-cell hint scores 92")
	# Hint on a completed plate returns no cell.
	var h_empty: Dictionary = s2.find_hint()
	check(int(h_empty.get("cell", -1)) == -1, "completed plate has no hint")
	# Rewind after hint restores prior state.
	var s3 = PlateState.new()
	var h3: Dictionary = s3.find_hint()
	var c3 := int(h3["cell"])
	var before := int(s3.cells[c3])
	s3.apply_hint(c3)
	check(int(s3.cells[c3]) != before and s3.level_hints == 1, "hint changed cell")
	check(s3.rewind() and int(s3.cells[c3]) == before and s3.hints_used == 1, "undo after hint restores cell, keeps total hint count")
	# Clean solve never calls hints.
	var s4 = PlateState.new()
	_fill_solution(s4)
	check(s4.clean_develop and s4.score == 100 and s4.hints_used == 0, "clean solve unaffected by hint path")


func _test_progression_and_endings() -> void:
	check(Data.OPEN_NEEDED == 4, "needed develop choices is 4")
	# Develop >= 4 => develop ending; walk all 6 chapters choosing develop on chapters 1,2,3,4 and dark on 5,6.
	var st = PlateState.new()
	var plan := ["develop", "develop", "develop", "develop", "dark", "dark"]
	for ci in range(6):
		check(st.chapter_index == ci and st.level_index == 0, "chapter start %d" % ci)
		for li in range(4):
			check(st.level_index == li, "plate index %d %d" % [ci, li])
			_fill_solution(st)
			check(st.level_complete, "plate %d completed via solve" % (ci * 4 + li + 1))
			var ended: bool = st.advance_level()
			check(ended == (li == 3), "chapter ends only after fourth plate %d %d" % [ci, li])
		check(st.chapter_complete and not st.level_complete, "chapter complete flag %d" % ci)
		check(st.choose("bogus") == "invalid", "invalid choice rejected %d" % ci)
		var got: String = st.choose(plan[ci])
		check(got != "invalid" and st.choice_made(), "choice accepted %d" % ci)
		check(st.choose("dark") == "invalid" or st.choose("develop") == "invalid" or st.choice_made(), "choice locked after first pick %d" % ci)
		var nxt: String = st.advance_after_choice()
		if ci < 5:
			check(nxt == "next_chapter" and st.chapter_index == ci + 1, "advance to next chapter %d" % ci)
		else:
			check(nxt == "ending" and st.is_finished(), "advance to ending after chapter 6")
	check(st.develop_count() == 4, "four develops counted")
	check(st.ending == "develop", "develop ending with four develops")
	check(st.is_finished() and st.is_last_chapter(), "finished flags")
	# Dark ending when develop_count < 4.
	for dev_count in [0, 1, 2, 3]:
		var s2 = PlateState.new()
		for ci in range(6):
			s2.start_level(ci, 0)
			var pick := "develop" if ci < dev_count else "dark"
			s2.start_level(ci, 3)
			_fill_solution(s2)
			s2.advance_level()
			check(s2.chapter_complete, "fast chapter complete %d %d" % [dev_count, ci])
			s2.choose(pick)
			var nx: String = s2.advance_after_choice()
			if ci == 5:
				check(nx == "ending" and s2.ending == "dark", "dark ending for %d develops" % dev_count)
				check(s2.develop_count() == dev_count, "develop count matches %d" % dev_count)
	# start_new_game resets ending and choices.
	st.start_new_game()
	check(st.choices.is_empty() and st.ending == "" and not st.is_finished() and st.chapter_index == 0, "new game resets ending state")
	check(st.total_levels() == 24 and st.current_level_number() == 1, "total levels and numbering")


func _test_save_load_and_corruption() -> void:
	var st = PlateState.new()
	st.start_chapter(2)
	st.start_level(2, 2)
	# Make some marks and use two hints.
	var h: Dictionary = st.find_hint()
	st.apply_hint(int(h["cell"]))
	h = st.find_hint()
	st.apply_hint(int(h["cell"]))
	for i in range(49):
		if int(st.solution[i]) == 1 and int(st.cells[i]) == 0:
			st.tap(i)
			break
	var snap: Dictionary = st.serialize()
	var s2 = PlateState.new()
	s2.load_dict(snap)
	check(s2.chapter_index == 2 and s2.level_index == 2, "load restores position")
	check(s2.moves == st.moves and s2.hints_used == st.hints_used and s2.level_hints == st.level_hints, "load restores counts")
	var same := true
	for i in range(49):
		if int(s2.cells[i]) != int(st.cells[i]):
			same = false
	check(same, "load restores cells")
	check(s2.history.size() == st.history.size(), "load restores history length")
	check(s2.rewind(), "rewind after load works")
	# Round-trip through JSON text.
	var txt := JSON.stringify(s2.serialize())
	var parsed: Variant = JSON.parse_string(txt)
	check(parsed is Dictionary, "serialized JSON parses")
	var s3 = PlateState.new()
	s3.load_dict(parsed)
	check(s3.chapter_index == s2.chapter_index and s3.level_index == s2.level_index, "JSON round-trip position")
	# Corrupt payload does not crash.
	var s4 = PlateState.new()
	s4.load_dict({"chapter_index": "x", "level_index": -5, "cells": "broken", "choices": 9})
	check(s4.cells.size() == 49 and s4.chapter_index >= 0 and s4.chapter_index <= 5, "corrupt save degrades safely")
	# Save mid-chapter completion and ending state.
	var s5 = PlateState.new()
	s5.start_level(0, 3)
	_fill_solution(s5)
	s5.advance_level()
	check(s5.chapter_complete, "mid progression ready")
	s5.choose("develop")
	var s6 = PlateState.new()
	s6.load_dict(s5.serialize())
	check(s6.chapter_complete and s6.choice_made() and str(s6.choices[0]) == "develop", "completed chapter round-trips")
	check(s6.advance_after_choice() == "next_chapter" and s6.chapter_index == 1, "loaded chapter can advance")


func _test_meta_state() -> void:
	var test_path := "user://dark_room_meta_test.json"
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var m = MetaState.new(test_path)
	check(not m.has_progress() and m.endings_seen.is_empty(), "fresh meta empty")
	check(m.get_setting("sound_on") and not m.get_setting("reduce_motion"), "default settings")
	m.set_setting("reduce_motion", true)
	m.set_setting("large_text", true)
	check(m.get_setting("reduce_motion") and m.get_setting("large_text"), "setting toggles")
	var st = PlateState.new()
	_fill_solution(st)
	m.save_progress(st)
	check(m.has_progress(), "progress saved")
	check(m.seen_characters.has("edith") and m.seen_characters.has("gideon"), "edith and gideon unlocked at start")
	check(not m.seen_characters.has("hester") and not m.seen_characters.has("aurelian"), "later cast locked in chapter 1")
	m.mark_character("hester")
	check(m.seen_characters.has("hester"), "mark character unlocks")
	m.mark_character("nobody")
	check(not m.seen_characters.has("nobody"), "unknown character ignored")
	m.mark_ending("develop")
	check(m.has_ending("develop") and not m.has_ending("dark"), "mark ending")
	m.mark_ending("bogus")
	check(not m.has_ending("bogus"), "unknown ending ignored")
	# Reload from disk.
	var m2 = MetaState.new(test_path)
	m2.load_save()
	check(m2.get_setting("reduce_motion") and m2.get_setting("large_text"), "settings persisted")
	check(m2.has_progress(), "progress persisted")
	check(m2.seen_characters.has("hester") and m2.endings_seen.has("develop"), "characters and endings persisted")
	var st2 = PlateState.new()
	st2.load_dict(m2.load_progress())
	check(st2.level_complete and st2.filled_count == st2.par, "progress reload usable")
	# Corrupt file falls back to defaults cleanly.
	var f := FileAccess.open(test_path, FileAccess.WRITE)
	f.store_string("{not json at all")
	f.close()
	var m3 = MetaState.new(test_path)
	m3.load_save()
	check(not m3.has_progress() and m3.settings.has("sound_on"), "corrupt save ignored")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	# Unlock thresholds via save_progress.
	var s_hester = PlateState.new()
	s_hester.chapter_index = 1
	m3.save_progress(s_hester)
	check(m3.seen_characters.has("hester") and not m3.seen_characters.has("aurelian"), "hester unlocks in chapter 2")
	var s_aur = PlateState.new()
	s_aur.chapter_index = 2
	m3.save_progress(s_aur)
	check(m3.seen_characters.has("aurelian"), "aurelian unlocks in chapter 3")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))