extends Node
## Player-owned state: gold, energy, inventory and hotbar selection, how many hens they
## own and which tools were upgraded.

signal gold_changed(gold: int)
signal energy_changed(energy: int, max_energy: int)
signal health_changed(health: int, max_health: int)
signal inventory_changed
signal selected_changed(index: int)
signal notified(text: String)
## Energy fell to EXHAUSTED_LIMIT or health to 0: the player collapses (main ends the day).
signal collapsed
## The player's look (LookDB) changed: the sprite is rebuilt.
signal look_changed

const HOTBAR_SIZE := 9
const INVENTORY_SIZE := 12 # the bag a new farmer starts with
const BACKPACK_SIZE := 24 # with the backpack from the general store (ShopDB "backpack")
const BIG_BAG_SIZE := 36 # with the leather backpack (ShopDB "big_backpack"), or once the đình's Gian Quỹ Làng is restored
const MAX_ENERGY := 500
## Health: only the mine's creatures take it (hurt). Full again every morning, so it is not
## saved; food and the clinic bring it back up. The maximum grows with the Mining level
## (max_health).
const MAX_HEALTH := 100
const HEALTH_PER_MINING_LEVEL := 5
## Stone hearts (tim_da) eaten add HEART_HEALTH each, up to MAX_HEARTS (Progress.stats.hearts_used).
const MAX_HEARTS := 10
const HEART_HEALTH := 10
const EQUIP_SLOTS := ["armor", "ring1", "ring2"]
const WARRIOR_BONUS := 0.1 # nhẫn chiến binh: more damage
const LIFESTEAL := 0.1 # nhẫn hỏa xà: this share of damage dealt comes back as health
const SPEED_STEP := 8.0 # px/s per point of speed (ring, buff)
## Knocked out in the mine: a few random stacks (never tools) lose half of what they hold.
const KNOCKOUT_STACKS := 3
const START_GOLD := 500
## At 0 energy the player is exhausted (walks slowly) but may keep working, down to this.
const EXHAUSTED_LIMIT := -75
## Passing out (2:00 AM or exhaustion) costs this share of gold, at most PASS_OUT_MAX_FEE.
const PASS_OUT_FEE := 0.1
const PASS_OUT_MAX_FEE := 1000
const CAN_CAPACITY := 40 # waterings per full basic watering can (times its tier: can_capacity)

var gold := START_GOLD
## Picked on the character screen of a new game (LookDB; the default is the sheet as drawn).
var look: Dictionary = LookDB.DEFAULT.duplicate()
var player_name := "" # from the "Về Làng" application in the opening (MQ00)
var energy := MAX_ENERGY
var health := MAX_HEALTH
## Health ran out (not energy): the night's collapse also costs some items (lose_items).
var knocked_out := false
var selected := 0
## Each slot is null or {"id": String, "count": int, "q": int}; q is the quality
## (ItemDB.QUALITY_*, 0 when missing). Stacks only join the same id and quality.
var slots: Array = []
## True while a menu, dialog or transition owns the input.
var ui_open := false
## True while the player is fishing (movement and hotbar are locked).
var fishing := false
## True while a hoe or can swing is being charged (movement locked).
var charging := false
## Stacks dropped in the shipping bin today: [{"id", "count"}], paid when the day ends.
var shipped: Array[Dictionary] = []
## Water left in the watering can; refilled at the river or a creek.
var can_water := CAN_CAPACITY
## Hens living in the coop (Livestock shows them).
var hens := WorldDB.START_CHICKENS
## tool id -> hit power (1 = basic, 2 copper, 3 iron, 4 gold, 5 tinh kim).
var _tool_power: Dictionary = {}
## Worn gear, out of the bag: armour and two rings (item id or "").
var equipment := {"armor": "", "ring1": "", "ring2": ""}
## Food buffs: kind (ItemDB.BUFFS) -> {"amount", "until", "keep"}; until in absolute game hours
## (day x 24 + hour). Eating another of the same kind replaces it; sleeping clears them, except
## a "keep" one (bánh tét: the whole week) that runs until its time is up.
var buffs: Dictionary = {}
var backpack := false # bought the backpack (bag_size)
var big_backpack := false # bought the leather backpack after it (bag_size)


func _ready() -> void:
	GameTime.day_started.connect(func(_d: int) -> void: clear_buffs()) # sleeping ends every buff
	slots.resize(INVENTORY_SIZE)
	# The basic tools and a few seeds; the fishing rod comes later by post (MailDB "fishing").
	for id in ["hoe", "watering_can", "axe", "pickaxe", "scythe"]:
		add_item(id, 1)
	add_item("turnip_seed", 15)


