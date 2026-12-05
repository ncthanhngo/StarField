class_name Player
extends CharacterBody2D
## Top-down farmer. Moves in 4 directions and reports action presses to the world.

signal action_pressed

## LimeZu character sheet: row 1 = idle, row 2 = walk; 6 frames per direction
## in the order right, up, left, down.
const SHEET: Texture2D = preload("res://assets/limezu/farmer.png")
const FRAME_SIZE := Vector2i(16, 32)
const FRAMES_PER_DIR := 6
const ANIM_ROWS := {"idle": 1, "walk": 2}
const DIR_INDEX := {Vector2i.RIGHT: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.DOWN: 3}
const TILE := 16

@export var speed := 80.0

## Last movement direction; picks the tile in front of the player.
var facing := Vector2i.DOWN

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_area: Area2D = $InteractArea


func _ready() -> void:
	sprite.sprite_frames = _build_frames()
	_play_anim(false)


func _physics_process(_delta: float) -> void:
	var input := Vector2.ZERO
	if not GameState.is_input_locked():
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input * speed
	if input != Vector2.ZERO:
		facing = _to_cardinal(input)
	_play_anim(input != Vector2.ZERO)
	interact_area.position = Vector2(facing) * 10.0 + Vector2(0, -4)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_open:
		return
	if event.is_action_pressed("use_tool") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		action_pressed.emit()


## Grid cell directly in front of the player's feet.
func get_target_cell() -> Vector2i:
	var point := global_position + Vector2(facing) * 12.0 + Vector2(0, -2)
	return Vector2i(floori(point.x / TILE), floori(point.y / TILE))


func get_facing_interactable() -> Interactable:
	for area in interact_area.get_overlapping_areas():
		if area is Interactable:
			return area
	return null


func face(dir: Vector2i) -> void:
	facing = dir
	_play_anim(false)


## Short squash so tool use reads visually.
func play_use_animation() -> void:
	var tw := create_tween()
	sprite.scale = Vector2(1.15, 0.85)
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.15)


func _play_anim(moving: bool) -> void:
	var anim := "%s_%d" % ["walk" if moving else "idle", DIR_INDEX[facing]]
	if sprite.animation != anim:
		sprite.play(anim)


func _to_cardinal(v: Vector2) -> Vector2i:
	if absf(v.x) > absf(v.y):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.y)))


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for kind in ANIM_ROWS:
		for dir in 4:
			var anim := "%s_%d" % [kind, dir]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 10.0 if kind == "walk" else 6.0)
			for i in FRAMES_PER_DIR:
				var tex := AtlasTexture.new()
				tex.atlas = SHEET
				var col: int = dir * FRAMES_PER_DIR + i
				tex.region = Rect2(Vector2(col, ANIM_ROWS[kind]) * Vector2(FRAME_SIZE), FRAME_SIZE)
				frames.add_frame(anim, tex)
	return frames
