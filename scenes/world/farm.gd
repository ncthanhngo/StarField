class_name Farm
extends Node2D
## Farm map. Builds tiles and props in code, owns soil, weed and crop state,
## and routes the player's action button to objects, crops, tools or fishing.
## Any free grass can be tilled once its weeds are cleared; soil left idle turns green
## and returns to grass, and weeds keep spreading over empty grass day by day.
## Presentation (particles, lighting, water, wildlife, cursor) lives in scenes/fx and is
## only triggered from here; game state always changes immediately.

signal sleep_requested
## The player opened the house door (inside = true) or walked out of the house.
signal travel_requested(inside: bool)
signal shop_requested

const TILE := MapBuilder.TILE
const CROPS_TEX: Texture2D = preload("res://assets/sprites/crops.png")
const WEEDS_TEX: Texture2D = preload("res://assets/sprites/weeds.png")

## Door panel in house.png pixels, darkened while the door stands open.
const HOUSE_DOOR_OPENING := Rect2(33, 142, 11, 28)
const ENERGY_HOE := 2
const ENERGY_WATER := 2
const ENERGY_WEED := 1
## Empty soil that is neither planted nor watered for this many days becomes grass again.
const SOIL_REVERT_DAYS := 3
const REVERTED_WEED_CHANCE := 0.5
const WEED_SPREAD_GARDEN := 0.03 # daily chance per free garden cell
const WEED_SPREAD_MEADOW := 0.004 # daily chance per other free grass cell

var map := MapBuilder.new()
var fx: Fx
var water_fx: WaterFx
var day_cycle: DayCycle
var cursor: TileCursor
var soil_view: SoilRenderer
var interior: HouseInterior
var inside := false
var _soil_fx: Node2D # tile pops and wet fades, drawn above the soil and below entities
var _rng := RandomNumberGenerator.new()
var _smoke_timer := 0.0
var _glint_timer := 0.0
## Vector2i -> {"watered": bool, "crop": String, "growth": int, "idle": int, "sprite": Sprite2D}
## idle: days the empty soil was left unplanted and unwatered.
var plots: Dictionary = {}
## Vector2i -> Sprite2D
var weeds: Dictionary = {}

@onready var ground: TileMapLayer = $Ground
@onready var water: TileMapLayer = $Water
@onready var bridge: TileMapLayer = $Bridge
@onready var entities: Node2D = $Entities
@onready var player: Player = $Entities/Player
@onready var fishing: Fishing = $Fishing
@onready var daylight: CanvasModulate = $Daylight


func _ready() -> void:
	var decor := Node2D.new()
	decor.name = "GroundDecor"
	add_child(decor)
	move_child(decor, entities.get_index())
	map.build(ground, water, bridge, entities, decor)
	_rng.seed = 4242
	_build_presentation()
	for cell in map.weed_cells:
		spawn_weed(cell)
	interior = HouseInterior.new()
	interior.name = "HouseInterior"
	add_child(interior)
	move_child(interior, entities.get_index())
	interior.bed.interacted.connect(func() -> void: sleep_requested.emit())
	interior.exit_reached.connect(_on_house_exit)
	map.door.interacted.connect(_open_house_door)
	map.shipping_bin.interacted.connect(_on_ship)
	map.shop.interacted.connect(func() -> void: shop_requested.emit())
	_build_bounds()
	_fit_camera()
	player.action_pressed.connect(_on_player_action)
	player.stepped.connect(_on_player_stepped)
	fishing.setup(self, player)


func _process(delta: float) -> void:
	var cell := player.get_target_cell()
	var show := not GameState.is_input_locked() and _in_map(cell)
	if show:
		cursor.visible = true
		cursor.aim(cell, _cursor_hint(cell))
	else:
		cursor.hide_cursor()
	_ambient_effects(delta)


# --- player actions --------------------------------------------------------

func _on_player_action(interact: bool) -> void:
	if fishing.is_active():
		fishing.on_action()
		return
	var obj := player.get_facing_interactable()
	if obj != null:
		if obj.needs_interact and not interact:
			GameState.notify("Nhấn chuột phải (hoặc E) để mở cửa.")
			return
		obj.interact()
		return
	if inside:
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
					fishing.start_charge()
		ItemDB.TYPE_SEED:
			_use_seed(id, cell)
		ItemDB.TYPE_CROP, ItemDB.TYPE_FISH:
			GameState.notify("Mang tới thùng gỗ cạnh nhà để bán.")


