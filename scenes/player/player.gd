class_name Player
extends CharacterBody2D
## Top-down farmer. Moves in 4 directions and reports action presses to the world.

## interact: true for X / right mouse button, false for the tool button (C / Space / left mouse).
signal action_pressed(interact: bool)
## Emitted every few steps while walking; the world plays a sound and kicks up dust.
signal stepped(feet: Vector2)

## LimeZu character sheet: row 1 = idle, row 2 = walk; 6 frames per direction
## in the order right, up, left, down.
const SHEET: Texture2D = preload("res://assets/limezu/farmer.png")
const FRAME_SIZE := Vector2i(16, 32)
const FRAMES_PER_DIR := 6
const ANIM_ROWS := {"idle": 1, "walk": 2}
## Two-handed overhead swing for these tools, from the look sheet's throw row (PlayerLook):
## frames of each direction's 14 (hands up, up, down in front, down, recover).
const CHOP_TOOLS := ["hoe", "axe", "pickaxe"]
const CHOP_ROW := 3
const CHOP_FRAMES := [7, 8, 9, 10, 11]
const CHOP_PER_DIR := 14
const CHOP_FPS := 18.0
## The watering can held out in both hands: the throw row's arms-forward frames.
const POUR_FRAMES := [3, 4]
const DIR_INDEX := {Vector2i.RIGHT: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.DOWN: 3}
const TILE := 16
const STEP_DISTANCE := 15.0
## A right click on an interactable (door, bin, villager) within this many px of the player
## uses it, wherever the player faces; the pointer may miss the small area by POINT_SLACK px.
const POINT_REACH := 40.0
const POINT_SLACK := 10.0
## On mine ice the player keeps sliding: velocity eases toward the input this fast (1/s).
const ICE_GRIP := 3.0
const NO_AIM := Vector2i(-99999, -99999)

@export var speed := 80.0

## Last movement direction; picks the tile in front of the player.
var facing := Vector2i.DOWN
## Standing on mine ice (Farm sets it each frame).
var on_ice := false

var _step_accum := 0.0
var _pointed: Interactable = null # what the last right click pointed at (null: none, or a key)
var _aim := NO_AIM # cell the last left click picked next to the player; NO_AIM: the one ahead
var _tool: ToolSwing
var _acting := 0.0 # seconds the chop animation still owns the sprite

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_area: Area2D = $InteractArea


func _ready() -> void:
	_apply_look()
	GameState.look_changed.connect(_apply_look)
	FxTextures.add_shadow(self, 14.0)
	_tool = ToolSwing.new()
	add_child(_tool)


func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	if not GameState.is_input_locked():
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var want := input * (speed + GameState.speed_bonus()) * (0.6 if GameState.is_exhausted() else 1.0)
	velocity = velocity.lerp(want, clampf(ICE_GRIP * delta, 0.0, 1.0)) if on_ice else want
	if input != Vector2.ZERO:
		facing = _to_cardinal(input)
		_aim = NO_AIM
		_acting = 0.0
	_acting = maxf(_acting - delta, 0.0)
	if _acting <= 0.0:
		_play_anim(input != Vector2.ZERO)
	interact_area.position = Vector2(facing) * 10.0 + Vector2(0, -4)
	var before := global_position
	move_and_slide()
	_step_accum += global_position.distance_to(before)
	if _step_accum >= STEP_DISTANCE:
		_step_accum = 0.0
		stepped.emit(global_position)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_open:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_pointed = pointed_at(get_global_mouse_position()) if event is InputEventMouseButton else null
		action_pressed.emit(true)
	elif event.is_action_pressed("use_tool"):
		get_viewport().set_input_as_handled()
		if event is InputEventMouseButton:
			aim_at(get_global_mouse_position())
		else:
			_aim = NO_AIM
		action_pressed.emit(false)


## Grid cell the player acts on: the one a left click picked next to them, else the one
## directly in front of their feet.
func get_target_cell() -> Vector2i:
	if _aim != NO_AIM:
		if _next_to_feet(_aim):
			return _aim
		_aim = NO_AIM
	var point := global_position + Vector2(facing) * 12.0 + Vector2(0, -2)
	return Vector2i(floori(point.x / TILE), floori(point.y / TILE))


func get_facing_interactable() -> Interactable:
	if _pointed != null and is_instance_valid(_pointed):
		var p := _pointed
		_pointed = null
		face(_to_cardinal(p.global_position - global_position))
		return p
	for area in interact_area.get_overlapping_areas():
		if area is Interactable:
			return area
	return null


