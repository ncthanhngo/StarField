class_name BarnHerd
extends Node2D
## The big barn and its cows and goats (numbers in WorldDB). The barn on the farm map shows
## once Progress.built("barn"); until then its lot has a sign and the door only tells what the
## lot is for. Animals bought at the ranch (Progress.animals) turn up inside. Each night every
## animal eats one fiber from the trough; a grown, fed cow leaves milk in front of its stall
## each morning, a goat every other morning. Petting (action button) once a day and being fed
## raise its love, hunger lowers it; love sets the milk's quality.

const TEXTURES := {"cow": preload("res://assets/sprites/cow.png"), "goat": preload("res://assets/sprites/goat.png")}
const MILK := {"cow": "sua_bo", "goat": "sua_de"}
const EVERY := {"cow": 1, "goat": 2} # days between milkings

var hopper := 0
## {"kind", "age", "love", "petted": last day petted, "made": last day it gave milk,
## "fed": ate last night, "node": Sprite2D, "target", "wait"}
var animals: Array[Dictionary] = []
var products: Dictionary = {} # world cell -> {"id", "q", "node"}
var _farm: Farm
var _barn: BarnInterior
var _rng := RandomNumberGenerator.new()
var _cleared := false


func setup(farm: Farm) -> void:
	_farm = farm
	_barn = farm.barn
	_rng.seed = 919
	_barn.hopper.interacted.connect(fill_hopper)
	refresh_building()
	_sync()
	_update_prompt()


## Shows the barn once it stands, the sign on the lot until then. The first morning it
## stands, whatever still lies on the lot (an old save's trees, soil or objects) is cleared.
func refresh_building() -> void:
	var up := Progress.built("barn")
	var map := _farm.map
	map.barn.visible = up
	for c in map.barn.get_children():
		if c is CollisionShape2D:
			(c as CollisionShape2D).set_deferred("disabled", not up)
	map.barn_sign.visible = not up
	var door: Interactable = map.doors["barn"]
	door.prompt = "Chuồng lớn: Vào trong" if up else ("Chuồng lớn đang xây" if Progress.buildings.has("barn")
		else "Bãi đất để xây chuồng lớn")
	if up and not _cleared:
		_cleared = true
		_clear_lot()


## The door of the barn (or of its lot): false when there is no barn to go into yet.
func can_enter() -> bool:
	if Progress.built("barn"):
		return true
	if Progress.buildings.has("barn"):
		GameState.notify("Đạt đang dựng chuồng, %d ngày nữa xong." % (Progress.buildings.barn + ShopDB.BUILD_DAYS - GameTime.day))
	else:
		GameState.notify("Bãi đất để xây chuồng lớn: đặt xây ở Xưởng Mộc Gió Tây trong làng.")
	return false


func fill_hopper() -> void:
	var room := WorldDB.BARN_HOPPER_MAX - hopper
	var have := GameState.count_of("fiber")
	if have == 0 or room == 0:
		GameState.notify("Máng cỏ: %d/%d xơ cỏ. %s" % [hopper, WorldDB.BARN_HOPPER_MAX,
			"Đã đầy." if room == 0 else "Cắt cỏ dại hoặc mua xơ cỏ ở Trại Gà."])
		Sfx.play("error" if room > 0 else "select")
		return
	var put := mini(room, have)
	GameState.remove_item("fiber", put)
	hopper += put
	Sfx.play("plant")
	GameState.notify("Đổ %d xơ cỏ vào máng (%d/%d)." % [put, hopper, WorldDB.BARN_HOPPER_MAX])
	_update_prompt()


## Overnight: each animal eats from the trough (or goes hungry), grows a day older, and a
## grown fed one whose turn it is leaves milk at a free stall.
func advance_day() -> void:
	_sync()
	var free: Array[Vector2i] = []
	for c in _barn.pail_cells:
		if not products.has(c):
			free.append(c)
	var tomorrow := GameTime.day + 1
	for a in animals:
		a.fed = hopper > 0
		if a.fed:
			hopper -= 1
		a.love = clampi(a.love + (WorldDB.LOVE_FED if a.fed else WorldDB.LOVE_HUNGRY), 0, WorldDB.LOVE_MAX)
		a.age += 1
		if a.fed and a.age >= WorldDB.GROWN_DAYS and tomorrow - a.made >= EVERY[a.kind] and not free.is_empty():
			a.made = tomorrow
			_leave(free.pop_front(), MILK[a.kind], quality(a.love))
		_scale(a)
	_place_all()
	_update_prompt()


static func quality(love: int) -> int:
	return 2 if love >= WorldDB.LOVE_GOLD else 1 if love >= WorldDB.LOVE_SILVER else 0


func has_product(cell: Vector2i) -> bool:
	return products.has(cell)


## The action button in the barn: milk off the floor, or a pat for the animal in front.
func collect(cell: Vector2i) -> bool:
	if _farm.zone != "barn":
		return false
	if products.has(cell):
		var p: Dictionary = products[cell]
		if not GameState.can_fit(p.id):
			GameState.notify(GameState.bag_full_text())
			Sfx.play("error")
			return true
		GameState.add_item(p.id, 1, p.q)
		Progress.add_stat("milk")
		Progress.add_xp("farming", 5)
		Sfx.play("egg")
		_farm.fx.fly_item(ItemDB.get_icon(p.id), p.node.global_position, _farm.player, "+1 " + ItemDB.quality_name(p.id, p.q))
		p.node.queue_free()
		products.erase(cell)
		_farm.player.play_use_animation()
		return true
	return pet(cell)


