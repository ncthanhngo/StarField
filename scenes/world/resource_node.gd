class_name ResourceNode
extends StaticBody2D
## One tree, stump, rock or boulder on the map. Holds its hit points; the ResourceField
## applies hits and drops. Hit and break animations are presentation only: the node is
## already out of the game state when it starts to topple or crumble.

const BOULDER_TEX: Texture2D = preload("res://assets/sprites/boulder.png")
const CAVE_ROCKS_TEX: Texture2D = preload("res://assets/sprites/cave_rocks.png")
const CAVE_ROCK_FRAMES := 9 # cave_rocks.png: plain, copper, coal, quartz, amethyst, iron, gold, gem, tinh kim
const BIG_VEINS_TEX: Texture2D = preload("res://assets/sprites/mine_big_veins.png") # 3 x 32x16
const TWIG_TEX: Texture2D = preload("res://assets/sprites/twig.png")
const LARGE_STUMP_TEX: Texture2D = preload("res://assets/sprites/large_stump.png")
const SWAY_SHADER: Shader = preload("res://scenes/fx/sway.gdshader")

var kind := ""
var hp := 0
var max_hp := 0
var spec: Dictionary = {}
var sprite := Sprite2D.new()


## spec: {"kind", "foot", "cells", "footprint", optional "tex" (DecorCatalog file), "trunk_w",
## "hp_mult" (mine rocks are tougher deeper: MineDB.rock_hp_mult)}.
func setup(resource_spec: Dictionary) -> void:
	spec = resource_spec
	kind = spec.kind
	var data := WorldDB.resource(kind)
	max_hp = maxi(roundi(data.hp * spec.get("hp_mult", 1.0)), 1)
	hp = max_hp
	name = kind.to_pascal_case()
	position = spec.foot
	sprite.centered = false
	add_child(sprite)
	var body := Rect2()
	var shadow := 0.0
	match kind:
		"boulder":
			sprite.texture = BOULDER_TEX
			sprite.hframes = data.frames
			body = Rect2(-15, -26, 30, 24)
			shadow = 34.0
		"large_stump":
			sprite.texture = LARGE_STUMP_TEX
			body = Rect2(-13, -20, 26, 18)
			shadow = 30.0
		"twig":
			sprite.texture = TWIG_TEX
			body = Rect2(-5, -6, 10, 5)
			shadow = 0.0
		_ when data.has("big"):
			sprite.texture = BIG_VEINS_TEX
			sprite.hframes = 3
			sprite.frame = data.big
			body = Rect2(-14, -7, 28, 6)
			shadow = 28.0
		_ when data.has("frame"):
			sprite.texture = CAVE_ROCKS_TEX
			sprite.hframes = CAVE_ROCK_FRAMES
			sprite.frame = data.frame
			body = Rect2(-6, -7, 12, 6)
			shadow = 14.0
		_:
			sprite.texture = DecorCatalog.tex(spec.tex)
			if kind in ["tree", "small_tree"]:
				var w: float = spec.get("trunk_w", 12.0)
				body = Rect2(-w * 0.5, -10, w, 8)
				shadow = sprite.texture.get_width() * 0.62
				var m := ShaderMaterial.new()
				m.shader = SWAY_SHADER
				m.set_shader_parameter("amplitude", 1.4 if kind == "tree" else 0.9)
				sprite.material = m
			else:
				body = Rect2(-5, -8, 10, 7)
				shadow = 15.0
	var frame_size := sprite.texture.get_size() / Vector2(sprite.hframes, 1)
	sprite.offset = Vector2(-frame_size.x * 0.5, -frame_size.y)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = body.size
	shape.shape = rect
	shape.position = body.get_center()
	add_child(shape)
	FxTextures.add_shadow(self, shadow)
	move_child(sprite, -1)


func is_tree() -> bool:
	return kind in ["tree", "small_tree", "stump", "twig", "large_stump"]


## Takes a hit of `power` (2 with an upgraded tool). Returns true when it breaks.
func take_hit(power := 1) -> bool:
	hp -= power
	if kind == "boulder":
		sprite.frame = clampi((max_hp - hp) * sprite.hframes / max_hp, 0, sprite.hframes - 1)
	return hp <= 0


## Shake on impact: trees rock around their base, rocks jitter.
func play_hit(from_dir: Vector2) -> void:
	var tw := create_tween()
	if kind in ["tree", "small_tree"]:
		var lean := 0.07 * signf(from_dir.x if absf(from_dir.x) > 0.1 else 1.0)
		tw.tween_property(sprite, "rotation", lean, 0.05)
		tw.tween_property(sprite, "rotation", -lean * 0.6, 0.09)
		tw.tween_property(sprite, "rotation", 0.0, 0.12)
	else:
		for x in [1.5, -1.5, 1.0, 0.0]:
			tw.tween_property(sprite, "position:x", x, 0.035)


## No longer blocks the way (called the moment it breaks).
func remove_collision() -> void:
	for c in get_children():
		if c is CollisionShape2D:
			c.set_deferred("disabled", true)


## Trees topple away from the player and rocks crumble; `landed` is called once it has
## hit the ground.
func play_break(from_dir: Vector2, landed: Callable) -> void:
	var tw := create_tween()
	if kind in ["tree", "small_tree"]:
		var side := signf(from_dir.x) if absf(from_dir.x) > 0.1 else 1.0
		tw.tween_property(sprite, "rotation", side * 1.45, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(landed)
		tw.tween_property(sprite, "modulate:a", 0.0, 0.35)
	else:
		tw.tween_property(sprite, "scale", Vector2(1.25, 0.6), 0.08)
		tw.parallel().tween_property(sprite, "modulate:a", 0.0, 0.12)
		tw.tween_callback(landed)
	tw.tween_callback(queue_free)
