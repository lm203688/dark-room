extends Control
## Full-screen night backdrop: Crosskeys Wharf under a red safelight.
## The Silverhouse stands on the black river with one red window burning,
## a loading winch at its arm, a barge at the quay and the last bridge
## strung with trust lanterns.

var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var tint := Color(0.110, 0.055, 0.060)
var glow := Color(0.98, 0.48, 0.34)
var accent := Color(0.98, 0.48, 0.34)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := float(i) / 24.0 * TAU
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _rectf(x: float, y: float, rw: float, rh: float, col: Color) -> void:
	draw_rect(Rect2(x, y, rw, rh), col)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	var horizon := h * 0.585

	# Sky: deep sepia night to a low coal-red horizon glow.
	for i in range(40):
		var t := float(i) / 39.0
		var low := Color(tint.r * 0.94 + 0.055, tint.g * 0.78 + 0.030, tint.b * 0.80 + 0.030)
		var high := Color(0.012, 0.014, 0.024)
		var c := high.lerp(low, pow(t, 1.35))
		draw_rect(Rect2(0.0, h * t, w, h / 40.0 + 1.6), c)

	# Stars through river haze.
	for i in range(70):
		var sx := fmod(float(i * 197 + 41), w + 18.0) - 9.0
		var sy := fmod(float(i * 73 + 17), h * 0.40)
		var depth := (i % 6) / 5.0
		var tw := 0.42 + 0.38 * sin(anim_time * (0.45 + depth) + i * 1.7) if not reduce_motion else 0.55
		draw_circle(Vector2(sx, sy), 0.5 + depth * 1.0, Color(0.92, 0.90, 0.86, (0.14 + 0.42 * depth) * tw))

	# Low copper moon behind the chimneys.
	var moon_pos := Vector2(w * 0.22, h * 0.19)
	var pulse := 0.94 + 0.06 * sin(anim_time * 1.1 if not reduce_motion else 0.0)
	for r in [126.0, 92.0, 64.0, 44.0]:
		draw_circle(moon_pos, r * pulse, Color(1.0, 0.56, 0.38, 0.022))
	draw_circle(moon_pos, 37.0 * pulse, Color(1.0, 0.64, 0.44, 0.16))
	draw_circle(moon_pos, 30.0 * pulse, Color(1.0, 0.74, 0.54, 0.92))
	draw_circle(moon_pos + Vector2(-3.0, -2.0), 25.0 * pulse, Color(1.0, 0.84, 0.66, 0.90))
	draw_circle(moon_pos + Vector2(9.0, 7.0), 24.0 * pulse, Color(0.62, 0.36, 0.28, 0.18))
	draw_circle(moon_pos + Vector2(-9.0, -7.0), 4.8, Color(0.74, 0.46, 0.34, 0.24))

	# Thin smoke and cloud bars drifting across the moon.
	for i in range(7):
		var cy := h * (0.075 + i * 0.050)
		var dir := 1.0 if i % 2 == 0 else -1.0
		var cx := fmod(float(i) * 143.0 + anim_time * dir * (2.2 + i * 0.28), w + 280.0) - 140.0 if not reduce_motion else w * (0.10 + 0.12 * i)
		var alpha := 0.11 + 0.03 * ((i * 3) % 4)
		_ellipse(Vector2(cx, cy), w * 0.30, h * 0.016, Color(0.05, 0.045, 0.06, alpha))
		_ellipse(Vector2(cx + w * 0.14, cy + h * 0.007), w * 0.21, h * 0.010, Color(0.08, 0.065, 0.075, alpha * 0.85))
	_ellipse(Vector2(moon_pos.x + w * 0.05, moon_pos.y + 20.0), w * 0.24, 3.6, Color(0.050, 0.045, 0.060, 0.56))

	# Far bank silhouettes.
	var far_y := horizon - h * 0.028
	for i in range(9):
		var bx := w * (0.02 + i * 0.115)
		var bh := h * (0.022 + 0.012 * ((i * 5) % 4))
		_rectf(bx, far_y - bh + h * 0.028, w * 0.085, bh + h * 0.04, Color(0.030, 0.026, 0.036, 0.96))
	draw_line(Vector2(0.0, far_y + h * 0.012), Vector2(w, far_y + h * 0.012), Color(0.08, 0.055, 0.06, 0.90), 2.0)

	# River: black water with a copper moon road.
	_rectf(0.0, horizon, w, h - horizon, Color(0.038, 0.040, 0.052, 1.0))
	for i in range(10):
		var ty := horizon + (h - horizon) * float(i) / 10.0
		var tc := Color(0.040 + i * 0.004, 0.042 + i * 0.004, 0.054 + i * 0.005, 0.98)
		_rectf(0.0, ty, w, (h - horizon) / 10.0 + 1.0, tc)
	for i in range(15):
		var ry := horizon + 4.0 + i * (h * 0.020)
		var shimmer := 0.5 + 0.5 * sin(anim_time * 1.35 + i * 1.15) if not reduce_motion else 0.5
		var rw := w * (0.024 + 0.007 * i) * (0.72 + 0.36 * shimmer)
		var rx := moon_pos.x + sin(anim_time * 1.0 + i * 0.8) * 8.0 if not reduce_motion else moon_pos.x
		draw_line(Vector2(rx - rw, ry), Vector2(rx + rw, ry), Color(1.0, 0.72, 0.50, (0.22 - i * 0.011) * (0.65 + 0.35 * shimmer)), 2.0, true)

	# The last bridge on the left, strung with the trust's paper lanterns.
	var bridge_y := horizon - h * 0.040
	draw_line(Vector2(-2.0, bridge_y), Vector2(w * 0.34, bridge_y - h * 0.012), Color(0.045, 0.032, 0.036, 0.98), maxf(3.0, h * 0.008))
	for k in range(5):
		var bx2 := w * (0.015 + k * 0.066)
		var by2 := bridge_y - h * 0.004 - k * h * 0.0028
		draw_line(Vector2(bx2, by2), Vector2(bx2, by2 + h * 0.036), Color(0.050, 0.036, 0.040, 0.98), 2.2)
	for k in range(6):
		var lx2 := w * (0.035 + k * 0.056)
		var ly2 := bridge_y + h * 0.004 - k * h * 0.002
		var flick := 0.72 + 0.28 * sin(anim_time * 2.3 + k * 1.2 if not reduce_motion else 0.0)
		draw_circle(Vector2(lx2, ly2 + 5.0), 7.0, Color(1.0, 0.66, 0.36, 0.10 * flick))
		draw_circle(Vector2(lx2, ly2 + 5.0), 1.8, Color(1.0, 0.80, 0.50, 0.90 * flick))
		draw_line(Vector2(lx2 - 2.4, ly2 + 5.0), Vector2(lx2 + 2.4, ly2 + 5.0), Color(0.86, 0.52, 0.32, 0.55), 0.7)

	# The Silverhouse: tall brick block on the quay right of centre.
	_draw_silverhouse(w, h, horizon)

	# Quay, cobbles, loading arm and winch.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, h * 0.770), Vector2(w * 0.42, h * 0.728), Vector2(w, h * 0.690),
		Vector2(w, h * 0.800), Vector2(0.0, h * 0.860),
	]), Color(0.040, 0.034, 0.038, 0.99))
	for k in range(5):
		var yy2 := h * (0.745 + k * 0.023)
		draw_line(Vector2(0.0, yy2 + h * 0.030), Vector2(w, yy2 - h * 0.028), Color(0.62, 0.46, 0.36, 0.13), 1.0)
	# Puddles catching the red lamp.
	for k in range(3):
		var px := w * (0.16 + k * 0.20)
		var py := h * (0.785 + k * 0.014)
		_ellipse(Vector2(px, py), w * (0.075 - k * 0.012), 3.6, Color(1.0, 0.30, 0.24, 0.14))
		_ellipse(Vector2(px, py), w * (0.040 - k * 0.006), 1.8, Color(1.0, 0.54, 0.40, 0.26))
	# Bollards.
	for k in range(4):
		var bx3 := w * (0.10 + k * 0.23)
		var by3 := h * (0.792 - k * 0.006)
		_rectf(bx3, by3, w * 0.024, h * 0.040, Color(0.028, 0.026, 0.030, 0.99))
		_ellipse(Vector2(bx3 + w * 0.012, by3), w * 0.022, 4.0, Color(0.095, 0.080, 0.075, 0.98))
	# Mooring rope and barge at the quay.
	draw_line(Vector2(w * 0.91, horizon + h * 0.036), Vector2(w * 0.71, h * 0.752), Color(0.44, 0.34, 0.24, 0.62), 1.6, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.76, horizon + h * 0.054), Vector2(w * 0.97, horizon + h * 0.044),
		Vector2(w * 0.985, horizon + h * 0.064), Vector2(w * 0.745, horizon + h * 0.074),
	]), Color(0.030, 0.028, 0.034, 0.99))
	_rectf(w * 0.82, horizon + h * 0.018, w * 0.10, h * 0.028, Color(0.038, 0.030, 0.034, 0.98))
	draw_line(Vector2(w * 0.87, horizon + h * 0.018), Vector2(w * 0.87, horizon - h * 0.012), Color(0.16, 0.12, 0.11, 0.95), 1.6)
	draw_circle(Vector2(w * 0.87, horizon - h * 0.012), 5.0, Color(1.0, 0.72, 0.42, 0.10))

	# Drifting silver dust, ash and safelight sparks.
	for i in range(46):
		var speed := 9.0 + (i % 5) * 6.0
		var fx := fmod(float(i * 89 + 23) + sin(anim_time * 0.5 + i) * 20.0 + w, w)
		var fy := fmod(float(i * 61 + 11) + anim_time * speed, h + 20.0) - 10.0
		var rr2 := 0.6 + (i % 4) * 0.5
		var fa := 0.13 + 0.16 * ((i * 7) % 5) / 4.0
		var dc := Color(0.96, 0.80, 0.68, fa) if i % 3 == 0 else Color(0.82, 0.84, 0.88, fa * 0.8)
		draw_circle(Vector2(fx, fy), rr2, dc)

	# Bottom vignette.
	for i in range(4):
		draw_rect(Rect2(0.0, h - 8.0 - i * 7.0, w, 8.0 + i * 7.0), Color(0.004, 0.004, 0.008, 0.10 - i * 0.02))
	if high_contrast:
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.82, 0.80, 0.84, 0.16), false, 2.0)


