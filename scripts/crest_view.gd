extends Control
## Title crest: a round silver-gelatine plate inside a brass darkroom ring,
## carrying a glowing 7x7 picture of the wharf bell, lit by a red safelight
## and rising silver bubbles. Procedural _draw().

const BELL := [
	"0001100",
	"0011110",
	"0111111",
	"0011110",
	"1010010",
	"0001000",
	"0011100",
]

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(116, 116)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var R := minf(size.x, size.y) * 0.40
	var pulse := 1.0 + (sin(anim_time * 1.5) * 0.03 if not reduce_motion else 0.0)
	# Red safelight halo.
	for rr in [R * 1.50, R * 1.30, R * 1.13]:
		draw_circle(c, rr * pulse, Color(1.0, 0.26, 0.20, 0.034))
	for k in range(24):
		var a := float(k) * TAU / 24.0 + (anim_time * 0.04 if not reduce_motion else 0.0)
		var d := Vector2(cos(a), sin(a))
		var r1 := R * 1.06
		var r2 := R * (1.14 if k % 3 == 0 else 1.10)
		draw_line(c + d * r1, c + d * r2, Color(1.0, 0.56, 0.42, 0.58 if k % 3 == 0 else 0.26), 1.3 if k % 3 == 0 else 0.9, true)
	# Cast-iron and brass plate ring.
	draw_circle(c, R * 1.05, Color(0.030, 0.024, 0.028, 0.99))
	draw_circle(c, R * 0.98, Color(0.32, 0.20, 0.12, 1.0))
	draw_circle(c, R * 0.91, Color(0.78, 0.56, 0.30, 1.0))
	draw_circle(c, R * 0.85, Color(0.050, 0.038, 0.038, 1.0))
	draw_arc(c, R * 0.98, 0.0, TAU, 54, Color(1.0, 0.84, 0.56, 0.92), 1.7, true)
	draw_arc(c, R * 0.85, 0.0, TAU, 48, Color(0.065, 0.050, 0.048, 0.94), 2.0, true)
	for k in range(10):
		var a2 := float(k) * TAU / 10.0 + PI * 0.1
		var sp := c + Vector2(cos(a2), sin(a2)) * R * 0.945
		draw_circle(sp, R * 0.048, Color(0.14, 0.09, 0.06, 1.0))
		draw_circle(sp, R * 0.030, Color(1.0, 0.82, 0.50, 0.95))
	# Smoked glass bed.
	draw_circle(c, R * 0.80, Color(0.085, 0.062, 0.055, 1.0))
	draw_circle(c + Vector2(-R * 0.10, -R * 0.12), R * 0.58, Color(0.12, 0.085, 0.070, 0.55))
	# 7x7 developing plate: the wharf bell in silver.
	var grid_r := R * 0.64
	var step := grid_r * 2.0 / 7.0
	for r in range(7):
		for col in range(7):
			var lx := c.x - grid_r + step * (float(col) + 0.5)
			var ly := c.y - grid_r + step * (float(r) + 0.5)
			var on: bool = BELL[r].substr(col, 1) == "1"
			var cell := step * 0.80
			if on:
				var tw := 0.78 + 0.22 * sin(anim_time * 2.4 + r * 0.6 + col * 0.8 if not reduce_motion else 0.0)
				draw_rect(Rect2(lx - cell * 0.5 - 1.2, ly - cell * 0.5 - 1.2, cell + 2.4, cell + 2.4), Color(1.0, 0.74, 0.48, 0.16 * tw))
				draw_rect(Rect2(lx - cell * 0.5, ly - cell * 0.5, cell, cell), Color(0.95, 0.92, 0.84, 0.96 * tw))
				draw_rect(Rect2(lx - cell * 0.32, ly - cell * 0.32, cell * 0.64, cell * 0.64), Color(1.0, 0.99, 0.94, 0.92))
				draw_rect(Rect2(lx - cell * 0.5, ly - cell * 0.5, cell, cell), Color(1.0, 0.88, 0.64, 0.62), false, 0.7)
			else:
				draw_rect(Rect2(lx - cell * 0.5, ly - cell * 0.5, cell, cell), Color(0.062, 0.046, 0.042, 0.98))
				draw_rect(Rect2(lx - cell * 0.5, ly - cell * 0.5, cell, cell), Color(0.50, 0.36, 0.24, 0.30), false, 0.6)
	# Tiny clue ticks around the plate (row and column hints).
	for k in range(7):
		var yy := c.y - grid_r + step * (float(k) + 0.5)
		draw_circle(Vector2(c.x - grid_r - step * 0.32, yy), maxf(0.8, R * 0.012), Color(1.0, 0.84, 0.54, 0.72))
		var xx := c.x - grid_r + step * (float(k) + 0.5)
		draw_circle(Vector2(xx, c.y - grid_r - step * 0.32), maxf(0.8, R * 0.012), Color(1.0, 0.84, 0.54, 0.72))
	# Red safelight reflection sweep across the plate.
	draw_arc(c, R * 0.76, -2.60, -1.72, 18, Color(1.0, 0.48, 0.34, 0.36), 2.2, true)
	draw_arc(c, R * 0.60, -2.40, -2.05, 10, Color(1.0, 0.78, 0.58, 0.26), 1.4, true)
	# Rising silver bubbles in the developing bath.
	for k in range(5):
		var t := fmod(anim_time * 0.22 + k * 0.19 if not reduce_motion else k * 0.19, 1.0)
		var bx := c.x + sin(k * 2.1 + anim_time * 0.7) * R * 0.55
		var by := c.y + R * 0.84 - t * R * 0.36
		draw_circle(Vector2(bx, by), 1.2 + (k % 2) * 0.8, Color(0.92, 0.94, 0.90, 0.42 * (1.0 - t)))
	# Enamel tray lip and brass rivet.
	draw_line(c + Vector2(-R * 0.62, R * 1.30), c + Vector2(R * 0.62, R * 1.30), Color(0.82, 0.60, 0.34, 0.58), 1.4)
	draw_circle(c + Vector2(0, R * 1.30), 2.2, Color(1.0, 0.84, 0.54, 0.90))