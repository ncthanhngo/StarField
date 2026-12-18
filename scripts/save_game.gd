class_name SaveGame
extends RefCounted
## Saves the game each night (main.gd, after sleeping) and restores it at start-up, through
## Backend. What is kept: the player (GameState), the day, every soil plot and crop, weeds,
## the trees and rocks still standing (and forest trees waiting to regrow), the coop, forage,
## and skills / professions / stats / achievements (Progress).
## The state goes in as one var_to_str string so Vector2 / Vector2i values survive JSON.

const SLOT := "farm"
## 3: kept as two parts, the player (what travels with them on a visit) and their world.
## 2: one state string; still read.
const VERSION := 3
## What of Progress belongs to the player rather than to their world: skills, professions,
## their own counters and finds. Friendship, story, buildings stay with the world.
const PLAYER_PROGRESS: Array[String] = ["xp", "professions", "pending", "stats", "crop_kinds", "unlocked",
	"fish_log", "found", "net_perks"]
## Bumped when the farm map is laid out anew: an older save keeps everything but what lay on
## the farm map itself (plots, weeds, trees and rocks, forage, placed objects), which starts fresh.
const LAYOUT := 10
const OLD_MAP_SIZE := Vector2i(96, 56) # the largest farm map a save may come from
const RELAYOUT_PARCEL := "parcel:relayout" # what stood on an older farm map, sent back by post


static func save(farm: Farm) -> void:
	if Backend.enabled and not Visit.is_guest(): # a guest's world is the host's: never saved here
		var parts := split(capture(farm))
		Backend.save_data(SLOT, {"version": VERSION, "player": var_to_str(parts.player),
			"world": var_to_str(parts.world)})


## Writes `look` into the stored save at once (the rest of it is left as it was), so a look
## changed in the morning outlasts a page closed before bedtime. False when there is no save.
static func store_look(look: Dictionary, slot := SLOT) -> bool:
	var raw := Backend.load_data(slot)
	var player: Variant = str_to_var(str(raw.get("player", "")))
	if not (player is Dictionary and player.get("base") is Dictionary):
		return false
	player.base.look = look.duplicate()
	raw.player = var_to_str(player)
	return Backend.save_data(slot, raw) == OK


## The whole state as two parts: "player" (GameState and the player's share of Progress) and
## "world" (everything else, with the rest of Progress).
static func split(state: Dictionary) -> Dictionary:
	var world := state.duplicate()
	var progress: Dictionary = state.get("progress", {}).duplicate()
	var mine := {}
	for k in PLAYER_PROGRESS:
		if progress.has(k):
			mine[k] = progress[k]
			progress.erase(k)
	world.progress = progress
	world.erase("player")
	return {"player": {"base": state.player, "progress": mine}, "world": world}


static func join(parts: Dictionary) -> Dictionary:
	var state: Dictionary = parts.world.duplicate()
	state.player = parts.player.base
	state.progress = state.get("progress", {}).duplicate()
	state.progress.merge(parts.player.progress, true)
	return state


## The saved state as one dictionary, from either save version (null when none or unreadable).
static func _read() -> Variant:
	if not Backend.enabled or not Backend.has_save(SLOT):
		return null
	var raw := Backend.load_data(SLOT)
	match int(raw.get("version", 0)):
		2:
			var state: Variant = str_to_var(str(raw.get("state", "")))
			return state if state is Dictionary else null
		3:
			var player: Variant = str_to_var(str(raw.get("player", "")))
			var world: Variant = str_to_var(str(raw.get("world", "")))
			if player is Dictionary and world is Dictionary:
				return join({"player": player, "world": world})
	return null


## Loads the saved game into `farm`. Returns false when there is none (new game).
static func load_into(farm: Farm) -> bool:
	var state: Variant = _read()
	if not state is Dictionary:
		return false
	apply(farm, state)
	return true


## One line about the saved game for the title screen ("" when there is none).
static func summary() -> String:
	var state: Variant = _read()
	if not state is Dictionary:
		return ""
	var day: int = state.day
	var per_year := GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()
	var who: String = state.player.get("name", "")
	return "%s%s %d, năm %d · %dG" % ["%s · " % who if who != "" else "", GameTime.season_name(GameTime.season(day)),
		(day - 1) % GameTime.DAYS_PER_SEASON + 1, (day - 1) / per_year + 1, state.player.gold]


static func capture(farm: Farm) -> Dictionary:
	var plots: Array = []
	for cell: Vector2i in farm.plots:
		var p: Dictionary = farm.plots[cell]
		plots.append([cell, p.crop, p.growth, p.watered, p.idle, p.get("helper", {})])
	return {
		"player": GameState.save_state(),
		"day": GameTime.day,
		"plots": plots,
		"weeds": farm.weeds.keys(),
		"resources": farm.resources.save_state(),
		"livestock": farm.livestock.save_state(),
		"forage": farm.forage.save_state(),
		"progress": Progress.save_state(),
		"placed": farm.placeables.save_state(),
		"mill": farm.scenery.save_state(),
		"digs": farm.digs.save_state(),
		"orchard": farm.orchard.save_state(),
		"barn": farm.barn_herd.save_state(),
		"ground": farm.drops.save_state(),
		"layout": LAYOUT,
	}


