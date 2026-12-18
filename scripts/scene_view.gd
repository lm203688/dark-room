extends Control
## Procedural story stage: six Crosskeys Wharf settings and inked paper-cut
## portraits of the four people who remember the Magdalen Ward fire. Every
## line is drawn in code, lit by the chapter accent against darkroom sepia.

const Data = preload("res://scripts/data.gd")

var left_id := "edith"
var right_id := "gideon"
var active_speaker := ""
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func set_cast(left: String, right: String, speaker: String = "") -> void:
	left_id = left
	right_id = right
	active_speaker = speaker
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	var ch: Dictionary = Data.chapter(chapter_index)
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	draw_rect(Rect2(0, 0, w, h), Color(0.016, 0.014, 0.018, 0.99))
	_draw_stage(w, h, tint, accent)
	draw_rect(Rect2(0, 0, w, h * 0.13), Color(0.008, 0.008, 0.012, 0.42))
	draw_rect(Rect2(0, h * 0.66, w, h * 0.34), Color(0.008, 0.008, 0.012, 0.36))
	var s := clampf(h / 140.0, 0.82, 1.12)
	if left_id == right_id:
		_spot(Vector2(w * 0.30, h * 0.40), s, Color(accent.r, accent.g, accent.b, 0.15))
		_draw_portrait(Vector2(w * 0.30, h * 0.40), s, left_id, true, accent)
	else:
		var lc := Vector2(w * 0.18, h * 0.40)
		var rc := Vector2(w * 0.82, h * 0.40)
		var l_act := active_speaker == left_id
		var r_act := active_speaker == right_id
		if l_act:
			_spot(lc, s, Color(accent.r, accent.g, accent.b, 0.17))
		elif r_act:
			_spot(rc, s, Color(accent.r, accent.g, accent.b, 0.17))
		_draw_portrait(lc, s, left_id, l_act, accent)
		_draw_portrait(rc, s, right_id, r_act, accent)
		if l_act:
			draw_rect(Rect2(w * 0.50, 0, w * 0.50, h * 0.88), Color(0.010, 0.010, 0.014, 0.32))
		elif r_act:
			draw_rect(Rect2(0, 0, w * 0.50, h * 0.88), Color(0.010, 0.010, 0.014, 0.36))
	draw_line(Vector2(0, h - 1.0), Vector2(w, h - 1.0), Color(accent.r, accent.g, accent.b, 0.62), 1.0)
	draw_line(Vector2(0, 0), Vector2(w, 0), Color(accent.r, accent.g, accent.b, 0.44), 1.0)
	draw_line(Vector2(0, 3.0), Vector2(w, 3.0), Color(accent.r, accent.g, accent.b, 0.14), 1.0)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.94, 0.86, 0.68, 0.80), false, 1.5)


func _glow(c: Vector2, r: float, col: Color, steps: int = 3) -> void:
	for k in range(steps):
		draw_circle(c, r * (1.0 - float(k) * 0.26), Color(col.r, col.g, col.b, col.a * (0.34 + float(k) * 0.24)))


func _safelamp(c: Vector2, r: float, accent: Color) -> void:
	var pulse := 0.80 + 0.20 * sin(anim_time * 2.7 if not reduce_motion else 0.0)
	draw_line(c + Vector2(0, -r * 2.4), c + Vector2(0, -r * 0.9), Color(0.12, 0.08, 0.07, 0.95), 1.4)
	_glow(c, r * 6.0, Color(1.0, 0.24, 0.18, 0.11 * pulse), 4)
	draw_colored_polygon(PackedVector2Array([Vector2(c.x - r * 0.8, c.y - r * 0.8), Vector2(c.x + r * 0.8, c.y - r * 0.8), Vector2(c.x + r * 1.15, c.y + r * 0.75), Vector2(c.x - r * 1.15, c.y + r * 0.75)]), Color(1.0, 0.34, 0.24, 0.92 * pulse))
	draw_rect(Rect2(c.x - r * 0.9, c.y - r * 1.05, r * 1.8, r * 0.30), Color(0.14, 0.09, 0.08, 0.98))
	draw_circle(c + Vector2(0, r * 0.05), r * 0.42, Color(1.0, 0.78, 0.58, 0.94 * pulse))
	draw_arc(c, r * 2.1, 0.0, TAU, 20, Color(accent.r, accent.g, accent.b, 0.22 * pulse), 1.0, true)


func _candle(c: Vector2, r: float, col: Color) -> void:
	var flick := 0.76 + 0.24 * sin(anim_time * 3.2 + c.x * 0.07 if not reduce_motion else 0.0)
	_glow(c, r * 5.0, Color(col.r, col.g, col.b, 0.10 * flick), 3)
	draw_rect(Rect2(c.x - r * 0.32, c.y - r * 0.3, r * 0.64, r * 1.6), Color(0.92, 0.86, 0.72, 0.90))
	draw_colored_polygon(PackedVector2Array([Vector2(c.x, c.y - r * 1.5), Vector2(c.x + r * 0.42, c.y - r * 0.25), Vector2(c.x, c.y + r * 0.12), Vector2(c.x - r * 0.42, c.y - r * 0.25)]), Color(1.0, 0.82, 0.48, 0.94 * flick))


func _small_plate(c: Vector2, pw: float, ph: float, col: Color, glow: float = 0.0) -> void:
	if glow > 0.0:
		draw_rect(Rect2(c.x - pw * 0.72, c.y - ph * 0.72, pw * 1.44, ph * 1.44), Color(col.r, col.g, col.b, 0.14 * glow))
	draw_rect(Rect2(c.x - pw * 0.5, c.y - ph * 0.5, pw, ph), Color(0.050, 0.042, 0.044, 0.98))
	draw_rect(Rect2(c.x - pw * 0.5, c.y - ph * 0.5, pw, ph), Color(col.r, col.g, col.b, 0.46 + 0.22 * glow), false, 0.9)
	if glow > 0.0:
		draw_rect(Rect2(c.x - pw * 0.32, c.y - ph * 0.32, pw * 0.64, ph * 0.64), Color(0.90, 0.88, 0.80, 0.32 * glow))


