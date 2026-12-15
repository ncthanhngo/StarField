class_name FishShop
extends RefCounted
## Ông Năm's fish stall on the sand by the pier at the ferry (bến ghe), open in the mornings
## (ShopDB "fish"), Ông Năm standing beside it. His letter on day 2 sends the player here:
## the first visit from that day gets his old bamboo rod (hard to reel with, any fish bites;
## Progress stat OLD_ROD), later ones open the shop: the cheap beginner's rod, the bamboo rod,
## and better rods from Fishing levels 2 and 6 (ItemDB.RODS).

const STALL_CELL := Vector2i(24, 13) # ferry-local, the stall's cell
const STALL_TEX: Texture2D = preload("res://assets/sprites/market_stall.png")
const OLD_ROD := "old_rod_given"

var stall: Interactable
var keeper: Resident
var _farm: Farm
var _keeper_spot := Vector2.ZERO


func setup(farm: Farm) -> void:
	_farm = farm
	var cell := Vector2i(farm.ferry.position / MapBuilder.TILE) + STALL_CELL
	var prop := farm.map.add_prop("FishStall", STALL_TEX, Vector2(cell * MapBuilder.TILE) + Vector2(8, 21),
		Rect2(-14, -6, 28, 6), Rect2(96, 0, 32, 32), 30.0)
	stall = farm.map._add_interactable(prop, "Tiệm cá Ông Năm", Vector2(0, 2), Vector2(30, 10))
	stall.needs_interact = true
	stall.interacted.connect(visit)
	var stand := cell + Vector2i(2, 0)
	keeper = Resident.new("ong_nam", "ferry", stand, Rect2i(0, 0, 1, 1), {}, farm.map._entities)
	keeper.villager.area.prompt = "Tiệm cá Ông Năm"
	keeper.villager.area.interacted.connect(visit)
	_keeper_spot = keeper.spot(stand)


## Ông Năm stands by the stall while it is open.
func refresh(hour: float) -> void:
	var open := ShopDB.is_open("fish", hour)
	if open and not keeper.villager.present:
		keeper.villager.place_inside(_keeper_spot)
	elif not open and keeper.villager.present:
		keeper.villager.set_present(false)


func visit() -> void:
	if not ShopDB.is_open("fish", GameTime.get_day_hour()):
		GameState.notify("Tiệm cá mở %s." % ShopDB.hours_text("fish"))
		return
	if Progress.stats.get(OLD_ROD, 0) == 0:
		if GameTime.day < 2:
			_farm.dialogue_requested.emit("Ông Năm",
				"Cháu là người mới về làm đất nhà ông Bảy à? Mai ghé lại đây, ông có cái này cho cháu.")
			return
		if GameState.slots.count(null) == 0:
			GameState.notify(GameState.bag_full_text())
			return
		GameState.add_item("fishing_rod", 1)
		Progress.add_stat(OLD_ROD)
		Sfx.play("coin")
		_farm.dialogue_requested.emit("Ông Năm", "Đây, cái cần trúc ông dùng từ hồi còn trai trẻ. Kéo cá khó lắm, "
			+ "nhưng cá gì cũng cắn. Muốn dễ hơn thì mua cái cần tập sự ở sạp ông: rẻ thôi, có điều chỉ câu được cá nhỏ. "
			+ "Câu giỏi lên thì ông bán cần tốt hơn.")
		return
	_farm.shop_requested.emit("fish")
