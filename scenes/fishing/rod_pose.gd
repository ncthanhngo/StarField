class_name RodPose
extends Node2D
## The fishing rod held in both hands, drawn as a child of the player (local space, origin at
## the feet). The grip sits at the waist on the facing side and the rod points forward and up;
## facing away from the camera the rod goes behind the body. `wind` tilts the rod back while
## charging a cast (1 = fully back, negative = flicked forward); `pull` bends the tip toward
## `toward` (direction to the bobber) while a fish fights.

const ROD_DARK := Color("3b2614")
const ROD_LIGHT := Color("a8753d")
## Colours sampled from the farmer sprite so the drawn arms match its bare arms.
const SKIN := Color("ffb893")
const SKIN_SHADE := Color("f69784")
const SKIN_OUTLINE := Color("46465e")
const LENGTH := 26.0

var facing := Vector2i.DOWN
var wind := 0.0
var pull := 0.0
var toward := Vector2.DOWN


func _ready() -> void:
	visible = false


func set_facing(dir: Vector2i) -> void:
	facing = dir
	# Behind the body when facing up (reorder; a negative z_index would sink under the ground).
	show_behind_parent = dir == Vector2i.UP
	get_parent().move_child(self, 0 if dir == Vector2i.UP else -1)
	queue_redraw()


## Front hand on the handle (local space; the sprite's feet are at the origin).
func grip() -> Vector2:
	match facing:
		Vector2i.UP:
			return Vector2(1, -8)
		Vector2i.LEFT:
			return Vector2(-5, -8)
		Vector2i.RIGHT:
			return Vector2(5, -8)
	return Vector2(1, -1)


## Where each arm starts: the sprite's own hands hang here (left, right).
func _shoulders() -> Array[Vector2]:
	match facing:
		Vector2i.LEFT:
			return [Vector2(1, -8), Vector2(-2, -8)]
		Vector2i.RIGHT:
			return [Vector2(-2, -8), Vector2(1, -8)]
	return [Vector2(-6, -6), Vector2(5, -6)]


## Rod angle before winding: forward and raised.
func _base_angle() -> float:
	match facing:
		Vector2i.UP:
			return -PI * 0.5 + 0.25
		Vector2i.LEFT:
			return PI + 0.75
		Vector2i.RIGHT:
			return -0.75
	return PI * 0.5 - 0.45


## Winding swings the tip back over the shoulder.
func _angle() -> float:
	var side := -1.0 if facing == Vector2i.LEFT else 1.0
	var back := -1.6 # sideways: tip goes up and over the shoulder
	match facing:
		Vector2i.DOWN:
			back = -2.0 # from down-right up past the right shoulder
		Vector2i.UP:
			back = 1.9 # from up-right down toward the camera
	return _base_angle() + side * back * wind


func tip_local() -> Vector2:
	var tip := grip() + Vector2.RIGHT.rotated(_angle()) * LENGTH
	return tip + toward * pull * 0.6


func tip_global() -> Vector2:
	return to_global(tip_local())


func _draw() -> void:
	var g := grip()
	var dir := Vector2.RIGHT.rotated(_angle())
	var butt := g - dir * 7.0
	var tip := tip_local()
	var mid := g.lerp(tip, 0.55) + toward * pull * 0.5
	var pts := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		var a := butt.lerp(mid, t)
		var b := mid.lerp(tip, t)
		pts.append(a.lerp(b, t))
	draw_polyline(pts, ROD_DARK, 2.5)
	draw_polyline(pts, ROD_LIGHT, 1.2)
	# Reel just above the grip.
	draw_rect(Rect2(g - dir * 2.5 - Vector2(1.5, 1.5), Vector2(3, 3)), Color("5c6670"))
	# Both arms reach in from the sides of the body: one hand at the butt of the handle,
	# the other further up. Hidden behind the body when facing away.
	if facing == Vector2i.UP:
		return
	var hands: Array[Vector2] = [(g - dir * 5.0).round(), g.round()]
	var shoulders := _shoulders()
	# The hand nearer each shoulder takes that arm, so the arms do not cross.
	if shoulders[0].distance_to(hands[1]) < shoulders[0].distance_to(hands[0]):
		hands.reverse()
	for i in 2:
		draw_line(shoulders[i], hands[i], SKIN_OUTLINE, 3.0)
	for i in 2:
		draw_line(shoulders[i], hands[i], SKIN, 1.0)
		draw_rect(Rect2(hands[i] - Vector2(2, 2), Vector2(4, 4)), SKIN_OUTLINE)
		draw_rect(Rect2(hands[i] - Vector2(1, 1), Vector2(2, 2)), SKIN)
		draw_rect(Rect2(hands[i] + Vector2(0, 0), Vector2(1, 1)), SKIN_SHADE)
