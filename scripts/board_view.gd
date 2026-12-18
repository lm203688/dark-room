extends Control
## The 7x7 silver-gelatine plate: a smoked glass negative in an iron-and-brass
## darkroom frame, with engraved row and column clues. Filled cells bloom
## into exposed silver; marked cells carry a scratched cross. Completed lines
## ignite their clues in gold. Pure procedural _draw().

signal cell_clicked(flat: int)

const Data = preload("res://scripts/data.gd")

const GRID := 7
const GAP := 3.4
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")
const FONT_SERIF = preload("res://assets/fonts/DejaVuSerif-Italic.ttf")

var state: RefCounted = null
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var accent := Color(0.98, 0.48, 0.34)
var tint := Color(0.11, 0.055, 0.060)
var hover_cell := -1
var hint_anchor := -1
var hint_state := 0
var deny_time := 0.0
var deny_cell := -1
var rings: Array = []
var particles: Array = []
var line_flashes: Array = []
var complete_flash := 0.0
var _board_level := -1
var _last_filled := {}
var _pulse_rows: Array = []
var _pulse_cols: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_chapter(ci: int) -> void:
	var ch: Dictionary = Data.chapter(ci)
	accent = ch["accent"]
	tint = ch["tint"]
	queue_redraw()


func _process(delta: float) -> void:
	if not reduce_motion:
		anim_time += delta
	deny_time = maxf(0.0, deny_time - delta)
	complete_flash = maxf(0.0, complete_flash - delta * 1.6)
	for i in range(rings.size() - 1, -1, -1):
		rings[i]["age"] = float(rings[i]["age"]) + delta
		if float(rings[i]["age"]) > 0.52:
			rings.remove_at(i)
	for i in range(line_flashes.size() - 1, -1, -1):
		line_flashes[i]["age"] = float(line_flashes[i]["age"]) + delta
		if float(line_flashes[i]["age"]) > 0.75:
			line_flashes.remove_at(i)
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			particles.remove_at(i)
			continue
		var vel: Vector2 = p["vel"]
		vel.y += float(p.get("grav", -2.0)) * delta
		vel *= 0.965
		p["vel"] = vel
		p["pos"] = p["pos"] + vel * delta
		p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
	if not reduce_motion or not particles.is_empty() or not rings.is_empty() or not line_flashes.is_empty() or complete_flash > 0.0:
		queue_redraw()


func _sync_level() -> void:
	if state == null:
		return
	var lv: int = state.current_level_number()
	if lv != _board_level:
		_board_level = lv
		rings.clear()
		particles.clear()
		line_flashes.clear()
		hint_anchor = -1
		hint_state = 0
		hover_cell = -1
		deny_time = 0.0
		deny_cell = -1
		complete_flash = 0.0
		_last_filled = {}
		_pulse_rows = []
		_pulse_cols = []


func clear_fx() -> void:
	rings.clear()
	particles.clear()
	line_flashes.clear()
	deny_time = 0.0
	deny_cell = -1
	hint_anchor = -1
	hint_state = 0
	complete_flash = 0.0
	_pulse_rows = []
	_pulse_cols = []
	hover_cell = -1
	queue_redraw()


func clear_hint() -> void:
	hint_anchor = -1
	hint_state = 0
	queue_redraw()


func play_hint(cell_idx: int, want_state: int = 0) -> void:
	hint_anchor = cell_idx
	hint_state = want_state
	if not reduce_motion:
		_spark(_cell_center(maxi(0, cell_idx)), 6, Color(1.0, 0.84, 0.52), 22.0, 0.44, -3.0)
	queue_redraw()


func play_deny(cell: int = -1) -> void:
	deny_time = 0.28
	deny_cell = cell
	hint_anchor = -1
	hint_state = 0
	queue_redraw()


