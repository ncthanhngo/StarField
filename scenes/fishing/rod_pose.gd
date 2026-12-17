class_name RodPose
extends Node2D
## The fishing rod held in both hands, drawn as a child of the player (local space, origin at
## the feet; the sprite's shoulders are at SHOULDER_Y). `wind` is the cast: 0 the waiting pose
## (hands at the chest, rod forward and up), 1 wound up (hands by the shoulder, the rod slung
## back over it), below 0 the follow-through after the flick (rod low and far forward).
## `pull` bends the tip toward `toward` (direction to the bobber) while a fish fights.
## Facing away from the camera the rod is drawn behind the body.

const ROD_DARK := Color("3b2614")
const ROD_LIGHT := Color("a8753d")
const SKIN_OUTLINE := Color("46465e")
const LENGTH := 24.0
const SHOULDER_Y := -6.0
const HAND_GAP := 4.0 # px between the two hands on the handle
## Rod angle in the side view (0 = straight ahead, PI/2 = straight up): waiting, wound back
## over the shoulder, and how much further down the flick goes per unit of negative wind.
const REST := 0.5
const WOUND := 2.65
const FLICK := 1.6

var facing := Vector2i.DOWN
var wind := 0.0
var pull := 0.0
var toward := Vector2.DOWN
## The body's own sprite holds the rod (Player.hold_pose): draw the rod but no arms.
var body_posed := false


func _ready() -> void:
	visible = false


func set_facing(dir: Vector2i) -> void:
	facing = dir
	# Behind the body when facing up (reorder; a negative z_index would sink under the ground).
	show_behind_parent = dir == Vector2i.UP
	get_parent().move_child(self, 0 if dir == Vector2i.UP else -1)
	queue_redraw()


## Side-view rod angle for the current wind.
func _theta() -> float:
	return lerpf(REST, WOUND, wind) if wind >= 0.0 else REST + wind * FLICK


## Where the upper hand sits in the side view: (forward, up) from the shoulder. In front of
## the chest when waiting, up by the shoulder when wound, reaching out on the flick.
func _hand_side() -> Vector2:
	if wind >= 0.0:
		return Vector2(3, -2).lerp(Vector2(1, 3), wind)
	return Vector2(3, -2).lerp(Vector2(6, -1), minf(-wind / 0.3, 1.0))


## The upper hand on screen. Sideways the side view is the screen plane. Toward or away
## from the camera the hands rise from the middle of the chest to the rod arm's shoulder.
func _anchor(hand: Vector2) -> Vector2:
	match facing:
		Vector2i.RIGHT:
			return Vector2(hand.x, SHOULDER_Y - hand.y)
		Vector2i.LEFT:
			return Vector2(-hand.x, SHOULDER_Y - hand.y)
	return Vector2(1.0 + maxf(hand.y + 2.0, 0.0) * 0.8, SHOULDER_Y - hand.y + hand.x * 0.2)


## A side-view direction (forward, up) on screen. Toward the camera forward is down the
## screen and up is up (seen from above, so shortened); away from it forward is up. The rod
## leans out to the side so it never hides behind the head.
func _project_dir(d: Vector2) -> Vector2:
	match facing:
		Vector2i.RIGHT:
			return Vector2(d.x, -d.y)
		Vector2i.LEFT:
			return Vector2(-d.x, -d.y)
		Vector2i.DOWN:
			return Vector2(0.3, d.x - d.y * 0.6)
	return Vector2(0.3, -d.x * 0.9 - d.y * 0.6)


## The point `along` px from the upper hand along the rod (negative: toward the butt).
func _on_rod(along: float) -> Vector2:
	return _anchor(_hand_side()) + _project_dir(_dir_side()) * along


func _dir_side() -> Vector2:
	return Vector2.RIGHT.rotated(-_theta()) * Vector2(1, -1) # (forward, up)


## Front hand on the handle (local space).
func grip() -> Vector2:
	return _on_rod(0.0)


func tip_local() -> Vector2:
	return _on_rod(LENGTH) + toward * pull * 0.6


func tip_global() -> Vector2:
	return to_global(tip_local())


func _shoulders() -> Array[Vector2]:
	match facing:
		Vector2i.RIGHT:
			return [Vector2(1, SHOULDER_Y), Vector2(-1, SHOULDER_Y)]
		Vector2i.LEFT:
			return [Vector2(-1, SHOULDER_Y), Vector2(1, SHOULDER_Y)]
	return [Vector2(5, SHOULDER_Y), Vector2(-5, SHOULDER_Y)]


func _draw() -> void:
	var g := _on_rod(0.0)
	var low := _on_rod(-HAND_GAP)
	var butt := _on_rod(-7.0)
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
	# Reel between the hands.
	var reel := g.lerp(low, 0.5)
	draw_rect(Rect2(reel - Vector2(1.5, 1.5), Vector2(3, 3)), Color("5c6670"))
	if facing == Vector2i.UP or body_posed:
		return # the body hides the arms, or draws its own
	# Both arms from the shoulders: the near one to the upper hand, the other to the lower.
	var hands: Array[Vector2] = [g.round(), low.round()]
	var shoulders := _shoulders()
	var colors: Array = get_parent().arm_colors() if get_parent().has_method("arm_colors") else \
			[SKIN_OUTLINE, PlayerLook.skin_color(GameState.look), PlayerLook.skin_color(GameState.look)]
	if shoulders[0].distance_to(hands[1]) < shoulders[0].distance_to(hands[0]) and facing == Vector2i.DOWN:
		hands.reverse()
	for i in 2:
		draw_line(shoulders[i], hands[i], colors[0], 3.0)
	for i in 2:
		draw_line(shoulders[i], hands[i], colors[1], 1.0)
	for i in 2:
		draw_rect(Rect2(hands[i] - Vector2(1, 1), Vector2(3, 3)), colors[0]) # small fists to suit the chibi body
		draw_rect(Rect2(hands[i], Vector2(1, 1)), colors[2])
