extends Node
## Player-owned state: gold, energy, inventory and hotbar selection.

signal gold_changed(gold: int)
signal energy_changed(energy: int, max_energy: int)
signal inventory_changed
signal selected_changed(index: int)
signal notified(text: String)

const HOTBAR_SIZE := 9
const INVENTORY_SIZE := 27
const MAX_ENERGY := 100
const START_GOLD := 200

var gold := START_GOLD
var energy := MAX_ENERGY
var selected := 0
## Each slot is null or {"id": String, "count": int}.
var slots: Array = []
## True while a menu, dialog or transition owns the input.
var ui_open := false
## True while the player is fishing (movement and hotbar are locked).
var fishing := false


func _ready() -> void:
	slots.resize(INVENTORY_SIZE)
	for id in ["hoe", "watering_can", "fishing_rod"]:
		add_item(id, 1)
	add_item("turnip_seed", 10)
	add_item("potato_seed", 5)


func is_input_locked() -> bool:
	return ui_open or fishing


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
func sell_selected() -> int:
	var id := selected_id()
	if id == "" or ItemDB.get_type(id) == ItemDB.TYPE_TOOL:
		return 0
	var earned: int = ItemDB.sell_price(id) * slots[selected].count
	slots[selected] = null
	inventory_changed.emit()
	add_gold(earned)
	return earned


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


func use_energy(amount: int) -> bool:
	if energy < amount:
		notify("Bạn quá mệt! Hãy về nhà ngủ.")
		return false
	energy -= amount
	energy_changed.emit(energy, MAX_ENERGY)
	return true


func restore_energy() -> void:
	energy = MAX_ENERGY
	energy_changed.emit(energy, MAX_ENERGY)