func _use_hoe(cell: Vector2i) -> void:
	if weeds.has(cell):
		if not GameState.use_energy(ENERGY_WEED):
			return
		clear_weed(cell)
		player.play_tool("hoe")
		_after(0.14, _weed_impact.bind(cell))
		return
	if not can_till(cell):
		if not plots.has(cell):
			GameState.notify("Chỉ cuốc được trên bãi cỏ trống.")
			Sfx.play("error")
		return
	if not GameState.use_energy(ENERGY_HOE):
		return
	till(cell)
	player.play_tool("hoe")
	_after(0.14, _hoe_impact.bind(cell))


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
	player.play_tool("watering_can")
	Sfx.play("water")
	_wet_fade(cell)
	fx.water_drops(cell_center(cell))
	Fx.bounce(plots[cell].sprite, 0.15)


func _use_seed(seed_id: String, cell: Vector2i) -> void:
	if weeds.has(cell):
		GameState.notify("Dùng cuốc dọn cỏ dại trước đã.")
		Sfx.play("error")
		return
	if not plots.has(cell) or plots[cell].crop != "":
		GameState.notify("Gieo hạt lên ô đất đã cuốc còn trống.")
		Sfx.play("error")
		return
	plant(cell, ItemDB.get_item(seed_id).crop)
	plots[cell].idle = 0
	GameState.remove_at(GameState.selected, 1)
	player.play_tool(seed_id)
	Sfx.play("plant")
	fx.dirt(cell_center(cell) + Vector2(0, 3))
	Fx.bounce(plots[cell].sprite, 0.35)


# --- farming state ---------------------------------------------------------

## Free grass that may become soil (weeds must be cleared first).
func is_farmland(cell: Vector2i) -> bool:
	return map.tillable.has(cell)


func can_till(cell: Vector2i) -> bool:
	return is_farmland(cell) and not plots.has(cell) and not weeds.has(cell)


func till(cell: Vector2i) -> void:
	plots[cell] = {"watered": false, "crop": "", "growth": 0, "idle": 0, "sprite": null}
	_set_decals_visible(cell, false)
	_refresh_plot(cell)


func spawn_weed(cell: Vector2i) -> void:
	if weeds.has(cell) or plots.has(cell) or not is_farmland(cell):
		return
	var s := Sprite2D.new()
	s.texture = WEEDS_TEX
	s.hframes = 3
	s.frame = _rng.randi() % 3
	s.flip_h = _rng.randf() < 0.5
	s.position = cell_center(cell) + Vector2(_rng.randi_range(-2, 2), 7)
	s.offset = Vector2(0, -8)
	entities.add_child(s)
	weeds[cell] = s


func clear_weed(cell: Vector2i) -> void:
	if weeds.has(cell):
		weeds[cell].queue_free()
		weeds.erase(cell)


## Empty soil goes back to grass.
func revert_to_grass(cell: Vector2i) -> void:
	plots.erase(cell)
	soil_view.erase_soil(cell)
	_set_decals_visible(cell, true)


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
	FxTextures.add_shadow(s, 10.0, Vector2(0, 1))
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
	fx.fly_item(ItemDB.get_icon(data.produce), cell_center(cell) + Vector2(0, -4), player, "+%d" % data.yield)
	fx.leaves(cell_center(cell))
	if data.regrow > 0:
		Fx.bounce(p.sprite, 0.3)
		p.growth = data.days - data.regrow
	else:
		p.sprite.queue_free()
		p.sprite = null
		p.crop = ""
		p.growth = 0
	player.play_use_animation()
	Sfx.play("harvest")
	_refresh_plot(cell)


## Watered crops grow one day; watering resets for the new day. Empty soil that was
## left alone greens over and finally returns to grass; weeds spread over free grass.
func advance_day() -> void:
	var reverted: Array[Vector2i] = []
	for cell in plots:
		var p: Dictionary = plots[cell]
		if p.crop != "" and p.watered and not is_ripe(cell):
			p.growth += 1
		if p.crop != "" or p.watered:
			p.idle = 0
		else:
			p.idle += 1
		p.watered = false
		if p.idle >= SOIL_REVERT_DAYS:
			reverted.append(cell)
		else:
			_refresh_plot(cell)
	for cell in reverted:
		revert_to_grass(cell)
		if _rng.randf() < REVERTED_WEED_CHANCE:
			spawn_weed(cell)
	_spread_weeds()


func _spread_weeds() -> void:
	var player_cell := Vector2i(floori(player.global_position.x / TILE), floori(player.global_position.y / TILE))
	for cell in map.tillable:
		if plots.has(cell) or weeds.has(cell) or cell == player_cell:
			continue
		var chance := WEED_SPREAD_GARDEN if map.garden.has(cell) else WEED_SPREAD_MEADOW
		if _rng.randf() < chance:
			spawn_weed(cell)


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
	soil_view.set_soil(cell, p.watered, mini(p.idle, 2))
	if p.sprite != null:
		var row: int = ItemDB.CROPS[p.crop].row
		p.sprite.texture.region = Rect2(crop_stage(cell) * TILE, row * TILE, TILE, TILE)


