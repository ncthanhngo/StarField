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
const FOOD_HEAL_SHARE := 0.2 # food without its own "health" heals this share of its energy
const CAN_AREA_TIER := 5 # the tinh kim can waters the 3x3 cells ahead at full charge

var farm: Farm # a Node: no reference cycle with this RefCounted
## Critical hits (ItemDB.WEAPON_KINDS crit): tests turn them off to count swings exactly.
var crits := true
var rng := RandomNumberGenerator.new()
var _next_swing := 0 # ticks (ms) when the weapon is ready again


func _init(owner_farm: Farm) -> void:
	rng.seed = 7171
	farm = owner_farm


func use(id: String, cell: Vector2i) -> void:
	if not Visit.can_use(id):
		GameState.notify(Visit.refusal())
		Sfx.play("error")
		return
	if id == "hoa_dang":
		farm.games.release_lantern(cell)
		return
	if CraftDB.PLACEABLE.has(id):
		farm.placeables.place_selected(cell)
		return
	if id == "to_ong":
		farm.orchard.place_hive(cell)
		return
	match ItemDB.get_type(id):
		ItemDB.TYPE_TOOL:
			match id:
				"hoe", "watering_can":
					if _can_charge(id, cell):
						farm.start_charge(id, cell)
					else:
						use_charged(id, cell, 1)
				"fishing_rod", "rod_training", "rod_fiberglass", "rod_tinh_kim":
					farm.fishing.start_charge()
				"axe", "pickaxe":
					_use_breaker(id, cell)
				"scythe":
					_use_scythe(cell)
				_ when ItemDB.is_weapon(id):
					_use_weapon(id, cell)
				_ when ItemDB.equip_slot(id) != "":
					var why := GameState.equip_from(GameState.selected)
					GameState.notify(why if why != "" else "Đã mặc / đeo %s." % ItemDB.get_item_name(id))
		ItemDB.TYPE_SEED:
			_use_seed(id, cell)
		ItemDB.TYPE_SAPLING:
			farm.orchard.plant_selected(cell)
		ItemDB.TYPE_FERTILIZER:
			_use_fertilizer(id, cell)
		ItemDB.TYPE_FOOD:
			eat_selected()
		ItemDB.TYPE_KEEPSAKE:
			GameState.notify("%s. Kỷ vật: đem cho người trong làng xem." % ItemDB.get_item(id).info)
		ItemDB.TYPE_ARTIFACT:
			GameState.notify("Cổ vật: mang tới đình góp cho Nhà truyền thống, hoặc bán ở thùng gỗ.")
		ItemDB.TYPE_CROP, ItemDB.TYPE_FISH, ItemDB.TYPE_MATERIAL:
			var info: String = ItemDB.get_item(id).get("info", "")
			GameState.notify(info if info != "" else "Mang tới thùng gỗ cạnh nhà để bán.") # a lamp, a hook: what it is for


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
	if farm.digs.dig(cell):
		return
	if farm.weeds.has(cell):
		if not GameState.use_energy(Progress.energy_cost("hoe", ENERGY_WEED)):
			return
		farm.player.play_tool("hoe")
		WorldCommand.apply(farm, {"op": "cut_weed", "cell": cell})
		return
	if farm.plots.has(cell) and farm.plots[cell].crop != "":
		_ask_uproot(cell)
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
		WorldCommand.apply(farm, {"op": "till", "cell": c})
		farm.after(0.14, farm.hoe_impact.bind(c))


## The hoe on a crop: ask first (the crop is lost), then pull it up and keep the soil.
## A ripe crop is picked by hand first.
func _ask_uproot(cell: Vector2i) -> void:
	var p: Dictionary = farm.plots[cell]
	var name := ItemDB.get_item_name(ItemDB.CROPS[p.crop].produce)
	if farm.is_ripe(cell):
		GameState.notify("%s đã chín: hái trước (nút tương tác), rồi mới cuốc nhổ gốc." % name)
		return
	farm.confirm_requested.emit("Nhổ bỏ cây %s đang trồng? Cây sẽ mất, luống đất vẫn giữ để gieo hạt khác." % name,
		func() -> void:
			if WorldCommand.apply(farm, {"op": "uproot", "cell": cell}):
				farm.player.play_tool("hoe")
				GameState.notify("Đã nhổ cây %s. Luống trống, gieo hạt khác được rồi." % name))


