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

const HOTBAR_SIZE := 9
const INVENTORY_SIZE := 27
const MAX_ENERGY := 500
## Health: only the mine's creatures take it (hurt). Full again every morning, so it is not
## saved; food and the clinic bring it back up. The maximum grows with the Mining level
## (max_health).
const MAX_HEALTH := 100
const HEALTH_PER_MINING_LEVEL := 5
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
var energy := MAX_ENERGY
var health := MAX_HEALTH
## Health ran out (not energy): the night's collapse also costs some items (lose_items).
var knocked_out := false
var selected := 0
## Each slot is null or {"id": String, "count": int}.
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
## tool id -> hit power (1 = basic, 2 = copper upgrade).
var _tool_power: Dictionary = {}


func _ready() -> void:
	slots.resize(INVENTORY_SIZE)
	for id in ["hoe", "watering_can", "fishing_rod"]:
		add_item(id, 1)
	add_item("turnip_seed", 10)
	add_item("potato_seed", 5)
	for id in ["axe", "pickaxe", "scythe"]:
		add_item(id, 1)


## What SaveGame keeps of the player.
func save_state() -> Dictionary:
	return {"gold": gold, "energy": energy, "selected": selected, "slots": slots.duplicate(true),
		"hens": hens, "tool_power": _tool_power.duplicate(), "can_water": can_water}


func load_state(s: Dictionary) -> void:
	gold = s.gold
	energy = s.energy
	slots = s.slots.duplicate(true)
	slots.resize(INVENTORY_SIZE)
	hens = s.hens
	_tool_power = s.tool_power.duplicate()
	can_water = s.can_water
	shipped.clear()
	gold_changed.emit(gold)
	energy_changed.emit(energy, MAX_ENERGY)
	inventory_changed.emit()
	select(s.selected)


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


## Adds items, stacking first. Returns how many did not fit.
func add_item(id: String, count: int) -> int:
	var left := count
	if ItemDB.is_stackable(id):
		for s in slots:
			if s != null and s.id == id and s.count < ItemDB.MAX_STACK:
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
			slots[i] = {"id": id, "count": add}
			left -= add
	inventory_changed.emit()
	return left


func can_fit(id: String) -> bool:
	for s in slots:
		if s == null:
			return true
		if ItemDB.is_stackable(id) and s.id == id and s.count < ItemDB.MAX_STACK:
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


## Removes `count` of item `id` from wherever it sits in the bag.
func remove_item(id: String, count: int) -> void:
	for i in slots.size():
		var s: Variant = slots[i]
		if count == 0:
			return
		if s != null and s.id == id:
			var n := mini(count, s.count)
			remove_at(i, n)
			count -= n


func count_of(id: String) -> int:
	var total := 0
	for s in slots:
		if s != null and s.id == id:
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
	shipped.append({"id": id, "count": count})
	slots[selected] = null
	inventory_changed.emit()
	return ItemDB.sell_price(id) * count


func shipped_value() -> int:
	var total := 0
	for s: Dictionary in shipped:
		total += ItemDB.sell_price(s.id) * s.count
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


## A creature's hit. At 0 health the player collapses like at the end of their strength.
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
	return MAX_HEALTH + HEALTH_PER_MINING_LEVEL * Progress.level("mining")


## After a knock-out: up to KNOCKOUT_STACKS random non-tool stacks lose half (rounded up).
## Returns what went: [[id, count], ...].
func lose_items(rng: RandomNumberGenerator) -> Array:
	var stacks: Array = []
	for i in slots.size():
		if slots[i] != null and ItemDB.get_type(slots[i].id) != ItemDB.TYPE_TOOL:
			stacks.append(i)
	var lost: Array = []
	for n in mini(KNOCKOUT_STACKS, stacks.size()):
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
	gold -= fee
	gold_changed.emit(gold)
	return fee