func _draw_stage(w: float, h: float, tint: Color, accent: Color) -> void:
	for i in range(14):
		var t := float(i) / 13.0
		var c := Color(tint.r * 0.55 + 0.012, tint.g * 0.55 + 0.010, tint.b * 0.62 + 0.012).lerp(
			Color(tint.r * 1.65 + 0.050, tint.g * 1.22 + 0.036, tint.b * 1.28 + 0.038), t)
		draw_rect(Rect2(0, h * 0.82 * t / 13.0, w, h * 0.82 / 13.0 + 1.2), c)
	match chapter_index:
		0: _stage_red_lamp(w, h, accent)
		1: _stage_ward(w, h, accent)
		2: _stage_cinder(w, h, accent)
		3: _stage_silver_bath(w, h, accent)
		4: _stage_cellar(w, h, accent)
		_: _stage_wharf(w, h, accent)
	# Floating silver dust and tiny chemical sparks.
	for i in range(22):
		var px := fmod(float(i * 73 + 19), w)
		var speed := 5.0 + (i % 5) * 2.2
		var py := fmod(float(i * 41 + 9) + (anim_time * speed if not reduce_motion else 0.0), h * 0.82)
		var drift := sin(anim_time * 0.9 + i * 1.7) * 6.0 if not reduce_motion else 0.0
		var col := Color(0.92, 0.84, 0.76, 0.14 + (i % 3) * 0.06)
		if i % 7 == 0:
			col = Color(accent.r, accent.g, accent.b, 0.30)
		draw_circle(Vector2(fmod(px + drift + w, w), py), 0.8 + (i % 3) * 0.45, col)


func _stage_red_lamp(w: float, h: float, accent: Color) -> void:
	# The Silverhouse darkroom: shelving, drying line, red safelamp.
	draw_rect(Rect2(w * 0.02, h * 0.08, w * 0.20, h * 0.68), Color(0.040, 0.028, 0.032, 0.97))
	draw_rect(Rect2(w * 0.02, h * 0.08, w * 0.20, h * 0.68), Color(0.52, 0.34, 0.24, 0.34), false, 1.0)
	for r in range(4):
		var sy := h * (0.16 + r * 0.155)
		draw_line(Vector2(w * 0.03, sy), Vector2(w * 0.21, sy), Color(0.48, 0.34, 0.24, 0.55), 1.4)
		for k in range(4):
			var bx := w * (0.052 + k * 0.041)
			var bh := h * (0.060 + ((r * 3 + k * 2) % 3) * 0.012)
			draw_rect(Rect2(bx, sy - bh, w * 0.026, bh), Color(0.10 + (k % 2) * 0.03, 0.06, 0.045, 0.95))
			draw_rect(Rect2(bx, sy - bh, w * 0.026, bh), Color(0.72, 0.48, 0.32, 0.38), false, 0.7)
	# Drying line with six plates.
	draw_line(Vector2(w * 0.27, h * 0.16), Vector2(w * 0.70, h * 0.20), Color(0.60, 0.44, 0.30, 0.52), 1.2, true)
	for k in range(6):
		var t := float(k) / 5.0
		var px := w * (0.31 + t * 0.35)
		var py := h * (0.175 + t * 0.035) + h * 0.060
		var sway := sin(anim_time * 1.1 + k if not reduce_motion else 0.0) * 0.6
		_small_plate(Vector2(px + sway, py), w * 0.050, h * 0.115, accent, 0.72 if k < 3 else 0.20)
	# Hanging red safelamp.
	_safelamp(Vector2(w * 0.60, h * 0.30), minf(w, h) * 0.048, accent)
	# Developing bench with three trays at the right.
	draw_rect(Rect2(w * 0.72, h * 0.66, w * 0.26, h * 0.06), Color(0.050, 0.036, 0.035, 0.98))
	for k in range(3):
		var tx := w * (0.742 + k * 0.076)
		draw_rect(Rect2(tx, h * 0.625, w * 0.062, h * 0.040), Color(0.10, 0.15, 0.15, 0.94))
		draw_rect(Rect2(tx, h * 0.625, w * 0.062, h * 0.040), Color(0.64, 0.78, 0.74, 0.42), false, 0.8)
	# Red volumetric spill.
	draw_colored_polygon(PackedVector2Array([Vector2(w * 0.60, h * 0.30), Vector2(w * 0.86, h * 0.70), Vector2(w * 0.38, h * 0.70)]), Color(1.0, 0.24, 0.18, 0.035))


