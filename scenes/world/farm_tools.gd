class_name FarmTools
extends RefCounted
## What the selected hotbar item does on the cell in front of the player: hoe, watering
## can, axe / pickaxe (trees and rocks via ResourceField, weeds; mine creatures too),
## sword, scythe, fishing rod, seeds, food. Changes the farm's state at once; effects are
## only triggered. Upgraded hoes and cans charge while the button is held (Farm.start_charge):
## each step works a longer line of cells ahead (line_cells), up to the tool's tier.

const ENERGY_HOE := 10
const ENERGY_WATER := 10
const ENERGY_WEED := 5 # hoe or axe on weeds; the scythe is free
const TOOL_DAMAGE := 1 # axe or pickaxe swung at a creature
const FOOD_HEAL_SHARE := 0.2 # food heals this share of its energy as health

var farm: Farm # a Node: no reference cycle with this RefCounted


func _init(owner_farm: Farm) -> void:
	farm = owner_farm


func use(id: String, cell: Vector2i) -> void:
	if id == "hoa_dang":
		farm.games.release_lantern(cell)
		return
	if CraftDB.PLACEABLE.has(id):
		farm.placeables.place_selected(cell)
		return
	match ItemDB.get_type(id):
		ItemDB.TYPE_TOOL:
			match id:
				"hoe", "watering_can":
					if _can_charge(id, cell):
						farm.start_charge(id, cell)
					else:
						use_charged(id, cell, 1)
				"fishing_rod":
					farm.fishing.start_charge()
				"axe", "pickaxe":
					_use_breaker(id, cell)
				"scythe":
					_use_scythe(cell)
				_ when ItemDB.is_weapon(id):
					_use_sword(id, cell)
		ItemDB.TYPE_SEED:
			_use_seed(id, cell)
		ItemDB.TYPE_FOOD:
			eat_selected()
		ItemDB.TYPE_CROP, ItemDB.TYPE_FISH, ItemDB.TYPE_MATERIAL:
			GameState.notify("Mang tới thùng gỗ cạnh nhà để bán.")


## Held down with an upgraded hoe or can on soil or grass (not weeds or water, which act at once).
func _can_charge(id: String, cell: Vector2i) -> bool:
	if GameState.tool_power(id) < 2 or not Input.is_action_pressed("use_tool"):
		return false
	return not farm.weeds.has(cell) if id == "hoe" else not farm.map.river.has(cell)


## A hoe or can swing charged to `level` (1 = one cell): see line_cells. The energy grows
## by half the base cost per level.
func use_charged(id: String, cell: Vector2i, level: int) -> void:
	if id == "hoe":
		_use_hoe(cell, level)
	else:
		_use_watering_can(cell, level)


func _charged_cost(tool: String, base: int, level: int) -> int:
	return Progress.energy_cost(tool, base * (level + 1) / 2)


func _use_hoe(cell: Vector2i, level := 1) -> void:
	if farm.weeds.has(cell):
		if not GameState.use_energy(Progress.energy_cost("hoe", ENERGY_WEED)):
			return
		farm.player.play_tool("hoe")
		farm.cut_weed(cell)
		return
	var cells := line_cells(cell, level).filter(farm.can_till)
	if cells.is_empty():
		if not farm.plots.has(cell):
			GameState.notify("Chỉ cuốc được trên bãi cỏ trống.")
			Sfx.play("error")
		return
	if not GameState.use_energy(_charged_cost("hoe", ENERGY_HOE, level)):
		return
	farm.player.play_tool("hoe")
	for c: Vector2i in cells:
		farm.till(c)
		farm.after(0.14, farm.hoe_impact.bind(c))


## The cells a swing charged to `level` works: `cell` and the next ones straight ahead,
## 1 / 3 / 5 / 7 in all for levels 1-4 (a tool charges up to its tier).
static func line_length(level: int) -> int:
	return 1 + 2 * (level - 1)


func line_cells(cell: Vector2i, level: int) -> Array:
	var out: Array = []
	for i in line_length(level):
		out.append(cell + farm.player.facing * i)
	return out


## Sword swing: hits a mine creature in front for the sword's damage (by its tier); the
## golden bow hits the first one along the line ahead, for less. Free, like every swing
## at nothing.
func _use_sword(id: String, cell: Vector2i) -> void:
	var data := ItemDB.get_item(id)
	farm.player.play_tool(id)
	Sfx.play("scythe")
	for i in data.get("range", 1):
		var c: Vector2i = cell + farm.player.facing * i
		if farm.mine.monsters.hit(c, ItemDB.weapon_damage(id)):
			if i > 0:
				farm.fx.sparkle(farm.cell_center(c), 4)
			return


## Axe and pickaxe: trees and rocks first; the axe also hacks through weeds.
func _use_breaker(tool: String, cell: Vector2i) -> void:
	if farm.placeables.pick_up(cell):
		farm.player.play_tool(tool)
		return
	if farm.mine.monsters.hit(cell, TOOL_DAMAGE):
		farm.player.play_tool(tool)
		return
	if farm.resources.hit(cell, tool):
		return
	if tool == "axe" and farm.weeds.has(cell):
		if GameState.use_energy(Progress.energy_cost(tool, ENERGY_WEED)):
			farm.player.play_tool(tool)
			farm.cut_weed(cell)
		return
	farm.player.play_tool(tool) # a swing at nothing costs no energy


