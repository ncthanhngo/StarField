class_name Farm
extends Node2D
## Farm map. Builds tiles and props in code, owns soil, weed and crop state,
## and routes the player's action button to objects, crops, tools or fishing.
## The farm's grass starts under weeds, branches and rocks: clear a cell, then till it. Soil
## left unplanted grows over with weeds again, and weeds keep spreading over empty grass.
## Also routes travel between the farm and its zones (house, greenhouse, coop, cave,
## forest, town). Tool use on the field lives in FarmTools.
## Presentation (particles, lighting, water, wildlife, cursor) lives in scenes/fx and is
## only triggered from here; game state always changes immediately.

signal sleep_requested
## The player opened a door or walked into an exit: go to zone `target` ("farm" = back
## outside).
signal travel_requested(target: String)
## The player came near a newcomer (Resident) and one of their heart scenes is waiting.
signal neighbour_scene_ready(who: String)
## A villager says something (talking, a gift, a festival prize).
signal dialogue_requested(speaker: String, text: String)
## A question with buttons (options: [[key, text, note], ...]); `done` gets the key picked.
## A picture held up close (the postcard in the opening): HUD.show_picture.
signal picture_requested(tex: Texture2D, caption: String)
signal choice_requested(title: String, text: String, options: Array, done: Callable)
## A placed chest was opened (Placeables).
signal chest_requested(cell: Vector2i)
## The đình's book of offerings (BundlePanel).
signal bundles_requested
## A mine lift was used: pick a floor (MineLiftPanel, then Mine.ride_lift).
signal lift_requested
## The bả trạo practice starts (MQ37): BaTraoPanel from this round, then Year3Story.ba_trao_done.
signal ba_trao_requested(first_round: int)
## A shop door (or the farm's seed stall) was opened during opening hours.
signal shop_requested(shop_id: String)
## The game menu on a tab (the kitchen stove opens the dishes).
signal menu_requested(tab: String)
## A change to the soil went through WorldCommand (for mirroring the world over the network).
signal world_command(cmd: Dictionary)
## A yes/no question for the player (HUD confirm); `on_yes` runs when they agree.
signal confirm_requested(question: String, on_yes: Callable)
## A short scene of several lines: [speaker villager id ("" = narration), text].
signal scene_requested(lines: Array)

const TILE := MapBuilder.TILE
const CROPS_TEX: Texture2D = preload("res://assets/sprites/crops.png")
const WEEDS_TEX: Texture2D = preload("res://assets/sprites/weeds.png")
const ICE_TEX: Texture2D = preload("res://assets/sprites/ice.png")
const SNOW_SHADER: Shader = preload("res://scenes/fx/snow.gdshader")

## Tilled soil left unplanted this many nights grows over with weeds (watering does not help).
const SOIL_REVERT_DAYS := 2
const BANYAN_REST := 60 # energy back from resting under the banyan, once a day
const CHARGE_STEP := 0.35 # seconds per charge level of an upgraded hoe or can
const WEED_SPREAD_MEADOW := 0.004 # daily chance per free grass cell
const CHANNEL_REACH := 7 # cells: once the well's channels are dug, plots this close are watered each morning
const MAGNET_REACH := 2 # cells round the player the magnet ring picks forage from