func _stage_ward(w: float, h: float, accent: Color) -> void:
	# Ruined Magdalen Ward corridor: round cross window, arches, empty crib.
	var moon := Vector2(w * 0.50, h * 0.26)
	draw_circle(moon, minf(w, h) * 0.25, Color(accent.r, accent.g, accent.b, 0.07))
	draw_circle(moon, minf(w, h) * 0.17, Color(0.050, 0.070, 0.100, 0.97))
	draw_arc(moon, minf(w, h) * 0.17, 0.0, TAU, 30, Color(accent.r, accent.g, accent.b, 0.62), 1.6, true)
	draw_arc(moon, minf(w, h) * 0.13, 0.0, TAU, 26, Color(accent.r, accent.g, accent.b, 0.34), 1.0, true)
	for k in range(4):
		var a := float(k) * PI * 0.5 + PI * 0.25
		draw_line(moon + Vector2(cos(a), sin(a)) * minf(w, h) * 0.04, moon + Vector2(cos(a), sin(a)) * minf(w, h) * 0.165, Color(0.07, 0.09, 0.12, 0.92), 1.6)
	draw_line(moon + Vector2(-minf(w, h) * 0.15, 0), moon + Vector2(minf(w, h) * 0.15, 0), Color(0.07, 0.09, 0.12, 0.92), 1.6)
	draw_line(moon + Vector2(0, -minf(w, h) * 0.15), moon + Vector2(0, minf(w, h) * 0.15), Color(0.07, 0.09, 0.12, 0.92), 1.6)
	# Light shafts falling from the window.
	draw_colored_polygon(PackedVector2Array([Vector2(w * 0.42, h * 0.38), Vector2(w * 0.58, h * 0.38), Vector2(w * 0.74, h * 0.82), Vector2(w * 0.26, h * 0.82)]), Color(accent.r, accent.g, accent.b, 0.045))
	# Brick corridor arches receding left and right.
	for side in [0.0, 1.0]:
		for k in range(3):
			var ax := w * (0.02 + k * 0.085) if side == 0.0 else w * (0.98 - k * 0.085)
			var aw := w * 0.16
			var ah := h * (0.56 - k * 0.055)
			var ah_rect := Rect2(ax - aw * 0.5 if side == 0.0 else ax - aw * 0.5, h * 0.72 - ah, aw, ah)
			draw_rect(ah_rect, Color(0.030, 0.038, 0.052, 0.84))
			draw_arc(Vector2(ah_rect.get_center().x, h * 0.72 - ah), aw * 0.5, PI, TAU, 20, Color(0.26, 0.32, 0.42, 0.44), 1.4, true)
			draw_line(Vector2(ah_rect.position.x, h * 0.72 - ah), Vector2(ah_rect.position.x, h * 0.72), Color(0.26, 0.32, 0.42, 0.34), 1.0)
			draw_line(Vector2(ah_rect.end.x, h * 0.72 - ah), Vector2(ah_rect.end.x, h * 0.72), Color(0.26, 0.32, 0.42, 0.34), 1.0)
	# Floor tiles and an empty crib silhouette.
	for k in range(5):
		var fy := h * (0.66 + k * 0.032)
		draw_line(Vector2(w * 0.12, fy), Vector2(w * 0.88, fy), Color(0.42, 0.48, 0.56, 0.14), 1.0)
	var cx := w * 0.70
	var cy := h * 0.64
	draw_rect(Rect2(cx - 24.0, cy, 48.0, 18.0), Color(0.035, 0.042, 0.052, 0.96))
	draw_rect(Rect2(cx - 26.0, cy - 14.0, 52.0, 4.0), Color(0.045, 0.054, 0.064, 0.98))
	for k in range(5):
		draw_line(Vector2(cx - 21.0 + k * 10.5, cy - 12.0), Vector2(cx - 21.0 + k * 10.5, cy + 16.0), Color(0.30, 0.36, 0.44, 0.72), 1.2)
	draw_rect(Rect2(cx - 22.0, cy + 18.0, 44.0, 2.4), Color(0.30, 0.36, 0.44, 0.55))
	# Falling ash motes.
	for k in range(10):
		var ax2 := fmod(float(k * 97 + 23) + anim_time * 3.0 if not reduce_motion else k * 37.0, w)
		var ay2 := fmod(float(k * 53 + 11) + anim_time * (6.0 + k * 0.8) if not reduce_motion else k * 19.0, h * 0.8)
		draw_circle(Vector2(ax2, ay2), 1.0 + (k % 2) * 0.4, Color(0.78, 0.82, 0.90, 0.26))


func _stage_cinder(w: float, h: float, accent: Color) -> void:
	# Burnt nursery: black rafters, hanging lamp bracket, embers and smoke.
	for i in range(6):
		var x0 := w * (0.06 + i * 0.165)
		draw_line(Vector2(x0, 0.0), Vector2(x0 + w * 0.06, h * 0.42), Color(0.030, 0.020, 0.016, 0.96), maxf(2.6, h * 0.020))
		draw_line(Vector2(x0 + w * 0.06, h * 0.42), Vector2(x0 - w * 0.03, h * 0.76), Color(0.032, 0.022, 0.018, 0.92), maxf(2.0, h * 0.014))
	# Broken window frames with ember light behind.
	for k in range(2):
		var wx := w * (0.70 + k * 0.13)
		var wy := h * 0.18
		draw_rect(Rect2(wx, wy, w * 0.09, h * 0.26), Color(0.14, 0.055, 0.020, 0.96))
		draw_rect(Rect2(wx, wy, w * 0.09, h * 0.26), Color(accent.r, accent.g, accent.b, 0.60), false, 1.4)
		draw_line(Vector2(wx + w * 0.045, wy), Vector2(wx + w * 0.045, wy + h * 0.26), Color(0.030, 0.020, 0.016, 0.94), 2.0)
		draw_line(Vector2(wx, wy + h * 0.13), Vector2(wx + w * 0.09, wy + h * 0.13), Color(0.030, 0.020, 0.016, 0.94), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(wx + w * 0.02, wy + h * 0.26), Vector2(wx + w * 0.08, wy + h * 0.26), Vector2(wx + w * 0.13, h * 0.76), Vector2(wx + w * 0.02, h * 0.76)]), Color(1.0, 0.50, 0.18, 0.055))
	# Black iron lamp bracket at the corner and a broken chain on the door.
	draw_line(Vector2(w * 0.24, h * 0.12), Vector2(w * 0.24, h * 0.27), Color(0.08, 0.06, 0.05, 0.98), 2.2)
	draw_line(Vector2(w * 0.24, h * 0.27), Vector2(w * 0.30, h * 0.29), Color(0.08, 0.06, 0.05, 0.98), 2.2)
	draw_circle(Vector2(w * 0.30, h * 0.30), 5.0, Color(0.14, 0.08, 0.05, 0.98))
	draw_arc(Vector2(w * 0.30, h * 0.30), 9.0, 0.0, TAU, 16, Color(accent.r, accent.g, accent.b, 0.48), 1.2, true)
	# Door with chain.
	draw_rect(Rect2(w * 0.10, h * 0.30, w * 0.15, h * 0.48), Color(0.036, 0.024, 0.020, 0.98))
	draw_rect(Rect2(w * 0.10, h * 0.30, w * 0.15, h * 0.48), Color(0.46, 0.28, 0.16, 0.44), false, 1.2)
	for k in range(6):
		var lx := w * (0.115 + k * 0.023)
		var ly := h * (0.36 + k * 0.026)
		draw_arc(Vector2(lx, ly), 4.4, 0.0, TAU, 12, Color(0.34, 0.28, 0.24, 0.92), 1.5, true)
	# Smoke ribbons.
	for k in range(5):
		var t := fmod(anim_time * 0.030 + k * 0.19 if not reduce_motion else k * 0.19, 1.0)
		var sx := w * (0.30 + k * 0.13) + sin(anim_time * 0.8 + k * 1.3) * 8.0
		var sy := h * (0.66 - t * 0.52)
		for j in range(4):
			draw_circle(Vector2(sx + j * 5.0, sy - j * 7.0), 10.0 + j * 2.5 + t * 10.0, Color(0.16, 0.12, 0.10, 0.075 * (1.0 - t)))
	# Floor ash glow and scattered embers.
	for k in range(18):
		var ex := fmod(float(k * 67 + 13), w)
		var ey := h * (0.70 + ((k * 11) % 6) * 0.020)
		var pulse := 0.5 + 0.5 * sin(anim_time * 2.4 + k if not reduce_motion else 0.0)
		draw_circle(Vector2(ex, ey), 1.0 + (k % 3) * 0.4, Color(1.0, 0.48, 0.18, 0.26 + 0.28 * pulse))


