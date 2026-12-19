class_name MineDB
extends RefCounted
## Every number of the 100-floor mine: the four regions (rocks, ores, gems, creatures,
## look), the difficulty curves by depth, the creatures and the four bosses, and the rest
## floor chests. Static data and pure functions only, so tests can read them without a scene.
## Floor 1 is the cave room (CaveInterior, the lobby with the lift); floors 2-100 are cave
## maps grown by MineGenerator inside the MineFloor zone.

const FLOORS := 120
const LIFT_STEP := 5 # the lift stops at every 5th floor reached
const BOSS_FLOORS := [25, 50, 75, 100]
## The dark galleries from this floor (story 1.3): only with the miner's lamp of the forge
## (item den_dat_2, sold once the fish market stands).
const DARK_FROM := 41
const LAMP := "den_dat_2"
## Below floor 80 the galleries are flooded until the hand pump (story MQ21, Progress stat "pump").
const FLOODED_FROM := 81

## Difficulty within a region grows with k = floor - region first floor.
const HP_GROWTH := 0.045 # creature health: base x (1 + HP_GROWTH x k)
const DAMAGE_GROWTH := 0.03 # creature damage: base x (1 + DAMAGE_GROWTH x k)
const ORE_SHARE_TOP := 0.15 # share of ore and gem veins among a floor's rocks on floor 1 ...
const ORE_SHARE_BOTTOM := 0.45 # ... and on floor ORE_SHARE_FLOOR and below (linear between)
const ORE_SHARE_FLOOR := 100
const LUCK_ORE_BONUS := 0.08 # the luck buff (food) adds this to the ore share
const ROCK_SHARE := 0.18 # rocks on a normal floor: this share of its free floor cells ...
const ROCK_SHARE_REST := 0.08 # ... on a rest floor ...
const ROCK_SHARE_BOSS := 0.05 # ... and in a boss den
const ROCK_MAX := 70
const ROCK_MIN := 6
const MONSTER_MAX := 14
const BIG_VEIN_CHANCE := 0.3 # from the second region, one 2x1 big vein on a floor this often