var map := MapBuilder.new()
var fx: Fx
var water_fx: WaterFx
var day_cycle: DayCycle
var cursor: TileCursor
var soil_view: SoilRenderer
var interior: HouseInterior
var cellar: CellarInterior
var apartment: ApartmentInterior # the opening (MQ00)
var incense_day := 0 # day incense was last lit at the house altar
var greenhouse: GreenhouseInterior
var coop: CoopInterior
var cave: CaveInterior
var bat_cave: BatCaveInterior
var _mask: Node2D # OutsideMask (_mask_outside)
var mine_floor: MineFloor
var forest: ForestArea
## A hoe or can swing being charged (start_charge): tool, cell, t, level; empty otherwise.
var _charge: Dictionary = {}
var town: TownArea
var ferry: FerryArea
var islet: IsletArea
var mountain: MountainArea
var newcomers: NewcomerServices
var long_hai: LongHaiArea
var long_hai_services: LongHaiServices
var fish_shop := FishShop.new()
var sea_isle: SeaIsleArea
var zones: Dictionary = {} # zone id -> Zone
var zone := "farm"
## The zone whose mouth the player went into the mine by (Thác Mây), where leaving it comes out.
var mine_from := "thac"
## In a room (house, greenhouse, coop, cave); false on the farm and in the forest.
var inside := false
var resources: ResourceField
var tools := FarmTools.new(self)
var social := Social.new(self)
var games: FestivalGames
var placeables: Placeables
var machines: Machines
var market: Market
var digs: DigSpots
var orchard: Orchard
var windbreak: Windbreak
var barn: BarnInterior
var barn_herd: BarnHerd
var services: TownServices
var scenery := FarmScenery.new(self)
var story := Year2Story.new(self) # the main quests of year 2 where the player goes
var story3 := Year3Story.new(self) # ... of year 3 and after
var mine: Mine
var _mail_day := 0 # last day letters were delivered
var _rested_day := 0 # last day the player rested under the banyan
var _open_chest := Vector2i(-9999, -9999) # cell of the chest showing its open lid
## Snow over grass, ground decals and weeds in winter (snow.gdshader).
var snow_material := ShaderMaterial.new()
var weather_fx: WeatherFx
var _ice: Node2D # creek ice, shown in winter
var livestock: Livestock
var forage: Forage
var drops: GroundItems # what a full bag left lying on the ground
var greenhouse_beds: Dictionary = {} # cell -> true
var _soil_fx: Node2D # tile pops and wet fades, drawn above the soil and below entities
var _rng := RandomNumberGenerator.new()
var _smoke_timer := 0.0
var _glint_timer := 0.0
## Vector2i -> {"watered": bool, "crop": String, "growth": int, "idle": int, "sprite": Sprite2D}
## idle: nights the soil was left unplanted.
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
	snow_material.shader = SNOW_SHADER
	get_viewport().size_changed.connect(_fit_camera) # fullscreen shows more of the world
	var decor := Node2D.new()
	decor.name = "GroundDecor"
	add_child(decor)
	move_child(decor, entities.get_index())
	map.build(ground, water, bridge, entities, decor)
	_rng.seed = 4242
	_build_zones()
	_build_presentation()
	for cell in map.weed_cells:
		spawn_weed(cell)
	resources = ResourceField.new()
	resources.name = "Resources"
	add_child(resources)
	resources.setup(self)
	for spec in map.resource_spawns + forest.spawns:
		resources.spawn(spec)
	resources.cave_cells.assign(cave.rock_cells) # a copy: deeper floors replace the field's list, never the room's
	resources.refill_cave()
	for cell in greenhouse.beds:
		greenhouse_beds[cell] = true
		till(cell)
		water_cell(cell)
	livestock = Livestock.new()
	livestock.name = "Livestock"
	add_child(livestock)
	livestock.setup(self)
	forage = Forage.new()
	forage.name = "Forage"
	add_child(forage)
	drops = GroundItems.new()
	drops.name = "GroundItems"
	entities.add_child(drops)
	drops.setup(self)
	GameTime.day_started.connect(func(_d: int) -> void: drops.on_new_day())
	forage.shore_cells = ferry.shore_cells + islet.shore_cells + sea_isle.shore_cells
	forage.shore_cells.append_array(map.islands.keys())
	forage.shore_cells.append_array(map.sand.keys())
	forage.mountain_cells = mountain.free_cells
	forage.setup(self, forest.free_cells)
	interior.bed.interacted.connect(func() -> void: sleep_requested.emit())
	for id in map.doors:
		map.doors[id].interacted.connect(_open_door.bind(id))
	for id in map.exits:
		map.exits[id].body_entered.connect(func(_body: Node2D) -> void:
			if zone == "farm":
				travel_requested.emit(id))
	for id in town.doors:
		town.doors[id].interacted.connect(_enter_shop.bind(id))
		var room: ShopInterior = town.shop_rooms[id]
		room.register.interacted.connect(_open_shop.bind(id))
		room.talk.interacted.connect(_talk_at_counter.bind(id))
	for v: Villager in town.villagers.values():
		v.area.interacted.connect(social.interact.bind(v))
	games = FestivalGames.new()
	games.name = "FestivalGames"
	add_child(games)
	games.setup(self)
	mine = Mine.new()
	mine.name = "Mine"
	add_child(mine)
	mine.setup(self)
	placeables = Placeables.new()
	placeables.name = "Placeables"
	add_child(placeables)
	placeables.setup(self)
	Visit.register(self)
	Plaza.register(self)
	machines = Machines.new()
	machines.name = "Machines"
	add_child(machines)
	machines.setup(self)
	placeables.chest_opened.connect(func(cell: Vector2i) -> void:
		placeables.set_open(cell, true)
		_open_chest = cell
		Sfx.play("lid")
		chest_requested.emit(cell))
	orchard = Orchard.new()
	orchard.name = "Orchard"
	add_child(orchard)
	orchard.setup(self)
	windbreak = Windbreak.new()
	windbreak.name = "Windbreak"
	add_child(windbreak)
	windbreak.setup(self)
	GameTime.day_started.connect(func(_d: int) -> void: windbreak.refresh())
	digs = DigSpots.new()
	digs.name = "DigSpots"
	add_child(digs)
	digs.setup(self, forest.free_cells)
	barn_herd = BarnHerd.new()
	barn_herd.name = "BarnHerd"
	add_child(barn_herd)
	barn_herd.setup(self)
	GameTime.day_started.connect(func(_d: int) -> void: barn_herd.refresh_building(); refresh_house(); refresh_greenhouse(); refresh_story_world())
	refresh_greenhouse()
	mountain.painting.interacted.connect(func() -> void:
		if zone == "mountain":
			dialogue_requested.emit("Bức tranh của Khuê", MountainArea.PAINTING_TEXT))
	refresh_house()
	GameTime.day_started.connect(func(_d: int) -> void: apply_weather(); _show_forage())
	for id in zones:
		zones[id].exit_reached.connect(_on_zone_exit.bind(id))
	map.shipping_bin.interacted.connect(_on_ship)
	map.mailbox.interacted.connect(_read_mail)
	ferry.tea.interacted.connect(ferry.buy_tea)
	ferry.lantern_post.interacted.connect(func() -> void: if zone == "ferry": story3.hang_lanterns())
	ferry.boat.interacted.connect(_ask_ferry)
	islet.boat.interacted.connect(func() -> void: travel_requested.emit("ferry"))
	islet.shrine.interacted.connect(islet.light_incense)
	sea_isle.boat.interacted.connect(func() -> void: travel_requested.emit("farm"))
	town.ferry_reached.connect(func() -> void: if zone == "town": travel_requested.emit("ferry"))
	town.shore_reached.connect(func() -> void: if zone == "town": travel_requested.emit("bai_da"))
	town.falls_reached.connect(func() -> void: if zone == "town": travel_requested.emit("thac"))
	ferry.beach_reached.connect(func() -> void: if zone == "ferry": _travel_if_open("bai_nam"))
	services = TownServices.new(self)
	for id: String in town.building_doors:
		town.building_doors[id].interacted.connect(services.use.bind(id))
	map.well.interacted.connect(tools.refill_from_well)
	map.banyan.interacted.connect(_rest_at_banyan)
	scenery.connect_landmarks()
	newcomers = NewcomerServices.new()
	newcomers.name = "Newcomers"
	add_child(newcomers)
	newcomers.setup(self)
	long_hai_services = LongHaiServices.new()
	long_hai_services.name = "LongHai"
	add_child(long_hai_services)
	long_hai_services.setup(self)
	fish_shop.setup(self)
	story3.build_sites()
	var seine := SeineNet.put(zones[CoopDB.SEINE_ZONE])
	seine.spot.interacted.connect(func() -> void:
		var said: String = Plaza.coop.use_net()
		if said != "":
			GameState.notify(said))
	apartment.said.connect(func(who: String, text: String) -> void: dialogue_requested.emit(who, text))
	apartment.picture.connect(func(tex: Texture2D, caption: String) -> void: picture_requested.emit(tex, caption))
	apartment.follow = player
	apartment.asked.connect(func(t: String, text: String, options: Array, done: Callable) -> void:
		choice_requested.emit(t, text, options, done))
	refresh_story_world()
	_build_bounds()
	_fit_camera()
	player.action_pressed.connect(_on_player_action)
	player.stepped.connect(_on_player_stepped)
	fishing.setup(self, player)


func _process(delta: float) -> void:
	var cell := player.get_target_cell()
	if not _charge.is_empty():
		_update_charge(delta)
	# The target square shows only while charging a tool or holding something to place.
	var show := (not GameState.is_input_locked() or GameState.charging) and _in_zone(cell) \
			and (GameState.charging or CraftDB.PLACEABLE.has(GameState.selected_id()))
	if show:
		cursor.visible = true
		cursor.aim(cell, _cursor_hint(cell))
	else:
		cursor.hide_cursor()
	_ambient_effects(delta)
	town.refresh(GameTime.day, GameTime.get_day_hour(), zone == "town")
	newcomers.refresh(GameTime.get_day_hour())
	long_hai_services.refresh(GameTime.get_day_hour())
	fish_shop.refresh(GameTime.get_day_hour())
	if _mail_day != GameTime.day:
		_mail_day = GameTime.day
		Progress.deliver_mail(GameTime.day)
		refresh_house() # the year-end vote may have hung a new certificate
	map.mailbox_sprite.region_rect.position.x = 16 if not Progress.mailbox.is_empty() else 0
	if _open_chest.x != -9999 and not GameState.ui_open:
		placeables.set_open(_open_chest, false)
		_open_chest = Vector2i(-9999, -9999)
	player.on_ice = mine.on_ice()
	var winter := GameTime.season() == "winter"
	if _ice.visible != winter:
		_ice.visible = winter