## The cells a swing charged to `level` works: `cell` and the next ones straight ahead,
## 1 / 3 / 5 / 7 / 9 in all for levels 1-5 (a tool charges up to its tier).
static func line_length(level: int) -> int:
	return 1 + 2 * (level - 1)


func line_cells(cell: Vector2i, level: int) -> Array:
	var out: Array = []
	for i in line_length(level):
		out.append(cell + farm.player.facing * i)
	return out


## The tinh kim can at full charge: the 3x3 cells centred one step ahead of `cell`.
func area_cells(cell: Vector2i) -> Array:
	var out: Array = []
	var mid: Vector2i = cell + farm.player.facing
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			out.append(mid + Vector2i(dx, dy))
	return out


## Whether the weapon is ready to swing again (its kind's cooldown since the last swing).
func swing_ready(_id: String) -> bool:
	return Time.get_ticks_msec() >= _next_swing


## Seconds between swings of weapon `id`.
static func swing_cooldown(id: String) -> float:
	return ItemDB.weapon_stats(id).cooldown


## The cells a weapon reaches from the player: the sword the cell ahead and both diagonals
## beyond the player's sides; the dagger only the cell ahead; the hammer the cell ahead,
## its two neighbours and the cells right beside the player.
func weapon_cells(kind: String, cell: Vector2i) -> Array:
	var side := Vector2i(farm.player.facing.y, farm.player.facing.x)
	match kind:
		"dagger":
			return [cell]
		"hammer":
			return [cell, cell + side, cell - side, cell - farm.player.facing + side, cell - farm.player.facing - side]
		_:
			return [cell, cell + side, cell - side]


## A weapon swing: every creature in reach takes the weapon's damage (rings and the attack
## buff add theirs; a crit doubles it); the hỏa xà ring turns some into health. The bow
## hits the first creature along the line ahead, for less. Free, like every swing at nothing.
func _use_weapon(id: String, cell: Vector2i) -> void:
	var w := ItemDB.weapon_stats(id)
	_next_swing = Time.get_ticks_msec() + roundi(w.cooldown * 1000.0)
	farm.player.play_tool(id)
	Sfx.play("scythe")
	var damage := roundi(w.damage * GameState.attack_mult())
	var crit: bool = crits and rng.randf() < w.crit
	if crit:
		damage *= 2
	var dealt := 0
	if w.kind == "bow":
		for i in w.range:
			var c: Vector2i = cell + farm.player.facing * i
			dealt = farm.mine.monsters.hit_cells([c], damage, w.knockback)
			if dealt > 0:
				if i > 0:
					farm.fx.sparkle(farm.cell_center(c), 4)
				break
	else:
		dealt = farm.mine.monsters.hit_cells(weapon_cells(w.kind, cell), damage, w.knockback)
	if dealt > 0 and crit:
		farm.fx.float_text(farm.cell_center(cell) + Vector2(0, -26), "Chí mạng!", Color("ffe066"))
	if dealt > 0 and GameState.has_ring("nhan_hoa_xa"):
		GameState.heal(maxi(roundi(dealt * GameState.LIFESTEAL), 1))


## Axe and pickaxe: trees and rocks first; the axe also hacks through weeds.
func _use_breaker(tool: String, cell: Vector2i) -> void:
	if farm.placeables.pick_up(cell) or farm.orchard.pick_up(cell):
		farm.player.play_tool(tool)
		return
	if farm.mine.monsters.hit(cell, roundi(TOOL_DAMAGE * GameState.attack_mult())):
		farm.player.play_tool(tool)
		return
	if farm.resources.hit(cell, tool):
		return
	if tool == "axe" and farm.weeds.has(cell):
		if GameState.use_energy(Progress.energy_cost(tool, ENERGY_WEED)):
			farm.player.play_tool(tool)
			WorldCommand.apply(farm, {"op": "cut_weed", "cell": cell})
		return
	farm.player.play_tool(tool) # a swing at nothing costs no energy