func _stage_silver_bath(w: float, h: float, accent: Color) -> void:
	# Ward archive: shelves of ledgers, steel table with silver bath, hanging bulb.
	for r in range(4):
		var sy := h * (0.16 + r * 0.145)
		draw_line(Vector2(w * 0.02, sy), Vector2(w * 0.40, sy), Color(0.34, 0.30, 0.26, 0.64), 1.4)
		for k in range(6):
			var bw := w * (0.028 + ((r + k) % 3) * 0.010)
			var bh := h * (0.085 + ((k * 3 + r) % 3) * 0.010)
			var bx := w * (0.035 + k * 0.060)
			var col := Color(0.10, 0.11, 0.10, 0.96) if (r + k) % 2 == 0 else Color(0.12, 0.09, 0.07, 0.96)
			draw_rect(Rect2(bx, sy - bh, bw, bh), col)
			draw_rect(Rect2(bx, sy - bh, bw, bh), Color(0.66, 0.54, 0.36, 0.42), false, 0.7)
			draw_line(Vector2(bx + bw * 0.2, sy - bh * 0.65), Vector2(bx + bw * 0.8, sy - bh * 0.65), Color(0.76, 0.66, 0.48, 0.42), 0.8)
	# Hanging bulb and light cone.
	var bulb := Vector2(w * 0.62, h * 0.20)
	draw_line(Vector2(w * 0.62, 0), Vector2(w * 0.62, h * 0.16), Color(0.08, 0.07, 0.06, 0.92), 1.4)
	_glow(bulb, minf(w, h) * 0.20, Color(accent.r, accent.g, accent.b, 0.12), 4)
	draw_circle(bulb, 4.2, Color(0.94, 0.92, 0.78, 0.94))
	draw_colored_polygon(PackedVector2Array([Vector2(w * 0.61, h * 0.20), Vector2(w * 0.63, h * 0.20), Vector2(w * 0.84, h * 0.80), Vector2(w * 0.44, h * 0.80)]), Color(accent.r, accent.g, accent.b, 0.045))
	# Steel table with two trays.
	draw_rect(Rect2(w * 0.44, h * 0.64, w * 0.48, h * 0.05), Color(0.075, 0.085, 0.085, 0.98))
	draw_rect(Rect2(w * 0.44, h * 0.64, w * 0.48, h * 0.05), Color(0.62, 0.68, 0.66, 0.44), false, 1.0)
	draw_rect(Rect2(w * 0.48, h * 0.69, w * 0.03, h * 0.13), Color(0.050, 0.060, 0.060, 0.98))
	draw_rect(Rect2(w * 0.85, h * 0.69, w * 0.03, h * 0.13), Color(0.050, 0.060, 0.060, 0.98))
	for k in range(2):
		var tx := w * (0.49 + k * 0.21)
		draw_rect(Rect2(tx, h * 0.585, w * 0.18, h * 0.058), Color(0.070, 0.115, 0.112, 0.96))
		draw_rect(Rect2(tx, h * 0.585, w * 0.18, h * 0.058), Color(accent.r, accent.g, accent.b, 0.58), false, 1.2)
		var ripple := 0.5 + 0.5 * sin(anim_time * 1.8 + k * 1.4 if not reduce_motion else 0.0)
		draw_line(Vector2(tx + w * 0.02, h * 0.607), Vector2(tx + w * 0.16, h * 0.607), Color(0.86, 0.96, 0.90, 0.30 + 0.20 * ripple), 1.2, true)
		draw_rect(Rect2(tx + w * 0.055, h * 0.566, w * 0.070, h * 0.036), Color(0.52, 0.62, 0.62, 0.54))
		draw_rect(Rect2(tx + w * 0.055, h * 0.566, w * 0.070, h * 0.036), Color(0.92, 0.94, 0.88, 0.60), false, 0.8)
	# Paper sheets and fixing bath crock.
	draw_rect(Rect2(w * 0.42, h * 0.60, w * 0.07, h * 0.045), Color(0.86, 0.82, 0.72, 0.78))
	draw_circle(Vector2(w * 0.46, h * 0.615), 2.2, Color(0.58, 0.20, 0.18, 0.86))
	draw_rect(Rect2(w * 0.86, h * 0.53, w * 0.055, h * 0.105), Color(0.20, 0.12, 0.07, 0.96))
	draw_rect(Rect2(w * 0.86, h * 0.53, w * 0.055, h * 0.105), Color(0.68, 0.52, 0.32, 0.54), false, 0.9)