# --- landmarks ------------------------------------------------------------------

func _read_mail() -> void:
	if Visit.is_guest():
		GameState.notify("Hộp thư của chủ nhà, khách không mở.")
		return
	var l := Progress.read_letter()
	if l.is_empty():
		GameState.notify("Hộp thư trống.")
		return
	Sfx.play("pick")
	var text: String = l.text
	if not l.items.is_empty():
		var parts: Array[String] = []
		for item: String in l.items:
			parts.append("%d %s" % [l.items[item], ItemDB.get_item_name(item)])
		text += "\n(Kèm theo: %s)" % ", ".join(parts)
	var who: String = TownDB.VILLAGERS[l.from].name if TownDB.VILLAGERS.has(l.from) else l.from # mother is no villager
	dialogue_requested.emit("Thư của " + who, text)


## Once a day: sitting under the old banyan brings back some energy.
func _rest_at_banyan() -> void:
	if _rested_day == GameTime.day:
		GameState.notify("Hôm nay đã nghỉ dưới gốc đa rồi.")
		return
	_rested_day = GameTime.day
	GameState.add_energy(BANYAN_REST)
	Sfx.play("eat")
	GameState.notify("Ngồi hóng gió dưới gốc đa, thấy khoẻ lại (+%d thể lực)." % BANYAN_REST)


# --- player actions --------------------------------------------------------

## Holding the button with an upgraded hoe or can: the charge level climbs every
## CHARGE_STEP up to the tool's tier (the cursor stretches over the cells), and letting go
## swings it (FarmTools.use_charged). The player stands still meanwhile.
func start_charge(tool: String, cell: Vector2i) -> void:
	_charge = {"tool": tool, "cell": cell, "t": 0.0, "level": 1}
	GameState.charging = true


func _update_charge(delta: float) -> void:
	_charge.t += delta
	var level := mini(1 + int(_charge.t / CHARGE_STEP), GameState.tool_power(_charge.tool))
	if level != _charge.level:
		_charge.level = level
		Sfx.play("pick")
		fx.float_text(player.global_position + Vector2(0, -26), "%d ô" % FarmTools.line_length(level), Color("ffe066"))
	cursor.span = FarmTools.line_length(_charge.level)
	cursor.dir = player.facing
	if not Input.is_action_pressed("use_tool"):
		var c := _charge
		_charge = {}
		GameState.charging = false
		cursor.span = 1
		tools.use_charged(c.tool, c.cell, c.level)


func _on_player_action(interact: bool) -> void:
	if fishing.is_active():
		fishing.on_action()
		return
	var obj := player.get_facing_interactable()
	if obj != null:
		if obj.needs_interact and not interact:
			GameState.notify("Nhấn chuột phải (hoặc X): %s." % obj.prompt)
			return
		obj.interact()
		return
	var cell := player.get_target_cell()
	if machines.use(cell):
		return
	if zone in ["house", "cellar"]:
		# Indoors only decorations go down or come back up.
		var id := GameState.selected_id()
		if CraftDB.PLACEABLE.has(id) or (id in ["axe", "pickaxe"] and placeables.at(cell) != ""):
			tools.use(id, cell)
		return
	if livestock.collect(cell):
		player.play_use_animation()
		return
	if orchard.collect(cell) or barn_herd.collect(cell):
		return
	if forage.collect(cell):
		return
	if plots.has(cell) and is_ripe(cell):
		WorldCommand.apply(self, {"op": "harvest", "cell": cell})
		return
	var held := GameState.selected_id()
	if ItemDB.is_weapon(held) and not tools.swing_ready(held):
		return # still recovering from the last swing
	tools.use(held, cell)


# --- farming state ---------------------------------------------------------

## Free grass that may become soil (weeds must be cleared first).
func is_farmland(cell: Vector2i) -> bool:
	return map.tillable.has(cell) or greenhouse_beds.has(cell)


func can_till(cell: Vector2i) -> bool:
	return is_farmland(cell) and not plots.has(cell) and not weeds.has(cell)


func till(cell: Vector2i) -> void:
	plots[cell] = {"watered": false, "crop": "", "growth": 0, "idle": 0, "sprite": null, "helper": {}}
	_set_decals_visible(cell, false)
	_refresh_plot(cell)


func spawn_weed(cell: Vector2i) -> void:
	if weeds.has(cell) or plots.has(cell) or not is_farmland(cell) or (forage != null and forage.at(cell) != ""):
		return
	var s := Sprite2D.new()
	s.texture = WEEDS_TEX
	s.material = snow_material # snowed over in winter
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


## Clears a weed and gives its fiber (the coop's hens eat it).
func cut_weed(cell: Vector2i) -> void:
	if not weeds.has(cell):
		return
	clear_weed(cell)
	GameState.add_item("fiber", 1)
	after(0.14, _weed_impact.bind(cell))


## Empty soil goes back to grass.
## Takes a plot and its crop away (loading a save).
func clear_plot(cell: Vector2i) -> void:
	if plots[cell].sprite != null:
		plots[cell].sprite.queue_free()
	revert_to_grass(cell)


## Puts back a saved plot (`helper`: the friend who sowed or watered it, see harvest).
func restore_plot(cell: Vector2i, crop: String, growth: int, watered: bool, idle: int, helper := {}) -> void:
	till(cell)
	if crop != "":
		plant(cell, crop)
	var p: Dictionary = plots[cell]
	p.growth = growth
	p.watered = watered
	p.idle = idle
	p.helper = helper
	_refresh_plot(cell)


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
	p.helper = {}
	var s := Sprite2D.new()
	s.texture = AtlasTexture.new()
	s.texture.atlas = CROPS_TEX
	s.position = Vector2(cell * TILE) + Vector2(8, 14)
	s.offset = Vector2(0, -6)
	entities.add_child(s)
	FxTextures.add_shadow(s, 10.0, Vector2(0, 1))
	p.sprite = s
	_refresh_plot(cell)


## Takes the crop off `cell` (pulled up, or withered); the tilled soil stays for a new seed.
func uproot(cell: Vector2i) -> void:
	var p: Dictionary = plots[cell]
	if p.sprite != null:
		p.sprite.queue_free()
	p.sprite = null
	p.crop = ""
	p.growth = 0
	p.helper = {}
	_refresh_plot(cell)


func is_ripe(cell: Vector2i) -> bool:
	var p: Dictionary = plots[cell]
	return p.crop != "" and p.growth >= ItemDB.CROPS[p.crop].days


## The soil of `cell` as plain data: [plot, weed] with plot [] or [crop, growth, watered, idle].
func cell_state(cell: Vector2i) -> Array:
	var p: Array = []
	if plots.has(cell):
		p = [plots[cell].crop, plots[cell].growth, plots[cell].watered, plots[cell].idle]
	return [p, weeds.has(cell)]