func _draw_silverhouse(w: float, h: float, horizon: float) -> void:
	var x0 := w * 0.475
	var bw := w * 0.405
	var base_y := h * 0.730
	var top_y := horizon - h * 0.175
	# Chimney first.
	_rectf(x0 + bw * 0.64, top_y - h * 0.095, bw * 0.13, h * 0.085, Color(0.038, 0.030, 0.034, 0.99))
	_rectf(x0 + bw * 0.62, top_y - h * 0.100, bw * 0.17, h * 0.014, Color(0.060, 0.046, 0.044, 0.98))
	# Smoke plume.
	for k in range(5):
		var t := fmod(anim_time * 0.10 + k * 0.17 if not reduce_motion else k * 0.17, 1.0)
		var sx := x0 + bw * 0.70 - t * w * 0.10 + sin(anim_time * 0.7 + k) * 6.0
		var sy := top_y - h * 0.100 - t * h * 0.15
		_ellipse(Vector2(sx, sy), w * (0.030 + t * 0.050), h * (0.014 + t * 0.020), Color(0.14, 0.11, 0.11, 0.16 * (1.0 - t)))
	# Main brick block.
	_rectf(x0, top_y, bw, base_y - top_y, Color(0.036, 0.030, 0.036, 0.995))
	# Pitched roof.
	draw_colored_polygon(PackedVector2Array([
		Vector2(x0 - 4.0, top_y + 2.0), Vector2(x0 + bw * 0.22, top_y - h * 0.044),
		Vector2(x0 + bw * 0.78, top_y - h * 0.044), Vector2(x0 + bw + 4.0, top_y + 2.0),
	]), Color(0.026, 0.022, 0.028, 0.995))
	# Brick courses and corner quoins.
	for k in range(8):
		var ly := top_y + (base_y - top_y) * float(k) / 8.0
		draw_line(Vector2(x0, ly), Vector2(x0 + bw, ly), Color(0.16, 0.11, 0.10, 0.10), 0.8)
	draw_line(Vector2(x0, top_y), Vector2(x0, base_y), Color(0.24, 0.16, 0.13, 0.50), 1.4)
	draw_line(Vector2(x0 + bw, top_y), Vector2(x0 + bw, base_y), Color(0.24, 0.16, 0.13, 0.44), 1.4)
	# Sign board SILVERHOUSE suggested by small pale letter marks.
	var sign_y := top_y + h * 0.030
	_rectf(x0 + bw * 0.26, sign_y, bw * 0.48, h * 0.022, Color(0.075, 0.058, 0.050, 0.96))
	draw_rect(Rect2(x0 + bw * 0.26, sign_y, bw * 0.48, h * 0.022), Color(0.66, 0.50, 0.30, 0.42), false, 0.8)
	for k in range(11):
		var lx := x0 + bw * (0.285 + k * 0.040)
		draw_line(Vector2(lx, sign_y + h * 0.006), Vector2(lx + bw * 0.012, sign_y + h * 0.006), Color(0.84, 0.76, 0.62, 0.46), 1.2)
		draw_line(Vector2(lx, sign_y + h * 0.015), Vector2(lx + bw * 0.012, sign_y + h * 0.015), Color(0.84, 0.76, 0.62, 0.32), 1.0)
	# Two rows of dark windows.
	var cols := 4
	for row in range(2):
		for c in range(cols):
			var wx := x0 + bw * (0.11 + c * 0.215)
			var wy := top_y + h * (0.070 + row * 0.092)
			var ww := bw * 0.125
			var wh := h * 0.060
			var is_red := (row == 0 and c == 2)
			if is_red:
				continue
			_rectf(wx, wy, ww, wh, Color(0.018, 0.020, 0.026, 0.99))
			draw_rect(Rect2(wx, wy, ww, wh), Color(0.34, 0.26, 0.20, 0.55), false, 0.9)
			draw_line(Vector2(wx + ww * 0.5, wy), Vector2(wx + ww * 0.5, wy + wh), Color(0.26, 0.20, 0.17, 0.55), 0.9)
			draw_line(Vector2(wx, wy + wh * 0.5), Vector2(wx + ww, wy + wh * 0.5), Color(0.26, 0.20, 0.17, 0.50), 0.9)
	# The one red window: the darkroom on the first floor.
	var rwx := x0 + bw * (0.11 + 2 * 0.215)
	var rwy := top_y + h * 0.070
	var rww := bw * 0.125
	var rwh := h * 0.060
	var lp := 0.82 + 0.18 * sin(anim_time * 2.0 if not reduce_motion else 0.0)
	for rr in [w * 0.20, w * 0.12, w * 0.065]:
		draw_circle(Vector2(rwx + rww * 0.5, rwy + rwh * 0.5), rr, Color(1.0, 0.22, 0.16, 0.028 * lp))
	_rectf(rwx, rwy, rww, rwh, Color(1.0, 0.30, 0.22, 0.92))
	_rectf(rwx + rww * 0.12, rwy + rwh * 0.10, rww * 0.76, rwh * 0.80, Color(1.0, 0.48, 0.32, 0.92 * lp))
	for k in range(4):
		var sy2 := rwy + rwh * (0.22 + k * 0.19)
		draw_line(Vector2(rwx, sy2), Vector2(rwx + rww, sy2), Color(0.32, 0.06, 0.05, 0.58), 1.2)
	draw_rect(Rect2(rwx, rwy, rww, rwh), Color(0.14, 0.05, 0.04, 0.98), false, 1.8)
	draw_line(Vector2(rwx + rww * 0.5, rwy), Vector2(rwx + rww * 0.5, rwy + rwh), Color(0.16, 0.05, 0.04, 0.92), 1.4)
	# Red reflection smeared across the river.
	for k in range(9):
		var ry2 := horizon + h * (0.012 + k * 0.010)
		var rw2 := w * (0.035 + k * 0.007) * (0.72 + 0.28 * sin(anim_time * 1.6 + k if not reduce_motion else 0.0))
		draw_line(Vector2(rwx + rww * 0.5 - rw2, ry2), Vector2(rwx + rww * 0.5 + rw2, ry2), Color(1.0, 0.30, 0.22, 0.20 - k * 0.018), 2.2, true)
	# Door with warm transom.
	var dx := x0 + bw * 0.42
	var dy := base_y - h * 0.086
	_rectf(dx, dy, bw * 0.17, h * 0.086, Color(0.020, 0.018, 0.022, 0.99))
	draw_rect(Rect2(dx, dy, bw * 0.17, h * 0.086), Color(0.42, 0.32, 0.22, 0.60), false, 1.0)
	_rectf(dx + bw * 0.035, dy + h * 0.012, bw * 0.10, h * 0.020, Color(1.0, 0.72, 0.42, 0.60 * lp))
	draw_line(Vector2(dx + bw * 0.085, dy + h * 0.036), Vector2(dx + bw * 0.085, dy + h * 0.080), Color(0.46, 0.34, 0.22, 0.55), 1.0)
	# Loading arm jutting over the quay with the demolition winch.
	var arm_y := top_y + h * 0.175
	draw_line(Vector2(x0 + bw, arm_y), Vector2(x0 + bw + w * 0.11, arm_y - h * 0.010), Color(0.075, 0.062, 0.055, 0.98), maxf(3.2, h * 0.008))
	draw_line(Vector2(x0 + bw, arm_y + h * 0.060), Vector2(x0 + bw + w * 0.085, arm_y - h * 0.008), Color(0.070, 0.058, 0.052, 0.94), 2.0)
	draw_line(Vector2(x0 + bw + w * 0.105, arm_y - h * 0.009), Vector2(x0 + bw + w * 0.105, arm_y + h * 0.070), Color(0.46, 0.36, 0.26, 0.70), 1.4)
	# Winch drum on the quay.
	var wx2 := x0 + bw + w * 0.085
	var wy2 := h * 0.715
	draw_circle(Vector2(wx2, wy2), w * 0.030, Color(0.030, 0.026, 0.030, 0.99))
	draw_circle(Vector2(wx2, wy2), w * 0.024, Color(0.085, 0.070, 0.060, 0.98))
	draw_arc(Vector2(wx2, wy2), w * 0.030, 0.0, TAU, 22, Color(0.52, 0.40, 0.26, 0.72), 1.6, true)
	for k in range(4):
		var aa := float(k) * PI * 0.5 + (anim_time * 0.10 if not reduce_motion else 0.0)
		draw_line(Vector2(wx2, wy2), Vector2(wx2 + cos(aa) * w * 0.021, wy2 + sin(aa) * w * 0.021), Color(0.48, 0.36, 0.24, 0.62), 1.2)
	# Small white chalk demolition notice on the brick.
	_rectf(x0 + bw * 0.72, base_y - h * 0.070, bw * 0.10, h * 0.040, Color(0.80, 0.76, 0.66, 0.78))
	draw_rect(Rect2(x0 + bw * 0.72, base_y - h * 0.070, bw * 0.10, h * 0.040), Color(0.20, 0.16, 0.14, 0.60), false, 0.8)
	draw_line(Vector2(x0 + bw * 0.735, base_y - h * 0.060), Vector2(x0 + bw * 0.805, base_y - h * 0.060), Color(0.20, 0.15, 0.14, 0.62), 1.0)
	draw_line(Vector2(x0 + bw * 0.735, base_y - h * 0.050), Vector2(x0 + bw * 0.790, base_y - h * 0.050), Color(0.20, 0.15, 0.14, 0.52), 1.0)
	# Warm spill on the quay from red window and door transom.
	_ellipse(Vector2(rwx + rww * 0.5, base_y + h * 0.010), w * 0.13, h * 0.014, Color(1.0, 0.26, 0.18, 0.075 * lp))
	_ellipse(Vector2(dx + bw * 0.085, base_y + h * 0.008), w * 0.075, h * 0.010, Color(1.0, 0.62, 0.34, 0.10 * lp))