## Regions, top to bottom. row: row of mine_tiles.png (floor, walls, decals). tint: the
## colour cast over the floor (deeper floors of the region lean darker). rock_hp: rock
## health multiplier. ores: [rock kind, weight, first floor] picked when a rock is an ore
## vein (ore_share). gems: [gem, weight, first floor] in a gem vein. ore_drop: ore per vein.
## feature: what marks the region's floors (MineGenerator).
const REGIONS := [
	# Đá Ong (Làng Vĩnh Hy map plan 3.6): red-orange laterite in warm yellow light.
	{"id": "earth", "first": 1, "last": 25, "name": "Đá Ong", "row": 0, "tint": Color(1.0, 0.92, 0.8),
		"deep_tint": Color(0.86, 0.66, 0.52), "rock_hp": 1.0, "boss": "chan_tinh", "feature": "",
		"ores": [["copper_rock", 40, 1], ["coal_rock", 25, 1], ["quartz_rock", 14, 4], ["amethyst_rock", 7, 8],
			["gem_rock", 6, 6]],
		"gems": [["hoang_ngoc", 10, 1]], "ore_drop": [1, 2]},
	{"id": "ice", "first": 26, "last": 50, "name": "Hang Băng", "row": 1, "tint": Color(0.82, 0.92, 1.0),
		"deep_tint": Color(0.6, 0.72, 0.95), "rock_hp": 1.5, "boss": "thuong_luong", "feature": "ice",
		"ores": [["iron_rock", 36, 26], ["coal_rock", 18, 26], ["quartz_rock", 16, 26], ["copper_rock", 10, 26],
			["amethyst_rock", 8, 26], ["gem_rock", 10, 26]],
		"gems": [["ngoc_thach", 8, 26], ["lam_ngoc", 6, 30], ["hoang_ngoc", 4, 26]], "ore_drop": [1, 3]},
	{"id": "fire", "first": 51, "last": 75, "name": "Hang Lửa", "row": 2, "tint": Color(1.0, 0.86, 0.78),
		"deep_tint": Color(0.92, 0.62, 0.52), "rock_hp": 2.0, "boss": "hoa_xa", "feature": "lava",
		"ores": [["gold_rock", 30, 51], ["iron_rock", 24, 51], ["coal_rock", 20, 51], ["gem_rock", 13, 51],
			["amethyst_rock", 8, 51]],
		"gems": [["luc_bao", 7, 51], ["hong_ngoc", 5, 56], ["lam_ngoc", 3, 51], ["ngoc_thach", 3, 51]],
		"ore_drop": [2, 3]},
	{"id": "ancient", "first": 76, "last": 100, "name": "Hang Cổ", "row": 3, "tint": Color(0.9, 0.84, 1.0),
		"deep_tint": Color(0.66, 0.6, 0.86), "rock_hp": 3.0, "boss": "ho_tinh", "feature": "pillar",
		"ores": [["tinh_kim_rock", 26, 76], ["gold_rock", 26, 76], ["iron_rock", 10, 76], ["coal_rock", 10, 76],
			["gem_rock", 20, 76]],
		"gems": [["kim_cuong", 4, 76], ["hong_ngoc", 5, 76], ["luc_bao", 5, 76], ["lam_ngoc", 4, 76],
			["ngoc_thach", 4, 76], ["hoang_ngoc", 3, 76]], "ore_drop": [2, 4]},
	# Lò Ngập: the old galleries the pump drained (story MQ21-MQ32), the ancient caves' stone
	# washed blue-grey; their creatures come up from the Hang Cổ ("creatures_of").
	{"id": "flooded", "first": 101, "last": 120, "name": "Lò Ngập", "row": 3, "tint": Color(0.78, 0.9, 1.0),
		"deep_tint": Color(0.5, 0.64, 0.82), "rock_hp": 3.5, "boss": "", "feature": "ice", "creatures_of": 3,
		"ores": [["tinh_kim_rock", 30, 101], ["gold_rock", 24, 101], ["iron_rock", 12, 101], ["gem_rock", 24, 101]],
		"gems": [["kim_cuong", 6, 101], ["hong_ngoc", 5, 101], ["luc_bao", 5, 101], ["lam_ngoc", 5, 101]],
		"ore_drop": [3, 4]},
]
## The 2x1 big vein of each region from the second (4-8 ore): kind by region index.
const BIG_VEINS := ["", "big_iron_rock", "big_gold_rock", "big_tinh_kim_rock", "big_tinh_kim_rock"]

