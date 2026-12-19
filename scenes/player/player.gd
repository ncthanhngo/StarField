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
## Asleep in bed: the look sheet's last row (PlayerLook.SLEEP_ROW), slow breathing.
const SLEEP_SHEET_ROW := CHOP_ROW + 1
const SLEEP_FRAMES := 6
const DIR_INDEX := {Vector2i.RIGHT: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.DOWN: 3}
const TILE := 16
const STEP_DISTANCE := 15.0
## A right click on an interactable (door, bin, villager) within this many px of the player
## uses it, wherever the player faces; the pointer may miss the small area by POINT_SLACK px.
const POINT_REACH := 40.0
const POINT_SLACK := 10.0
## On mine ice the player keeps sliding: velocity eases toward the input this fast (1/s).
const ICE_GRIP := 3.0
## The world is seen this many times larger (camera zoom) while characters keep their size
## on screen: every character sprite is drawn at 1 / VIEW_ZOOM (CHAR_SCALE).
const VIEW_ZOOM := 2.0
const CHAR_SCALE := Vector2.ONE / VIEW_ZOOM
## Players with a LimeZu look (the player and the other players) are drawn at CHAR_SCALE: as
## tall as the villagers, one tile high in the world.
const LIMEZU_SCALE := CHAR_SCALE
const LIMEZU_OFFSET := Vector2(0, -15)
## Holding "run" (Shift): this many times the walking speed, the steps quicker.
const RUN_SPEED := 1.6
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
var _pose := "" # a held action frame ("anim_dir:frame") that owns the sprite until cleared
var _running := false
var _scale := CHAR_SCALE # the sprite's resting scale (sheet characters differ)
var in_bed := false # lying in bed (lie_down) until a move or an action gets them up
var _bed_exit := Vector2.ZERO # where they stand up, beside the bed
var _shadow: Sprite2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_area: Area2D = $InteractArea


var _name_tag: Label


func _ready() -> void:
	# The body moves on physics ticks (60 Hz) but the screen may draw at 144 Hz: interpolate
	# the player and its camera between ticks, or it judders against the smooth world.
	# The sprite and tool are animated in _process, so they follow the body uninterpolated.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_ON
	sprite.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	_apply_look()
	GameState.look_changed.connect(_apply_look)
	_shadow = FxTextures.add_shadow(self, 14.0 * LIMEZU_SCALE.x)
	_name_tag = RemotePlayer.own_tag()
	add_child(_name_tag)
	_tool = ToolSwing.new()
	_tool.scale = _scale
	var id: String = GameState.look.get("char", "")
	_tool.raise_shift = SheetCharacters.CHARS[id].get("raise", {}) if SheetCharacters.has(id) else {}
	_tool.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_tool)
	$Camera2D.zoom = Vector2.ONE * VIEW_ZOOM


## Online, the player's own name shows over their head, as the others' do.
func _update_name_tag() -> void:
	_name_tag.visible = Backend.online
	if _name_tag.visible:
		var shown := RemotePlayer.short_name(Plaza.my_name())
		if _name_tag.text != shown:
			_name_tag.text = shown


func _physics_process(delta: float) -> void:
	_update_name_tag()
	var input := Vector2.ZERO
	if not GameState.is_input_locked():
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if in_bed: # no sliding out of the bed's collision: a move gets up beside it
		if input != Vector2.ZERO:
			get_up(_to_cardinal(input))
		return
	# Divided by VIEW_ZOOM: on screen the player walks as fast as before the world was zoomed.
	_running = input != Vector2.ZERO and Input.is_action_pressed("run") and not GameState.is_exhausted()
	var want := input * (speed + GameState.speed_bonus()) / VIEW_ZOOM * (0.6 if GameState.is_exhausted() else 1.0) \
			* (RUN_SPEED if _running else 1.0)
	velocity = velocity.lerp(want, clampf(ICE_GRIP * delta, 0.0, 1.0)) if on_ice else want
	if input != Vector2.ZERO:
		facing = _to_cardinal(input)
		_aim = NO_AIM
		_acting = 0.0
	_acting = maxf(_acting - delta, 0.0)
	if _acting <= 0.0 and _pose == "":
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
	if in_bed and (event.is_action_pressed("interact") or event.is_action_pressed("use_tool")):
		get_viewport().set_input_as_handled()
		get_up(Vector2i.DOWN)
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


