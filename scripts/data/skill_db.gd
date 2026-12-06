class_name SkillDB
extends RefCounted
## Skills, professions and achievements (data only; Progress holds the player's state).
## Each skill levels 0..10 from XP; every level makes its tools cost 3% less energy.
## At level 5 and level 10 the player picks one of two professions.

const MAX_LEVEL := 10
## Total XP needed for levels 1..10.
const XP_TABLE: Array[int] = [100, 380, 770, 1300, 2150, 3300, 4800, 6900, 10000, 15000]
const ENERGY_PER_LEVEL := 0.03

const SKILLS := {
	"farming": {"name": "Trồng trọt", "icon": "hoe", "tools": ["hoe", "watering_can", "scythe"]},
	"fishing": {"name": "Câu cá", "icon": "fishing_rod", "tools": ["fishing_rod"]},
	"foraging": {"name": "Lâm nghiệp", "icon": "axe", "tools": ["axe"]},
	"mining": {"name": "Khai khoáng", "icon": "pickaxe", "tools": ["pickaxe"]},
}
const SKILL_ORDER: Array[String] = ["farming", "fishing", "foraging", "mining"]

## skill -> {5: [a, b], 10: [a, b]} of profession ids.
const PROFESSION_TIERS := {
	"farming": {5: ["gardener", "poultry"], 10: ["trader", "green_thumb"]},
	"fishing": {5: ["angler", "patient"], 10: ["rare_hunter", "fishmonger"]},
	"foraging": {5: ["woodcutter", "gatherer"], 10: ["lumberjack", "botanist"]},
	"mining": {5: ["miner", "stonecutter"], 10: ["smelter", "strongarm"]},
}
## Effects are read by Progress (sell_bonus, drop_bonus, energy_cost, ...).
const PROFESSIONS := {
	"gardener": {"name": "Nhà vườn", "info": "Nông sản bán được giá hơn 10%."},
	"poultry": {"name": "Chủ trại gà", "info": "Trứng bán được giá hơn 20%."},
	"trader": {"name": "Thương lái", "info": "Nông sản bán được giá hơn thêm 15%."},
	"green_thumb": {"name": "Bàn tay xanh", "info": "Thu hoạch có 20% cơ hội được gấp đôi."},
	"angler": {"name": "Ngư dân", "info": "Cá bán được giá hơn 25%."},
	"patient": {"name": "Kiên nhẫn", "info": "Quăng câu chỉ tốn một nửa thể lực."},
	"rare_hunter": {"name": "Săn cá hiếm", "info": "Dễ câu được cá hiếm hơn."},
	"fishmonger": {"name": "Lái cá", "info": "Cá bán được giá hơn thêm 25%."},
	"woodcutter": {"name": "Tiều phu", "info": "Chặt cây được thêm 25% gỗ."},
	"gatherer": {"name": "Người hái lượm", "info": "Đồ hái lượm có 20% cơ hội được gấp đôi."},
	"lumberjack": {"name": "Thợ rừng", "info": "Rìu chỉ tốn một nửa thể lực."},
	"botanist": {"name": "Nhà thực vật", "info": "Đồ hái lượm bán được giá hơn 50%."},
	"miner": {"name": "Thợ mỏ", "info": "Mỗi mạch quặng cho thêm 1 quặng."},
	"stonecutter": {"name": "Thợ đá", "info": "Đập đá được thêm 50% đá."},
	"smelter": {"name": "Thợ luyện", "info": "Quặng và than bán được giá hơn 50%."},
	"strongarm": {"name": "Sức trâu", "info": "Cuốc chim chỉ tốn một nửa thể lực."},
}

## XP for breaking each resource, by kind (skill comes from its tool).
const RESOURCE_XP := {
	"tree": 12, "small_tree": 6, "stump": 4, "twig": 1, "large_stump": 25,
	"rock": 3, "boulder": 15, "cave_rock": 3, "copper_rock": 7, "coal_rock": 7, "quartz_rock": 10, "amethyst_rock": 15,
}