static func apply(farm: Farm, state: Dictionary) -> void:
	if state.get("layout", 1) != LAYOUT:
		state = _off_farm_map(farm, state)
	GameState.load_state(state.player)
	GameTime.day = state.day - 1
	GameTime.start_new_day() # morning of the saved day
	GameState.buffs = state.player.get("buffs", {}).duplicate(true) # the new day cleared them; ended ones drop on their own
	for cell: Vector2i in farm.plots.keys():
		farm.clear_plot(cell)
	for cell: Vector2i in farm.weeds.keys():
		farm.clear_weed(cell)
	farm.resources.load_state(state.resources) # before plots: frees the ground they stood on
	for cell: Vector2i in state.weeds:
		farm.spawn_weed(cell)
	for p: Array in state.plots:
		farm.restore_plot(p[0], p[1], p[2], p[3], p[4], p[5] if p.size() > 5 and p[5] is Dictionary else {})
	farm.apply_weather()
	farm.livestock.load_state(state.livestock)
	farm.forage.load_state(state.forage)
	farm.placeables.load_state(state.get("placed", []))
	farm.machines.refresh()
	farm.scenery.load_state(state.get("mill", []))
	farm.digs.load_state(state.get("digs", []))
	farm.orchard.load_state(state.get("orchard", []))
	Progress.load_state(state.progress)
	farm.livestock.refresh_coop() # both need the buildings and animals in Progress
	farm.barn_herd.load_state(state.get("barn", {}))
	farm.drops.load_state(state.get("ground", []))
	farm.refresh_house()
	farm.refresh_greenhouse()
	farm.refresh_story_world()
	farm.windbreak.refresh()


## The state without what lay on the farm map (an older layout): zones (house, greenhouse,
## cave, forest...) sit off the map and keep theirs; the farm keeps its freshly built trees.
static func _off_farm_map(farm: Farm, state: Dictionary) -> Dictionary:
	var out := state.duplicate()
	# Every layout so far fits in the old 96x56 farm; the zones all sit further out.
	var on_map := func(cell: Vector2i) -> bool: return Rect2i(Vector2i.ZERO, OLD_MAP_SIZE).has_point(cell)
	out.plots = state.plots.filter(func(p: Array) -> bool: return not on_map.call(p[0]))
	out.weeds = state.weeds.filter(func(c: Vector2i) -> bool: return not on_map.call(c))
	out.forage = state.forage.filter(func(f: Array) -> bool: return not on_map.call(f[0]))
	out.placed = state.get("placed", []).filter(func(o: Array) -> bool: return not on_map.call(o[0]))
	out.digs = state.get("digs", []).filter(func(d: Array) -> bool: return not on_map.call(d[0]))
	out.orchard = state.get("orchard", []).filter(func(o: Array) -> bool: return not on_map.call(o[0]))
	var fresh: Dictionary = farm.resources.save_state()
	var standing: Array = fresh.standing.filter(func(spec: Dictionary) -> bool: return on_map.call(spec.cells[0]))
	standing.append_array(state.resources.standing.filter(func(spec: Dictionary) -> bool:
		return not on_map.call(spec.cells[0])))
	out.resources = {"standing": standing, "regrow": state.resources.regrow}
	# What the player had set down on the old farm comes back by post: chests (with what was
	# in them), machines and decorations, saplings for fruit trees, the beehives.
	var back := {}
	var add := func(id: String, n: int) -> void: back[id] = back.get(id, 0) + n
	for o: Array in state.get("placed", []):
		if on_map.call(o[0]):
			add.call(o[1], 1)
			if o[1] == "chest":
				for slot in o[2]:
					if slot != null:
						add.call(slot.id, slot.count)
	for o: Array in state.get("orchard", []):
		if on_map.call(o[0]):
			add.call("to_ong" if o[1] == "hive" else "cay_" + str(o[2]), 1)
	out.progress = state.get("progress", {}).duplicate(true)
	# The greenhouse stood whole on the old farm: it stays usable (no repair to pay for).
	var buildings: Dictionary = out.progress.get("buildings", {})
	if not buildings.has("greenhouse"):
		buildings["greenhouse"] = -ShopDB.BUILD_DAYS
	out.progress.buildings = buildings
	if not back.is_empty():
		var parcels: Dictionary = out.progress.get("parcels", {})
		parcels[RELAYOUT_PARCEL] = back
		out.progress.parcels = parcels
		var box: Array = out.progress.get("mailbox", [])
		box.append(RELAYOUT_PARCEL)
		out.progress.mailbox = box
	return out
