class_name Villager
extends CharacterBody2D
## A villager in town: out and about near their home spot during their hours (in the
## square on festival days), away otherwise. Facing them and pressing E talks or, with an
## item in hand, gives it as a gift (Farm handles that through `area`).
## Looks: the farmer sheet with hair, shirt and trousers recoloured (TownDB look).

const SPEED := 26.0
const ROAM := 2.5 * 16.0 # how far from home they wander

var id := ""
var data: Dictionary = {}
var area := Interactable.new()
var present := false
var _home := Vector2.ZERO
var _target := Vector2.ZERO
var _wait := 0.0
var _facing := Vector2i.DOWN
var _sprite := AnimatedSprite2D.new()
var _shape := CollisionShape2D.new()
var _rng := RandomNumberGenerator.new()

static var _sheets: Dictionary = {}


func setup(villager_id: String, home: Vector2) -> void:
	id = villager_id
	data = TownDB.VILLAGERS[id]
	name = id.to_pascal_case()
	_home = home
	_rng.seed = hash(id)
	collision_layer = 1
	collision_mask = 1
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	_shape.shape = rect
	_shape.position = Vector2(0, -3)
	add_child(_shape)
	_sprite.sprite_frames = Player.build_frames(_sheet(id, data.look))
	_sprite.offset = Vector2(0, -16)
	add_child(_sprite)
	FxTextures.add_shadow(self, 12.0)
	area.prompt = "Nói chuyện với %s (%s)" % [data.name, data.role]
	area.needs_interact = true
	var ashape := CollisionShape2D.new()
	var arect := RectangleShape2D.new()
	arect.size = Vector2(14, 18)
	ashape.shape = arect
	ashape.position = Vector2(0, -9)
	area.add_child(ashape)
	add_child(area)
	go_home(home)


## Where they stand today (home spot, or a spot in the square on festival days).
func go_home(spot: Vector2) -> void:
	_home = spot
	position = spot
	_target = spot
	_wait = _rng.randf_range(0.5, 3.0)


func set_present(on: bool) -> void:
	present = on
	visible = on
	_shape.set_deferred("disabled", not on)
	area.set_deferred("monitorable", on)


## Turns to face the player while talking.
func look_at_point(point: Vector2) -> void:
	var d := point - global_position
	_facing = Vector2i(int(signf(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, int(signf(d.y)))
	_wait = 3.0
	_play(false)


func _physics_process(delta: float) -> void:
	if not present:
		return
	if _wait > 0.0:
		_wait -= delta
		_play(false)
		return
	var to := _target - position
	if to.length() < 2.0:
		_target = _home + Vector2(_rng.randf_range(-ROAM, ROAM), _rng.randf_range(-ROAM * 0.6, ROAM * 0.6))
		_wait = _rng.randf_range(1.5, 5.0)
		return
	velocity = to.normalized() * SPEED
	_facing = Vector2i(int(signf(to.x)), 0) if absf(to.x) > absf(to.y) else Vector2i(0, int(signf(to.y)))
	var before := position
	move_and_slide()
	if position.distance_to(before) < SPEED * delta * 0.3: # bumped into something
		_target = position
	_play(true)


func _play(walking: bool) -> void:
	_sprite.play("%s_%d" % ["walk" if walking else "idle", Player.DIR_INDEX[_facing]])


## The farmer sheet with hair, shirt and trousers swapped to `look` (cached per villager).
static func _sheet(villager_id: String, look: Array) -> Texture2D:
	if _sheets.has(villager_id):
		return _sheets[villager_id]
	var img := Player.SHEET.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var part := _part(c)
			if part >= 0:
				var to: Color = look[part]
				var shade := clampf(c.v / _part_value(part), 0.4, 1.4)
				img.set_pixel(x, y, Color.from_hsv(to.h, to.s, clampf(to.v * shade, 0.0, 1.0), c.a))
	_sheets[villager_id] = ImageTexture.create_from_image(img)
	return _sheets[villager_id]


## 0 hair (browns), 1 shirt (pale blue-white), 2 trousers (dark slate), -1 keep (skin, eyes).
static func _part(c: Color) -> int:
	if c.h > 0.04 and c.h < 0.11 and c.s > 0.38 and c.v < 0.76:
		return 0
	if c.s < 0.25 and c.v > 0.8:
		return 1
	if c.h > 0.6 and c.h < 0.72 and c.v < 0.56:
		return 2
	return -1


## Typical brightness of each part on the sheet, so shading carries over.
static func _part_value(part: int) -> float:
	return [0.6, 0.9, 0.36][part]
