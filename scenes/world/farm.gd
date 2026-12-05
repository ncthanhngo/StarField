class_name Farm
extends Node2D
## Farm map. Builds tiles and props in code, owns soil and crop state,
## and routes the player's action button to objects, crops, tools or fishing.

signal sleep_requested
signal shop_requested

const TILE := 16
const MAP_SIZE := Vector2i(48, 32)

# LimeZu sheets (git-ignored, see tools/import_limezu_assets.sh) + generated soil/crops.
const TERRAIN: Texture2D = preload("res://assets/limezu/terrain.png")
const CAMPING: Texture2D = preload("res://assets/limezu/camping.png")
const WATER_TEX: Texture2D = preload("res://assets/limezu/water.png")
const SHOP_TEX: Texture2D = preload("res://assets/limezu/shop.png")
const CART_TEX: Texture2D = preload("res://assets/limezu/shipping_cart.png")
const FISH_CRATE_TEX: Texture2D = preload("res://assets/limezu/fish_crate.png")
const TREE_TEXES: Array[Texture2D] = [preload("res://assets/limezu/tree_1.png"), preload("res://assets/limezu/tree_2.png")]
const FARM_TILES: Texture2D = preload("res://assets/tilesets/farm_tiles.png")
const CROPS_TEX: Texture2D = preload("res://assets/sprites/crops.png")

const SRC_TERRAIN := 0
const SRC_FARM := 1
const SRC_WATER := 2
const SRC_CAMPING := 3
const T_GRASS := Vector2i(1, 7)
const T_DIRT := Vector2i(1, 31) # farmable soil
const T_PATH := Vector2i(9, 31)
const T_TILLED := Vector2i(0, 0)
const T_WET := Vector2i(1, 0)
# Water autotile (3x3, 8 animation frames laid out every 3 columns).
const W_BANK_N := Vector2i(1, 0)
const W_WATER := Vector2i(1, 1)
const W_BANK_S := Vector2i(1, 2)
const WATER_FRAMES := 8
const T_BRIDGE: Array[Vector2i] = [Vector2i(3, 16), Vector2i(4, 16)]
const HOUSE_REGION := Rect2(48, 656, 80, 112) # cabin in camping.png

const RIVER_TOP := 17 # north bank row; water rows follow, south bank at RIVER_TOP + 4
const BRIDGE_COLS: Array[int] = [23, 24]
const FARM_RECT := Rect2i(13, 4, 20, 9)
const HOUSE_DOOR_CELL := Vector2i(6, 8)

const ENERGY_HOE := 2
const ENERGY_WATER := 2

## Vector2i -> {"watered": bool, "crop": String, "growth": int, "sprite": Sprite2D}
var plots: Dictionary = {}

@onready var ground: TileMapLayer = $Ground
@onready var water: TileMapLayer = $Water
@onready var soil: TileMapLayer = $Soil
@onready var bridge: TileMapLayer = $Bridge
@onready var entities: Node2D = $Entities
@onready var player: Player = $Entities/Player
@onready var fishing: Fishing = $Fishing
@onready var cursor: Line2D = $Cursor
@onready var daylight: CanvasModulate = $Daylight


func _ready() -> void:
	var tileset := _build_tileset()
	for layer in [ground, water, soil, bridge]:
		layer.tile_set = tileset
	_build_map()
	_build_props()
	_build_bounds()
	_fit_camera()
	player.action_pressed.connect(_on_player_action)
	fishing.setup(self, player)
	GameTime.time_changed.connect(func(_d: int, _h: int, _m: int) -> void: _update_daylight())
	_update_daylight()


func _process(_delta: float) -> void:
	var cell := player.get_target_cell()
	var show := not GameState.is_input_locked() and _in_map(cell)
	cursor.visible = show
	if show:
		cursor.position = Vector2(cell * TILE)


# --- player actions --------------------------------------------------------

func _on_player_action() -> void:
	if fishing.is_active():
		fishing.on_action()
		return
	var obj := player.get_facing_interactable()
	if obj != null:
		obj.interact()
		return
	var cell := player.get_target_cell()
	if plots.has(cell) and is_ripe(cell):
		harvest(cell)
		return
	_use_item(GameState.selected_id(), cell)


