class_name Livestock
extends Node2D
## The coop's hens. With the hatch open they spend the day (7:00-18:00) out in the fenced
## pasture and feed on grass; otherwise they stay inside and eat from the trough, which the
## player fills with fiber. Every fed hen lays an egg overnight in front of a nest box;
## the player picks eggs up with the action button. Ducks (Progress.animals "duck", once the
## coop is enlarged) live with them and lay duck eggs, from year 2 now and then a feather.

const CHICKEN_TEX: Texture2D = preload("res://assets/sprites/chicken.png")
const DUCK_TEX: Texture2D = preload("res://assets/sprites/duck.png")
const OUT_FROM := 7.0
const OUT_UNTIL := 18.0

var hatch_open := true
var hopper := 0 # fiber in the trough
var eggs: Dictionary = {} # world cell -> Sprite2D
var egg_ids: Dictionary = {} # world cell -> item id when not a hen's egg (duck egg, feather)
var hens: Array[Dictionary] = [] # {"node", "target", "wait", "grazed"}
var ducks: Array[Dictionary] = [] # the same, for ducks
var _farm: Farm
var _coop: CoopInterior
var _pasture := Rect2()
var _hatch: Interactable
var _entities: Node2D
var _rng := RandomNumberGenerator.new()
var _outside := false
var _cluck := 0.0


func setup(farm: Farm) -> void:
	_farm = farm
	_coop = farm.coop
	_pasture = farm.map.pasture
	_hatch = farm.map.coop_hatch
	_entities = farm.entities
	_rng.seed = 333
	_coop.hopper.interacted.connect(fill_hopper)
	_coop.set_big(Progress.built("coop2"))
	_hatch.interacted.connect(toggle_hatch)
	_sync_hens()
	_outside = should_be_outside()
	_place_all()
	_update_prompts()


func should_be_outside() -> bool:
	var hour := GameTime.get_day_hour()
	return hatch_open and hour >= OUT_FROM and hour < OUT_UNTIL


func toggle_hatch() -> void:
	hatch_open = not hatch_open
	Sfx.play("door")
	GameState.notify("Đã mở cửa chuồng: gà sẽ ra bãi cỏ ăn ban ngày." if hatch_open
		else "Đã đóng cửa chuồng: gà ở trong, cần xơ cỏ trong máng.")
	_update_prompts()


## Moves all fiber from the bag into the trough (up to its capacity).
func fill_hopper() -> void:
	var room := WorldDB.HOPPER_MAX - hopper
	var have := GameState.count_of("fiber")
	if have == 0 or room == 0:
		GameState.notify("Máng ăn: %d/%d xơ cỏ. %s" % [hopper, WorldDB.HOPPER_MAX,
			"Đã đầy." if room == 0 else "Cắt cỏ dại để lấy xơ."])
		Sfx.play("error" if room > 0 else "select")
		return
	var put := mini(room, have)
	GameState.remove_item("fiber", put)
	hopper += put
	Sfx.play("plant")
	GameState.notify("Đổ %d xơ cỏ vào máng (%d/%d)." % [put, hopper, WorldDB.HOPPER_MAX])
	_update_prompts()


## Overnight: each hen or duck that grazed or found fiber in the trough lays an egg.
func advance_day() -> void:
	_coop.set_big(Progress.buildings.has("coop2") and GameTime.day + 1 >= Progress.buildings.coop2 + ShopDB.BUILD_DAYS)
	var nests: Array[Vector2i] = []
	for c in _coop.nest_cells:
		if not eggs.has(c):
			nests.append(c)
	for bird in hens + ducks:
		var fed: bool = bird.grazed
		if not fed and hopper > 0:
			hopper -= 1
			fed = true
		bird.grazed = false
		if fed and not nests.is_empty():
			var id := "egg"
			if bird.get("duck", false):
				id = "long_vit" if GameTime.year() >= 2 and _rng.randf() < WorldDB.DUCK_FEATHER_CHANCE else "trung_vit"
			_lay(nests.pop_front(), id)
	_outside = false
	_place_all()
	_update_prompts()


## The coop's look and nests follow its upgrade (after loading Progress).
func refresh_coop() -> void:
	_coop.set_big(Progress.built("coop2"))
	_sync_hens()


func save_state() -> Dictionary:
	return {"hatch_open": hatch_open, "hopper": hopper, "eggs": eggs.keys(), "egg_ids": egg_ids.duplicate()}