## The scythe sweeps the cell in front and both cells beside it, for free.
func _use_scythe(cell: Vector2i) -> void:
	farm.player.play_tool("scythe")
	Sfx.play("scythe")
	var side := Vector2i(farm.player.facing.y, farm.player.facing.x)
	for c in [cell, cell + side, cell - side]:
		if farm.weeds.has(c):
			farm.cut_weed(c)


## Waters tilled soil (one can-load per cell) or, facing water, fills the can up.
func _use_watering_can(cell: Vector2i, level := 1) -> void:
	if farm.map.river.has(cell) and not farm.map.bridge_cells.has(cell):
		if farm.is_frozen(cell):
			GameState.notify("Suối đóng băng rồi. Ra sông lớn mà múc nước.")
			Sfx.play("error")
		else:
			_refill_can(cell)
		return
	if not farm.plots.has(cell):
		GameState.notify("Hãy tưới lên ô đất đã cuốc.")
		Sfx.play("error")
		return
	var dry := line_cells(cell, level).filter(func(c: Vector2i) -> bool:
		return farm.plots.has(c) and not farm.plots[c].watered)
	if dry.is_empty():
		return
	if GameState.can_water <= 0:
		GameState.notify("Bình tưới hết nước! Ra sông hoặc suối, quay mặt vào nước để múc.")
		Sfx.play("error")
		return
	if not GameState.use_energy(_charged_cost("watering_can", ENERGY_WATER, level)):
		return
	farm.player.play_tool("watering_can")
	Sfx.play("water")
	for c: Vector2i in dry.slice(0, GameState.can_water):
		GameState.can_water -= 1
		farm.water_cell(c)
		farm.wet_fade(c)
		farm.fx.water_drops(farm.cell_center(c))
		Fx.bounce(farm.plots[c].sprite, 0.15)
	GameState.inventory_changed.emit() # redraw the can's water gauge


## The farm well fills the watering can from anywhere around it.
func refill_from_well() -> void:
	if GameState.count_of("watering_can") == 0:
		GameState.notify("Cần có bình tưới để múc nước giếng.")
		return
	farm.player.play_use_animation()
	Sfx.play("water")
	if GameState.can_water >= GameState.can_capacity():
		GameState.notify("Bình tưới đã đầy.")
		return
	GameState.can_water = GameState.can_capacity()
	GameState.inventory_changed.emit()
	GameState.notify("Đã múc đầy bình tưới ở giếng (%d lần tưới)." % GameState.can_capacity())


func _refill_can(cell: Vector2i) -> void:
	farm.player.play_tool("watering_can")
	Sfx.play("water")
	farm.fx.splash(farm.cell_center(cell), 8)
	farm.fx.ripple(farm.cell_center(cell))
	if GameState.can_water >= GameState.can_capacity():
		GameState.notify("Bình tưới đã đầy.")
		return
	GameState.can_water = GameState.can_capacity()
	GameState.inventory_changed.emit()
	GameState.notify("Đã múc đầy bình tưới (%d lần tưới)." % GameState.can_capacity())


func _use_seed(seed_id: String, cell: Vector2i) -> void:
	if farm.weeds.has(cell):
		GameState.notify("Dùng cuốc dọn cỏ dại trước đã.")
		Sfx.play("error")
		return
	if not farm.plots.has(cell) or farm.plots[cell].crop != "":
		GameState.notify("Gieo hạt lên ô đất đã cuốc còn trống.")
		Sfx.play("error")
		return
	var crop: String = ItemDB.get_item(seed_id).crop
	if not farm.greenhouse_beds.has(cell) and not ItemDB.in_season(crop, GameTime.season()):
		GameState.notify("%s chỉ trồng ngoài trời vào mùa %s (nhà kính thì mùa nào cũng được)." % [
			ItemDB.get_item_name(seed_id), ItemDB.season_names(crop)])
		Sfx.play("error")
		return
	farm.plant(cell, crop)
	Progress.note_planted(crop)
	farm.plots[cell].idle = 0
	GameState.remove_at(GameState.selected, 1)
	farm.player.play_tool(seed_id)
	Sfx.play("plant")
	farm.fx.dirt(farm.cell_center(cell) + Vector2(0, 3))
	Fx.bounce(farm.plots[cell].sprite, 0.35)


## Eats one of the selected food: energy back, unless already full.
func eat_selected() -> void:
	var id := GameState.selected_id()
	if GameState.energy >= GameState.MAX_ENERGY and GameState.health >= GameState.max_health():
		GameState.notify("Bạn đang no và khỏe, chưa cần ăn.")
		return
	var energy: int = ItemDB.get_item(id).energy
	var gained := GameState.add_energy(energy)
	var healed := GameState.heal(ceili(energy * FOOD_HEAL_SHARE))
	GameState.remove_at(GameState.selected, 1)
	Sfx.play("eat")
	farm.player.play_use_animation()
	farm.fx.float_text(farm.player.global_position + Vector2(0, -20), "+%d E" % gained, Color("9ae06a"))
	GameState.notify("Đã ăn %s: +%d thể lực%s." % [ItemDB.get_item_name(id), gained,
		", +%d máu" % healed if healed > 0 else ""])