func _use_item(id: String, cell: Vector2i) -> void:
	match ItemDB.get_type(id):
		ItemDB.TYPE_TOOL:
			match id:
				"hoe":
					_use_hoe(cell)
				"watering_can":
					_use_watering_can(cell)
				"fishing_rod":
					fishing.try_cast()
		ItemDB.TYPE_SEED:
			_use_seed(id, cell)
		ItemDB.TYPE_CROP, ItemDB.TYPE_FISH:
			GameState.notify("Mang tới thùng gỗ cạnh nhà để bán.")


func _use_hoe(cell: Vector2i) -> void:
	if not can_till(cell):
		if not plots.has(cell):
			GameState.notify("Chỉ cuốc được trên khu đất trồng.")
			Sfx.play("error")
		return
	if not GameState.use_energy(ENERGY_HOE):
		return
	till(cell)
	player.play_use_animation()
	Sfx.play("hoe")


func _use_watering_can(cell: Vector2i) -> void:
	if not plots.has(cell):
		GameState.notify("Hãy tưới lên ô đất đã cuốc.")
		Sfx.play("error")
		return
	if plots[cell].watered:
		return
	if not GameState.use_energy(ENERGY_WATER):
		return
	water_cell(cell)
	player.play_use_animation()
	Sfx.play("water")


func _use_seed(seed_id: String, cell: Vector2i) -> void:
	if not plots.has(cell) or plots[cell].crop != "":
		GameState.notify("Gieo hạt lên ô đất đã cuốc còn trống.")
		Sfx.play("error")
		return
	plant(cell, ItemDB.get_item(seed_id).crop)
	GameState.remove_at(GameState.selected, 1)
	player.play_use_animation()
	Sfx.play("plant")


# --- farming state ---------------------------------------------------------

func is_farmland(cell: Vector2i) -> bool:
	return ground.get_cell_source_id(cell) == SRC_TERRAIN and ground.get_cell_atlas_coords(cell) == T_DIRT


func can_till(cell: Vector2i) -> bool:
	return is_farmland(cell) and not plots.has(cell)


func till(cell: Vector2i) -> void:
	plots[cell] = {"watered": false, "crop": "", "growth": 0, "sprite": null}
	_refresh_plot(cell)


func water_cell(cell: Vector2i) -> void:
	plots[cell].watered = true
	_refresh_plot(cell)


func plant(cell: Vector2i, crop: String) -> void:
	var p: Dictionary = plots[cell]
	p.crop = crop
	p.growth = 0
	var s := Sprite2D.new()
	s.texture = AtlasTexture.new()
	s.texture.atlas = CROPS_TEX
	s.position = Vector2(cell * TILE) + Vector2(8, 14)
	s.offset = Vector2(0, -6)
	entities.add_child(s)
	p.sprite = s
	_refresh_plot(cell)


func is_ripe(cell: Vector2i) -> bool:
	var p: Dictionary = plots[cell]
	return p.crop != "" and p.growth >= ItemDB.CROPS[p.crop].days


func harvest(cell: Vector2i) -> void:
	var p: Dictionary = plots[cell]
	var data: Dictionary = ItemDB.CROPS[p.crop]
	if not GameState.can_fit(data.produce):
		GameState.notify("Túi đồ đã đầy!")
		Sfx.play("error")
		return
	GameState.add_item(data.produce, data.yield)
	GameState.notify("+%d %s" % [data.yield, ItemDB.get_item_name(data.produce)])
	if data.regrow > 0:
		p.growth = data.days - data.regrow
	else:
		p.sprite.queue_free()
		p.sprite = null
		p.crop = ""
		p.growth = 0
	player.play_use_animation()
	Sfx.play("harvest")
	_refresh_plot(cell)


## Watered crops grow one day; watering resets for the new day.
func advance_day() -> void:
	for cell in plots:
		var p: Dictionary = plots[cell]
		if p.crop != "" and p.watered and not is_ripe(cell):
			p.growth += 1
		p.watered = false
		_refresh_plot(cell)


func crop_stage(cell: Vector2i) -> int:
	var p: Dictionary = plots[cell]
	var days: int = ItemDB.CROPS[p.crop].days
	if p.growth >= days:
		return 3
	if p.growth == 0:
		return 0
	return 1 if p.growth * 2 < days else 2


func _refresh_plot(cell: Vector2i) -> void:
	var p: Dictionary = plots[cell]
	soil.set_cell(cell, SRC_FARM, T_WET if p.watered else T_TILLED)
	if p.sprite != null:
		var row: int = ItemDB.CROPS[p.crop].row
		p.sprite.texture.region = Rect2(crop_stage(cell) * TILE, row * TILE, TILE, TILE)