## The scythe sweeps the cell in front and both cells beside it, for free.
func _use_scythe(cell: Vector2i) -> void:
	farm.player.play_tool("scythe")
	Sfx.play("scythe")
	var side := Vector2i(farm.player.facing.y, farm.player.facing.x)
	for c in [cell, cell + side, cell - side]:
		if farm.weeds.has(c):
			WorldCommand.apply(farm, {"op": "cut_weed", "cell": c})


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
	var reach := area_cells(cell) if level >= CAN_AREA_TIER else line_cells(cell, level)
	# Wet soil can be watered again (it stays wet): the can still pours and spends water.
	var soil := reach.filter(func(c: Vector2i) -> bool: return farm.plots.has(c))
	if GameState.can_water <= 0:
		GameState.notify("Bình tưới hết nước! Ra sông hoặc suối, quay mặt vào nước để múc.")
		Sfx.play("error")
		return
	if not GameState.use_energy(_charged_cost("watering_can", ENERGY_WATER, level)):
		return
	farm.player.play_tool("watering_can")
	Sfx.play("water")
	for c: Vector2i in soil.slice(0, GameState.can_water):
		GameState.can_water -= 1
		WorldCommand.apply(farm, {"op": "water", "cell": c})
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


## Bat guano on a growing crop: it grows ColonyDB.growth_days at once.
func _use_fertilizer(id: String, cell: Vector2i) -> void:
	if not WorldCommand.apply(farm, {"op": "fertilize", "cell": cell, "days": ColonyDB.growth_days(id)}):
		GameState.notify("Bón phân dơi vào gốc cây đang lớn.")
		Sfx.play("error")
		return
	GameState.remove_at(GameState.selected, 1)
	Sfx.play("plant")
	farm.fx.float_text(farm.cell_center(cell) + Vector2(0, -10), "+%d ngày" % ColonyDB.growth_days(id), Color("8ac850"))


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
	if not WorldCommand.apply(farm, {"op": "plant", "cell": cell, "crop": crop}):
		return
	Progress.note_planted(crop)
	GameState.remove_at(GameState.selected, 1)
	farm.player.play_tool(seed_id)
	Sfx.play("plant")
	farm.fx.dirt(farm.cell_center(cell) + Vector2(0, 3))
	Fx.bounce(farm.plots[cell].sprite, 0.35)


## Eats one of the selected food: energy and health back (its own "health", or a share of
## its energy), and its buff (replacing one of the same kind). Not when already full, unless
## it brings a buff. A stone heart raises maximum health instead.
func eat_selected() -> void:
	var id := GameState.selected_id()
	var data := ItemDB.get_item(id)
	if data.get("heart", false):
		_eat_heart()
		return
	var full := GameState.energy >= GameState.MAX_ENERGY and GameState.health >= GameState.max_health()
	if full and not data.has("buff"):
		GameState.notify("Bạn đang no và khỏe, chưa cần ăn.")
		return
	var energy: int = data.get("energy", 0)
	var gained := GameState.add_energy(energy)
	var healed := GameState.heal(data.get("health", ceili(energy * FOOD_HEAL_SHARE)))
	GameState.remove_at(GameState.selected, 1)
	Sfx.play("eat")
	farm.player.play_use_animation()
	var at := farm.player.global_position + Vector2(0, -20)
	if healed > 0 and data.has("health"):
		farm.fx.float_text(at, "+%d máu" % healed, Color("ff8a8a"))
	else:
		farm.fx.float_text(at, "+%d E" % gained, Color("9ae06a"))
	var note := ""
	if data.has("buff"):
		var b: Array = data.buff
		GameState.add_buff(b[0], b[1], b[2], b.size() > 3 and b[3])
		note = " %s +%d%s trong %s." % [ItemDB.BUFFS[b[0]].name, b[1], ItemDB.BUFFS[b[0]].unit, ItemDB._minutes_text(b[2])]
	GameState.notify("Đã ăn %s: +%d thể lực%s.%s" % [ItemDB.get_item_name(id), gained,
		", +%d máu" % healed if healed > 0 else "", note])


func _eat_heart() -> void:
	if not GameState.use_heart():
		GameState.notify("Đã ăn đủ %d quả tim đá, không tăng thêm được nữa." % GameState.MAX_HEARTS)
		Sfx.play("error")
		return
	GameState.remove_at(GameState.selected, 1)
	Sfx.play("eat")
	farm.player.play_use_animation()
	farm.fx.float_text(farm.player.global_position + Vector2(0, -20), "+%d máu tối đa" % GameState.HEART_HEALTH,
		Color("ff8a8a"))
	GameState.notify("Tim đá tan vào người: máu tối đa lên %d (%d/%d quả)." % [GameState.max_health(),
		GameState.hearts_used(), GameState.MAX_HEARTS])
