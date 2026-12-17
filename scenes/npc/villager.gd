class_name Villager
extends CharacterBody2D
## A villager in town. Follows their TownDB schedule: steps out of their door, walks the
## streets (TownArea.path) to each spot of the day and strolls around it, goes into their
## shop (standing behind the counter, see ShopInterior) and walks home at night. On festival days they gather in the square. Facing them and pressing
## E talks or, with an item in hand, gives it as a gift (Social, via `area`).
## Looks: the farmer sheet with hair, shirt and trousers recoloured (TownDB look).

const SPEED := 34.0
const WANDER := 2 # cells around their spot they stroll to

var id := ""
var data: Dictionary = {}
var area := Interactable.new()
var present := false
var indoors := false # standing inside their shop
## Schedule goal (a local town cell, or "home"); TownArea.refresh sets it.
var goal: Variant = null
## Where they live: TownArea, or a Resident for a newcomer. Gives spot(cell),
## path(from, cell), walkable(cell) and door_of(id).
var town
var _spot_cell := Vector2i.ZERO
var _path: Array[Vector2] = []
var _going_in := false
## The door they went in by (local cell); they come back out there.
var door_cell := Vector2i(-1, -1)
var _inside_spot := Vector2.INF # where to stand once in (INF: out of sight)
var _wait := 0.0
var _facing := Vector2i.DOWN
var _sprite := AnimatedSprite2D.new()
var _shape := CollisionShape2D.new()
var _rng := RandomNumberGenerator.new()

static var _sheets: Dictionary = {}


func setup(villager_id: String, owner_town) -> void:
	id = villager_id
	town = owner_town
	data = TownDB.VILLAGERS[id]
	name = id.to_pascal_case()
	_rng.seed = hash(id)
	collision_layer = 1 # the player bumps into them
	collision_mask = 0 # they follow street paths, so they never need to slide around things
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	_shape.shape = rect
	_shape.position = Vector2(0, -3)
	add_child(_shape)
	_sprite.sprite_frames = Player.build_frames(_sheet(id, data.look))
	_sprite.offset = Vector2(0, -16)
	_sprite.scale = Player.CHAR_SCALE # characters keep their on-screen size (Player.VIEW_ZOOM)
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
	set_present(false)


## Stands at `cell` (local) right away, outdoors.
func place(cell: Vector2i) -> void:
	_path.clear()
	_going_in = false
	indoors = false
	_spot_cell = cell
	position = town.spot(cell)
	_wait = _rng.randf_range(0.5, 3.0)
	set_present(true)


## Walks along the streets to `cell`; with `inside`, goes in through the door on arrival
## (to stand at `inside_spot` in the shop, or out of sight). Steps out of their door first
## if they were in.
func walk_to(cell: Vector2i, inside := false, inside_spot := Vector2.INF) -> void:
	if not present or indoors:
		indoors = false
		position = town.spot(door_cell if door_cell.x >= 0 else town.door_of(id))
		set_present(true)
	_spot_cell = cell
	_going_in = inside
	if inside:
		door_cell = cell
	_inside_spot = inside_spot
	_path = town.path(position, cell)
	_wait = 0.0


## Stands at `spot` inside their shop (world position), facing the room.
func place_inside(spot: Vector2) -> void:
	_path.clear()
	_going_in = false
	indoors = true
	door_cell = town.door_of(id)
	position = spot
	_facing = Vector2i.DOWN
	set_present(true)


## Goes in (out of sight) at once, by `door` (local cell; default: their shop's).
func go_inside(door := Vector2i(-1, -1)) -> void:
	_path.clear()
	_going_in = false
	indoors = false
	door_cell = door if door.x >= 0 else town.door_of(id)
	position = town.spot(door_cell)
	set_present(false)


func is_walking() -> bool:
	return not _path.is_empty()


func set_present(on: bool) -> void:
	present = on
	visible = on
	_shape.set_deferred("disabled", not on)
	area.set_deferred("monitorable", on)


## Turns to face the player while talking (and stops for a moment).
func look_at_point(point: Vector2) -> void:
	_face(point - global_position)
	_wait = maxf(_wait, 3.0)
	_play(false)


func _physics_process(delta: float) -> void:
	if not present:
		return
	if _path.is_empty():
		if _going_in:
			if _inside_spot == Vector2.INF:
				go_inside()
			else:
				place_inside(_inside_spot)
			return
		if indoors:
			_play(false)
			return
		_wait -= delta
		_play(false)
		if _wait <= 0.0:
			_stroll()
		return
	if _wait > 0.0 and not _going_in: # paused to talk
		_wait -= delta
		_play(false)
		return
	var to := _path[0] - position
	var step := SPEED * delta
	if to.length() <= step:
		position = _path.pop_front()
	else:
		position += to.normalized() * step
	_face(to)
	_play(true)


func _face(d: Vector2) -> void:
	if not d.is_zero_approx():
		_facing = Vector2i(int(signf(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, int(signf(d.y)))


## A short walk near their spot, then back to standing around.
func _stroll() -> void:
	_wait = _rng.randf_range(2.0, 6.0)
	var near := _spot_cell + Vector2i(_rng.randi_range(-WANDER, WANDER), _rng.randi_range(-WANDER, WANDER))
	if town.walkable(near):
		_path = town.path(position, near)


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
