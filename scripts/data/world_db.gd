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
		"drops": [["wood", 22, 28, 1.0], ["sap", 1, 2, 0.75], ["pine_cone", 1, 1, 0.3]]},
	"small_tree": {"name": "Cây non", "tool": "axe", "hp": 5, "energy": 10,
		"drops": [["wood", 10, 14, 1.0], ["sap", 1, 1, 0.5], ["pine_cone", 1, 1, 0.15]]},
	"stump": {"name": "Gốc cây", "tool": "axe", "hp": 3, "energy": 10,
		"drops": [["wood", 6, 9, 1.0]]},
	"twig": {"name": "Cành khô", "tool": "axe", "hp": 1, "energy": 10,
		"drops": [["wood", 2, 3, 1.0]]},
	"large_stump": {"name": "Gốc cây lớn", "tool": "axe", "hp": 10, "energy": 10, "min_power": 2,
		"drops": [["wood", 30, 40, 1.0], ["sap", 1, 3, 0.8], ["go_lim", 1, 3, 1.0]]},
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
	"iron_rock": {"name": "Mạch sắt", "tool": "pickaxe", "hp": 4, "energy": 10, "frame": 5, "min_power": 2,
		"drops": [["iron_ore", 1, 2, 1.0], ["stone", 1, 1, 1.0]]},
	"gold_rock": {"name": "Mạch vàng", "tool": "pickaxe", "hp": 6, "energy": 10, "frame": 6, "min_power": 3,
		"drops": [["gold_ore", 1, 2, 1.0], ["stone", 1, 1, 1.0]]},
	# Its gem depends on the floor (GEMS); the stone always comes too.
	"gem_rock": {"name": "Mạch đá quý", "tool": "pickaxe", "hp": 6, "energy": 10, "frame": 7,
		"drops": [["stone", 1, 2, 1.0]]},
	"tinh_kim_rock": {"name": "Mạch tinh kim", "tool": "pickaxe", "hp": 8, "energy": 10, "frame": 8, "min_power": 4,
		"drops": [["tinh_kim_ore", 1, 2, 1.0], ["stone", 1, 2, 1.0]]},
	# Big 2x1 veins from the second region down (MineDB.BIG_VEINS): 4-8 ore. "big": frame in
	# mine_big_veins.png (32x16 each).
	"big_iron_rock": {"name": "Mạch sắt lớn", "tool": "pickaxe", "hp": 10, "energy": 10, "big": 0, "min_power": 2,
		"drops": [["iron_ore", 4, 8, 1.0], ["stone", 2, 4, 1.0]]},
	"big_gold_rock": {"name": "Mạch vàng lớn", "tool": "pickaxe", "hp": 14, "energy": 10, "big": 1, "min_power": 3,
		"drops": [["gold_ore", 4, 8, 1.0], ["stone", 2, 4, 1.0]]},
	"big_tinh_kim_rock": {"name": "Mạch tinh kim lớn", "tool": "pickaxe", "hp": 18, "energy": 10, "big": 2, "min_power": 4,
		"drops": [["tinh_kim_ore", 4, 8, 1.0], ["stone", 2, 4, 1.0]]},
}
## Ore items whose count per vein follows the region (MineDB.ore_drop).
const ORES := ["copper_ore", "coal", "iron_ore", "gold_ore", "tinh_kim_ore"]
## The mine (all its numbers live in MineDB): floor 1 is the cave room with its rocks;
## deeper floors are MineFloor maps.
const CAVE_ROCK_COUNT := 12 # rocks in the cave room (floor 1)
const MINE_LEVELS := MineDB.FLOORS
const MINE_ELEVATOR_STEP := MineDB.LIFT_STEP
const MONSTERS := MineDB.MONSTERS
const FOREST_REGROW_CHANCE := 0.5 # per felled forest tree, each night