# --- fishing helpers -------------------------------------------------------

func is_fishable(cell: Vector2i) -> bool:
	return water.get_cell_source_id(cell) == SRC_WATER and water.get_cell_atlas_coords(cell) == W_WATER


func cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE, TILE) * 0.5


# --- day/night & sleep -----------------------------------------------------

func place_player_at_home() -> void:
	player.global_position = cell_center(HOUSE_DOOR_CELL + Vector2i.DOWN) + Vector2(0, 4)
	player.face(Vector2i.DOWN)
	player.get_node("Camera2D").reset_smoothing()


func _update_daylight() -> void:
	var h := GameTime.get_day_hour()
	var day := Color.WHITE
	var dusk := Color(1.0, 0.82, 0.7)
	var night := Color(0.45, 0.5, 0.78)
	if h < 17.0:
		daylight.color = day
	elif h < 19.0:
		daylight.color = day.lerp(dusk, (h - 17.0) / 2.0)
	elif h < 21.0:
		daylight.color = dusk.lerp(night, (h - 19.0) / 2.0)
	else:
		daylight.color = night


# --- map building ----------------------------------------------------------

func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var terrain := _add_atlas(ts, TERRAIN, SRC_TERRAIN)
	for c in [T_GRASS, T_DIRT, T_PATH]:
		terrain.create_tile(c)

	var farm := _add_atlas(ts, FARM_TILES, SRC_FARM)
	farm.create_tile(T_TILLED)
	farm.create_tile(T_WET)

	var water_src := _add_atlas(ts, WATER_TEX, SRC_WATER)
	for c in [W_BANK_N, W_WATER, W_BANK_S]:
		water_src.create_tile(c)
		water_src.set_tile_animation_columns(c, 0)
		water_src.set_tile_animation_separation(c, Vector2i(2, 0))
		water_src.set_tile_animation_frames_count(c, WATER_FRAMES)
		for f in WATER_FRAMES:
			water_src.set_tile_animation_frame_duration(c, f, 0.18)
		_make_solid(water_src, c)

	var camping := _add_atlas(ts, CAMPING, SRC_CAMPING)
	for c in T_BRIDGE:
		camping.create_tile(c)
	return ts


func _add_atlas(ts: TileSet, tex: Texture2D, id: int) -> TileSetAtlasSource:
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(src, id)
	return src


func _make_solid(src: TileSetAtlasSource, coord: Vector2i) -> void:
	var data := src.get_tile_data(coord, 0)
	data.add_collision_polygon(0)
	var h := TILE * 0.5
	data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]))


func _build_map() -> void:
	for y in MAP_SIZE.y:
		for x in MAP_SIZE.x:
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, T_GRASS)

	for y in range(FARM_RECT.position.y, FARM_RECT.end.y):
		for x in range(FARM_RECT.position.x, FARM_RECT.end.x):
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, T_DIRT)

	# Paths: house door -> farm road -> bridge, and bridge -> shop.
	_path_rect(Rect2i(HOUSE_DOOR_CELL.x, HOUSE_DOOR_CELL.y + 1, 1, 14 - HOUSE_DOOR_CELL.y))
	_path_rect(Rect2i(HOUSE_DOOR_CELL.x, 14, BRIDGE_COLS[1] - HOUSE_DOOR_CELL.x + 1, 1))
	_path_rect(Rect2i(BRIDGE_COLS[0], 14, 2, 3))
	_path_rect(Rect2i(BRIDGE_COLS[0], RIVER_TOP + 5, 2, 6))
	_path_rect(Rect2i(BRIDGE_COLS[0], RIVER_TOP + 10, 10, 1))

	# River flowing west to east; banks are the autotile's top/bottom rows.
	for x in MAP_SIZE.x:
		for i in 5:
			var cell := Vector2i(x, RIVER_TOP + i)
			if x in BRIDGE_COLS:
				bridge.set_cell(cell, SRC_CAMPING, T_BRIDGE[BRIDGE_COLS.find(x)])
			elif i == 0:
				water.set_cell(cell, SRC_WATER, W_BANK_N)
			elif i == 4:
				water.set_cell(cell, SRC_WATER, W_BANK_S)
			else:
				water.set_cell(cell, SRC_WATER, W_WATER)


func _path_rect(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, T_PATH)