## Makes the soil of `cell` exactly `s` (from cell_state), without effects or items.
func apply_cell_state(cell: Vector2i, s: Array) -> void:
	var p: Array = s[0]
	if plots.has(cell) and (p.is_empty() or plots[cell].crop != p[0]):
		clear_plot(cell)
	if not p.is_empty():
		if plots.has(cell):
			plots[cell].growth = int(p[1])
			plots[cell].watered = bool(p[2])
			plots[cell].idle = int(p[3])
			_refresh_plot(cell)
		else:
			restore_plot(cell, p[0], int(p[1]), bool(p[2]), int(p[3]))
	if bool(s[1]):
		spawn_weed(cell)
	else:
		clear_weed(cell)


## The crop leaves the plot (regrows or is gone), without giving anything: a visitor picked it.
func take_crop(cell: Vector2i) -> void:
	var p: Dictionary = plots[cell]
	var data: Dictionary = ItemDB.CROPS[p.crop]
	p.helper = {}
	if data.regrow > 0:
		p.growth = data.days - data.regrow
		_refresh_plot(cell)
	else:
		p.sprite.queue_free()
		p.sprite = null
		p.crop = ""
		p.growth = 0
		_refresh_plot(cell)


func harvest(cell: Vector2i) -> void:
	var p: Dictionary = plots[cell]
	var data: Dictionary = ItemDB.CROPS[p.crop]
	if not GameState.can_fit(data.produce):
		GameState.notify(GameState.bag_full_text())
		Sfx.play("error")
		return
	var amount: int = data.yield * (2 if Progress.double_harvest() else 1)
	# One crop of rolled quality; the extra yield is normal (as in Stardew).
	var q := ItemDB.crop_quality(_rng, Progress.level("farming"))
	var helper: Dictionary = p.get("helper", {})
	if not helper.is_empty(): # a friend sowed or watered it: one quality up, and a share for them
		q = mini(q + 1, 2)
		p.helper = {}
		VillageNet.help_share(str(helper.get("id", "")), data.produce)
		GameState.notify("%s đã chăm cây này: chất lượng +1 bậc, gửi %s một phần cảm ơn." % [helper.get("name", "Bạn"), helper.get("name", "bạn")])
	var lost := amount - drops.give(data.produce, 1, cell_center(cell), q) - drops.give(data.produce, amount - 1, cell_center(cell))
	if lost == 0:
		GameState.notify("+%d %s" % [amount, ItemDB.quality_name(data.produce, q)])
	fx.fly_item(ItemDB.get_icon(data.produce), cell_center(cell) + Vector2(0, -4), player, "+%d" % amount)
	Progress.add_stat("harvested", amount)
	if data.produce == "corn": # the first corn points to the water mill
		if Progress.stats.get("corn_harvested", 0) == 0:
			GameState.notify("Bắp xay được thành bột ở cối xay nước Bến Ghe (phía Nam làng).")
		Progress.add_stat("corn_harvested", amount)
	Progress.add_xp("farming", 3 + roundi(ItemDB.get_item(data.produce).sell / 8.0))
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


## Watered crops grow one day (not in the open fields on a gió cát day, ProjectDB); watering
## resets for the new day. Soil left unplanted greens over and after SOIL_REVERT_DAYS nights
## is weeds again; weeds spread over free grass.
func advance_day() -> void:
	story.night()
	var reverted: Array[Vector2i] = []
	var gusty := Progress.sand_wind_today()
	for cell in plots:
		var p: Dictionary = plots[cell]
		if p.crop != "" and p.watered and not is_ripe(cell) and not (gusty and not greenhouse_beds.has(cell)):
			p.growth += 1
		if p.crop != "" or greenhouse_beds.has(cell):
			p.idle = 0
		else:
			p.idle += 1
		# Greenhouse beds are misted every morning.
		p.watered = greenhouse_beds.has(cell)
		if p.idle >= SOIL_REVERT_DAYS:
			reverted.append(cell)
		else:
			_refresh_plot(cell)
	for cell in reverted:
		revert_to_grass(cell)
		spawn_weed(cell)
	var tomorrow := GameTime.season(GameTime.day + 1)
	var new_season := tomorrow != GameTime.season()
	if new_season:
		var lost := _wither_crops(tomorrow)
		if lost > 0:
			GameState.notify("Sang mùa %s: %d cây trái mùa ngoài trời đã héo." % [GameTime.season_name(tomorrow), lost])
	_spread_weeds()
	livestock.advance_day()
	barn_herd.advance_day()
	scenery.advance_day()
	resources.on_new_day()
	mine.reset()
	forage.on_new_day(tomorrow, new_season)
	orchard.advance_day(tomorrow)
	digs.on_new_day()


## A new season: crops out of season die outdoors (the greenhouse keeps everything).
## The soil stays. Returns how many died.
func _wither_crops(season: String) -> int:
	var lost := 0
	for cell: Vector2i in plots:
		var p: Dictionary = plots[cell]
		if p.crop == "" or greenhouse_beds.has(cell) or ItemDB.in_season(p.crop, season):
			continue
		uproot(cell)
		lost += 1
	return lost


func _spread_weeds() -> void:
	var player_cell := Vector2i(floori(player.global_position.x / TILE), floori(player.global_position.y / TILE))
	for cell in map.tillable:
		if plots.has(cell) or weeds.has(cell) or cell == player_cell:
			continue
		var chance := WEED_SPREAD_MEADOW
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
	return map.fishable.has(cell) and not is_frozen(cell)


## Creek water is frozen over in winter (the big river stays open).
func is_frozen(cell: Vector2i) -> bool:
	return GameTime.season() == "winter" and map.creek_cells.has(cell)


## Morning watering that needs no can (the greenhouse is watered anyway): rain waters every
## outdoor plot, and once the đình's Gian Ruộng Vườn is restored the channels dug from the
## well water the fields within CHANNEL_REACH of it.
func apply_weather() -> void:
	var rain := GameTime.weather == "rain"
	var channels := Progress.room_unlocked("ruong_vuon")
	if not rain and not channels:
		return
	for cell: Vector2i in plots:
		if greenhouse_beds.has(cell) or plots[cell].watered:
			continue
		if rain or channel_waters(cell):
			water_cell(cell)


## Whether the well's channels reach `cell` (Chebyshev distance from the well).
func channel_waters(cell: Vector2i) -> bool:
	var well := map.marker("well")
	return well.x >= 0 and maxi(absi(cell.x - well.x), absi(cell.y - well.y)) <= CHANNEL_REACH


## Once the đình's Gian Rừng Núi is restored, the forest folk point out the day's forage on
## the farm each morning: it glows all day (Forage.highlight_farm).
func _show_forage() -> void:
	if Progress.room_unlocked("rung_nui"):
		forage.highlight_farm()