## What SaveGame keeps of the player.
func save_state() -> Dictionary:
	return {"gold": gold, "energy": energy, "selected": selected, "slots": slots.duplicate(true),
		"hens": hens, "tool_power": _tool_power.duplicate(), "can_water": can_water,
		"equipment": equipment.duplicate(), "buffs": buffs.duplicate(true), "backpack": backpack, "big_backpack": big_backpack, "look": look.duplicate(),
		"name": player_name, "shipped": shipped.duplicate(true)}


func load_state(s: Dictionary) -> void:
	gold = s.gold
	energy = s.energy
	slots = s.slots.duplicate(true)
	slots.resize(maxi(slots.size(), INVENTORY_SIZE))
	hens = s.hens
	_tool_power = s.tool_power.duplicate()
	can_water = s.can_water
	equipment = {"armor": "", "ring1": "", "ring2": ""}
	equipment.merge(s.get("equipment", {}), true)
	buffs = s.get("buffs", {}).duplicate(true)
	backpack = s.get("backpack", slots.size() >= BACKPACK_SIZE) # older saves had 27 slots from the start
	big_backpack = s.get("big_backpack", false)
	set_look(s.get("look", {}))
	player_name = s.get("name", "")
	# The bin's contents until the night pays for them: a save made during the day (autosave,
	# the page closing) keeps them, since they already left the bag.
	shipped.assign(s.get("shipped", []).duplicate(true))
	gold_changed.emit(gold)
	energy_changed.emit(energy, MAX_ENERGY)
	inventory_changed.emit()
	select(s.selected)


func set_look(new_look: Dictionary) -> void:
	look = LookDB.normalized(new_look)
	look_changed.emit()


## Slots the bag should have now: 36 with the leather backpack or from the morning after the
## village fund is complete, 24 with the backpack, else the starting 12.
func bag_size() -> int:
	if big_backpack or Progress.room_unlocked("quy_lang"):
		return BIG_BAG_SIZE
	return BACKPACK_SIZE if backpack else INVENTORY_SIZE


## Widens the bag when it should be bigger (never shrinks it: nothing is lost).
func fit_bag() -> void:
	if slots.size() < bag_size():
		slots.resize(bag_size())
		inventory_changed.emit()


## What to say when something does not fit: where a bigger backpack is sold, while there is one.
func bag_full_text() -> String:
	if slots.size() < BACKPACK_SIZE:
		return "Túi đồ đã đầy! Mua Ba lô lớn (24 ô) ở Tạp hóa Cô Mai để có thêm ngăn."
	if slots.size() < BIG_BAG_SIZE:
		return "Túi đồ đã đầy! Mua Ba lô da (36 ô) ở Tạp hóa Cô Mai để có thêm ngăn."
	return "Túi đồ đã đầy!"


func is_input_locked() -> bool:
	return ui_open or fishing or charging


func notify(text: String) -> void:
	notified.emit(text)


# --- inventory --------------------------------------------------------------

func get_slot(index: int) -> Variant:
	return slots[index]


func selected_id() -> String:
	var s: Variant = slots[selected]
	return s.id if s != null else ""


func select(index: int) -> void:
	selected = clampi(index, 0, HOTBAR_SIZE - 1)
	selected_changed.emit(selected)


func cycle_selection(step: int) -> void:
	select(posmod(selected + step, HOTBAR_SIZE))


## Quality of a slot (or 0 for an old save's slot without one).
static func q_of(s: Variant) -> int:
	return s.get("q", 0) if s != null else 0


## Adds items of quality q, stacking first. Returns how many did not fit.
func add_item(id: String, count: int, q := 0) -> int:
	var left := count
	if not ItemDB.has_quality(id):
		q = 0
	if ItemDB.is_stackable(id):
		for s in slots:
			if s != null and s.id == id and q_of(s) == q and s.count < ItemDB.MAX_STACK:
				var add := mini(left, ItemDB.MAX_STACK - s.count)
				s.count += add
				left -= add
				if left == 0:
					break
	for i in slots.size():
		if left == 0:
			break
		if slots[i] == null:
			var add := mini(left, ItemDB.MAX_STACK) if ItemDB.is_stackable(id) else 1
			slots[i] = {"id": id, "count": add, "q": q}
			left -= add
	inventory_changed.emit()
	return left


func can_fit(id: String, q := 0) -> bool:
	for s in slots:
		if s == null:
			return true
		if ItemDB.is_stackable(id) and s.id == id and q_of(s) == q and s.count < ItemDB.MAX_STACK:
			return true
	return false


func remove_at(index: int, count: int) -> void:
	var s: Variant = slots[index]
	if s == null:
		return
	s.count -= count
	if s.count <= 0:
		slots[index] = null
	inventory_changed.emit()