## Creatures. region: index in REGIONS; from: first floor; ai: walk (wander, chase),
## fly (crosses rocks, swoops), hop (leaps, rests), charge (winds up, dashes, stunned on a
## wall), shoot (keeps away, fires slow bolts; "spread": 3 at once); ghost: crosses walls
## too and flickers. hp / damage: at the region's first floor (monster_stats grows them).
## speed px/s. sprite: frame pair in monsters.png (8 x 4 grid of 16x16, two frames each).
## glow: halo in the dark. drops like WorldDB.RESOURCES.
## Bosses (boss = its floor) have their own sheet and attacks (MineBosses).
const MONSTERS := {
	"bo_hang": {"name": "Bọ hang", "region": 0, "from": 2, "ai": "walk", "hp": 4, "damage": 6, "speed": 18.0,
		"sprite": 0, "glow": Color(0.7, 1.0, 0.5), "drops": [["vo_bo", 1, 1, 1.0], ["copper_ore", 1, 2, 0.25]]},
	"doi": {"name": "Dơi", "region": 0, "from": 4, "ai": "fly", "hp": 4.5, "damage": 7, "speed": 34.0,
		"sprite": 1, "glow": Color(0.85, 0.6, 1.0), "drops": [["canh_doi", 1, 1, 1.0], ["coal", 1, 1, 0.3]]},
	"chuot_dat": {"name": "Chuột đất", "region": 0, "from": 8, "ai": "walk", "hp": 5, "damage": 6.5, "speed": 32.0,
		"sprite": 3, "glow": Color(1.0, 0.85, 0.6), "drops": [["copper_ore", 1, 2, 0.6], ["stone", 1, 3, 0.8]]},
	"nhen_hang": {"name": "Nhện hang", "region": 0, "from": 12, "ai": "charge", "hp": 9, "damage": 8, "speed": 16.0,
		"sprite": 4, "glow": Color(0.9, 0.7, 0.7), "drops": [["to_nhen", 1, 1, 1.0], ["coal", 1, 1, 0.35]]},
	"doi_bang": {"name": "Dơi băng", "region": 1, "from": 26, "ai": "fly", "hp": 13, "damage": 9, "speed": 38.0,
		"sprite": 5, "glow": Color(0.6, 0.85, 1.0), "drops": [["canh_doi", 1, 1, 1.0], ["iron_ore", 1, 1, 0.3]]},
	"slime_bang": {"name": "Slime băng", "region": 1, "from": 26, "ai": "hop", "hp": 15, "damage": 10, "speed": 20.0,
		"sprite": 6, "glow": Color(0.6, 1.0, 1.0), "drops": [["chat_nhon", 1, 2, 1.0], ["ngoc_thach", 1, 1, 0.05]]},
	"nguoi_tuyet": {"name": "Người tuyết đá", "region": 1, "from": 26, "ai": "walk", "hp": 21, "damage": 13, "speed": 11.0,
		"sprite": 7, "glow": Color(0.85, 0.95, 1.0), "drops": [["iron_ore", 1, 3, 0.7], ["quartz", 1, 1, 0.4]]},
	"ma_troi_lanh": {"name": "Ma trơi lạnh", "region": 1, "from": 26, "ai": "shoot", "hp": 16, "damage": 11, "speed": 22.0,
		"sprite": 8, "glow": Color(0.5, 0.8, 1.0), "drops": [["lan_tinh", 1, 1, 1.0], ["lam_ngoc", 1, 1, 0.05]]},
	"bo_lua": {"name": "Bọ lửa", "region": 2, "from": 51, "ai": "hop", "hp": 30, "damage": 15, "speed": 22.0,
		"sprite": 9, "glow": Color(1.0, 0.6, 0.3), "drops": [["coal", 1, 2, 1.0], ["gold_ore", 1, 1, 0.3]]},
	"doi_lua": {"name": "Dơi lửa", "region": 2, "from": 51, "ai": "fly", "hp": 31, "damage": 16, "speed": 42.0,
		"sprite": 10, "glow": Color(1.0, 0.5, 0.3), "drops": [["canh_doi", 1, 1, 1.0], ["gold_ore", 1, 1, 0.3]]},
	"ran_nham": {"name": "Rắn nham", "region": 2, "from": 51, "ai": "charge", "hp": 42, "damage": 20, "speed": 18.0,
		"sprite": 11, "glow": Color(1.0, 0.45, 0.25), "drops": [["vay_ran", 1, 1, 1.0], ["hong_ngoc", 1, 1, 0.05]]},
	"ma_troi": {"name": "Ma trơi", "region": 2, "from": 51, "ai": "shoot", "hp": 36, "damage": 18, "speed": 26.0,
		"sprite": 2, "glow": Color(0.5, 1.0, 0.9), "drops": [["lan_tinh", 1, 1, 1.0], ["luc_bao", 1, 1, 0.05]]},
	"linh_da": {"name": "Lính đá", "region": 3, "from": 76, "ai": "walk", "hp": 72, "damage": 26, "speed": 16.0,
		"sprite": 12, "glow": Color(0.85, 0.8, 1.0), "drops": [["tinh_kim_ore", 1, 1, 0.5], ["stone", 2, 4, 1.0]]},
	"bong_ma": {"name": "Bóng ma", "region": 3, "from": 76, "ai": "fly", "ghost": true, "hp": 66, "damage": 22,
		"speed": 30.0, "sprite": 13, "glow": Color(0.75, 0.7, 1.0), "drops": [["tinh_chat_ma", 1, 1, 1.0]]},
	"nhen_co": {"name": "Nhện cổ", "region": 3, "from": 76, "ai": "charge", "hp": 76, "damage": 28, "speed": 20.0,
		"sprite": 14, "glow": Color(0.95, 0.7, 0.85), "drops": [["to_nhen", 1, 2, 1.0], ["tinh_kim_ore", 1, 1, 0.4]]},
	"mat_da": {"name": "Mắt đá", "region": 3, "from": 76, "ai": "shoot", "spread": true, "hp": 70, "damage": 24,
		"speed": 14.0, "sprite": 15, "glow": Color(1.0, 0.9, 0.6), "drops": [["kim_cuong", 1, 1, 0.08], ["stone", 1, 3, 1.0]]},
	# Bosses: the guardian of each region's last floor (MineBosses). touch: contact damage.
	"chan_tinh": {"name": "Chằn Tinh", "boss": 25, "region": 0, "ai": "boss", "hp": 160, "damage": 22, "speed": 22.0,
		"sprite": 0, "glow": Color(1.0, 0.55, 0.35),
		"drops": [["gold_ore", 2, 4, 1.0], ["amethyst", 2, 3, 1.0], ["kim_cuong", 1, 1, 0.2]]},
	"thuong_luong": {"name": "Thuồng Luồng Băng", "boss": 50, "region": 1, "ai": "boss", "hp": 420, "damage": 28,
		"speed": 26.0, "sprite": 0, "glow": Color(0.55, 0.85, 1.0),
		"drops": [["iron_ore", 5, 8, 1.0], ["lam_ngoc", 1, 2, 1.0], ["ngoc_thach", 1, 2, 0.6]]},
	"hoa_xa": {"name": "Hỏa Xà", "boss": 75, "region": 2, "ai": "boss", "hp": 800, "damage": 36, "speed": 28.0,
		"sprite": 1, "glow": Color(1.0, 0.5, 0.25),
		"drops": [["gold_ore", 5, 8, 1.0], ["hong_ngoc", 1, 2, 1.0], ["luc_bao", 1, 2, 0.6]]},
	"ho_tinh": {"name": "Hồ Tinh Chín Đuôi", "boss": 100, "region": 3, "ai": "boss", "hp": 1400, "damage": 44,
		"speed": 30.0, "sprite": 2, "glow": Color(1.0, 0.75, 0.9),
		"drops": [["tinh_kim_ore", 5, 8, 1.0], ["kim_cuong", 1, 3, 1.0]]},
}
## What the first win over each boss gives (all at once, so it needs that many free slots;
## while the bag is too full, every later win offers it again). Tracked in Progress.bosses_beaten.
const BOSS_REWARDS := {
	25: ["nanh_chan_tinh", "cung_vang", "kiem_dong_den", "tim_da"],
	50: ["vay_thuong_luong", "giap_vay_bang", "kiem_bang_ngoc", "tim_da"],
	75: ["nanh_hoa_xa", "nhan_hoa_xa", "kiem_hoa_long", "tim_da"],
	100: ["ngoc_ho_ly", "kiem_thach_sanh", "tim_da"],
}
## Bác Tám's quests, one after another (Progress.stats "mine_quest" counts the ones handed in):
## beat the boss of `boss`; its first win drops `sword` (in BOSS_REWARDS). Back at the lobby he
## pays `gold` and gives the next one. ask: how he sets it, done: what he says when it is done.
const QUESTS := [
	{"boss": 25, "sword": "kiem_dong_den", "gold": 1000,
		"ask": "Dưới tầng 25 có con Chằn Tinh, gậy nó đập đất rung cả mỏ. Hạ được nó thì trong hang nó có thanh kiếm đồng đen, tốt hơn kiếm rỉ nhiều.",
		"done": "Hạ được Chằn Tinh thật rồi à? Giỏi lắm! Thanh kiếm đồng đen ấy cháu cứ giữ lấy."},
	{"boss": 50, "sword": "kiem_bang_ngoc", "gold": 2500,
		"ask": "Tầng 50, cuối Hang Băng, Thuồng Luồng Băng nằm dưới hồ đóng băng. Nó giữ thanh kiếm băng ngọc lạnh buốt, chém một nhát là quái run cả người.",
		"done": "Thuồng Luồng cũng gục dưới tay cháu! Bác đi mỏ cả đời chưa thấy ai được như thế."},
	{"boss": 75, "sword": "kiem_hoa_long", "gold": 5000,
		"ask": "Tầng 75 trong Hang Lửa có con Hỏa Xà. Người xưa bảo nó nuốt thanh kiếm hỏa long của một hiệp sĩ. Cẩn thận lửa của nó.",
		"done": "Kiếm hỏa long đây rồi! Lưỡi kiếm còn ấm. Cháu giữ cho kỹ."},
	{"boss": 100, "sword": "kiem_thach_sanh", "gold": 10000,
		"ask": "Tầng cuối cùng, tầng 100, là hang của Hồ Tinh Chín Đuôi. Thanh kiếm Thạch Sanh nằm trong hang nó. Chỉ người giỏi nhất mới mang được kiếm ra.",
		"done": "Cháu đã cầm kiếm Thạch Sanh! Từ nay mỏ này yên rồi. Bác già rồi, có cháu là bác yên lòng."},
]