func _stage_cellar(w: float, h: float, accent: Color) -> void:
	# Brick plate vault: vaulted ribs, shelves of negative tins, iron door.
	draw_rect(Rect2(0, h * 0.12, w, h * 0.68), Color(0.030, 0.024, 0.036, 0.95))
	for k in range(4):
		var rx := w * (0.12 + k * 0.255)
		draw_arc(Vector2(rx, h * 0.66), w * 0.15, PI, TAU, 24, Color(0.18, 0.15, 0.20, 0.72), maxf(1.4, h * 0.014), true)
	for r in range(3):
		var sy := h * (0.40 + r * 0.12)
		draw_line(Vector2(w * 0.02, sy), Vector2(w * 0.28, sy), Color(0.32, 0.24, 0.22, 0.66), 1.4)
		draw_line(Vector2(w * 0.72, sy), Vector2(w * 0.98, sy), Color(0.32, 0.24, 0.22, 0.66), 1.4)
		for k in range(5):
			var bx := w * (0.035 + k * 0.047)
			draw_rect(Rect2(bx, sy - h * 0.080, w * 0.036, h * 0.080), Color(0.065, 0.060, 0.072, 0.98))
			draw_rect(Rect2(bx, sy - h * 0.080, w * 0.036, h * 0.080), Color(0.64, 0.50, 0.40, 0.38), false, 0.7)
			draw_circle(Vector2(bx + w * 0.018, sy - h * 0.040), w * 0.011, Color(0.14, 0.12, 0.14, 0.98))
			var bx2 := w * (0.745 + k * 0.047)
			draw_rect(Rect2(bx2, sy - h * 0.080, w * 0.036, h * 0.080), Color(0.065, 0.060, 0.072, 0.98))
			draw_rect(Rect2(bx2, sy - h * 0.080, w * 0.036, h * 0.080), Color(0.64, 0.50, 0.40, 0.38), false, 0.7)
			draw_circle(Vector2(bx2 + w * 0.018, sy - h * 0.040), w * 0.011, Color(0.14, 0.12, 0.14, 0.98))
	# Iron door at the back, warm glow leaking beneath.
	var dx := w * 0.39
	var dw := w * 0.22
	var dy := h * 0.22
	var dh := h * 0.54
	draw_rect(Rect2(dx, dy, dw, dh), Color(0.055, 0.048, 0.052, 0.99))
	draw_rect(Rect2(dx, dy, dw, dh), Color(0.44, 0.36, 0.30, 0.62), false, 2.0)
	draw_rect(Rect2(dx + dw * 0.10, dy + dh * 0.08, dw * 0.80, dh * 0.28), Color(0.036, 0.032, 0.036, 0.98))
	draw_rect(Rect2(dx + dw * 0.10, dy + dh * 0.08, dw * 0.80, dh * 0.28), Color(0.40, 0.32, 0.28, 0.40), false, 1.0)
	for k in range(4):
		draw_circle(Vector2(dx + dw * (0.15 + k * 0.24), dy + dh * 0.48), 2.2, Color(0.56, 0.46, 0.34, 0.88))
	draw_circle(Vector2(dx + dw * 0.84, dy + dh * 0.56), 4.0, Color(0.58, 0.48, 0.34, 0.92))
	var leak := 0.55 + 0.25 * sin(anim_time * 1.8 if not reduce_motion else 0.0)
	draw_line(Vector2(dx + 3.0, dy + dh - 2.0), Vector2(dx + dw - 3.0, dy + dh - 2.0), Color(1.0, 0.52, 0.34, 0.70 * leak), 2.2, true)
	draw_colored_polygon(PackedVector2Array([Vector2(dx + 4.0, dy + dh), Vector2(dx + dw - 4.0, dy + dh), Vector2(dx + dw + w * 0.06, h * 0.82), Vector2(dx - w * 0.06, h * 0.82)]), Color(1.0, 0.40, 0.28, 0.06 * leak))
	# Hanging lamp at upper right.
	_candle(Vector2(w * 0.70, h * 0.25), minf(w, h) * 0.032, Color(0.94, 0.58, 0.82))


