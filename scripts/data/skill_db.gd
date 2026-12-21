class_name SkillDB
extends RefCounted
## Skills, professions and achievements (data only; Progress holds the player's state).
## Each skill levels 0..10 from XP; every level makes its tools cost 3% less energy.
## At level 5 and level 10 the player picks one of two professions.

const MAX_LEVEL := 10
## Total XP needed for levels 1..10.
const XP_TABLE: Array[int] = [100, 380, 770, 1300, 2150, 3300, 4800, 6900, 10000, 15000]
const ENERGY_PER_LEVEL := 0.03
## Changing a skill's professions (like Stardew's Statue of Uncertainty): at the đình's altar,
## once the Nhà truyền thống holds RESPEC_ARTIFACTS artifacts, for RESPEC_PRICE gold, one
## skill a day; both of its professions go and are picked again after the night's sleep.
const RESPEC_PRICE := 10000
const RESPEC_ARTIFACTS := 20

const SKILLS := {
	"farming": {"name": "Trồng trọt", "icon": "hoe", "tools": ["hoe", "watering_can", "scythe"]},
	"fishing": {"name": "Câu cá", "icon": "fishing_rod", "tools": ["fishing_rod", "rod_training", "rod_fiberglass", "rod_tinh_kim"]},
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
	"botanist": {"name": "Nhà thực vật", "info": "Đồ hái lượm nhặt được luôn đạt chất lượng vàng."},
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

## stat: counter in Progress.stats; goal: value to reach. "level_<skill>" is that skill's
## level; "skill_max" counts skills at level 10; "hens" and "year" read the game state; "met" / "best_hearts" read friendship.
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
	{"id": "met_all", "name": "Người quen", "info": "Trò chuyện với cả 8 người Làng Vĩnh Hy.", "stat": "met", "goal": 8},
	{"id": "best_friend", "name": "Tri kỷ", "info": "Đạt 5 tim với một dân làng.", "stat": "best_hearts", "goal": 5},
	{"id": "festival", "name": "Vui hội", "info": "Dự một lễ hội của làng.", "stat": "festivals", "goal": 1},
	{"id": "mine_10", "name": "Xuống lòng đất", "info": "Xuống tới tầng 10 của mỏ.", "stat": "mine_depth", "goal": 10},
	{"id": "mine_20", "name": "Sâu hai mươi tầng", "info": "Xuống tới tầng 20 của mỏ.", "stat": "mine_depth", "goal": 20},
	{"id": "mine_50", "name": "Lòng Hang Băng", "info": "Xuống tới tầng 50 của mỏ.", "stat": "mine_depth", "goal": 50},
	{"id": "mine_100", "name": "Trăm tầng", "info": "Xuống tới tầng 100 của mỏ.", "stat": "mine_depth", "goal": 100},
	{"id": "boss", "name": "Thạch Sanh", "info": "Hạ Chằn Tinh ở tầng 25 của mỏ.", "stat": "kills_chan_tinh", "goal": 1},
	{"id": "boss_100", "name": "Đáy mỏ", "info": "Hạ Hồ Tinh Chín Đuôi ở tầng 100.", "stat": "kills_ho_tinh", "goal": 1},
	{"id": "monsters_25", "name": "Người gác mỏ", "info": "Hạ 25 con vật trong mỏ.", "stat": "monsters", "goal": 25},
	{"id": "farming_3", "name": "Nhà nông tập sự", "info": "Đạt cấp 3 Trồng trọt.", "stat": "level_farming", "goal": 3},
	{"id": "farming_5", "name": "Nhà nông chăm chỉ", "info": "Đạt cấp 5 Trồng trọt.", "stat": "level_farming", "goal": 5},
	{"id": "farming_10", "name": "Lão nông tri điền", "info": "Đạt cấp 10 Trồng trọt.", "stat": "level_farming", "goal": 10},
	{"id": "fishing_3", "name": "Tay câu mới", "info": "Đạt cấp 3 Câu cá.", "stat": "level_fishing", "goal": 3},
	{"id": "fishing_5", "name": "Tay câu lành nghề", "info": "Đạt cấp 5 Câu cá.", "stat": "level_fishing", "goal": 5},
	{"id": "fishing_10", "name": "Ngư ông", "info": "Đạt cấp 10 Câu cá.", "stat": "level_fishing", "goal": 10},
	{"id": "foraging_3", "name": "Người đi rừng", "info": "Đạt cấp 3 Lâm nghiệp.", "stat": "level_foraging", "goal": 3},
	{"id": "foraging_5", "name": "Thợ rừng", "info": "Đạt cấp 5 Lâm nghiệp.", "stat": "level_foraging", "goal": 5},
	{"id": "foraging_10", "name": "Chúa sơn lâm", "info": "Đạt cấp 10 Lâm nghiệp.", "stat": "level_foraging", "goal": 10},
	{"id": "mining_3", "name": "Thợ đá", "info": "Đạt cấp 3 Khai khoáng.", "stat": "level_mining", "goal": 3},
	{"id": "mining_5", "name": "Thợ mỏ lão luyện", "info": "Đạt cấp 5 Khai khoáng.", "stat": "level_mining", "goal": 5},
	{"id": "mining_10", "name": "Vua hầm mỏ", "info": "Đạt cấp 10 Khai khoáng.", "stat": "level_mining", "goal": 10},
	{"id": "dinh_restored", "name": "Trùng tu đình làng", "info": "Hoàn thành cả năm gian của sổ công đức.", "stat": "dinh_restored", "goal": 1},
	{"id": "story_year1", "name": "Tròn năm đầu", "info": "Xong bốn chương đầu của câu chuyện.", "stat": "chapters_done", "goal": 4},
	{"id": "story_done", "name": "Tám mùa ở Làng Vĩnh Hy", "info": "Xong cả tám chương của câu chuyện.", "stat": "chapters_done", "goal": 8},
	{"id": "soulmates", "name": "Tri âm", "info": "Đạt 10 tim với 5 người.", "stat": "friends_10", "goal": 5},
	{"id": "all_fish", "name": "Đủ mặt sông nước", "info": "Câu được đủ 63 loài cá (cả năm loài của rạn sâu).", "stat": "fish_kinds", "goal": 63},
	{"id": "two_years", "name": "Hai năm ở Làng Vĩnh Hy", "info": "Đón Tết năm thứ ba cùng cả Làng Vĩnh Hy.", "stat": "ending", "goal": 1},
	{"id": "finale", "name": "Bén rễ", "info": "Đi hết mạch chính: tất niên năm thứ ba ở Làng Vĩnh Hy.", "stat": "tat_nien_3", "goal": 1},
	{"id": "model_farm", "name": "Nông hộ tiêu biểu", "info": "Được bằng khen bốn bông lúa.", "stat": "award", "goal": 4},
	{"id": "newcomers", "name": "Người mới, bạn mới", "info": "Đạt 6 tim với cả ba người mới tới làng.", "stat": "newcomer_friends", "goal": 3},
	{"id": "mountain_offerings", "name": "Lộc Lăng Ông", "info": "Dâng lễ ở Lăng Ông 10 lần.", "stat": "offerings", "goal": 10},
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