## The interactable under world point `at` (with POINT_SLACK) nearest the player, if it is
## within POINT_REACH of the player.
func pointed_at(at: Vector2) -> Interactable:
	var shape := CircleShape2D.new()
	shape.radius = POINT_SLACK
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = shape
	q.transform = Transform2D(0.0, at)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	q.collision_mask = 4 # "interactable"
	var best: Interactable = null
	var best_d := POINT_REACH
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_shape(q, 16):
		var a = hit.collider
		if a is Interactable and a.monitorable:
			var d: float = global_position.distance_to(a.global_position)
			if d <= best_d:
				best = a
				best_d = d
	return best


## A left click on world point `at`: if its cell touches the player's feet cell (sides or
## corners), the player turns toward it and acts on that cell. Returns whether it did.
func aim_at(at: Vector2) -> bool:
	var cell := Vector2i(floori(at.x / TILE), floori(at.y / TILE))
	if not _next_to_feet(cell):
		_aim = NO_AIM
		return false
	_aim = cell
	face(_to_cardinal(Vector2(cell - _feet_cell())))
	return true


func _feet_cell() -> Vector2i:
	var p := global_position + Vector2(0, -2)
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func _next_to_feet(cell: Vector2i) -> bool:
	var d := cell - _feet_cell()
	return d != Vector2i.ZERO and absi(d.x) <= 1 and absi(d.y) <= 1


func face(dir: Vector2i) -> void:
	facing = dir
	_play_anim(false)


## Short squash so tool use reads visually.
func play_use_animation() -> void:
	var tw := create_tween()
	sprite.scale = Vector2(1.15, 0.85)
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.15)


## Swings the tool for item `id` and leans the body into it. Returns the swing duration.
func play_tool(id: String) -> float:
	var tw := create_tween()
	var lean := Vector2(facing) * 1.5
	tw.tween_property(sprite, "position", -lean * 0.5 + Vector2(0, -1), 0.08)
	tw.parallel().tween_property(sprite, "scale", Vector2(0.92, 1.08), 0.08)
	tw.tween_property(sprite, "position", lean, 0.08)
	tw.parallel().tween_property(sprite, "scale", Vector2(1.12, 0.9), 0.08)
	tw.tween_property(sprite, "position", Vector2.ZERO, 0.14)
	tw.parallel().tween_property(sprite, "scale", Vector2.ONE, 0.14)
	var duration := _tool.play(id, facing)
	var act := "chop" if id in CHOP_TOOLS else "pour" if id == "watering_can" else ""
	if act != "" and sprite.sprite_frames.has_animation("%s_%d" % [act, DIR_INDEX[facing]]):
		sprite.play("%s_%d" % [act, DIR_INDEX[facing]])
		_acting = duration
	return duration


func _play_anim(moving: bool) -> void:
	var anim := "%s_%d" % ["walk" if moving else "idle", DIR_INDEX[facing]]
	if sprite.animation != anim:
		sprite.play(anim)


func _to_cardinal(v: Vector2) -> Vector2i:
	if absf(v.x) > absf(v.y):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.y)))


## Idle and walk animations ("idle_0".."walk_3", by DIR_INDEX) from a character sheet laid
## out like SHEET. Villagers use it with recoloured copies of the sheet.
## Rebuilds the sprite from GameState.look (PlayerLook), keeping the current animation.
func _apply_look() -> void:
	var anim := sprite.animation
	var frame := sprite.frame
	sprite.sprite_frames = build_frames(PlayerLook.sheet(GameState.look))
	if sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)
		sprite.frame = frame
	else:
		_play_anim(false)


static func build_frames(sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for kind in ANIM_ROWS:
		for dir in 4:
			var anim := "%s_%d" % [kind, dir]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 10.0 if kind == "walk" else 6.0)
			for i in FRAMES_PER_DIR:
				var tex := AtlasTexture.new()
				tex.atlas = sheet
				var col: int = dir * FRAMES_PER_DIR + i
				tex.region = Rect2(Vector2(col, ANIM_ROWS[kind]) * Vector2(FRAME_SIZE), FRAME_SIZE)
				frames.add_frame(anim, tex)
	if sheet.get_height() >= (CHOP_ROW + 1) * FRAME_SIZE.y: # look sheets; villagers have none
		for act: String in ["chop", "pour"]:
			for dir in 4:
				var anim := "%s_%d" % [act, dir]
				frames.add_animation(anim)
				frames.set_animation_speed(anim, CHOP_FPS)
				frames.set_animation_loop(anim, false)
				for i: int in (CHOP_FRAMES if act == "chop" else POUR_FRAMES):
					var tex := AtlasTexture.new()
					tex.atlas = sheet
					tex.region = Rect2(Vector2(dir * CHOP_PER_DIR + i, CHOP_ROW) * Vector2(FRAME_SIZE), FRAME_SIZE)
					frames.add_frame(anim, tex)
	return frames