## Removes `count` of item `id` from wherever it sits in the bag: only quality q, or
## (q = -1) any quality, lowest first.
func remove_item(id: String, count: int, q := -1) -> void:
	for want in ([q] if q >= 0 else range(ItemDB.QUALITY_NAMES.size())):
		for i in slots.size():
			var s: Variant = slots[i]
			if count == 0:
				return
			if s != null and s.id == id and q_of(s) == want:
				var n := mini(count, s.count)
				remove_at(i, n)
				count -= n


## How many of `id` the bag holds: of quality q, or (q = -1) of any quality.
func count_of(id: String, q := -1) -> int:
	var total := 0
	for s in slots:
		if s != null and s.id == id and (q < 0 or q_of(s) == q):
			total += s.count
	return total


func swap(a: int, b: int) -> void:
	var tmp: Variant = slots[a]
	slots[a] = slots[b]
	slots[b] = tmp
	inventory_changed.emit()


## Sells the whole selected stack. Returns gold earned (0 if not sellable).
## Puts the selected stack into the shipping bin. Returns its value (0 for tools / an
## empty slot); the gold arrives overnight (collect_shipping).
func ship_selected() -> int:
	var id := selected_id()
	if id == "" or ItemDB.get_type(id) == ItemDB.TYPE_TOOL:
		return 0
	var count: int = slots[selected].count
	var q := q_of(slots[selected])
	shipped.append({"id": id, "count": count, "q": q})
	slots[selected] = null
	inventory_changed.emit()
	return ItemDB.sell_price(id, q) * count


func shipped_value() -> int:
	var total := 0
	for s: Dictionary in shipped:
		total += ItemDB.sell_price(s.id, s.get("q", 0)) * s.count
	return total


## End of day: pays for everything in the bin and empties it. Returns the gold earned.
func collect_shipping() -> int:
	var total := shipped_value()
	shipped.clear()
	add_gold(total)
	Progress.add_stat("earned", total)
	return total


# --- gold & energy ---------------------------------------------------------

func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)


func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	gold_changed.emit(gold)
	return true


## Spends energy on work. Below 0 the player is exhausted; at EXHAUSTED_LIMIT they collapse.
func use_energy(amount: int) -> bool:
	if amount <= 0:
		return true
	var was_exhausted := is_exhausted()
	energy -= amount
	energy_changed.emit(energy, MAX_ENERGY)
	if energy <= EXHAUSTED_LIMIT:
		collapsed.emit()
	elif is_exhausted() and not was_exhausted:
		notify("Bạn kiệt sức rồi! Đi chậm lại; làm tiếp sẽ ngất. Ăn gì đó hoặc về nhà ngủ.")
	return true


## A creature's hit of `raw` damage: armour and the defense buff take off their share,
## but at least 1 always lands. Returns the health lost.
func hurt_by(raw: int) -> int:
	var amount := maxi(1, raw - defense())
	hurt(amount)
	return amount


## A hit that ignores armour. At 0 health the player collapses like at the end of their strength.
func hurt(amount: int) -> void:
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health())
	if health == 0:
		knocked_out = true
		collapsed.emit()


## Returns how much health was gained (up to the maximum).
func heal(amount: int) -> int:
	var gained := clampi(amount, 0, max_health() - health)
	health += gained
	health_changed.emit(health, max_health())
	return gained


func max_health() -> int:
	return MAX_HEALTH + HEALTH_PER_MINING_LEVEL * Progress.level("mining") + HEART_HEALTH * hearts_used()


func hearts_used() -> int:
	return Progress.stats.get("hearts_used", 0)


## Eats a stone heart: +HEART_HEALTH maximum health for good. False once MAX_HEARTS are used.
func use_heart() -> bool:
	if hearts_used() >= MAX_HEARTS:
		return false
	Progress.add_stat("hearts_used")
	health += HEART_HEALTH
	health_changed.emit(health, max_health())
	return true


# --- gear and buffs -----------------------------------------------------------

func defense() -> int:
	return ItemDB.get_item(equipment.armor).get("defense", 0) + buff("defense")


func has_ring(id: String) -> bool:
	return equipment.ring1 == id or equipment.ring2 == id


## Damage multiplier of rings and the attack buff.
func attack_mult() -> float:
	return 1.0 + (WARRIOR_BONUS if has_ring("nhan_chien_binh") else 0.0) + buff("attack") / 100.0


## Extra walking speed (px/s) from the emerald ring and the speed buff.
func speed_bonus() -> float:
	return SPEED_STEP * ((1 if has_ring("nhan_luc_bao") else 0) + buff("speed"))