## The greenhouse is a ruin until the carpenter has repaired it (ShopDB "fix_greenhouse").
## What the story has changed in the world, shown again after a load, a new day or a choice:
## the shrine and Khuê's painting, the lanterns on the landing, the Biển Vàng lift and site.
func refresh_story_world() -> void:
	mountain.refresh()
	ferry.refresh_lanterns(Progress.stat_value("lanterns_hung"))
	mine.refresh_lift()
	story3.refresh_sites()


func refresh_greenhouse() -> void:
	var fixed := Progress.built("greenhouse")
	(map.greenhouse.get_node("Sprite") as Sprite2D).texture = FarmStructures.GREENHOUSE_TEX if fixed \
		else FarmStructures.GREENHOUSE_RUIN_TEX
	map.doors["greenhouse"].prompt = "Nhà kính: Vào trong" if fixed else ("Nhà kính đang sửa"
		if Progress.buildings.has("greenhouse") else "Nhà kính đổ nát")


func cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE, TILE) * 0.5


# --- day/night & sleep -----------------------------------------------------

## Wakes the player up next to the bed.
## In bed at home, asleep: the night is over when they get up (Player.get_up).
func place_player_at_home() -> void:
	enter_house(interior.bed_spot, Vector2i.DOWN)
	player.lie_down(interior.pillow_spot, interior.bed_spot)


func enter_house(spot := Vector2.INF, facing := Vector2i.UP) -> void:
	_set_zone("house", interior.entry_spot if spot == Vector2.INF else spot, facing)


func leave_house() -> void:
	_set_zone("farm", map.home_spot, Vector2i.DOWN)


## Moves the player to zone `target`; "farm" puts them back outside the door they used.
func go_to(target: String) -> void:
	if target == "farm":
		var facing: Vector2i = {"forest": Vector2i.RIGHT, "town": Vector2i.LEFT}.get(zone, Vector2i.DOWN)
		_set_zone("farm", map.return_spots.get(zone, map.home_spot), facing)
	elif target == "town" and zone.begins_with("shop_"): # out of a shop onto its street
		_set_zone("town", town.door_spot(zone.trim_prefix("shop_")), Vector2i.DOWN)
	elif target == "town" and zone == "ferry":
		_set_zone("town", town.south_spot, Vector2i.UP)
	elif target == "town" and zone == "bai_da":
		_set_zone("town", town.shore_spot, Vector2i.RIGHT)
	elif target == "town" and zone == "thac":
		_set_zone("town", town.north_spot, Vector2i.DOWN)
	elif zone == "cave" and target == mine_from and zones.get(target) is LayoutZone:
		_set_zone(target, zones[target].mine_spot, Vector2i.DOWN)
	elif target == "town" and zone == "long_hai": # off the bus at the village stop
		_set_zone("town", town.bus_spot, Vector2i.DOWN)
	elif target == "ferry" and zone == "bai_nam":
		_set_zone("ferry", ferry.east_spot, Vector2i.LEFT)
	elif target == "house" and zone == "cellar":
		_set_zone("house", interior.trapdoor_spot, Vector2i.DOWN)
	elif target == "ferry" and zone == "islet":
		_set_zone("ferry", ferry.pier_spot, Vector2i.UP)
	elif target == "forest" and zone == "mountain":
		_set_zone("forest", forest.mountain_spot, Vector2i.DOWN)
	else:
		if target == "cave" and zone != "mine":
			mine_from = zone
			mine.reset()
			mine.welcome()
		var z: Zone = zones[target]
		var facing: Vector2i = {"forest": Vector2i.RIGHT, "town": Vector2i.RIGHT}.get(target, Vector2i.UP)
		_set_zone(target, z.spot_from(zone) if z is LayoutZone else z.entry_spot, facing)
		if target == "bat_cave":
			_enter_bat_cave()
		elif target == "mountain":
			_enter_shrine()
	story.entered(target)
	story3.entered(target)


## The first time in (story MQ05 "Hang ma"): Bé Na comes along, scared, and asks the player
## to count what lives in the roost.
func _enter_bat_cave() -> void:
	bat_cave.refresh()
	if Progress.stat_value("bat_cave_visits") == 0:
		dialogue_requested.emit("Bé Na", "Bé Na nấp sau lưng bạn, níu áo: \"Hang ma đó... Ông Bảy hồi xưa hay vô đây. "
			+ "Anh chị soi đèn lên trần đếm thử coi, có gì trên đó vậy?\"")
	Progress.add_stat("bat_cave_visits", 1)
	if GameTime.day >= ColonyDB.SURVEY_DAY and Progress.stat_value("bat_survey") == 0 and Progress.arrived("hai") \
			and not Visit.is_guest():
		Progress.add_stat("bat_survey")
		scene_requested.emit([["", "Hải đã chờ sẵn ở cửa hang, tay cầm đèn đỏ và cuốn sổ ghi chép."]] + ColonyDB.SURVEY_LINES)


## Leaves for `target` unless the way is not clear yet (WorldDB.ZONE_OPENS): then a word
## about it and a step back.
func _travel_if_open(target: String) -> void:
	if WorldDB.ZONE_NEEDS.has(target) and Progress.stat_value(WorldDB.ZONE_NEEDS[target][0]) == 0:
		GameState.notify(WorldDB.ZONE_NEEDS[target][1])
		Sfx.play("error")
		player.global_position -= player.velocity.normalized() * 12.0 if player.velocity != Vector2.ZERO else Vector2.ZERO
		return
	if WorldDB.zone_open(target, GameTime.day):
		travel_requested.emit(target)
		return
	GameState.notify("Đường ra %s còn ngổn ngang đá lở, bà con đang dọn. Từ %s mới đi được." % [
		WorldDB.zone_name(target), ProgressionDB.date_of(WorldDB.ZONE_OPENS[target])])
	Sfx.play("error")
	player.global_position -= player.velocity.normalized() * 12.0 if player.velocity != Vector2.ZERO else Vector2.ZERO


## Lăng Ông from Đông 20 of year 1, by day and dry (story MQ17): Ông Từ Kha opens the shrine
## and shows the whale's bones. Missed days carry over to the next dry one.
func _enter_shrine() -> void:
	var h := GameTime.get_day_hour()
	if Visit.is_guest() or Progress.stat_value("ca_ong_seen") > 0 or GameTime.day < StoryDB.BONES_DAY \
			or h < StoryDB.BONES_HOURS[0] or h >= StoryDB.BONES_HOURS[1] or GameTime.weather_for(GameTime.day) in ["rain", "snow"]:
		return
	Progress.add_stat("ca_ong_seen")
	Progress.add_friendship("su_tinh", 100)
	scene_requested.emit(StoryDB.BONES)