func _stage_wharf(w: float, h: float, accent: Color) -> void:
	# Dawn Loading Arm: river horizon, crane, plates hanging like bunting, crowd.
	for i in range(10):
		var t := float(i) / 9.0
		var c := Color(0.045, 0.050, 0.085).lerp(Color(0.76, 0.42, 0.24), t * t)
		draw_rect(Rect2(0, h * 0.08 + h * 0.40 * t, w, h * 0.04 + 1.0), Color(c.r, c.g, c.b, 0.94))
	var sun := Vector2(w * 0.70, h * 0.40)
	_glow(sun, minf(w, h) * 0.24, Color(1.0, 0.68, 0.38, 0.22), 4)
	draw_circle(sun, minf(w, h) * 0.070, Color(1.0, 0.84, 0.58, 0.94))
	# River band with sun path.
	draw_rect(Rect2(0, h * 0.48, w, h * 0.24), Color(0.055, 0.060, 0.090, 0.98))
	for k in range(6):
		var ry := h * (0.495 + k * 0.030)
		var rw := w * (0.030 + k * 0.010) * (0.74 + 0.26 * sin(anim_time * 1.5 + k if not reduce_motion else 0.0))
		draw_line(Vector2(sun.x - rw, ry), Vector2(sun.x + rw, ry), Color(1.0, 0.76, 0.50, 0.32 - k * 0.032), 1.8, true)
	# Loading Arm crane and winch on the quay.
	draw_rect(Rect2(0, h * 0.67, w, h * 0.16), Color(0.035, 0.030, 0.036, 0.99))
	draw_line(Vector2(w * 0.16, h * 0.67), Vector2(w * 0.16, h * 0.16), Color(0.052, 0.042, 0.044, 0.99), maxf(4.0, h * 0.024))
	draw_line(Vector2(w * 0.05, h * 0.22), Vector2(w * 0.52, h * 0.32), Color(0.058, 0.046, 0.048, 0.99), maxf(3.4, h * 0.020))
	draw_line(Vector2(w * 0.16, h * 0.16), Vector2(w * 0.52, h * 0.32), Color(0.20, 0.16, 0.15, 0.80), 1.6, true)
	draw_line(Vector2(w * 0.52, h * 0.32), Vector2(w * 0.52, h * 0.58), Color(0.56, 0.44, 0.32, 0.72), 1.4, true)
	draw_circle(Vector2(w * 0.34, h * 0.67), minf(w, h) * 0.052, Color(0.036, 0.030, 0.036, 0.99))
	draw_circle(Vector2(w * 0.34, h * 0.67), minf(w, h) * 0.034, Color(0.52, 0.40, 0.26, 0.82))
	# Twenty-four bright plates strung across the top like bunting.
	draw_line(Vector2(w * 0.03, h * 0.12), Vector2(w * 0.97, h * 0.16), Color(0.62, 0.52, 0.38, 0.60), 1.2, true)
	for k in range(12):
		var t2 := float(k) / 11.0
		var px := w * (0.055 + t2 * 0.87)
		var py := h * (0.125 + t2 * 0.038) + h * 0.060
		var glow := 0.60 + 0.30 * sin(anim_time * 2.0 + k * 0.8 if not reduce_motion else 0.0)
		_small_plate(Vector2(px, py), w * 0.036, h * 0.080, Color(1.0, 0.78, 0.48), glow)
	# Crowd lanterns along the quay.
	for k in range(9):
		var lx := w * (0.05 + k * 0.108)
		var ly := h * (0.68 - (k % 2) * 0.014)
		_candle(Vector2(lx, ly), minf(w, h) * 0.020, Color(1.0, 0.72, 0.40))
		draw_circle(Vector2(lx, ly + 6.0), 5.0, Color(0.030, 0.026, 0.032, 0.96))
	# One central figure with the last plate raised.
	var fx := w * 0.56
	draw_rect(Rect2(fx - 6.0, h * 0.58, 12.0, h * 0.13), Color(0.036, 0.028, 0.038, 0.98))
	draw_circle(Vector2(fx, h * 0.555), 6.5, Color(0.82, 0.64, 0.52, 0.96))
	draw_rect(Rect2(fx - 13.0, h * 0.46, 18.0, h * 0.075), Color(0.96, 0.90, 0.76, 0.94))
	draw_rect(Rect2(fx - 13.0, h * 0.46, 18.0, h * 0.075), Color(1.0, 0.84, 0.52, 0.76), false, 1.2)
	_glow(Vector2(fx - 4.0, h * 0.495), minf(w, h) * 0.20, Color(1.0, 0.82, 0.52, 0.14), 4)


func _spot(center: Vector2, s: float, color: Color) -> void:
	for k in range(3):
		draw_circle(center + Vector2(0, -4.0 * s), (52.0 - k * 10.0) * s, Color(color.r, color.g, color.b, 0.10 + k * 0.05))