# --- fishing helpers -------------------------------------------------------

func is_fishable(cell: Vector2i) -> bool:
	return map.fishable.has(cell)


func cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE, TILE) * 0.5


# --- day/night & sleep -----------------------------------------------------

## Wakes the player up next to the bed.
func place_player_at_home() -> void:
	enter_house(interior.bed_spot, Vector2i.DOWN)


func enter_house(spot := Vector2.INF, facing := Vector2i.UP) -> void:
	inside = true
	player.global_position = interior.entry_spot if spot == Vector2.INF else spot
	player.face(facing)
	_fit_camera()


func leave_house() -> void:
	inside = false
	player.global_position = map.home_spot
	player.face(Vector2i.DOWN)
	_fit_camera()


## The door swings open (a dark doorway shows for a moment) before the screen fades.
func _open_house_door() -> void:
	Sfx.play("door")
	var opening := ColorRect.new()
	opening.color = Color("1b1420")
	opening.position = MapBuilder.HOUSE_ORIGIN + HOUSE_DOOR_OPENING.position
	opening.size = HOUSE_DOOR_OPENING.size
	opening.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(opening)
	move_child(opening, entities.get_index() + 1)
	_after(0.9, opening.queue_free)
	travel_requested.emit(true)


func _on_house_exit() -> void:
	if inside:
		Sfx.play("door")
		travel_requested.emit(false)


# --- map bounds & camera -----------------------------------------------------

func _build_bounds() -> void:
	var body := StaticBody2D.new()
	body.name = "Bounds"
	var px := Vector2(MapBuilder.SIZE * TILE)
	for r in [Rect2(-16, -16, px.x + 32, 16), Rect2(-16, px.y, px.x + 32, 16),
			Rect2(-16, 0, 16, px.y), Rect2(px.x, 0, 16, px.y)]:
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		shape.shape = rect
		shape.position = r.position + r.size * 0.5
		body.add_child(shape)
	add_child(body)


## Outdoors the camera stays inside the map; indoors the small room is centred on screen.
func _fit_camera() -> void:
	var cam: Camera2D = player.get_node("Camera2D")
	var area := Rect2(Vector2.ZERO, Vector2(MapBuilder.SIZE * TILE))
	if inside:
		var view := get_viewport_rect().size / cam.zoom
		area = Rect2(interior.bounds.get_center() - view * 0.5, view)
	cam.limit_left = floori(area.position.x)
	cam.limit_top = floori(area.position.y)
	cam.limit_right = ceili(area.end.x)
	cam.limit_bottom = ceili(area.end.y)
	cam.reset_smoothing()


func _in_map(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, MapBuilder.SIZE).has_point(cell)


func _on_ship() -> void:
	var id := GameState.selected_id()
	var earned := GameState.sell_selected()
	_open_bin_lid()
	if earned > 0:
		GameState.notify("Đã bán %s: +%d Gold" % [ItemDB.get_item_name(id), earned])
		Sfx.play("coin")
		var lid := map.shipping_bin_sprite.global_position + Vector2(0, -20)
		fx.sparkle(lid, 6)
		fx.float_text(lid, "+%d G" % earned, Color("ffe066"))
	else:
		GameState.notify("Chọn nông sản hoặc cá trên thanh công cụ để bán.")


# --- presentation ------------------------------------------------------------

func _build_presentation() -> void:
	# Soil draws above the grass detail and ground decor, below everything that y-sorts.
	soil_view = SoilRenderer.new()
	soil_view.name = "Soil"
	add_child(soil_view)
	move_child(soil_view, entities.get_index())
	_soil_fx = Node2D.new()
	_soil_fx.name = "SoilFx"
	add_child(_soil_fx)
	move_child(_soil_fx, entities.get_index())

	day_cycle = DayCycle.new()
	day_cycle.name = "DayCycle"
	add_child(day_cycle)
	day_cycle.setup(daylight)
	for r in map.window_rects:
		day_cycle.add_window(r)
	for lamp in map.lamps:
		day_cycle.add_lamp(lamp, lamp.global_position + Vector2(4.5, -20))

	water_fx = WaterFx.new()
	water_fx.name = "WaterFx"
	water_fx.day_cycle = day_cycle
	add_child(water_fx)
	move_child(water_fx, water.get_index() + 1)
	water_fx.setup(map)

	cursor = TileCursor.new()
	cursor.name = "Cursor"
	add_child(cursor)
	move_child(cursor, entities.get_index())

	fx = Fx.new()
	fx.name = "Fx"
	add_child(fx)

	var life := AmbientLife.new()
	life.name = "AmbientLife"
	add_child(life)
	life.setup(map, day_cycle)


