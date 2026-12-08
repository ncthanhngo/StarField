class_name FarmScenery
extends RefCounted
## What the farm's landmarks do (they stand at the layout's markers, FarmStructures):
## the lighthouse keeper tells tomorrow's weather; the water mill grinds corn into corn
## flour overnight (one batch at a time, collected the next morning); the boat at the dock
## rows out to Hòn Đảo Xa (SeaIsleArea) for some energy. Once the đình's halls are restored
## (Progress.room_unlocked) the windmill turns and waters the garden each morning
## (Farm.apply_weather) and the watchtower shows the day's forage on the farm.

const MILL_MAX := 20 # corn per batch
const ROW_ENERGY := 20 # rowing out to the sea isle
const SAILS_HUB := Vector2(-2, -54) # windmill sails' hub, from the windmill's foot
const SAILS_SPEED := 0.8 # radians per second while pumping
const SAILS_BROKEN := 0.35 # the broken sails hang askew

var farm: Farm
var mill_corn := 0 # grinding tonight
var mill_flour := 0 # ready to collect
var sails: Sprite2D


func _init(owner: Farm) -> void:
	farm = owner


func connect_landmarks(landmarks: Dictionary) -> void:
	landmarks["lighthouse"].interacted.connect(forecast)
	landmarks["watermill"].interacted.connect(use_mill)
	landmarks["boat"].interacted.connect(ask_boat)
	if landmarks.has("windmill"):
		landmarks["windmill"].interacted.connect(use_windmill)
		sails = Sprite2D.new()
		sails.texture = load("res://assets/sprites/windmill_sails.png")
		sails.position = SAILS_HUB
		sails.rotation = SAILS_BROKEN
		landmarks["windmill"].get_parent().add_child(sails)
	if landmarks.has("tower"):
		landmarks["tower"].interacted.connect(use_tower)


## Turns the windmill's sails once the Gian Ruộng Vườn is restored.
func tick(delta: float) -> void:
	if sails != null and Progress.room_unlocked("ruong_vuon"):
		sails.rotation = wrapf(sails.rotation + SAILS_SPEED * delta, 0.0, TAU)


func use_windmill() -> void:
	if Progress.room_unlocked("ruong_vuon"):
		GameState.notify("Cối xay gió đang bơm nước: mỗi sáng tưới cả vườn rào.")
	else:
		farm.dialogue_requested.emit("Cối xay gió", "Cối xay gió đã hỏng, cánh quạt kẹt cứng. Ông Ba bảo đình làng đang góp công đức để sửa (Gian Ruộng Vườn).")


func use_tower() -> void:
	if not Progress.room_unlocked("rung_nui"):
		farm.dialogue_requested.emit("Tháp canh", "Thang lên tháp canh đã mục. Ông Ba bảo đình làng đang góp công đức để sửa (Gian Rừng Núi).")
		return
	var n := farm.forage.highlight_farm()
	Sfx.play("select")
	GameState.notify("Từ tháp canh nhìn thấy %d món hái lượm trên trang trại, đã đánh dấu tới hết ngày." % n
		if n > 0 else "Từ tháp canh nhìn khắp trang trại: hôm nay chưa có món hái lượm nào.")


func ask_boat() -> void:
	farm.choice_requested.emit("Thuyền nhà", "Chèo ra Hòn Đảo Xa câu cá biển? (%d thể lực)" % ROW_ENERGY,
		[["go", "Chèo đi", ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k == "go" and GameState.use_energy(ROW_ENERGY):
				farm.travel_requested.emit("sea_isle", false))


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