func _build_props() -> void:
	# House: wooden cabin, door and steps centered above HOUSE_DOOR_CELL + 1.
	var house_foot := Vector2(HOUSE_DOOR_CELL.x * TILE + 8, (HOUSE_DOOR_CELL.y + 1) * TILE)
	var house := _add_prop("House", CAMPING, HOUSE_REGION, house_foot, Rect2(-40, -84, 80, 80))
	var door := _add_interactable(house, "Cửa nhà: Đi ngủ", Vector2(0, -8), Vector2(16, 14))
	door.interacted.connect(func() -> void: sleep_requested.emit())

	# Shipping cart beside the house.
	var cart_foot := Vector2(10 * TILE + 8, (HOUSE_DOOR_CELL.y + 1) * TILE)
	var cart := _add_prop("ShippingBin", CART_TEX, Rect2(), cart_foot, Rect2(-14, -14, 28, 12))
	_add_interactable(cart, "Thùng bán hàng", Vector2(0, -8), Vector2(30, 18)).interacted.connect(_on_ship)

	# Seed shop on the south bank.
	var shop_foot := Vector2(30 * TILE, (RIVER_TOP + 10) * TILE)
	var shop := _add_prop("SeedShop", SHOP_TEX, Rect2(), shop_foot, Rect2(-40, -60, 80, 56))
	_add_interactable(shop, "Cửa hàng hạt giống", Vector2(0, -2), Vector2(70, 10)).interacted.connect(
		func() -> void: shop_requested.emit())

	_add_prop("FishCrate", FISH_CRATE_TEX, Rect2(), Vector2(21 * TILE, 16 * TILE), Rect2(-12, -10, 24, 8))

	var trees: Array[Vector2i] = [
		Vector2i(11, 3), Vector2i(36, 4), Vector2i(42, 8), Vector2i(46, 3), Vector2i(39, 14),
		Vector2i(2, 15), Vector2i(4, 27), Vector2i(11, 30), Vector2i(17, 26), Vector2i(40, 26),
		Vector2i(46, 30), Vector2i(36, 31), Vector2i(2, 31)]
	for i in trees.size():
		var foot := Vector2(trees[i] * TILE) + Vector2(8, 16)
		_add_prop("Tree%d" % i, TREE_TEXES[i % TREE_TEXES.size()], Rect2(), foot, Rect2(-8, -14, 16, 10))


## Adds a y-sorted sprite whose bottom-center sits at `foot`, with a solid body.
## An empty region uses the whole texture.
func _add_prop(prop_name: String, tex: Texture2D, region: Rect2, foot: Vector2, body: Rect2) -> StaticBody2D:
	var prop := StaticBody2D.new()
	prop.name = prop_name
	prop.position = foot
	var sprite := Sprite2D.new()
	sprite.texture = tex
	if region.has_area():
		sprite.region_enabled = true
		sprite.region_rect = region
	else:
		region = Rect2(Vector2.ZERO, tex.get_size())
	sprite.centered = false
	sprite.offset = Vector2(-region.size.x * 0.5, -region.size.y)
	prop.add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = body.size
	shape.shape = rect
	shape.position = body.position + body.size * 0.5
	prop.add_child(shape)
	entities.add_child(prop)
	return prop


func _add_interactable(parent: Node2D, prompt: String, offset: Vector2, size: Vector2) -> Interactable:
	var area := Interactable.new()
	area.prompt = prompt
	area.position = offset
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	area.add_child(shape)
	parent.add_child(area)
	return area


func _build_bounds() -> void:
	var body := StaticBody2D.new()
	body.name = "Bounds"
	var px := Vector2(MAP_SIZE * TILE)
	for r in [Rect2(-16, -16, px.x + 32, 16), Rect2(-16, px.y, px.x + 32, 16),
			Rect2(-16, 0, 16, px.y), Rect2(px.x, 0, 16, px.y)]:
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		shape.shape = rect
		shape.position = r.position + r.size * 0.5
		body.add_child(shape)
	add_child(body)


func _fit_camera() -> void:
	var cam: Camera2D = player.get_node("Camera2D")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = MAP_SIZE.x * TILE
	cam.limit_bottom = MAP_SIZE.y * TILE


func _in_map(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, MAP_SIZE).has_point(cell)


func _on_ship() -> void:
	var id := GameState.selected_id()
	var earned := GameState.sell_selected()
	if earned > 0:
		GameState.notify("Đã bán %s: +%d Gold" % [ItemDB.get_item_name(id), earned])
		Sfx.play("coin")
	else:
		GameState.notify("Chọn nông sản hoặc cá trên thanh công cụ để bán.")