## Wears the armour or ring in bag slot `index`; what was worn there goes back into that
## slot. Rings fill an empty ring slot first, else replace the first ring. Returns "" or why not.
func equip_from(index: int) -> String:
	var s: Variant = slots[index]
	if s == null:
		return "Ô trống."
	var kind := ItemDB.equip_slot(s.id)
	if kind == "":
		return "%s không mặc hay đeo được." % ItemDB.get_item_name(s.id)
	var slot := "armor"
	if kind == "ring":
		slot = "ring2" if equipment.ring1 != "" and equipment.ring2 == "" else "ring1"
	var old: String = equipment[slot]
	equipment[slot] = s.id
	slots[index] = {"id": old, "count": 1, "q": 0} if old != "" else null
	inventory_changed.emit()
	health_changed.emit(health, max_health())
	return ""


## Takes off what `slot` holds into the bag. False when the bag has no room (nothing moves).
func unequip(slot: String) -> bool:
	var id: String = equipment.get(slot, "")
	if id == "" or slots.count(null) == 0:
		return false
	equipment[slot] = ""
	add_item(id, 1)
	return true


## Absolute game hours now (day x 24 + hour of the day, which runs past 24 after midnight).
func now_hours() -> float:
	return GameTime.day * 24.0 + GameTime.get_day_hour()


## Eating a buff food: `kind` +amount for `minutes` game minutes (replaces the same kind).
func add_buff(kind: String, amount: int, minutes: int, keep := false) -> void:
	buffs[kind] = {"amount": amount, "until": now_hours() + minutes / 60.0, "keep": keep}
	inventory_changed.emit()


## The buff's amount now (0 once it ran out, which also drops it).
func buff(kind: String) -> int:
	if not buffs.has(kind):
		return 0
	if now_hours() >= buffs[kind].until:
		buffs.erase(kind)
		return 0
	return buffs[kind].amount


## Game minutes left on a buff.
func buff_minutes_left(kind: String) -> int:
	return maxi(roundi((buffs[kind].until - now_hours()) * 60.0), 0) if buff(kind) > 0 else 0


func clear_buffs() -> void:
	for kind: String in buffs.keys():
		if not buffs[kind].get("keep", false) or now_hours() >= buffs[kind].until:
			buffs.erase(kind)


## After a knock-out: up to KNOCKOUT_STACKS random non-tool stacks lose half (rounded up).
## Returns what went: [[id, count], ...].
func lose_items(rng: RandomNumberGenerator) -> Array:
	var stacks: Array = []
	for i in slots.size():
		if slots[i] != null and ItemDB.get_type(slots[i].id) != ItemDB.TYPE_TOOL:
			stacks.append(i)
	var lost: Array = []
	var stacks_lost := 1 if Progress.net_perks.has("lifeboat") else KNOCKOUT_STACKS # the shared rescue boat
	for n in mini(stacks_lost, stacks.size()):
		var i: int = stacks.pop_at(rng.randi() % stacks.size())
		var count := ceili(slots[i].count / 2.0)
		lost.append([slots[i].id, count])
		remove_at(i, count)
	return lost


func is_exhausted() -> bool:
	return energy <= 0


## Eating: adds energy up to the maximum. Returns how much was gained.
func add_energy(amount: int) -> int:
	var gained := mini(amount, MAX_ENERGY - energy)
	energy += gained
	energy_changed.emit(energy, MAX_ENERGY)
	return gained


func can_capacity() -> int:
	return CAN_CAPACITY * tool_power("watering_can")


func tool_power(tool: String) -> int:
	return _tool_power.get(tool, 1)


## Tool tiers: 1 plain, 2 copper, 3 iron, 4 gold; each hit counts `power` times.
func upgrade_tool(tool: String, power := 2) -> void:
	_tool_power[tool] = power


func restore_energy() -> void:
	energy = MAX_ENERGY
	energy_changed.emit(energy, MAX_ENERGY)


## Morning energy: full after a normal night; a quarter less for each hour slept past
## midnight; half after passing out or going to bed exhausted.
func wake_energy(bedtime_hour: float, passed_out: bool) -> int:
	var share := 1.0 - 0.25 * clampf(bedtime_hour - 24.0, 0.0, 2.0)
	if passed_out or is_exhausted():
		share = minf(share, 0.5)
	return roundi(MAX_ENERGY * share)


func set_energy(value: int) -> void:
	energy = value
	energy_changed.emit(energy, MAX_ENERGY)


## Fee charged when someone carries the passed-out player home. Returns the amount.
func charge_pass_out_fee() -> int:
	var fee := mini(roundi(gold * PASS_OUT_FEE), PASS_OUT_MAX_FEE)
	if Progress.net_perks.has("rescue"): # the shared sea rescue station
		fee /= 2
	gold -= fee
	gold_changed.emit(gold)
	return fee