func _spark(pos: Vector2, count: int, color: Color, speed: float, life: float, grav: float = -2.0) -> void:
	if reduce_motion:
		return
	for _i in range(count):
		var a := randf() * TAU
		var v := speed * (0.25 + randf())
		particles.append({
			"pos": pos + Vector2(cos(a), sin(a)) * randf() * 3.5,
			"vel": Vector2(cos(a), sin(a)) * v + Vector2(0.0, -3.0),
			"life": life * (0.55 + randf() * 0.65),
			"max": life,
			"color": color.lerp(Color(1.0, 0.97, 0.88), 0.20 + randf() * 0.4),
			"size": 0.7 + randf() * 1.5,
			"rot": randf() * TAU,
			"spin": (randf() - 0.5) * 6.0,
			"grav": grav,
		})


func play_result(res: Dictionary) -> void:
	if state == null:
		return
	var result := str(res.get("result", ""))
	var cell := int(res.get("cell", -1))
	if result == "invalid":
		play_deny(cell)
		return
	if cell < 0 or cell >= 49:
		queue_redraw()
		return
	hint_anchor = -1
	hint_state = 0
	deny_time = 0.0
	deny_cell = -1
	rings.append({"flat": cell, "age": 0.0})
	var st := int(res.get("state", -1))
	if not reduce_motion:
		if st == 1:
			_spark(_cell_center(cell), 8, Color(0.94, 0.96, 1.0), 38.0, 0.48, -3.0)
		elif st == 2:
			_spark(_cell_center(cell), 4, Color(1.0, 0.70, 0.45), 22.0, 0.34, 1.0)
	# Detect newly completed lines (from state row_done / col_done before recompute).
	if state != null:
		var r := cell / GRID
		var c := cell % GRID
		if state.row_satisfied(r) and not _pulse_rows.has(r):
			_pulse_rows.append(r)
			line_flashes.append({"kind": "row", "idx": r, "age": 0.0})
		if state.col_satisfied(c) and not _pulse_cols.has(c):
			_pulse_cols.append(c)
			line_flashes.append({"kind": "col", "idx": c, "age": 0.0})
		if state.level_complete:
			complete_flash = 1.0
			_spark(_cell_center(cell), 14, Color(1.0, 0.90, 0.62), 58.0, 0.62, -1.0)
	queue_redraw()


func _sync_line_tracking() -> void:
	if state == null:
		return
	if _pulse_rows.size() != GRID or _pulse_cols.size() != GRID:
		_pulse_rows = []
		_pulse_cols = []
		for r in range(GRID):
			if state.row_satisfied(r):
				_pulse_rows.append(r)
		for c in range(GRID):
			if state.col_satisfied(c):
				_pulse_cols.append(c)


func _clue_band() -> float:
	return clampf(minf(size.x, size.y) * 0.155, 34.0, 78.0)


func grid_rect() -> Rect2:
	var pad := clampf(minf(size.x, size.y) * 0.042, 8.0, 20.0)
	var band := _clue_band()
	return Rect2(pad + band, pad + band, maxf(10.0, size.x - pad * 2.0 - band), maxf(10.0, size.y - pad * 2.0 - band))


func inner_rect() -> Rect2:
	return grid_rect()


func cell_size() -> float:
	var gr := grid_rect()
	return (minf(gr.size.x, gr.size.y) - GAP * float(GRID - 1)) / float(GRID)


func cell_rect(flat: int) -> Rect2:
	var gr := grid_rect()
	var cs := cell_size()
	var r := flat / GRID
	var c := flat % GRID
	return Rect2(gr.position.x + float(c) * (cs + GAP), gr.position.y + float(r) * (cs + GAP), cs, cs)


func _cell_center(flat: int) -> Vector2:
	return cell_rect(flat).get_center()