## Lies down in bed with the head at `pillow` (the bed's quilt hides the body); getting up
## puts them at `exit`. Looks without a sleep row (whole-sheet characters) lie on their side.
func lie_down(pillow: Vector2, exit: Vector2) -> void:
	in_bed = true
	_bed_exit = exit
	velocity = Vector2.ZERO
	_acting = 0.0
	_pose = ""
	global_position = pillow
	reset_physics_interpolation()
	_shadow.hide()
	facing = Vector2i.DOWN
	if sprite.sprite_frames.has_animation("sleep"):
		sprite.play("sleep")
	else:
		sprite.play("idle_3")
		sprite.rotation = -PI / 2


## Out of bed (if in it) without moving: for a jump to another place.
func leave_bed() -> void:
	if not in_bed:
		return
	in_bed = false
	sprite.rotation = 0.0
	_shadow.show()
	_play_anim(false)


## Gets out of bed and stands beside it, facing `dir`.
func get_up(dir: Vector2i) -> void:
	if not in_bed:
		return
	leave_bed()
	global_position = _bed_exit
	reset_physics_interpolation()
	face(dir)


func get_facing_interactable() -> Interactable:
	if in_bed:
		return null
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


## Short squash so tool use reads visually; a body that can crouch crouches (pick, harvest).
func play_use_animation() -> void:
	_play_action("plant")
	var tw := create_tween()
	sprite.scale = Vector2(1.15, 0.85) * _scale
	tw.tween_property(sprite, "scale", _scale, 0.15)


## Swings the tool for item `id` and leans the body into it. Returns the swing duration.
func play_tool(id: String) -> float:
	var tw := create_tween()
	var lean := Vector2(facing) * 1.5
	tw.tween_property(sprite, "position", -lean * 0.5 + Vector2(0, -1), 0.08)
	tw.parallel().tween_property(sprite, "scale", Vector2(0.92, 1.08) * _scale, 0.08)
	tw.tween_property(sprite, "position", lean, 0.08)
	tw.parallel().tween_property(sprite, "scale", Vector2(1.12, 0.9) * _scale, 0.08)
	tw.tween_property(sprite, "position", Vector2.ZERO, 0.14)
	tw.parallel().tween_property(sprite, "scale", _scale, 0.14)
	_tool.position = hand_shift()
	var duration := _tool.play(id, facing)
	var act := "chop" if id in CHOP_TOOLS else "pour" if id == "watering_can" \
		else "plant" if ItemDB.get_item(id).has("crop") else ""
	if act != "" and sprite.sprite_frames.has_animation("%s_%d" % [act, DIR_INDEX[facing]]):
		sprite.play("%s_%d" % [act, DIR_INDEX[facing]])
		_acting = maxf(duration, _anim_length())
	return duration


## Plays action `act` once if this body has it (only some sheets do).
func _play_action(act: String) -> void:
	var anim := "%s_%d" % [act, DIR_INDEX[facing]]
	if _pose == "" and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)
		_acting = _anim_length()


func _anim_length() -> float:
	var frames := sprite.sprite_frames
	return frames.get_frame_count(sprite.animation) / maxf(frames.get_animation_speed(sprite.animation), 1.0)