func _draw_portrait(center: Vector2, s: float, cid: String, active: bool, accent: Color) -> void:
	var ch: Dictionary = Data.CHARACTERS.get(cid, {})
	if ch.is_empty():
		return
	var coat: Color = ch["coat"]
	var skin: Color = ch["skin"]
	var hair: Color = ch["hair"]
	var hat: Color = ch["hat"]
	var pcol: Color = ch["color"]
	if not active:
		coat = coat.darkened(0.36)
		skin = skin.darkened(0.28)
		hair = hair.darkened(0.30)
		hat = hat.darkened(0.36)
	var cx := center.x
	var cy := center.y
	# Coat, lapels and neck.
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 31.0 * s, cy + 60.0 * s), Vector2(cx - 22.0 * s, cy + 20.0 * s),
		Vector2(cx - 8.0 * s, cy + 11.0 * s), Vector2(cx + 8.0 * s, cy + 11.0 * s),
		Vector2(cx + 22.0 * s, cy + 20.0 * s), Vector2(cx + 31.0 * s, cy + 60.0 * s),
	]), coat)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 9.0 * s, cy + 13.0 * s), Vector2(cx, cy + 36.0 * s), Vector2(cx - 18.0 * s, cy + 26.0 * s),
	]), coat.lightened(0.14))
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx + 9.0 * s, cy + 13.0 * s), Vector2(cx, cy + 36.0 * s), Vector2(cx + 18.0 * s, cy + 26.0 * s),
	]), coat.lightened(0.14))
	draw_rect(Rect2(cx - 5.0 * s, cy + 7.0 * s, 10.0 * s, 10.0 * s), skin.darkened(0.10))
	draw_circle(Vector2(cx, cy - 5.0 * s), 15.0 * s, skin)
	draw_circle(Vector2(cx - 12.0 * s, cy - 4.0 * s), 3.2 * s, skin.darkened(0.08))
	draw_circle(Vector2(cx + 12.0 * s, cy - 4.0 * s), 3.2 * s, skin.darkened(0.08))
	# Eyes, brows, nose, mouth.
	var eye_y := cy - 7.0 * s
	for side in [-1.0, 1.0]:
		var ex: float = cx + float(side) * 5.6 * s
		draw_circle(Vector2(ex, eye_y), 1.8 * s, Color(0.98, 0.96, 0.90, 0.92))
		draw_circle(Vector2(ex + float(side) * 0.2 * s, eye_y), 1.0 * s, Color(0.16, 0.12, 0.10, 0.98))
		draw_line(Vector2(ex - 2.6 * s, eye_y - 3.3 * s), Vector2(ex + 2.6 * s, eye_y - 3.1 * s), hair.darkened(0.18), 1.1 * s, true)
	draw_line(Vector2(cx, eye_y + 1.0 * s), Vector2(cx - 1.2 * s, eye_y + 6.0 * s), skin.darkened(0.22), 1.0 * s, true)
	draw_line(Vector2(cx - 3.6 * s, cy + 3.2 * s), Vector2(cx + 3.6 * s, cy + 3.2 * s), Color(0.36, 0.15, 0.14, 0.85), 1.2 * s, true)
	match cid:
		"edith":
			# Copper hair pinned up, a red glass slide at the collar and brass loupe.
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 17.0 * s, cy - 6.0 * s), Vector2(cx - 15.0 * s, cy - 27.0 * s),
				Vector2(cx + 3.0 * s, cy - 32.0 * s), Vector2(cx + 18.0 * s, cy - 22.0 * s),
				Vector2(cx + 16.0 * s, cy - 5.0 * s), Vector2(cx + 12.0 * s, cy - 17.0 * s),
				Vector2(cx - 11.0 * s, cy - 16.0 * s),
			]), hair)
			draw_circle(Vector2(cx + 15.0 * s, cy - 18.0 * s), 6.4 * s, hair.darkened(0.10))
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 15.0 * s, cy - 5.0 * s), Vector2(cx - 19.0 * s, cy + 14.0 * s), Vector2(cx - 12.0 * s, cy + 7.0 * s)]), hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx + 15.0 * s, cy - 5.0 * s), Vector2(cx + 18.0 * s, cy + 11.0 * s), Vector2(cx + 12.0 * s, cy + 5.0 * s)]), hair)
			# Red safelight reflection on her left cheek.
			draw_circle(Vector2(cx - 9.0 * s, cy - 2.0 * s), 3.2 * s, Color(1.0, 0.44, 0.32, 0.16))
			# Brass loupe on a ribbon.
			draw_line(Vector2(cx - 9.0 * s, cy + 14.0 * s), Vector2(cx, cy + 25.0 * s), Color(0.86, 0.66, 0.34, 0.85), 1.2 * s, true)
			draw_arc(Vector2(cx, cy + 29.0 * s), 4.2 * s, 0.0, TAU, 16, Color(0.88, 0.70, 0.38, 0.95), 1.8 * s, true)
			draw_circle(Vector2(cx, cy + 29.0 * s), 2.8 * s, Color(0.46, 0.68, 0.72, 0.72))
			# Darkroom apron strap.
			draw_line(Vector2(cx - 15.0 * s, cy + 22.0 * s), Vector2(cx - 9.0 * s, cy + 42.0 * s), Color(0.30, 0.12, 0.10, 0.72), 1.6 * s, true)
		"gideon":
			# Flat cap, white side hair and stubble, printer's apron and ink-stained fingers.
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 18.0 * s, cy - 14.0 * s), Vector2(cx - 12.0 * s, cy - 27.0 * s), Vector2(cx + 13.0 * s, cy - 26.0 * s), Vector2(cx + 16.0 * s, cy - 12.0 * s), Vector2(cx, cy - 9.0 * s)]), hat)
			draw_line(Vector2(cx - 16.0 * s, cy - 13.0 * s), Vector2(cx + 16.0 * s, cy - 13.0 * s), hat.lightened(0.20), 1.6 * s, true)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 15.0 * s, cy - 6.0 * s), Vector2(cx - 16.0 * s, cy + 4.0 * s), Vector2(cx - 10.0 * s, cy + 1.0 * s)]), hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx + 15.0 * s, cy - 6.0 * s), Vector2(cx + 16.0 * s, cy + 4.0 * s), Vector2(cx + 10.0 * s, cy + 1.0 * s)]), hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 10.0 * s, cy + 3.5 * s), Vector2(cx + 10.0 * s, cy + 3.5 * s), Vector2(cx + 7.0 * s, cy + 16.0 * s), Vector2(cx, cy + 21.0 * s), Vector2(cx - 7.0 * s, cy + 16.0 * s)]), hair)
			draw_rect(Rect2(cx - 11.0 * s, cy + 10.0 * s, 22.0 * s, 5.0 * s), Color(0.26, 0.30, 0.28, 0.95))
			draw_line(Vector2(cx - 10.0 * s, cy + 24.0 * s), Vector2(cx - 4.0 * s, cy + 48.0 * s), Color(0.20, 0.25, 0.24, 0.88), 3.2 * s, true)
			draw_line(Vector2(cx + 10.0 * s, cy + 24.0 * s), Vector2(cx + 4.0 * s, cy + 48.0 * s), Color(0.20, 0.25, 0.24, 0.88), 3.2 * s, true)
			# Ink smudge on the jaw.
			draw_circle(Vector2(cx + 9.0 * s, cy + 1.0 * s), 2.4 * s, Color(0.08, 0.10, 0.12, 0.44))
		"hester":
			# Severe dark bun, round spectacles, white collar, Stillborn Ledger at her shoulder.
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 17.0 * s, cy - 8.0 * s), Vector2(cx - 13.0 * s, cy - 26.0 * s), Vector2(cx + 12.0 * s, cy - 27.0 * s), Vector2(cx + 17.0 * s, cy - 8.0 * s), Vector2(cx + 13.0 * s, cy - 16.0 * s), Vector2(cx - 13.0 * s, cy - 16.0 * s)]), hair)
			draw_circle(Vector2(cx + 15.0 * s, cy - 7.0 * s), 6.2 * s, hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 15.0 * s, cy - 5.0 * s), Vector2(cx - 15.5 * s, cy + 8.0 * s), Vector2(cx - 12.0 * s, cy + 3.0 * s)]), hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx + 15.0 * s, cy - 5.0 * s), Vector2(cx + 15.5 * s, cy + 8.0 * s), Vector2(cx + 12.0 * s, cy + 3.0 * s)]), hair)
			for side in [-1.0, 1.0]:
				var gcx: float = cx + float(side) * 5.6 * s
				draw_arc(Vector2(gcx, eye_y), 3.9 * s, 0.0, TAU, 16, Color(0.84, 0.90, 0.84, 0.92), 1.1 * s, true)
			draw_line(Vector2(cx - 1.7 * s, eye_y), Vector2(cx + 1.7 * s, eye_y), Color(0.84, 0.90, 0.84, 0.92), 1.0 * s, true)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 7.0 * s, cy + 11.0 * s), Vector2(cx, cy + 19.0 * s), Vector2(cx + 7.0 * s, cy + 11.0 * s), Vector2(cx + 5.0 * s, cy + 25.0 * s), Vector2(cx - 5.0 * s, cy + 25.0 * s)]), Color(0.92, 0.94, 0.90, 0.95))
			draw_circle(Vector2(cx, cy + 27.0 * s), 2.2 * s, Color(0.48, 0.78, 0.72, 0.95))
			# Leather ledger held at her shoulder.
			draw_rect(Rect2(cx + 16.0 * s, cy + 26.0 * s, 15.0 * s, 21.0 * s), Color(0.20, 0.13, 0.10, 0.98))
			draw_rect(Rect2(cx + 16.0 * s, cy + 26.0 * s, 15.0 * s, 21.0 * s), Color(0.74, 0.58, 0.34, 0.72), false, 1.1)
			draw_line(Vector2(cx + 18.5 * s, cy + 31.0 * s), Vector2(cx + 28.5 * s, cy + 31.0 * s), Color(0.90, 0.80, 0.58, 0.74), 0.9 * s, true)
			draw_line(Vector2(cx + 18.5 * s, cy + 35.0 * s), Vector2(cx + 26.5 * s, cy + 35.0 * s), Color(0.90, 0.80, 0.58, 0.62), 0.9 * s, true)
		"aurelian":
			# Silver hair, tall hat, white collar, cravat, gold watch-chain and trust ring.
			draw_rect(Rect2(cx - 12.0 * s, cy - 40.0 * s, 24.0 * s, 24.0 * s), hat)
			draw_rect(Rect2(cx - 19.0 * s, cy - 18.0 * s, 38.0 * s, 4.0 * s), hat.darkened(0.25))
			draw_rect(Rect2(cx - 12.0 * s, cy - 29.0 * s, 24.0 * s, 3.2 * s), Color(0.46, 0.34, 0.18, 0.94))
			draw_line(Vector2(cx - 15.0 * s, cy - 12.0 * s), Vector2(cx + 15.0 * s, cy - 12.0 * s), hat.lightened(0.20), 1.4 * s, true)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 15.0 * s, cy - 4.0 * s), Vector2(cx - 15.0 * s, cy + 4.0 * s), Vector2(cx - 11.0 * s, cy + 1.0 * s)]), hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx + 15.0 * s, cy - 4.0 * s), Vector2(cx + 15.0 * s, cy + 4.0 * s), Vector2(cx + 11.0 * s, cy + 1.0 * s)]), hair)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 8.0 * s, cy + 11.0 * s), Vector2(cx, cy + 18.0 * s), Vector2(cx + 8.0 * s, cy + 11.0 * s), Vector2(cx + 6.0 * s, cy + 25.0 * s), Vector2(cx - 6.0 * s, cy + 25.0 * s)]), Color(0.92, 0.90, 0.84, 0.95))
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 2.0 * s, cy + 18.0 * s), Vector2(cx + 2.0 * s, cy + 18.0 * s), Vector2(cx, cy + 30.0 * s)]), Color(0.48, 0.12, 0.14, 0.94))
			# Gold watch chain across the waistcoat.
			draw_arc(Vector2(cx + 15.0 * s, cy + 32.0 * s), 5.0 * s, -0.5, 1.8, 10, Color(0.94, 0.78, 0.42, 0.92), 1.3 * s, true)
			draw_circle(Vector2(cx - 17.0 * s, cy + 34.0 * s), 2.6 * s, Color(0.94, 0.76, 0.40, 0.92))
			draw_circle(Vector2(cx - 17.0 * s, cy + 34.0 * s), 1.2 * s, Color(0.30, 0.12, 0.14, 0.92))
			# Silver sideburns and a thin cruel smile line.
			draw_line(Vector2(cx - 4.6 * s, cy + 3.4 * s), Vector2(cx + 4.6 * s, cy + 2.4 * s), Color(0.32, 0.14, 0.13, 0.86), 1.1 * s, true)
	if active:
		draw_arc(Vector2(cx, cy - 5.0 * s), 15.0 * s, -2.4, -0.7, 14, Color(pcol.r, pcol.g, pcol.b, 0.62), 1.5 * s, true)
		draw_line(Vector2(cx - 28.0 * s, cy + 58.0 * s), Vector2(cx + 28.0 * s, cy + 58.0 * s), Color(accent.r, accent.g, accent.b, 0.50), 1.2 * s, true)