func idx_from_pos(pos: Vector2) -> int:
	if size.x < 20.0:
		return -1
	var gr := grid_rect()
	if not gr.grow(2.0).has_point(pos):
		return -1
	var cs := cell_size()
	var stride := cs + GAP
	var c := int(floor((pos.x - gr.position.x) / stride))
	var r := int(floor((pos.y - gr.position.y) / stride))
	if r < 0 or r >= GRID or c < 0 or c >= GRID:
		return -1
	var cr := cell_rect(r * GRID + c)
	if not cr.grow(1.0).has_point(pos):
		return -1
	return r * GRID + c


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hi := idx_from_pos((event as InputEventMouseMotion).position)
		if hi != hover_cell:
			hover_cell = hi
			queue_redraw()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var idx := idx_from_pos(mb.position)
			if idx >= 0:
				accept_event()
				cell_clicked.emit(idx)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var idx2 := idx_from_pos(st.position)
			if idx2 >= 0:
				accept_event()
				cell_clicked.emit(idx2)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		if hover_cell != -1:
			hover_cell = -1
			queue_redraw()


func _fill_round_rect(rect: Rect2, col: Color, radius: float) -> void:
	var rad := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	if rad <= 0.4:
		draw_rect(rect, col)
		return
	draw_rect(Rect2(rect.position.x + rad, rect.position.y, rect.size.x - rad * 2.0, rect.size.y), col)
	draw_rect(Rect2(rect.position.x, rect.position.y + rad, rect.size.x, rect.size.y - rad * 2.0), col)
	draw_circle(Vector2(rect.position.x + rad, rect.position.y + rad), rad, col)
	draw_circle(Vector2(rect.end.x - rad, rect.position.y + rad), rad, col)
	draw_circle(Vector2(rect.position.x + rad, rect.end.y - rad), rad, col)
	draw_circle(Vector2(rect.end.x - rad, rect.end.y - rad), rad, col)


func _draw_clue_numbers(gr: Rect2, cs: float) -> void:
	var pulse := 0.5 + 0.5 * sin(anim_time * 3.0 if not reduce_motion else 0.0)
	var margin_gap := 5.0
	# Row clues: right-aligned to the left of each row.
	for r in range(GRID):
		var cy := cell_rect(r * GRID).get_center().y
		var clue: Array = state.row_clues[r] if r < state.row_clues.size() else []
		var done: bool = state.row_satisfied(r)
		_draw_clue_array(clue, Vector2(gr.position.x - margin_gap, cy), true, cs, done, pulse)
	# Column clues: bottom-aligned above each column.
	for c in range(GRID):
		var cx := cell_rect(c).get_center().x
		var clue: Array = state.col_clues[c] if c < state.col_clues.size() else []
		var done: bool = state.col_satisfied(c)
		_draw_clue_array(clue, Vector2(cx, gr.position.y - margin_gap), false, cs, done, pulse)