## The wooden chest on a rest floor: the gift the first time it is opened (Progress.mine_chests);
## after that, and on rest floors without a gift, a handful of the region's ore and a gem once a day.
const CHEST_GIFTS := {
	5: ["nhan_dom_dom"], 10: ["dao_gam_dong", "tim_da"], 15: ["bua_go_lim"], 20: ["ao_vay_dong", "tim_da"],
	30: ["nhan_nam_cham", "tim_da"], 35: ["nhan_hoi_suc"], 40: ["dao_gam_bang", "tim_da"], 45: ["bua_da_bang"],
	55: ["nhan_chien_binh"], 60: ["tim_da"], 65: ["bua_nham_thach"], 70: ["dao_gam_hoa_ngoc", "tim_da"],
	80: ["giap_nham", "tim_da"], 90: ["tim_da"],
}
const SPRING_HEAL := 25 # the spring on a rest floor, once a day per floor


## Whether the player may go down to floor `floor_n` (the dark galleries need the lamp).
static func can_reach(floor_n: int) -> bool:
	return reach_block(floor_n) == ""


## Why floor `floor_n` cannot be reached yet ("" if it can): the dark galleries need the lamp,
## the flooded ones the pump.
static func reach_block(floor_n: int) -> String:
	if floor_n >= DARK_FROM and Progress.stats.get("bought_" + LAMP, 0) == 0:
		return "Lò phía dưới tối om, khí lạnh bốc lên. Cần Đèn đất cấp 2 trong túi: lò rèn Ông Lực bán, khi chợ cá đã họp (góp đồ cho \"Chợ cá sáng\" ở đình, mục Công trình chung)."
	if floor_n >= FLOODED_FROM and Progress.stats.get("pump", 0) == 0:
		return "Lò phía dưới ngập nước tới ngực. Phải có máy bơm mới xuống được (Đạt và Ông Lực đang tính)."
	return ""