## stat: counter in Progress.stats; goal: value to reach. "skill_max" counts skills at
## level 10; "hens" and "year" read the game state; "met" / "best_hearts" read friendship.
const ACHIEVEMENTS := [
	{"id": "first_harvest", "name": "Mùa đầu tiên", "info": "Thu hoạch nông sản đầu tiên.", "stat": "harvested", "goal": 1},
	{"id": "harvest_100", "name": "Tay làm hàm nhai", "info": "Thu hoạch 100 nông sản.", "stat": "harvested", "goal": 100},
	{"id": "all_crops", "name": "Trăm hoa đua nở", "info": "Trồng đủ 8 loại cây.", "stat": "crop_kinds", "goal": 8},
	{"id": "first_fish", "name": "Mồi đầu", "info": "Câu được con cá đầu tiên.", "stat": "fish", "goal": 1},
	{"id": "fish_50", "name": "Lão ngư", "info": "Câu được 50 con cá.", "stat": "fish", "goal": 50},
	{"id": "golden_fish", "name": "Vảy vàng", "info": "Câu được cá tầm vàng.", "stat": "golden_fish", "goal": 1},
	{"id": "trees_25", "name": "Tiếng rìu vang", "info": "Chặt hạ 25 cây.", "stat": "trees", "goal": 25},
	{"id": "rocks_50", "name": "Đá mòn tay", "info": "Đập vỡ 50 hòn đá.", "stat": "rocks", "goal": 50},
	{"id": "forage_30", "name": "Lộc rừng", "info": "Nhặt 30 món đồ hái lượm.", "stat": "forage", "goal": 30},
	{"id": "earn_1k", "name": "Đồng vốn đầu tiên", "info": "Kiếm 1.000G từ thùng bán.", "stat": "earned", "goal": 1000},
	{"id": "earn_10k", "name": "Có của ăn của để", "info": "Kiếm 10.000G từ thùng bán.", "stat": "earned", "goal": 10000},
	{"id": "earn_100k", "name": "Phú nông", "info": "Kiếm 100.000G từ thùng bán.", "stat": "earned", "goal": 100000},
	{"id": "full_coop", "name": "Gà đầy chuồng", "info": "Nuôi đủ 4 con gà.", "stat": "hens", "goal": 4},
	{"id": "skill_max", "name": "Bậc thầy", "info": "Đưa một kỹ năng lên cấp 10.", "stat": "skill_max", "goal": 1},
	{"id": "one_year", "name": "Bốn mùa trôi qua", "info": "Sống trọn một năm ở nông trại.", "stat": "year", "goal": 2},
	{"id": "met_all", "name": "Người quen", "info": "Trò chuyện với cả 8 dân làng.", "stat": "met", "goal": 8},
	{"id": "best_friend", "name": "Tri kỷ", "info": "Đạt 5 tim với một dân làng.", "stat": "best_hearts", "goal": 5},
	{"id": "festival", "name": "Vui hội", "info": "Dự một lễ hội của làng.", "stat": "festivals", "goal": 1},
	{"id": "mine_10", "name": "Xuống lòng đất", "info": "Xuống tới tầng 10 của mỏ.", "stat": "mine_depth", "goal": 10},
	{"id": "mine_20", "name": "Đáy mỏ", "info": "Xuống tới tầng 20 của mỏ.", "stat": "mine_depth", "goal": 20},
	{"id": "boss", "name": "Thạch Sanh", "info": "Hạ Chằn Tinh dưới đáy mỏ.", "stat": "boss", "goal": 1},
	{"id": "monsters_25", "name": "Người gác mỏ", "info": "Hạ 25 con vật trong mỏ.", "stat": "monsters", "goal": 25},
]


## Level reached with `xp` total XP.
static func level_for(xp: int) -> int:
	var level := 0
	for need in XP_TABLE:
		if xp >= need:
			level += 1
	return level


static func skill_of_tool(tool: String) -> String:
	for id: String in SKILLS:
		if tool in SKILLS[id].tools:
			return id
	return ""