## Holds frame `frame` of action `act` (negative: from the end) until hold_pose(""), for
## a body that has the action. Returns whether it does (the fishing rod then draws no arms).
func hold_pose(act: String, frame := 0) -> bool:
	var anim := "%s_%d" % [act, DIR_INDEX[facing]]
	if act == "" or not sprite.sprite_frames.has_animation(anim):
		if _pose != "":
			_pose = ""
			_play_anim(false)
		return false
	var n := sprite.sprite_frames.get_frame_count(anim)
	var f := clampi(frame + n if frame < 0 else frame, 0, n - 1)
	var key := "%s:%d" % [anim, f]
	if _pose != key:
		_pose = key
		sprite.play(anim)
		sprite.pause()
		sprite.frame = f
	return true


func _play_anim(moving: bool) -> void:
	var anim := "%s_%d" % ["walk" if moving else "idle", DIR_INDEX[facing]]
	# A body with its own run strides it; the others walk faster.
	var run := "run_%d" % DIR_INDEX[facing]
	var runs := moving and _running and sprite.sprite_frames.has_animation(run)
	if runs:
		anim = run
	if sprite.animation != anim:
		sprite.play(anim)
	sprite.speed_scale = RUN_SPEED if moving and _running and not runs else 1.0


func _to_cardinal(v: Vector2) -> Vector2i:
	if absf(v.x) > absf(v.y):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.y)))


## Where this character's hands are against the chibi's the tools are drawn for (mirrored
## when facing left): the tool and rod are moved by it so the handle sits in the hands.
func hand_shift() -> Vector2:
	var id: String = GameState.look.get("char", "")
	var hand: Vector2 = SheetCharacters.CHARS[id].get("hand", Vector2.ZERO) if SheetCharacters.has(id) else Vector2.ZERO
	return Vector2(hand.x * (-1.0 if facing == Vector2i.LEFT else 1.0 if facing == Vector2i.RIGHT else 0.0), hand.y) * _scale


## The colours of the arms drawn holding the fishing rod: outline, sleeve, skin.
func arm_colors() -> Array:
	var id: String = GameState.look.get("char", "")
	if SheetCharacters.has(id) and SheetCharacters.CHARS[id].has("arms"):
		return SheetCharacters.CHARS[id].arms
	var skin := PlayerLook.skin_color(GameState.look) # the drawn arms match the sprite's bare arms
	return [RodPose.SKIN_OUTLINE, skin, skin]


## The scale of the body the held tools and the fishing rod are drawn for.
func body_scale() -> Vector2:
	return _scale


## Idle and walk animations ("idle_0".."walk_3", by DIR_INDEX) from a character sheet laid
## out like SHEET. Villagers use it with recoloured copies of the sheet.
## Rebuilds the sprite from GameState.look (PlayerLook), keeping the current animation.
func _apply_look() -> void:
	var anim := sprite.animation
	var frame := sprite.frame
	var id: String = GameState.look.get("char", "")
	if SheetCharacters.has(id): # TRIAL: a whole-sheet character
		sprite.sprite_frames = SheetCharacters.frames(id)
		sprite.offset = SheetCharacters.CHARS[id].offset
		_scale = CHAR_SCALE * SheetCharacters.CHARS[id].scale # villager size, like the LimeZu look
	else:
		sprite.sprite_frames = build_frames(PlayerLook.sheet(GameState.look))
		sprite.offset = LIMEZU_OFFSET
		_scale = LIMEZU_SCALE
	sprite.scale = _scale
	if _tool != null:
		_tool.scale = _scale # tools are drawn for the chibi body, sized like the sprite
		_tool.raise_shift = SheetCharacters.CHARS[id].get("raise", {}) if SheetCharacters.has(id) else {}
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
	if sheet.get_height() >= (SLEEP_SHEET_ROW + 1) * FRAME_SIZE.y:
		frames.add_animation("sleep")
		frames.set_animation_speed("sleep", 2.0)
		for i in SLEEP_FRAMES:
			var tex := AtlasTexture.new()
			tex.atlas = sheet
			tex.region = Rect2(Vector2(i, SLEEP_SHEET_ROW) * Vector2(FRAME_SIZE), FRAME_SIZE)
			frames.add_frame("sleep", tex)
	return frames