func load_state(s: Dictionary) -> void:
	hatch_open = s.hatch_open
	hopper = s.hopper
	for cell: Vector2i in eggs:
		eggs[cell].queue_free()
	eggs.clear()
	egg_ids.clear()
	_coop.set_big(Progress.built("coop2"))
	var ids: Dictionary = s.get("egg_ids", {})
	for cell: Vector2i in s.eggs:
		_lay(cell, ids.get(cell, "egg"))
	_sync_hens()
	_outside = should_be_outside()
	_place_all()
	_update_prompts()


func has_egg(cell: Vector2i) -> bool:
	return eggs.has(cell)


func collect(cell: Vector2i) -> bool:
	if not eggs.has(cell):
		return false
	if not GameState.can_fit("egg"):
		GameState.notify(GameState.bag_full_text())
		Sfx.play("error")
		return true
	var id: String = egg_ids.get(cell, "egg")
	if not GameState.can_fit(id):
		GameState.notify(GameState.bag_full_text())
		Sfx.play("error")
		return true
	var s: Sprite2D = eggs[cell]
	eggs.erase(cell)
	egg_ids.erase(cell)
	GameState.add_item(id, 1)
	Sfx.play("egg")
	_farm.fx.fly_item(ItemDB.get_icon(id), s.global_position, _farm.player, "+1")
	s.queue_free()
	return true


func _process(delta: float) -> void:
	_sync_hens()
	var outside := should_be_outside()
	if outside != _outside:
		_outside = outside
		_place_all()
	for bird in hens + ducks:
		if outside:
			bird.grazed = true
		_wander(bird, delta)
	_cluck -= delta
	if _cluck <= 0.0:
		_cluck = _rng.randf_range(6.0, 14.0)
		var p: Vector2 = _farm.player.global_position
		if p.distance_to(hens[0].node.position) < 120.0:
			Sfx.play("cluck")


func _wander(hen: Dictionary, delta: float) -> void:
	var s: Sprite2D = hen.node
	hen.wait -= delta
	var to: Vector2 = hen.target - s.position
	if to.length() < 1.0:
		s.frame = 0
		if hen.wait <= 0.0:
			hen.target = _random_spot()
			hen.wait = _rng.randf_range(1.0, 4.0)
		return
	s.position += to.normalized() * minf(to.length(), 14.0 * delta)
	s.flip_h = to.x < 0.0
	s.frame = int(Time.get_ticks_msec() / 150) % 2


## A hen or duck bought in town turns up in the coop.
func _sync_hens() -> void:
	while hens.size() < GameState.hens:
		hens.append(_bird(CHICKEN_TEX, false))
	while ducks.size() < Progress.animals.get("duck", 0):
		ducks.append(_bird(DUCK_TEX, true))


func _bird(tex: Texture2D, duck: bool) -> Dictionary:
	var s := Sprite2D.new()
	s.texture = tex
	s.hframes = 2
	s.offset = Vector2(0, -7)
	_entities.add_child(s)
	FxTextures.add_shadow(s, 10.0)
	var bird := {"node": s, "target": Vector2.ZERO, "wait": 0.0, "grazed": false, "duck": duck}
	s.position = _random_spot()
	bird.target = s.position
	return bird


func _place_all() -> void:
	for hen in hens + ducks:
		var s: Sprite2D = hen.node
		s.position = _random_spot()
		hen.target = s.position
		hen.wait = _rng.randf_range(0.0, 2.0)


func _random_spot() -> Vector2:
	var r := _pasture if _outside else _coop.roam
	return (r.position + Vector2(_rng.randf() * r.size.x, _rng.randf() * r.size.y)).round()


func _lay(cell: Vector2i, id := "egg") -> void:
	var s := Sprite2D.new()
	s.texture = ItemDB.get_icon(id)
	if id != "egg":
		egg_ids[cell] = id
	s.scale = Vector2(0.75, 0.75)
	s.position = Vector2(cell * 16) + Vector2(8, 10)
	_entities.add_child(s)
	eggs[cell] = s


func _update_prompts() -> void:
	_hatch.prompt = "Cửa chuồng gà: %s" % ("Đóng lại" if hatch_open else "Mở cho gà ra bãi cỏ")
	_coop.hopper.prompt = "Máng ăn (%d/%d xơ cỏ): Đổ xơ vào" % [hopper, WorldDB.HOPPER_MAX]