## What the held item would do on `cell`, for the cursor tint. Read-only.
func _cursor_hint(cell: Vector2i) -> TileCursor.Hint:
	if plots.has(cell) and is_ripe(cell):
		return TileCursor.Hint.VALID
	var id := GameState.selected_id()
	match ItemDB.get_type(id):
		ItemDB.TYPE_TOOL:
			match id:
				"hoe":
					if can_till(cell) or weeds.has(cell):
						return TileCursor.Hint.VALID
					return TileCursor.Hint.NEUTRAL if plots.has(cell) else TileCursor.Hint.INVALID
				"watering_can":
					if plots.has(cell):
						return TileCursor.Hint.NEUTRAL if plots[cell].watered else TileCursor.Hint.VALID
					return TileCursor.Hint.INVALID
				"fishing_rod":
					return TileCursor.Hint.VALID if fishing.can_cast() else TileCursor.Hint.NEUTRAL
		ItemDB.TYPE_SEED:
			return TileCursor.Hint.VALID if plots.has(cell) and plots[cell].crop == "" and not weeds.has(cell) \
				else TileCursor.Hint.INVALID
	return TileCursor.Hint.NEUTRAL


func _hoe_impact(cell: Vector2i) -> void:
	Sfx.play("hoe")
	fx.dirt(cell_center(cell) + Vector2(0, 2))
	if plots.has(cell):
		_tile_overlay(cell, soil_view.make_texture(cell, false, 0), true)


func _weed_impact(cell: Vector2i) -> void:
	Sfx.play("weed")
	fx.leaves(cell_center(cell) + Vector2(0, 4))
	fx.dust(cell_center(cell) + Vector2(0, 6))


## Fades the dry soil out over the freshly watered tile.
func _wet_fade(cell: Vector2i) -> void:
	_tile_overlay(cell, soil_view.make_texture(cell, false, mini(plots[cell].idle, 2)), false)


func _tile_overlay(cell: Vector2i, tex: Texture2D, pop: bool) -> void:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = cell_center(cell)
	_soil_fx.add_child(s)
	var tw := s.create_tween()
	if pop:
		s.scale = Vector2(1.3, 0.75)
		tw.tween_property(s, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(s, "modulate:a", 0.0, 0.5)
	tw.tween_callback(s.queue_free)


func _open_bin_lid() -> void:
	Sfx.play("lid")
	map.shipping_bin_sprite.frame = 1
	Fx.bounce(map.shipping_bin_sprite, 0.08)
	_after(0.7, _close_bin_lid)


func _close_bin_lid() -> void:
	map.shipping_bin_sprite.frame = 0
	Sfx.play("lid_close")


func _on_player_stepped(feet: Vector2) -> void:
	var cell := Vector2i(floori(feet.x / TILE), floori((feet.y - 2.0) / TILE))
	if inside or map.bridge_cells.has(cell):
		Sfx.play("step_wood")
	elif map.path_cells.has(cell) or plots.has(cell):
		Sfx.play("step_dirt")
		fx.dust(feet)
	else:
		Sfx.play("step_grass")


## Chimney smoke, glints on wet soil, and the river's loudness near the player.
func _ambient_effects(delta: float) -> void:
	_smoke_timer -= delta
	if _smoke_timer <= 0.0:
		_smoke_timer = randf_range(0.35, 0.6)
		fx.smoke(map.chimney_top + Vector2(randf_range(-2, 2), 0))
	_glint_timer -= delta
	if _glint_timer <= 0.0:
		_glint_timer = 0.25
		var wet: Array = []
		for c in plots:
			if plots[c].watered:
				wet.append(c)
		if not wet.is_empty():
			fx.sparkle(cell_center(wet[randi() % wet.size()]))
	var col := clampi(floori(player.global_position.x / TILE), 0, MapBuilder.SIZE.x - 1)
	var row := player.global_position.y / TILE
	var dist: float = maxf(0.0, maxf(map.river_top[col] - row, row - map.river_bottom[col]))
	Sfx.set_ambience(0.0 if inside else clampf(1.0 - dist / 8.0, 0.0, 1.0), day_cycle.night, inside)


func _after(seconds: float, callback: Callable) -> void:
	get_tree().create_timer(seconds).timeout.connect(callback)


func _set_decals_visible(cell: Vector2i, shown: bool) -> void:
	for d: Sprite2D in map.decals_at.get(cell, []):
		d.visible = shown