func _draw_clue_array(clue: Array, anchor: Vector2, row_side: bool, cs: float, done: bool, pulse: float) -> void:
	if clue.is_empty():
		# Zero clue: one small etched dot.
		var dot_col := Color(0.84, 0.66, 0.36, 0.52) if not done else Color(1.0, 0.84, 0.48, 0.95)
		draw_circle(anchor + Vector2(0.0 if row_side else 0.0, 0.0), maxf(1.2, cs * 0.045), dot_col)
		return
	var fs := int(clampf(cs * 0.36, 8.0, 24.0))
	if clue.size() >= 4:
		fs = int(fs * 0.82)
	elif clue.size() == 3:
		fs = int(fs * 0.92)
	var sep := maxf(2.0, cs * 0.10)
	var parts: Array = []
	var total := 0.0
	for v in clue:
		var s := str(int(v))
		var w := FONT_BOLD.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		parts.append({"s": s, "w": w})
		total += w
	total += sep * float(maxi(0, clue.size() - 1))
	# Shrink to fit the clue band.
	var band_limit := _clue_band() - 12.0
	if total > band_limit and total > 0.0:
		var k := band_limit / total
		fs = maxi(6, int(float(fs) * k))
		total = 0.0
		for part in parts:
			part["w"] = FONT_BOLD.get_string_size(str(part["s"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			total += float(part["w"])
		total += sep * float(maxi(0, clue.size() - 1))
	var col := Color(0.92, 0.86, 0.72, 0.94)
	if done:
		col = Color(1.0, 0.84, 0.48, 0.88 + 0.12 * pulse)
	var ascent := FONT_BOLD.get_ascent(fs)
	var descent := FONT_BOLD.get_descent(fs)
	var text_h := ascent + descent
	var cursor := 0.0
	if row_side:
		cursor = anchor.x - total
		for part in parts:
			var s2 := str(part["s"])
			draw_string(FONT_BOLD, Vector2(cursor, anchor.y + ascent * 0.62), s2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
			cursor += float(part["w"]) + sep
	else:
		cursor = anchor.x - total * 0.5
		for part in parts:
			var s3 := str(part["s"])
			draw_string(FONT_BOLD, Vector2(cursor, anchor.y), s3, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
			cursor += float(part["w"]) + sep


func _draw() -> void:
	if state == null or size.x < 24.0:
		return
	_sync_level()
	_sync_line_tracking()
	var w := size.x
	var h := size.y
	var gr := grid_rect()
	var cs := cell_size()
	var pulse := 0.5 + 0.5 * sin(anim_time * 2.8 if not reduce_motion else 0.0)
	var shake := Vector2.ZERO
	if deny_time > 0.0 and not reduce_motion:
		shake = Vector2(sin(deny_time * 70.0) * 2.2 * (deny_time / 0.28), 0.0)

	# Iron-and-brass plate frame with corner screws.
	_fill_round_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.030, 0.026, 0.030, 0.99), 10.0)
	_fill_round_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.052, 0.040, 0.042, 0.99), 8.0)
	draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color(accent.r, accent.g, accent.b, 0.60), false, 1.4)
	draw_rect(Rect2(6.5, 6.5, w - 13.0, h - 13.0), Color(0.66, 0.50, 0.30, 0.42), false, 0.9)
	for corner in [Vector2(11.0, 11.0), Vector2(w - 11.0, 11.0), Vector2(11.0, h - 11.0), Vector2(w - 11.0, h - 11.0)]:
		draw_circle(corner, 2.3, Color(0.84, 0.64, 0.34, 0.92))
		draw_circle(corner, 0.9, Color(0.16, 0.11, 0.08, 0.94))

	# Smoked glass plate bed (sepia-brown, faint vertical bath streaks).
	_fill_round_rect(Rect2(gr.position.x - 3.0, gr.position.y - 3.0, gr.size.x + 6.0, gr.size.y + 6.0), Color(0.038, 0.030, 0.030, 1.0), 5.0)
	draw_rect(Rect2(gr.position.x - 2.0, gr.position.y - 2.0, gr.size.x + 4.0, gr.size.y + 4.0), Color(0.48, 0.34, 0.22, 0.42), false, 1.0)
	var streak_x := gr.position.x + 2.0
	while streak_x < gr.end.x:
		draw_line(Vector2(streak_x, gr.position.y), Vector2(streak_x, gr.end.y), Color(0.60, 0.50, 0.40, 0.028), 1.0)
		streak_x += maxf(7.0, gr.size.x * 0.115)

	# Gold wash behind completed rows and columns.
	for r in _pulse_rows:
		var rr := cell_rect(r * GRID)
		draw_rect(Rect2(gr.position.x - 2.0, rr.position.y - 1.0, gr.size.x + 4.0, rr.size.y + 2.0), Color(1.0, 0.78, 0.40, 0.055 + 0.025 * pulse))
	for c in _pulse_cols:
		var cc := cell_rect(c)
		draw_rect(Rect2(cc.position.x - 1.0, gr.position.y - 2.0, cc.size.x + 2.0, gr.size.y + 4.0), Color(1.0, 0.78, 0.40, 0.050 + 0.022 * pulse))

	# Grid cells.
	for flat in range(49):
		if flat >= state.cells.size():
			break
		var st := int(state.cells[flat])
		var cr := cell_rect(flat)
		var ctr := cr.get_center()
		var r := flat / GRID
		var c := flat % GRID
		var row_hit := _pulse_rows.has(r)
		var col_hit := _pulse_cols.has(c)
		var is_hover: bool = flat == hover_cell and hint_anchor == -1 and not state.level_complete
		# Smoked glass cell: darker center, faint sepia rim.
		_fill_round_rect(cr, Color(0.070, 0.052, 0.048, 1.0), 3.6)
		_fill_round_rect(cr.grow(-1.0), Color(0.050 + 0.010 * float(st == 1), 0.038, 0.036, 0.98), 3.2)
		draw_rect(cr.grow(-0.7), Color(0.62, 0.48, 0.30, 0.26 if not is_hover else 0.74), false, 0.9)
		if st == 1:
			# Exposed silver: luminous ivory square with a cool highlight heart.
			var srect := cr.grow(-maxf(1.4, cs * 0.055))
			_fill_round_rect(srect.grow(1.2), Color(1.0, 0.86, 0.62, 0.10 + 0.04 * pulse), 4.0)
			_fill_round_rect(srect, Color(0.90, 0.88, 0.82, 0.98), 3.2)
			_fill_round_rect(srect.grow(-maxf(1.2, cs * 0.055)), Color(0.99, 0.96, 0.88, 0.98), 2.4)
			draw_circle(srect.get_center() + Vector2(-cs * 0.12, -cs * 0.13), maxf(1.2, cs * 0.055), Color(1.0, 0.99, 0.94, 0.88))
			draw_rect(srect.grow(-0.4), Color(1.0, 0.95, 0.80, 0.62), false, 0.8)
		elif st == 2:
			# Scratched cross: two fine copper diagonals.
			var m := cs * 0.27
			var xcol := Color(0.86, 0.58, 0.36, 0.72)
			draw_line(ctr + Vector2(-m, -m), ctr + Vector2(m, m), xcol, maxf(1.1, cs * 0.045), true)
			draw_line(ctr + Vector2(m, -m), ctr + Vector2(-m, m), xcol, maxf(1.1, cs * 0.045), true)
			draw_circle(ctr, maxf(0.9, cs * 0.030), Color(1.0, 0.82, 0.52, 0.40))
		else:
			# Faint crosshair glint in untouched smoked glass.
			draw_line(ctr + Vector2(-cs * 0.08, 0.0), ctr + Vector2(cs * 0.08, 0.0), Color(0.80, 0.66, 0.50, 0.09), 0.7, true)
			draw_line(ctr + Vector2(0.0, -cs * 0.08), ctr + Vector2(0.0, cs * 0.08), Color(0.80, 0.66, 0.50, 0.09), 0.7, true)
		if is_hover:
			_fill_round_rect(cr, Color(1.0, 0.84, 0.54, 0.08), 3.6)
		if row_hit or col_hit:
			draw_rect(cr.grow(-0.5), Color(1.0, 0.80, 0.42, 0.24 if not (row_hit and col_hit) else 0.42), false, 1.1)
		if state.level_complete:
			draw_rect(cr.grow(-0.4), Color(1.0, 0.88, 0.58, 0.40 + 0.20 * pulse), false, 1.0)

		# Hint halo: double gold ring around the exact next cell.
		if hint_anchor == flat:
			var hr := cs * 0.50 + 2.4 + 1.6 * pulse
			draw_arc(ctr, hr, 0.0, TAU, 30, Color(1.0, 0.86, 0.48, 0.78 + 0.22 * pulse), 2.2, true)
			draw_arc(ctr, hr + 3.4, 0.0, TAU, 30, Color(1.0, 0.66, 0.44, 0.42), 1.0, true)
			if hint_state == 1:
				draw_circle(ctr, maxf(2.2, cs * 0.11), Color(1.0, 0.94, 0.76, 0.92))
			elif hint_state == 2:
				var hm := cs * 0.18
				draw_line(ctr + Vector2(-hm, -hm), ctr + Vector2(hm, hm), Color(1.0, 0.88, 0.56, 0.95), 2.0, true)
				draw_line(ctr + Vector2(hm, -hm), ctr + Vector2(-hm, hm), Color(1.0, 0.88, 0.56, 0.95), 2.0, true)

	# Cell tap ripple rings.
	for ring in rings:
		var flat2 := int(ring["flat"])
		if flat2 >= 0 and flat2 < 49:
			var t := clampf(float(ring["age"]) / 0.52, 0.0, 1.0)
			var rr2 := cs * (0.30 + 0.62 * t)
			draw_arc(_cell_center(flat2), rr2, 0.0, TAU, 26, Color(1.0, 0.90, 0.66, (1.0 - t) * 0.78), 1.8, true)

	# Line-completion flares: a bright gold sweep along the completed row/column.
	for lf in line_flashes:
		var age := float(lf["age"])
		var t2 := clampf(age / 0.75, 0.0, 1.0)
		var a2 := (1.0 - t2) * 0.80
		if str(lf["kind"]) == "row":
			var rr3 := cell_rect(int(lf["idx"]) * GRID)
			draw_rect(Rect2(gr.position.x - 4.0, rr3.position.y - 2.0, gr.size.x + 8.0, rr3.size.y + 4.0), Color(1.0, 0.82, 0.46, a2 * 0.55), false, 2.0)
			for k in range(6):
				var px := gr.position.x + gr.size.x * (float(k) + 0.5) / 6.0
				draw_circle(Vector2(px, rr3.get_center().y), 1.4 + 1.2 * (1.0 - t2), Color(1.0, 0.92, 0.68, a2))
		else:
			var cc2 := cell_rect(int(lf["idx"]))
			draw_rect(Rect2(cc2.position.x - 2.0, gr.position.y - 4.0, cc2.size.x + 4.0, gr.size.y + 8.0), Color(1.0, 0.82, 0.46, a2 * 0.55), false, 2.0)
			for k in range(6):
				var py := gr.position.y + gr.size.y * (float(k) + 0.5) / 6.0
				draw_circle(Vector2(cc2.get_center().x, py), 1.4 + 1.2 * (1.0 - t2), Color(1.0, 0.92, 0.68, a2))

	# Clue engravings above and beside the grid.
	_draw_clue_numbers(gr, cs)

	# Plate completion wash (silver light released across the whole negative).
	if complete_flash > 0.0:
		var cf := complete_flash
		draw_rect(Rect2(gr.position.x - 3.0, gr.position.y - 3.0, gr.size.x + 6.0, gr.size.y + 6.0), Color(1.0, 0.94, 0.76, 0.22 * cf))
		draw_rect(Rect2(gr.position.x - 3.0, gr.position.y - 3.0, gr.size.x + 6.0, gr.size.y + 6.0), Color(1.0, 0.86, 0.56, 0.80 * cf), false, 2.6)

	# Drifting silver particles.
	for p in particles:
		var pa := clampf(float(p["life"]) / maxf(0.01, float(p["max"])), 0.0, 1.0)
		var pc: Color = p["color"]
		var ppos: Vector2 = p["pos"]
		var ps := float(p["size"]) * (0.6 + 0.4 * pa)
		draw_circle(ppos, ps, Color(pc.r, pc.g, pc.b, pa))
		draw_circle(ppos, maxf(0.5, ps * 0.42), Color(1.0, 0.99, 0.94, pa * 0.72))
	if high_contrast:
		draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color(1.0, 0.90, 0.62, 0.92), false, 1.9)