static func region_index(floor_n: int) -> int:
	for i in REGIONS.size():
		if floor_n <= REGIONS[i].last:
			return i
	return REGIONS.size() - 1


static func region_of(floor_n: int) -> Dictionary:
	return REGIONS[region_index(floor_n)]


static func is_boss(floor_n: int) -> bool:
	return floor_n in BOSS_FLOORS


## Floors 5, 10, 15 ... but not the boss floors: few creatures and rocks, a chest and a spring.
static func is_rest(floor_n: int) -> bool:
	return floor_n % LIFT_STEP == 0 and not is_boss(floor_n)


## Every 5th floor has a lift (rest floors and boss floors alike).
static func has_lift(floor_n: int) -> bool:
	return floor_n % LIFT_STEP == 0


## The lift's stops once the deepest floor reached is `depth`: 5, 10 ... up to it.
## Biển Vàng choice C: the company's industrial lift reaches INDUSTRIAL_REACH floors past the
## deepest the player has walked to (never past a floor still dark or flooded for them).
const INDUSTRIAL_REACH := 20


## The deepest floor the lift goes to now.
static func lift_reach() -> int:
	var depth: int = Progress.stats.get("mine_depth", 1)
	if Progress.story.get("bien_vang", "") != "C":
		return depth
	var reach := mini(depth + INDUSTRIAL_REACH, FLOORS)
	while reach > depth and reach_block(reach) != "":
		reach -= 1
	return reach


static func lift_stops(depth: int) -> Array:
	return range(LIFT_STEP, mini(depth, FLOORS) + 1, LIFT_STEP)