## The farm map: its layout is drawn in assets/maps/ (FarmLayout); buildings, exits, boulders
## and big stumps stand at the layout's markers.
const MAP_SIZE := Vector2i(64, 44)
const START_CHICKENS := 2
const MAX_HENS := 4 # one per nest box
const HOPPER_MAX := 20
const COOP_NESTS_BIG := 8 # nest boxes once the carpenter has enlarged the coop
## The big barn (BarnHerd): how many cows and goats it holds, its trough, the days a calf or kid
## needs before it gives milk, and love per day petted / lost unfed (0..LOVE_MAX; quality).
const BARN_MAX := 8
const BARN_HOPPER_MAX := 40
const GROWN_DAYS := 10
const LOVE_MAX := 1000
const LOVE_PET := 15
const LOVE_FED := 10
const LOVE_HUNGRY := -20
const LOVE_SILVER := 400
const LOVE_GOLD := 800
const DUCK_FEATHER_CHANCE := 0.1 # from year 2, a duck sometimes leaves a feather instead of an egg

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
	"mine": Vector2(10400, 0), # floors 2-100 (MineFloor), rebuilt on every floor
	"shop_general": Vector2(1600, 1100),
	"shop_blacksmith": Vector2(2208, 1100),
	"shop_carpenter": Vector2(2816, 1100),
	"shop_ranch": Vector2(3424, 1100),
	"shop_diner": Vector2(4032, 1100),
	"barn": Vector2(4640, 1100),
	"cellar": Vector2(5248, 1100),
	"apartment": Vector2(5248, 1400), # the flat in Hà Nội (MQ00), only before a new game
	"mountain": Vector2(5760, 1100),
	"bai_da": Vector2(1600, 2000),
	"bat_cave": Vector2(2600, 2000),
	"bai_nam": Vector2(3200, 2000),
	"cua_lach": Vector2(2600, 2800), # BayArea, 72x46 cells: its own row, beside Long Hải
	"hang_ong": Vector2(5200, 2000),
	"thac": Vector2(6400, 2000),
	"long_hai": Vector2(1600, 2800), # the bus town (LongHaiArea), not a LAYOUT_ZONES entry: no edge exit
}
## Outdoor zones built from their layout pictures (LayoutZone, assets/maps/<id>_kind.png).
const LAYOUT_ZONES: Array[String] = ["bai_da", "bai_nam", "cua_lach", "hang_ong", "thac"]
## Zones behind a story moment: zone -> [Progress stat that must be above zero, why not yet].
const ZONE_NEEDS := {"hang_ong": ["blueprint_found", "Vách đá dựng đứng, sóng vỗ vào khe tối. Chưa có lối nào vào được."]}
## Zones the village opens later (story: Bãi Nam and the river mouth from Hạ 1 of year 1):
## zone -> first absolute day the way there is clear.
const ZONE_OPENS := {"bai_nam": 29, "cua_lach": 29}
const ZONE_NAMES := {
	"farm": "Nông trại", "house": "Nhà", "greenhouse": "Nhà kính", "coop": "Chuồng gà",
	"cave": "Hang đá", "mine": "Mỏ Vĩnh Hy", "forest": "Rừng Thông", "town": "Làng Vĩnh Hy", "ferry": "Bến Ghe", "islet": "Cồn Giữa Sông", "sea_isle": "Hòn Nghê",
	"shop_general": "Tạp hóa Cô Mai", "shop_blacksmith": "Lò rèn Ông Lực", "shop_carpenter": "Xưởng mộc nhà Đạt",
	"shop_ranch": "Trại gà Bà Thào", "shop_diner": "Quán Tùng", "barn": "Chuồng lớn",
	"cellar": "Hầm nhà", "mountain": "Lăng Ông", "bai_da": "Bãi Đá Phía Bắc", "bat_cave": "Hang dơi",
	"bai_nam": "Bãi Nam", "cua_lach": "Vịnh Vĩnh Hy", "hang_ong": "Hang Ông", "thac": "Thác Mây", "long_hai": "Thị trấn Long Hải",
	"apartment": "Căn hộ ở Hà Nội",
}


static func resource(kind: String) -> Dictionary:
	return RESOURCES.get(kind, {})


## Whether zone `id` can be entered on absolute day `day` (ZONE_OPENS).
static func zone_open(id: String, day: int) -> bool:
	return day >= ZONE_OPENS.get(id, 0)


static func zone_name(id: String) -> String:
	return ZONE_NAMES.get(id, id)


## Rolls the drops of a broken resource: Array of [item, count].
## level: the mine floor (gem veins hold a gem of its region; ore veins give more ore deeper).
static func roll_drops(kind: String, rng: RandomNumberGenerator, level := 1) -> Array:
	var out := roll_drops_from(resource(kind).get("drops", []), rng)
	if kind.ends_with("_rock") and not kind.begins_with("big_"):
		var span: Array = MineDB.ore_drop(level)
		for d: Array in out:
			if d[0] in ORES:
				d[1] = rng.randi_range(span[0], span[1])
	if kind == "gem_rock":
		out.push_front([pick_gem(rng, level), 1])
	return out


static func pick_gem(rng: RandomNumberGenerator, level: int) -> String:
	return MineDB.pick_gem(rng, level)


static func roll_drops_from(drops: Array, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for d in drops:
		if rng.randf() <= d[3]:
			out.append([d[0], rng.randi_range(d[1], d[2])])
	return out


static func pick_cave_rock(rng: RandomNumberGenerator, level := 1) -> String:
	return MineDB.pick_rock(rng, level)


static func monster_count(level: int) -> int:
	return MineDB.monster_count(level)


static func pick_monster(rng: RandomNumberGenerator, level: int) -> String:
	return MineDB.pick_monster(rng, level)
