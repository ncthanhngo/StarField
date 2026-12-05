extends Node
## Wires the farm and HUD together and runs the sleep / new-day transition.

@onready var farm: Farm = $Farm
@onready var hud: Hud = $HUD

var _sleeping := false


func _ready() -> void:
	farm.sleep_requested.connect(_ask_sleep)
	farm.travel_requested.connect(_travel)
	farm.shop_requested.connect(hud.open_shop)
	farm.fishing.fish_caught.connect(hud.show_catch)
	GameTime.day_ended.connect(func(_day: int) -> void: sleep(true))
	farm.place_player_at_home()
	hud.toast("Day %d — chúc một ngày làm nông vui vẻ!" % GameTime.day)


func _process(_delta: float) -> void:
	var obj := farm.player.get_facing_interactable()
	var show := obj != null and not GameState.is_input_locked()
	hud.set_prompt(("[E] " + obj.prompt) if show else "")


## Door transition: fade out, move the player in or out of the house, fade back in.
func _travel(inside: bool) -> void:
	if _sleeping or GameState.ui_open:
		return
	GameState.ui_open = true
	await hud.fade(true)
	if inside:
		farm.enter_house()
	else:
		farm.leave_house()
	await hud.fade(false)
	GameState.ui_open = false


func _ask_sleep() -> void:
	hud.confirm("Đi ngủ và kết thúc ngày hôm nay?", sleep.bind(false))


## Ends the day: fade out, grow crops, restore energy, start the next day.
func sleep(passed_out: bool) -> void:
	if _sleeping:
		return
	_sleeping = true
	if farm.fishing.is_active():
		farm.fishing.cancel()
	GameState.ui_open = true
	GameTime.paused = true
	await hud.fade(true)
	farm.advance_day()
	GameTime.start_new_day()
	GameState.restore_energy()
	farm.place_player_at_home()
	await get_tree().create_timer(0.4).timeout
	await hud.fade(false)
	GameState.ui_open = false
	_sleeping = false
	Sfx.play("new_day")
	var note := "Bạn ngủ gục vì thức quá khuya... " if passed_out else ""
	hud.toast(note + "Day %d bắt đầu. Thể lực đã hồi đầy!" % GameTime.day)