## The roost: with a bat box in hand it goes up (MQ09); else the lamp counts the bats (MQ05;
## the first count calms Bé Na down), the morning's guano is picked up, and from level 5 the
## deep crack leads down to the mine.
func roost_used() -> void:
	if Visit.is_guest():
		count_bats()
		return
	if GameState.selected_id() == "hop_doi" or (GameState.count_of("hop_doi") > 0 and Progress.colony.box == 0):
		var why := Progress.hang_bat_box()
		if why == "":
			Sfx.play("plant")
			dialogue_requested.emit("Hang dơi", "Bạn treo hộp dơi vào vách đá gần vòm hang. Trồng đủ %d cây ăn quả quanh trại, một tuần nữa dơi sẽ về ở." % ColonyDB.FIRST_TREES)
		else:
			GameState.notify(why)
		return
	count_bats()
	var got := Progress.glean_roost()
	for id: String in got:
		drops.give(id, got[id], player.global_position)
	if not got.is_empty():
		GameState.notify("Nhặt dưới vòm hang: %s." % Progress.reward_text(got))
	if Progress.colony.level >= ColonyDB.MAX_LEVEL:
		choice_requested.emit("Hang dơi", "Theo lối dơi bay, có một ngách sâu dẫn xuống mỏ.",
			[["go", "Xuống mỏ tầng %d" % ColonyDB.SHORTCUT_FLOOR, ""], ["", "Ở lại", ""]],
			func(k: String) -> void:
				if k == "go":
					mine.go_to_level(ColonyDB.SHORTCUT_FLOOR))


## Shining a lamp on the roost (MQ05): counts the bats; the first count calms Bé Na down.
func count_bats() -> void:
	var n := BatCaveInterior.bat_count(Progress.stat_value("bat_level"))
	var first := Progress.stat_value("bats_counted") == 0
	Progress.stats["bats_counted"] = maxi(Progress.stat_value("bats_counted"), n)
	Progress.check_achievements()
	Sfx.play("select")
	if first:
		dialogue_requested.emit("Bé Na", "Bạn soi đèn: %d con dơi treo ngược ngủ say. Bé Na thở phào: " % n
			+ "\"Dơi hả? Vậy đâu phải ma! Mà sao ít quá... Mai mốt em lên đếm tiếp nghen.\"")
	else:
		GameState.notify("Trên trần hang có %d con dơi." % n)


## The house's look follows its upgrades (Progress.house_level): the rooms they add and,
## at the last one, the tiled house outside.
func refresh_house() -> void:
	var lv := Progress.house_level()
	interior.set_level(lv)
	interior.set_award(Progress.award)
	(map.house.get_node("Sprite") as Sprite2D).texture = MapBuilder.HOUSE_TILE_TEX if lv >= 3 else MapBuilder.HOUSE_TEX
	interior.set_attic(attic_leaks())


## The attic leaks from Thu 12 of year 1 until it is fixed (story MQ14).
func attic_leaks() -> bool:
	return GameTime.day >= StoryDB.ATTIC_DAY and not Progress.memories.has("photo") and not Visit.is_guest()


## Up the ladder Ông Lực lent (MQ14): the roof fixed, and the old photo in a tin box.
func climb_attic() -> void:
	if not attic_leaks():
		return
	drops.give("anh_cu", 1, player.global_position)
	Progress.found_keepsake("anh_cu")
	interior.set_attic(false)
	scene_requested.emit(StoryDB.ATTIC)


## The altar: incense once a day brings a little luck until night.
func light_incense() -> void:
	if incense_day == GameTime.day:
		GameState.notify("Hôm nay đã thắp nhang rồi.")
		return
	incense_day = GameTime.day
	GameState.add_buff("luck", 1, 18 * 60)
	Progress.add_stat("incense")
	fx.sparkle(player.global_position + Vector2(0, -24), 4)
	Sfx.play("select")
	GameState.notify("Thắp nén nhang cho ông bà. Hôm nay may mắn hơn một chút.")


## The mine moves the player between its floors (the cave room and the MineFloor zone).
func enter_mine_zone(target: String, spot: Vector2) -> void:
	_set_zone(target, spot, Vector2i.DOWN)


func _set_zone(target: String, spot: Vector2, facing: Vector2i) -> void:
	zone = target
	var z: Zone = zones.get(target)
	for id in zones:
		if zones[id].backdrop:
			zones[id].backdrop.visible = id == target
	inside = z != null and not z.outdoor
	day_cycle.dark = z != null and z.dark
	day_cycle.outdoor = not inside
	player.leave_bed()
	player.global_position = spot
	player.reset_physics_interpolation() # a jump, not a walk: no sliding across the world
	player.face(facing)
	_fit_camera()


func _open_shop(id: String) -> void:
	if not ShopDB.is_open(id, GameTime.get_day_hour()):
		GameState.notify("%s đã đóng cửa. Giờ mở cửa: %s." % [ShopDB.shop(id).name, ShopDB.hours_text(id)])
		Sfx.play("error")
		return
	if id != "seeds":
		Sfx.play("door")
	shop_requested.emit(id)


## Shop doors in town lead inside while the shop is open (unless the story is at the door).
func _enter_shop(id: String) -> void:
	if story.knock(id):
		return
	enter_shop_now(id)


func enter_shop_now(id: String) -> void:
	if not ShopDB.is_open(id, GameTime.get_day_hour()):
		GameState.notify("%s đã đóng cửa. Giờ mở cửa: %s." % [ShopDB.shop(id).name, ShopDB.hours_text(id)])
		Sfx.play("error")
		return
	Sfx.play("door")
	travel_requested.emit("shop_" + id)


func _talk_at_counter(id: String) -> void:
	var keeper := town.keeper_in(id)
	if keeper == null:
		GameState.notify("Quầy không có ai.")
		return
	social.interact(keeper)


func _open_door(id: String) -> void:
	if id == "barn" and not barn_herd.can_enter():
		return
	if id == "greenhouse" and not Progress.built("greenhouse"):
		if Progress.buildings.has("greenhouse"):
			GameState.notify("Đạt đang sửa nhà kính, %d ngày nữa xong."
				% (Progress.buildings.greenhouse + ShopDB.BUILD_DAYS - GameTime.day))
		else:
			dialogue_requested.emit("Nhà kính đổ nát", "Kính vỡ gần hết, khung gỗ mục, cửa bị đóng ván. "
				+ "Xưởng Mộc Gió Tây trong làng nhận sửa lại: trồng được mọi mùa.")
		return
	if id == "house":
		_open_house_door()
		return
	if id == "bat_cave" and GameTime.day < BatCaveInterior.OPENS_DAY:
		dialogue_requested.emit("Hang dơi", "Trong hang tối om, thoang thoảng tiếng sột soạt. "
			+ "Bé Na bảo đó là \"hang ma\", đừng vào một mình. Để hôm nào hỏi Bé Na xem.")
		return
	Sfx.play("door")
	travel_requested.emit(id)


## The door swings open (a dark doorway shows for a moment) before the screen fades.
func _open_house_door() -> void:
	Sfx.play("door")
	var opening := ColorRect.new()
	opening.color = Color("1b1420")
	opening.position = map.house_door_rect.position
	opening.size = map.house_door_rect.size
	opening.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(opening)
	move_child(opening, entities.get_index() + 1)
	after(0.9, opening.queue_free)
	travel_requested.emit("house")


