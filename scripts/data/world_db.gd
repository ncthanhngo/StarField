class_name WorldDB
extends RefCounted
## Static world data: harvestable resources (trees, rocks, boulders), where the farm's
## buildings and map exits sit, and the zones the player can travel to.
## Layout numbers are in map cells (16 px) unless noted.

## tool: item that works on it. hp: hits to break. energy: per swing.
## min_power: tool upgrade needed (GameState.tool_power), e.g. the copper axe.
## drops: [item, min, max, chance]. frames: sprite frames shown as hp drops (cracks).
## regrow: zone resources that come back overnight (forest trees, cave rocks).
const RESOURCES := {
	"tree": {"name": "Cây", "tool": "axe", "hp": 10, "energy": 10,
		"drops": [["wood", 6, 10, 1.0], ["sap", 1, 2, 0.75], ["pine_cone", 1, 1, 0.3]]},
	"small_tree": {"name": "Cây non", "tool": "axe", "hp": 5, "energy": 10,
		"drops": [["wood", 3, 5, 1.0], ["sap", 1, 1, 0.5], ["pine_cone", 1, 1, 0.15]]},
	"stump": {"name": "Gốc cây", "tool": "axe", "hp": 3, "energy": 10,
		"drops": [["wood", 2, 4, 1.0]]},
	"twig": {"name": "Cành khô", "tool": "axe", "hp": 1, "energy": 10,
		"drops": [["wood", 1, 2, 1.0]]},
	"large_stump": {"name": "Gốc cây lớn", "tool": "axe", "hp": 10, "energy": 10, "min_power": 2,
		"drops": [["wood", 10, 15, 1.0], ["sap", 1, 3, 0.8]]},
	"rock": {"name": "Đá", "tool": "pickaxe", "hp": 2, "energy": 10,
		"drops": [["stone", 1, 3, 1.0]]},
	"boulder": {"name": "Tảng đá lớn", "tool": "pickaxe", "hp": 8, "energy": 10, "frames": 3,
		"drops": [["stone", 10, 15, 1.0]]},
	"cave_rock": {"name": "Đá hang", "tool": "pickaxe", "hp": 2, "energy": 10, "frame": 0,
		"drops": [["stone", 1, 2, 1.0]]},
	"copper_rock": {"name": "Mạch đồng", "tool": "pickaxe", "hp": 3, "energy": 10, "frame": 1,
		"drops": [["copper_ore", 1, 2, 1.0], ["stone", 1, 1, 1.0]]},
	"coal_rock": {"name": "Vỉa than", "tool": "pickaxe", "hp": 3, "energy": 10, "frame": 2,
		"drops": [["coal", 1, 1, 1.0], ["stone", 1, 1, 1.0]]},
	"quartz_rock": {"name": "Đá thạch anh", "tool": "pickaxe", "hp": 4, "energy": 10, "frame": 3,
		"drops": [["quartz", 1, 1, 1.0], ["stone", 1, 1, 1.0]]},
	"amethyst_rock": {"name": "Mạch thạch anh tím", "tool": "pickaxe", "hp": 5, "energy": 10, "frame": 4,
		"drops": [["amethyst", 1, 1, 1.0], ["stone", 1, 2, 1.0]]},
	"iron_rock": {"name": "Mạch sắt", "tool": "pickaxe", "hp": 4, "energy": 10, "frame": 5,
		"drops": [["iron_ore", 1, 2, 1.0], ["stone", 1, 1, 1.0]]},
	"gold_rock": {"name": "Mạch vàng", "tool": "pickaxe", "hp": 6, "energy": 10, "frame": 6,
		"drops": [["gold_ore", 1, 2, 1.0], ["stone", 1, 1, 1.0]]},
}
## Weights of rock kinds on mine floor 1 (the cave); deeper floors shift them toward ore
## and gems (pick_cave_rock). Floors: a ladder down turns up under a broken rock.
const CAVE_ROCKS := [["cave_rock", 60], ["copper_rock", 28], ["coal_rock", 12]]
const CAVE_ROCK_COUNT := 12 # on floor 1; one more per floor below
const MINE_LEVELS := 20
const IRON_FLOOR := 6 # iron veins from this floor down
const GOLD_FLOOR := 12 # gold veins from this floor down
const MINE_ELEVATOR_STEP := 5 # the lift at the entrance stops every 5 floors reached
## Creatures that roam the mine floors from `from` down (boss: only the guardian of the last
## floor, drawn from its own sheet and twice the size): hp (swords hit 3 / 5 / 8, axe and
## pickaxe 1), damage (health lost on contact), speed (px/s), fly (crosses rocks), frame in
## monsters.png, glow (halo colour in the dark), drops like RESOURCES.
const MONSTERS := {
	"bo_hang": {"name": "Bọ hang", "from": 2, "hp": 4, "damage": 8, "speed": 18.0, "fly": false, "frame": 0, "glow": Color(0.7, 1.0, 0.5),
		"drops": [["vo_bo", 1, 1, 1.0], ["copper_ore", 1, 2, 0.25]]},
	"doi": {"name": "Dơi", "from": 8, "hp": 5, "damage": 12, "speed": 34.0, "fly": true, "frame": 1, "glow": Color(0.85, 0.6, 1.0),
		"drops": [["canh_doi", 1, 1, 1.0], ["coal", 1, 1, 0.3]]},
	"ma_troi": {"name": "Ma trơi", "from": 14, "hp": 8, "damage": 18, "speed": 26.0, "fly": true, "frame": 2, "glow": Color(0.5, 1.0, 0.9),
		"drops": [["lan_tinh", 1, 1, 1.0], ["gold_ore", 1, 1, 0.25]]},
	# The guardian of the mine's bottom floor (Thạch Sanh's ogre): one waits on floor 20 every
	# visit; the first win also gives its fang (Mine creatures: BOSS_TROPHY).
	"chan_tinh": {"name": "Chằn Tinh", "boss": true, "from": MINE_LEVELS + 1, "hp": 60, "damage": 25, "speed": 20.0,
		"fly": true, "frame": 0, "glow": Color(1.0, 0.55, 0.35),
		"drops": [["gold_ore", 3, 5, 1.0], ["amethyst", 2, 3, 1.0]]},
}
const MONSTERS_MAX := 6 # per floor; one more every 3 floors from floor 2
const FOREST_REGROW_CHANCE := 0.5 # per felled forest tree, each night

