class_name SaveGame
extends RefCounted
## Saves the game each night (main.gd, after sleeping) and restores it at start-up, through
## Backend. What is kept: the player (GameState), the day, every soil plot and crop, weeds,
## the trees and rocks still standing (and forest trees waiting to regrow), the coop, forage,
## and skills / professions / stats / achievements (Progress).
## The state goes in as one var_to_str string so Vector2 / Vector2i values survive JSON.

const SLOT := "farm"
const VERSION := 2


static func save(farm: Farm) -> void:
	if Backend.enabled:
		Backend.save_data(SLOT, {"version": VERSION, "state": var_to_str(capture(farm))})


## Loads the saved game into `farm`. Returns false when there is none (new game).
static func load_into(farm: Farm) -> bool:
	if not Backend.enabled or not Backend.has_save(SLOT):
		return false
	var raw := Backend.load_data(SLOT)
	if raw.get("version", 0) != VERSION:
		return false
	var state: Variant = str_to_var(str(raw.get("state", "")))
	if not state is Dictionary:
		return false
	apply(farm, state)
	return true


## One line about the saved game for the title screen ("" when there is none).
static func summary() -> String:
	if not Backend.enabled or not Backend.has_save(SLOT):
		return ""
	var raw := Backend.load_data(SLOT)
	if raw.get("version", 0) != VERSION:
		return ""
	var state: Variant = str_to_var(str(raw.get("state", "")))
	if not state is Dictionary:
		return ""
	var day: int = state.day
	var per_year := GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()
	return "%s %d, năm %d · %dG" % [GameTime.season_name(GameTime.season(day)),
		(day - 1) % GameTime.DAYS_PER_SEASON + 1, (day - 1) / per_year + 1, state.player.gold]


static func capture(farm: Farm) -> Dictionary:
	var plots: Array = []
	for cell: Vector2i in farm.plots:
		var p: Dictionary = farm.plots[cell]
		plots.append([cell, p.crop, p.growth, p.watered, p.idle])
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
	}


static func apply(farm: Farm, state: Dictionary) -> void:
	GameState.load_state(state.player)
	GameTime.day = state.day - 1
	GameTime.start_new_day() # morning of the saved day
	for cell: Vector2i in farm.plots.keys():
		farm.clear_plot(cell)
	for cell: Vector2i in farm.weeds.keys():
		farm.clear_weed(cell)
	farm.resources.load_state(state.resources) # before plots: frees the ground they stood on
	for cell: Vector2i in state.weeds:
		farm.spawn_weed(cell)
	for p: Array in state.plots:
		farm.restore_plot(p[0], p[1], p[2], p[3], p[4])
	farm.apply_weather()
	farm.livestock.load_state(state.livestock)
	farm.forage.load_state(state.forage)
	farm.placeables.load_state(state.get("placed", []))
	Progress.load_state(state.progress)
