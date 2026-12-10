class_name FarmScenery
extends RefCounted
## What the landmarks around the farm do: the boat at the farm's dock rows out to Hòn Nghê
## (SeaIsleArea) for some energy; the lighthouse keeper out there tells tomorrow's weather;
## the water mill at the ferry (FerryArea) grinds corn into corn flour overnight (one batch
## at a time, collected the next morning).

const MILL_MAX := 20 # corn per batch
const ROW_ENERGY := 20 # rowing out to the sea isle

var farm: Farm
var mill_corn := 0 # grinding tonight
var mill_flour := 0 # ready to collect


func _init(owner: Farm) -> void:
	farm = owner


func connect_landmarks() -> void:
	farm.map.landmarks["boat"].interacted.connect(ask_boat)
	farm.sea_isle.lighthouse.interacted.connect(forecast)
	farm.ferry.mill.interacted.connect(use_mill)


func ask_boat() -> void:
	farm.story.boat_used(_row_out)


## The boat once it is the player's own (Year2Story.boat_used).
func _row_out() -> void:
	farm.choice_requested.emit("Thuyền nhà", "Chèo ra Hòn Nghê câu cá biển? (%d thể lực)" % ROW_ENERGY,
		[["go", "Chèo đi", ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k == "go" and GameState.use_energy(ROW_ENERGY):
				farm.travel_requested.emit("sea_isle"))


func forecast() -> void:
	var tomorrow := GameTime.day + 1
	var text := "Ngày mai trời %s." % GameTime.WEATHER_NAMES[GameTime.weather_for(tomorrow)].to_lower()
	var fest := TownDB.festival(tomorrow)
	if not fest.is_empty():
		text += " Mai làng có %s đấy, nhớ ghé!" % fest.name
	if GameTime.season(tomorrow) != GameTime.season():
		text += " Mai đã sang mùa %s." % GameTime.season_name(GameTime.season(tomorrow))
	farm.dialogue_requested.emit("Ông gác hải đăng", text)


## Collect the flour if it is ready; otherwise put in the corn from the bag.
func use_mill() -> void:
	if mill_flour > 0:
		var left := GameState.add_item("bot_bap", mill_flour)
		var got := mill_flour - left
		mill_flour = left
		if got > 0:
			Sfx.play("harvest")
			GameState.notify("Lấy %d bột bắp ở cối xay nước." % got)
		else:
			GameState.notify("Túi đầy rồi, không lấy được bột.")
		return
	if mill_corn > 0:
		GameState.notify("Cối đang xay %d bắp, sáng mai có bột." % mill_corn)
		return
	var put := mini(GameState.count_of("corn"), MILL_MAX)
	if put == 0:
		GameState.notify("Cối xay nước: bỏ bắp vào (tối đa %d), sáng hôm sau có bột bắp." % MILL_MAX)
		return
	GameState.remove_item("corn", put)
	mill_corn = put
	Sfx.play("lid")
	GameState.notify("Bỏ %d bắp vào cối xay. Sáng mai có bột." % put)


func advance_day() -> void:
	mill_flour += mill_corn
	mill_corn = 0


func save_state() -> Array:
	return [mill_corn, mill_flour]


func load_state(state: Array) -> void:
	mill_corn = state[0] if state.size() > 0 else 0
	mill_flour = state[1] if state.size() > 1 else 0
