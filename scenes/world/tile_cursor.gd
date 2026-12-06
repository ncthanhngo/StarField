class_name TileCursor
extends Node2D
## Target-tile highlight in front of the player: glides between cells, breathes softly
## and is tinted by what the held item would do there (green = works, red = can't).

enum Hint { NEUTRAL, VALID, INVALID }

const TILE := 16.0
const COLORS := {
	Hint.NEUTRAL: Color(1, 1, 1, 0.75),
	Hint.VALID: Color(0.55, 1.0, 0.55, 0.9),
	Hint.INVALID: Color(1.0, 0.45, 0.4, 0.8),
}

var hint := Hint.NEUTRAL
## Cells covered while a hoe or can swing is charged: this one and span-1 more along dir.
var span := 1
var dir := Vector2i.DOWN

var _target := Vector2.ZERO
var _time := 0.0
var _snapped := false


func _ready() -> void:
	z_index = 3


## Moves the highlight to `cell`; the first call after showing snaps instead of gliding.
func aim(cell: Vector2i, new_hint: Hint) -> void:
	_target = Vector2(cell) * TILE
	hint = new_hint
	if not _snapped:
		position = _target
		_snapped = true


func hide_cursor() -> void:
	visible = false
	_snapped = false


func _process(delta: float) -> void:
	_time += delta
	position = position.lerp(_target, clampf(delta * 20.0, 0.0, 1.0))
	if position.distance_to(_target) < 0.3:
		position = _target
	queue_redraw()


func _draw() -> void:
	var c: Color = COLORS[hint]
	var pulse := 0.5 + 0.5 * sin(_time * 5.0)
	var grow := roundf(pulse)
	var r := Rect2(Vector2(-grow, -grow), Vector2(TILE + grow * 2, TILE + grow * 2))
	draw_rect(r, Color(c.r, c.g, c.b, 0.12 + 0.06 * pulse))
	for i in range(1, span):
		var cell := Rect2(Vector2(dir * i) * TILE, Vector2(TILE, TILE))
		draw_rect(cell, Color(c.r, c.g, c.b, 0.18 + 0.06 * pulse))
		draw_rect(cell, Color(c.r, c.g, c.b, 0.7), false, 1.0)
	# Corner brackets read better than a full outline over busy ground.
	var arm := 5.0
	for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var sx := 1.0 if corner.x == r.position.x else -1.0
		var sy := 1.0 if corner.y == r.position.y else -1.0
		var o: Vector2 = corner + Vector2(-0.5 * sx, -0.5 * sy) * -1.0
		draw_line(o, o + Vector2(arm * sx, 0), Color(0.1, 0.08, 0.05, 0.5), 3.0)
		draw_line(o, o + Vector2(0, arm * sy), Color(0.1, 0.08, 0.05, 0.5), 3.0)
		draw_line(o, o + Vector2(arm * sx, 0), c, 1.0)
		draw_line(o, o + Vector2(0, arm * sy), c, 1.0)