## Pets the animal standing on (or next to the middle of) `cell`, once a day each.
func pet(cell: Vector2i) -> bool:
	var at := _farm.cell_center(cell)
	for a in animals:
		if (a.node as Sprite2D).position.distance_to(at) <= 14.0:
			var name := "Bò" if a.kind == "cow" else "Dê"
			if a.petted == GameTime.day:
				GameState.notify("%s đã được vuốt ve hôm nay. Thương: %d/%d" % [name, a.love / 100, WorldDB.LOVE_MAX / 100])
			else:
				a.petted = GameTime.day
				a.love = mini(WorldDB.LOVE_MAX, a.love + WorldDB.LOVE_PET)
				_farm.fx.sparkle(a.node.global_position + Vector2(0, -16), 3)
				Sfx.play("select")
				GameState.notify("%s dụi đầu vào tay bạn. Thương: %d/%d%s" % [name, a.love / 100, WorldDB.LOVE_MAX / 100,
					"" if a.age >= WorldDB.GROWN_DAYS else " (còn nhỏ, %d ngày nữa lớn)" % (WorldDB.GROWN_DAYS - a.age)])
			_farm.player.play_use_animation()
			return true
	return false


func _process(delta: float) -> void:
	_sync()
	for a in animals:
		var s: Sprite2D = a.node
		a.wait -= delta
		var to: Vector2 = a.target - s.position
		if to.length() < 1.0:
			s.frame = 0
			if a.wait <= 0.0:
				a.target = _random_spot()
				a.wait = _rng.randf_range(2.0, 6.0)
			continue
		s.position += to.normalized() * minf(to.length(), 10.0 * delta)
		s.flip_h = to.x < 0.0
		s.frame = int(Time.get_ticks_msec() / 220) % 2


func save_state() -> Dictionary:
	var herd: Array = []
	for a in animals:
		herd.append([a.kind, a.age, a.love, a.petted, a.made])
	var left: Array = []
	for c: Vector2i in products:
		left.append([c, products[c].id, products[c].q])
	return {"hopper": hopper, "animals": herd, "products": left}


func load_state(s: Dictionary) -> void:
	hopper = s.get("hopper", 0)
	for a in animals:
		a.node.queue_free()
	animals.clear()
	for h: Array in s.get("animals", []):
		_add(h[0], h[1], h[2], h[3], h[4])
	for c: Vector2i in products:
		products[c].node.queue_free()
	products.clear()
	for p: Array in s.get("products", []):
		_leave(p[0], p[1], p[2])
	_sync()
	_cleared = false
	refresh_building()
	_update_prompt()


## Animals bought at the ranch move in.
func _sync() -> void:
	for kind: String in ["cow", "goat"]:
		var have := animals.filter(func(a: Dictionary) -> bool: return a.kind == kind).size()
		for i in Progress.animals.get(kind, 0) - have:
			_add(kind, 0, 0, 0, 0)


func _add(kind: String, age: int, love: int, petted: int, made: int) -> void:
	var s := Sprite2D.new()
	s.texture = TEXTURES[kind]
	s.hframes = 2
	s.offset = Vector2(0, -12)
	_farm.entities.add_child(s)
	FxTextures.add_shadow(s, 18.0)
	var a := {"kind": kind, "age": age, "love": love, "petted": petted, "made": made, "fed": false, "node": s,
		"target": Vector2.ZERO, "wait": 0.0}
	animals.append(a)
	s.position = _random_spot()
	a.target = s.position
	_scale(a)


## Young ones are smaller.
func _scale(a: Dictionary) -> void:
	var k := 1.0 if a.age >= WorldDB.GROWN_DAYS else 0.7
	(a.node as Sprite2D).scale = Vector2(k, k)


func _place_all() -> void:
	for a in animals:
		a.node.position = _random_spot()
		a.target = a.node.position
		a.wait = _rng.randf_range(0.0, 3.0)


func _random_spot() -> Vector2:
	var r := _barn.roam
	return (r.position + Vector2(_rng.randf() * r.size.x, _rng.randf() * r.size.y)).round()


func _leave(cell: Vector2i, id: String, q: int) -> void:
	var s := Sprite2D.new()
	s.texture = ItemDB.get_icon(id)
	s.scale = Vector2(0.8, 0.8)
	s.position = Vector2(cell * 16) + Vector2(8, 10)
	_farm.entities.add_child(s)
	products[cell] = {"id": id, "q": q, "node": s}


func _update_prompt() -> void:
	_barn.hopper.prompt = "Máng cỏ (%d/%d xơ cỏ): Đổ xơ vào" % [hopper, WorldDB.BARN_HOPPER_MAX]


## Clears the barn's lot: trees and rocks from an old save go, soil and weeds turn back to
## grass, objects set down there (and what a chest held) come back by post.
func _clear_lot() -> void:
	var parcel := {}
	for cell in _farm.map._cells_of(_farm.map.barn_lot):
		var node := _farm.resources.at(cell)
		if node != null:
			_farm.resources._remove(node)
		if _farm.weeds.has(cell):
			_farm.clear_weed(cell)
		if _farm.plots.has(cell):
			_farm.clear_plot(cell)
		_farm.map.tillable.erase(cell)
		var id := _farm.placeables.at(cell)
		if id != "":
			parcel[id] = parcel.get(id, 0) + 1
			for slot: Variant in _farm.placeables.objects[cell].items:
				if slot != null:
					parcel[slot.id] = parcel.get(slot.id, 0) + slot.count
			_farm.placeables._remove(cell)
	if not parcel.is_empty():
		Progress.parcels["parcel:%d:barn" % GameTime.day] = parcel