## The ferryman offers the ride to the islet; the fare is paid on yes.
func _ask_ferry() -> void:
	choice_requested.emit("Người lái đò", "Sang Cồn Giữa Sông không cháu? Tiền đò %dG, chở về miễn phí." % FerryArea.FARE,
		[["go", "Đi (%dG)" % FerryArea.FARE, ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k == "go" and ferry.pay_fare():
				travel_requested.emit("islet"))


func _on_zone_exit(id: String) -> void:
	if zone != id:
		return
	var z: Zone = zones[id]
	if not z.outdoor:
		Sfx.play("door")
	travel_requested.emit(mine_from if id == "cave" else "town" if id.begins_with("shop_") or id == "ferry" else "house" if id == "cellar"
		else "forest" if id == "mountain" else "farm")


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


## Outdoors the camera stays inside the map (or the forest); a small room is centred on screen.
func _fit_camera() -> void:
	var cam: Camera2D = player.get_node("Camera2D")
	var area := Rect2(Vector2.ZERO, Vector2(MapBuilder.SIZE * TILE))
	var z: Zone = zones.get(zone)
	if z != null and (z.outdoor or z is MineFloor):
		area = z.bounds
	elif z != null:
		area = Rect2(z.bounds.get_center(), Vector2.ZERO)
	# A view wider or taller than the area (a room, a big fullscreen window) centres the
	# area on that axis instead of pinning it to the top-left corner.
	var view := get_viewport_rect().size / cam.zoom
	_mask_outside(z.bounds if z != null else area, view)
	for axis in 2:
		if area.size[axis] < view[axis]:
			area.position[axis] = area.get_center()[axis] - view[axis] * 0.5
			area.size[axis] = view[axis]
	cam.limit_left = floori(area.position.x)
	cam.limit_top = floori(area.position.y)
	cam.limit_right = ceili(area.end.x)
	cam.limit_bottom = ceili(area.end.y)
	cam.reset_smoothing()


## Black beyond the current place (the farm map or a zone's bounds), so a view bigger than
## it (fullscreen, a small room) never shows the zones laid out next to it.
func _mask_outside(area: Rect2, view: Vector2) -> void:
	if _mask == null:
		_mask = Node2D.new()
		_mask.name = "OutsideMask"
		_mask.z_index = 100
		add_child(_mask)
		for i in 4:
			var r := ColorRect.new()
			r.color = Color.BLACK
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_mask.add_child(r)
	var pad := view.length() # far enough to cover the screen however the area sits on it
	var outer := area.grow(pad)
	var parts := [Rect2(outer.position, Vector2(outer.size.x, pad)), # top
		Rect2(Vector2(outer.position.x, area.end.y), Vector2(outer.size.x, pad)), # bottom
		Rect2(Vector2(outer.position.x, area.position.y), Vector2(pad, area.size.y)), # left
		Rect2(Vector2(area.end.x, area.position.y), Vector2(pad, area.size.y))] # right
	for i in 4:
		var r: ColorRect = _mask.get_child(i)
		r.position = parts[i].position
		r.size = parts[i].size


func _in_zone(cell: Vector2i) -> bool:
	var z: Zone = zones.get(zone)
	if z == null:
		return Rect2i(Vector2i.ZERO, MapBuilder.SIZE).has_point(cell)
	return z.bounds.has_point(cell_center(cell))


## Drops the selected stack in the bin; it is paid for when the day ends.
func _on_ship() -> void:
	var id := GameState.selected_id()
	var value := GameState.ship_selected()
	_open_bin_lid()
	if value > 0:
		GameState.notify("Đã bỏ %s vào thùng (%dG). Trong thùng: %dG, nhận tiền khi ngủ." % [
			ItemDB.get_item_name(id), value, GameState.shipped_value()])
		Sfx.play("plant")
		var lid := map.shipping_bin_sprite.global_position + Vector2(0, -20)
		fx.sparkle(lid, 6)
		fx.float_text(lid, "%dG" % value, Color("ffe066"))
	else:
		GameState.notify("Chọn nông sản hoặc cá trên thanh công cụ để bán.")


# --- zones & hints -----------------------------------------------------------

## Rooms and the forest, drawn under the soil layer so greenhouse beds show their soil.
func _build_zones() -> void:
	interior = HouseInterior.new()
	cellar = CellarInterior.new()
	apartment = ApartmentInterior.new()
	greenhouse = GreenhouseInterior.new()
	coop = CoopInterior.new()
	barn = BarnInterior.new()
	cave = CaveInterior.new()
	bat_cave = BatCaveInterior.new()
	mine_floor = MineFloor.new()
	forest = ForestArea.new()
	town = TownArea.new()
	ferry = FerryArea.new()
	islet = IsletArea.new()
	sea_isle = SeaIsleArea.new()
	mountain = MountainArea.new()
	long_hai = LongHaiArea.new()
	var rooms: Array[Zone] = []
	for id: String in TownArea.SHOP_FRAMES:
		var room := ShopInterior.new(id)
		town.shop_rooms[id] = room
		rooms.append(room)
	for id: String in WorldDB.LAYOUT_ZONES:
		var lz: LayoutZone = BayArea.new() if id == "cua_lach" else LayoutZone.new(id)
		lz.travel_to.connect(func(target: String) -> void:
			if zone == id:
				_travel_if_open(target))
		rooms.append(lz)
	for z: Zone in [interior, cellar, apartment, greenhouse, coop, barn, cave, bat_cave, mine_floor, forest, town, ferry, islet, sea_isle, mountain, long_hai] + rooms:
		zones[z.zone_id] = z
		add_child(z)
		move_child(z, entities.get_index())
	market = Market.new()
	market.name = "Market"
	add_child(market)
	market.setup(self)
	interior.stove.interacted.connect(func() -> void: menu_requested.emit("craft"))
	interior.altar.interacted.connect(light_incense)
	interior.trapdoor.interacted.connect(func() -> void: travel_requested.emit("cellar"))
	interior.attic.interacted.connect(climb_attic)
	bat_cave.roost.interacted.connect(roost_used)
	forest.build(map, ground)
	town.build(map, ground)
	ferry.build(map, ground)
	islet.build(map, ground)
	sea_isle.build(map, ground)
	mountain.build(map, ground)
	long_hai.build(map, ground)
	for id: String in WorldDB.LAYOUT_ZONES:
		zones[id].build(map, ground)
		var lz: LayoutZone = zones[id]
		if lz.mine_door != null:
			lz.mine_door.interacted.connect(func() -> void:
				if zone == id:
					Sfx.play("door")
					travel_requested.emit("cave"))
	story.build()


## What to tell the player about the spot in front of them (HUD prompt), or "".
func prompt_text() -> String:
	var obj := player.get_facing_interactable()
	if obj != null:
		if zone.begins_with("shop_") and obj == zones[zone].talk:
			var keeper := town.keeper_in(zone.trim_prefix("shop_"))
			return "[X] Nói chuyện với %s" % keeper.data.name if keeper != null else "Quầy không có ai"
		return "[X] " + obj.prompt
	var cell := player.get_target_cell()
	if machines.prompt(cell) != "":
		return machines.prompt(cell)
	if zone in ["house", "cellar"]:
		return ""
	var node := resources.at(cell)
	if node != null:
		var data := WorldDB.resource(node.kind)
		return "%s — dùng %s" % [data.name, ItemDB.get_item_name(data.tool)]
	if livestock.has_egg(cell):
		return "[C] Nhặt trứng"
	if barn_herd.has_product(cell):
		return "[C] Lấy sữa"
	if forage.at(cell) != "":
		return "[C] Nhặt %s" % ItemDB.get_item_name(forage.at(cell))
	if orchard.prompt(cell) != "":
		return "[C] " + orchard.prompt(cell)
	if digs.has_spot(cell):
		return "Ô đất xáo — dùng Cuốc"
	var hints: Array = map.hints + [forest.exit_hint, forest.falls_hint, town.exit_hint, town.south_hint, town.shore_hint, town.north_hint, ferry.exit_hint, ferry.east_hint,
		mountain.exit_hint]
	for h in hints:
		if player.global_position.distance_to(h[0]) < 40.0:
			return h[1]
	return ""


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

	ground.material = snow_material
	get_node("GroundDecor").material = snow_material
	_ice = Node2D.new()
	_ice.name = "Ice"
	add_child(_ice)
	move_child(_ice, entities.get_index())
	for cell: Vector2i in map.creek_cells:
		var s := Sprite2D.new()
		s.texture = ICE_TEX
		s.centered = false
		s.position = Vector2(cell * TILE)
		_ice.add_child(s)
	_ice.visible = false

	day_cycle = DayCycle.new()
	day_cycle.name = "DayCycle"
	add_child(day_cycle)
	day_cycle.setup(daylight)
	weather_fx = WeatherFx.new()
	weather_fx.name = "WeatherFx"
	add_child(weather_fx)
	weather_fx.setup(day_cycle)
	for r in map.window_rects:
		day_cycle.add_window(r)
	for lamp in map.lamps:
		day_cycle.add_lamp(lamp, lamp.global_position + Vector2(4.5, -20))
	for r in town.window_rects:
		day_cycle.add_window(r)
	for lamp in town.lamps:
		day_cycle.add_lamp(lamp, lamp.global_position + Vector2(4.5, -20))
	for s in ferry.lanterns:
		ferry.lantern_glows.append(day_cycle.add_glow(s.global_position + Vector2(0, 2), 20.0, Color(1.0, 0.45, 0.3), 0.9, 0.2))
	ferry.refresh_lanterns(Progress.stat_value("lanterns_hung"))
	var bay: BayArea = zones["cua_lach"]
	for r in bay.window_rects:
		day_cycle.add_window(r)
	for lamp in bay.lamps:
		day_cycle.add_lamp(lamp, lamp.global_position + Vector2(4.5, -20))
	for lantern: Node2D in town.festival_lanterns():
		town.add_festival_node("riddles", day_cycle.add_glow(lantern.global_position + Vector2(0, -15), 26.0,
			Color(1.0, 0.45, 0.3), 0.9, 0.2))
	for g in map.glows:
		day_cycle.add_glow(g[0], g[1], Color(1.0, 0.75, 0.4), 0.85, 0.2)
	for p in cave.lanterns:
		day_cycle.add_glow(p, 72.0, Color(1.0, 0.7, 0.35), 0.9, 0.9)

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
	if (plots.has(cell) and is_ripe(cell)) or livestock.has_egg(cell):
		return TileCursor.Hint.VALID
	var id := GameState.selected_id()
	var node := resources.at(cell)
	if node != null and id in ["axe", "pickaxe", "hoe", "scythe"]:
		return TileCursor.Hint.VALID if WorldDB.resource(node.kind).tool == id else TileCursor.Hint.INVALID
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
				"fishing_rod", "rod_training", "rod_fiberglass", "rod_tinh_kim":
					return TileCursor.Hint.VALID if fishing.can_cast() else TileCursor.Hint.NEUTRAL
				"axe", "scythe":
					return TileCursor.Hint.VALID if weeds.has(cell) else TileCursor.Hint.NEUTRAL
		ItemDB.TYPE_SEED:
			return TileCursor.Hint.VALID if plots.has(cell) and plots[cell].crop == "" and not weeds.has(cell) \
				else TileCursor.Hint.INVALID
	return TileCursor.Hint.NEUTRAL


func hoe_impact(cell: Vector2i) -> void:
	Sfx.play("hoe")
	fx.dirt(cell_center(cell) + Vector2(0, 2))
	if plots.has(cell):
		_tile_overlay(cell, soil_view.make_texture(cell, false, 0), true)


func _weed_impact(cell: Vector2i) -> void:
	Sfx.play("weed")
	fx.leaves(cell_center(cell) + Vector2(0, 4))
	fx.dust(cell_center(cell) + Vector2(0, 6))


## Fades the dry soil out over the freshly watered tile.
func wet_fade(cell: Vector2i) -> void:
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
	after(0.7, _close_bin_lid)


func _close_bin_lid() -> void:
	map.shipping_bin_sprite.frame = 0
	Sfx.play("lid_close")


func _on_player_stepped(feet: Vector2) -> void:
	var cell := Vector2i(floori(feet.x / TILE), floori((feet.y - 2.0) / TILE))
	if newcomers.scene_near(feet) != "":
		neighbour_scene_ready.emit(newcomers.scene_near(feet))
	if GameState.has_ring("nhan_nam_cham"):
		_magnet(cell)
	if zone == "cave" or zone == "mine":
		Sfx.play("step_stone")
		if zone == "mine" and mine.on_ice():
			fx.sparkle(feet, 1)
	elif inside or map.bridge_cells.has(cell):
		Sfx.play("step_wood")
	elif GameTime.season() == "winter":
		Sfx.play("step_snow")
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
	var river := clampf(1.0 - dist / 8.0, 0.0, 1.0) if zone == "farm" else 0.0
	Sfx.set_ambience(river, day_cycle.night, inside)


## Nhẫn nam châm: forage within MAGNET_REACH cells of the player's feet is picked up.
func _magnet(at: Vector2i) -> void:
	for dy in range(-MAGNET_REACH, MAGNET_REACH + 1):
		for dx in range(-MAGNET_REACH, MAGNET_REACH + 1):
			var c := at + Vector2i(dx, dy)
			if forage.at(c) != "":
				forage.collect(c)


func after(seconds: float, callback: Callable) -> void:
	get_tree().create_timer(seconds).timeout.connect(callback)


func _set_decals_visible(cell: Vector2i, shown: bool) -> void:
	for d: Sprite2D in map.decals_at.get(cell, []):
		d.visible = shown