## The farm map: its layout is drawn in assets/maps/ (FarmLayout); buildings, exits, boulders
## and big stumps stand at the layout's markers.
const MAP_SIZE := Vector2i(96, 56)
const START_CHICKENS := 2
const MAX_HENS := 4 # one per nest box
const HOPPER_MAX := 20

## Where each zone sits in the world (top-left, px), far off the farm map.
const ZONE_ORIGINS := {
	"house": Vector2(1600, 64),
	"greenhouse": Vector2(2608, 64),
	"coop": Vector2(3616, 64),
	"cave": Vector2(4624, 64),
	"forest": Vector2(5760, 0),
	"town": Vector2(6720, 0),
	"ferry": Vector2(7600, 0),
	"islet": Vector2(8480, 0),
	"sea_isle": Vector2(9200, 0),
	"shop_general": Vector2(1600, 1100),
	"shop_blacksmith": Vector2(2208, 1100),
	"shop_carpenter": Vector2(2816, 1100),
	"shop_ranch": Vector2(3424, 1100),
	"shop_diner": Vector2(4032, 1100),
}
const ZONE_NAMES := {
	"farm": "Nông trại", "house": "Nhà", "greenhouse": "Nhà kính", "coop": "Chuồng gà",
	"cave": "Hang đá", "forest": "Rừng Thông", "town": "Làng Bến Sông", "ferry": "Bến Đò", "islet": "Cồn Giữa Sông", "sea_isle": "Hòn Đảo Xa",
	"shop_general": "Tạp Hóa Bà Sáu", "shop_blacksmith": "Lò Rèn Đá Đỏ", "shop_carpenter": "Xưởng Mộc Gió Tây",
	"shop_ranch": "Trại Gà Đồi Cỏ", "shop_diner": "Quán Cơm Ven Sông",
}


static func resource(kind: String) -> Dictionary:
	return RESOURCES.get(kind, {})


static func zone_name(id: String) -> String:
	return ZONE_NAMES.get(id, id)


## Rolls the drops of a broken resource: Array of [item, count].
static func roll_drops(kind: String, rng: RandomNumberGenerator) -> Array:
	return roll_drops_from(resource(kind).get("drops", []), rng)


static func roll_drops_from(drops: Array, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for d in drops:
		if rng.randf() <= d[3]:
			out.append([d[0], rng.randi_range(d[1], d[2])])
	return out


static func pick_cave_rock(rng: RandomNumberGenerator, level := 1) -> String:
	var table: Array = CAVE_ROCKS.duplicate(true)
	table[1][1] += (level - 1) * 2
	table[2][1] += level - 1
	if level >= 4:
		table.append(["quartz_rock", 6 + level])
	if level >= IRON_FLOOR:
		table.append(["iron_rock", 8 + level])
	if level >= 8:
		table.append(["amethyst_rock", 2 + level / 2])
	if level >= GOLD_FLOOR:
		table.append(["gold_rock", level - 6])
	var total := 0
	for r in table:
		total += r[1]
	var roll := rng.randi_range(1, total)
	for r in table:
		roll -= r[1]
		if roll <= 0:
			return r[0]
	return table[0][0]


static func monster_count(level: int) -> int:
	return 0 if level < 2 else mini(1 + (level - 2) / 3, MONSTERS_MAX)


static func pick_monster(rng: RandomNumberGenerator, level: int) -> String:
	var kinds: Array = MONSTERS.keys().filter(func(k: String) -> bool:
		return level >= MONSTERS[k].from and not MONSTERS[k].get("boss", false))
	return kinds[rng.randi() % kinds.size()]
