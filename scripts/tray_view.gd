extends Control
## Developing tray beneath the plate: fourteen silver pips for the seven rows
## and seven columns, a rippling chemical bath and the plate's one rule.
## Non-interactive.

const Data = preload("res://scripts/data.gd")
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")
const FONT_SERIF = preload("res://assets/fonts/DejaVuSerif-Italic.ttf")

var state: RefCounted = null
var accent := Color(0.98, 0.48, 0.34)
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var hint_color := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func clear_hint() -> void:
	hint_color = -1
	queue_redraw()


func _draw() -> void:
	if size.x < 20.0:
		return
	var w := size.x
	var h := size.y
	var pulse := 0.5 + 0.5 * sin(anim_time * 2.2 if not reduce_motion else 0.0)
	# Enamel developing tray.
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.040, 0.032, 0.034, 0.97))
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(accent.r, accent.g, accent.b, 0.48), false, 1.0)
	draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.64, 0.48, 0.28, 0.28), false, 0.8)
	# Chemical bath meniscus.
	var bath_y := h * 0.44
	draw_rect(Rect2(7.0, bath_y, w - 14.0, h * 0.30), Color(0.070, 0.088, 0.092, 0.72))
	for k in range(3):
		var yy := bath_y + 3.0 + k * 5.0
		var off := sin(anim_time * 0.9 + k * 1.4 if not reduce_motion else 0.0) * 6.0
		draw_line(Vector2(14.0 + off, yy), Vector2(w - 18.0 + off * 0.4, yy), Color(0.44, 0.66, 0.68, 0.24 - k * 0.05), 1.0, true)
	# Fourteen silver pips: seven rows (top), seven columns (bottom).
	var lines := 0
	if state != null:
		lines = int(state.lines_done)
	var left := 14.0
	var pw := minf(6.4, (w * 0.34) / 7.0)
	for i in range(14):
		var row := 0 if i < 7 else 1
		var col := i % 7
		var px := left + float(col) * (pw + 2.5)
		var py := h * 0.22 + float(row) * (pw + 3.2)
		var on := i < lines
		if on:
			draw_rect(Rect2(px - 0.8, py - 0.8, pw + 1.6, pw + 1.6), Color(1.0, 0.84, 0.50, 0.22 + 0.10 * pulse))
			draw_rect(Rect2(px, py, pw, pw), Color(1.0, 0.90, 0.64, 0.96))
			draw_rect(Rect2(px, py, pw, pw), Color(1.0, 0.98, 0.90, 0.75), false, 0.7)
		else:
			draw_rect(Rect2(px, py, pw, pw), Color(0.11, 0.10, 0.10, 0.95))
			draw_rect(Rect2(px, py, pw, pw), Color(0.62, 0.50, 0.34, 0.45), false, 0.7)
	var mark_x := left + 7.0 * (pw + 2.5) + 8.0
	draw_line(Vector2(mark_x, h * 0.18), Vector2(mark_x, h * 0.56), Color(0.66, 0.50, 0.30, 0.42), 1.0)
	# Red safelight glass and three small floating cover glasses on the right.
	var lx := w - 46.0
	var ly := h * 0.30
	draw_circle(Vector2(lx, ly), 11.0, Color(1.0, 0.32, 0.24, 0.12 + 0.08 * pulse))
	draw_arc(Vector2(lx, ly), 7.0, 0.0, TAU, 20, accent, 1.4, true)
	draw_circle(Vector2(lx, ly), 3.0, Color(1.0, 0.84, 0.62, 0.90))
	for k in range(3):
		var gx := lx + 16.0 + k * 9.0
		var gy := ly - 5.0 + sin(anim_time * 1.2 + k if not reduce_motion else 0.0) * 1.8
		draw_rect(Rect2(gx, gy, 7.0, 10.0), Color(0.80, 0.88, 0.90, 0.36))
		draw_rect(Rect2(gx, gy, 7.0, 10.0), Color(0.94, 0.92, 0.82, 0.60), false, 0.7)
	# Rule text.
	var txt := "TAP: FILL SILVER  ·  AGAIN: SCRATCH A CROSS  ·  AGAIN: CLEAR  ·  FILL TO THE CLUES"
	var fs := 6
	var tw := FONT_BOLD.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if tw > w - 14.0:
		fs = maxi(5, int(fs * (w - 14.0) / tw))
		tw = FONT_BOLD.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(FONT_BOLD, Vector2((w - tw) * 0.5, h - 6.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.94, 0.88, 0.76, 0.94))
	if high_contrast:
		draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color(1.0, 0.90, 0.64, 0.86), false, 1.6)