## "Mỏ — tầng 35 · Hang Băng"
static func floor_title(floor_n: int) -> String:
	return "Mỏ — tầng %d · %s" % [floor_n, region_of(floor_n).name]


## Ordinary creatures on a floor (the boss comes on top on its floor).
static func monster_count(floor_n: int) -> int:
	if floor_n < 2 or is_boss(floor_n):
		return 0
	if is_rest(floor_n):
		return 1
	return mini(2 + floor_n / 6, MONSTER_MAX)


## The creatures that may roam floor `floor_n`: its region's, once their first floor is reached.
static func monster_kinds(floor_n: int) -> Array:
	var r: int = REGIONS[region_index(floor_n)].get("creatures_of", region_index(floor_n))
	return MONSTERS.keys().filter(func(k: String) -> bool:
		return not MONSTERS[k].has("boss") and MONSTERS[k].region == r and floor_n >= MONSTERS[k].from)


static func pick_monster(rng: RandomNumberGenerator, floor_n: int) -> String:
	var kinds := monster_kinds(floor_n)
	return kinds[rng.randi() % kinds.size()] if not kinds.is_empty() else "bo_hang"


## A creature's health and contact damage on floor `floor_n`: its base, grown with the
## floors below its region's first. Bosses keep their own numbers.
static func monster_stats(kind: String, floor_n: int) -> Dictionary:
	var m: Dictionary = MONSTERS[kind]
	if m.has("boss"):
		return {"hp": int(m.hp), "damage": int(m.damage)}
	var k := maxi(floor_n - REGIONS[m.region].first, 0)
	return {"hp": maxi(roundi(m.hp * (1.0 + HP_GROWTH * k)), 1),
		"damage": maxi(roundi(m.damage * (1.0 + DAMAGE_GROWTH * k)), 1)}


static func boss_on(floor_n: int) -> String:
	return REGIONS[region_index(floor_n)].boss if is_boss(floor_n) else ""


## Share of a floor's rocks that are ore or gem veins: 15% on floor 1 up to 45% on floor 100.
static func ore_share(floor_n: int, luck := false) -> float:
	var t := clampf((floor_n - 1) / float(ORE_SHARE_FLOOR - 1), 0.0, 1.0)
	return lerpf(ORE_SHARE_TOP, ORE_SHARE_BOTTOM, t) + (LUCK_ORE_BONUS if luck else 0.0)


static func rock_hp_mult(floor_n: int) -> float:
	return region_of(floor_n).rock_hp


## How many rocks a floor with `free_cells` places for them gets.
static func rock_count(floor_n: int, free_cells: int) -> int:
	var share := ROCK_SHARE_BOSS if is_boss(floor_n) else (ROCK_SHARE_REST if is_rest(floor_n) else ROCK_SHARE)
	return clampi(roundi(free_cells * share), mini(ROCK_MIN, free_cells), ROCK_MAX)


## A rock for floor `floor_n`: plain cave rock, or (ore_share) one of the region's veins.
static func pick_rock(rng: RandomNumberGenerator, floor_n: int, luck := false) -> String:
	if rng.randf() >= ore_share(floor_n, luck):
		return "cave_rock"
	var table: Array = region_of(floor_n).ores.filter(func(o: Array) -> bool: return floor_n >= o[2])
	return _weighted(rng, table)


## The gem in a gem vein on floor `floor_n`.
static func pick_gem(rng: RandomNumberGenerator, floor_n: int) -> String:
	var table: Array = region_of(floor_n).gems.filter(func(g: Array) -> bool: return floor_n >= g[2])
	return _weighted(rng, table)


## [min, max] ore from one vein on floor `floor_n`.
static func ore_drop(floor_n: int) -> Array:
	return region_of(floor_n).ore_drop


static func big_vein(floor_n: int) -> String:
	return BIG_VEINS[region_index(floor_n)]


static func _weighted(rng: RandomNumberGenerator, table: Array) -> String:
	var total := 0
	for e: Array in table:
		total += e[1]
	var roll := rng.randi_range(1, maxi(total, 1))
	for e: Array in table:
		roll -= e[1]
		if roll <= 0:
			return e[0]
	return table[0][0]
