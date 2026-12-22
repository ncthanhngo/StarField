class_name ItemDB
extends RefCounted
## Static game data: items, crops and fish. Icons come from items.png (16x16, 8 per row).
## World resources (trees, rocks) and layout live in world_db.gd.

const ICON_SHEET: Texture2D = preload("res://assets/sprites/items.png")

const TYPE_TOOL := "tool"
const TYPE_SEED := "seed"
const TYPE_CROP := "crop"
const TYPE_FISH := "fish"
const TYPE_MATERIAL := "material"
const TYPE_FOOD := "food" # eaten from the hotbar: restores `energy`
const TYPE_FORAGE := "forage" # picked up off the ground; edible ones also have `energy`
const TYPE_SAPLING := "sapling" # planted on the farm as a fruit tree (OrchardDB)
const TYPE_FERTILIZER := "fertilizer" # put on a growing crop: it grows ColonyDB.growth_days at once
## Keepsakes of the family story (MemoryDB): shown to someone who knows them, never sold or given.
const TYPE_KEEPSAKE := "keepsake"
const TYPE_ARTIFACT := "artifact" # old things for the Nhà truyền thống (HeritageDB); "info" is its story

const MAX_STACK := 99
## Tool tiers (GameState.tool_power) by name: 1 plain .. 5 tinh kim.
const TIER_NAMES := ["", "thường", "đồng", "sắt", "vàng", "tinh kim"]
## Tier colours (copper, iron, gold, tinh kim) for the mark on an upgraded tool's slot.
const TIER_COLORS := [Color("d9823b"), Color("c8d0d8"), Color("ffd447"), Color("7fe6ff")]
## Tools the smith upgrades in place: their name and tooltip follow GameState.tool_power.
const TIERED_TOOLS := ["hoe", "watering_can", "axe", "pickaxe"]
## Weapon kinds (an item's "weapon"): cooldown between swings (s), crit chance (double
## damage), knockback (px) and the cells it reaches (FarmTools.weapon_cells).
const WEAPON_KINDS := {
	"sword": {"name": "Kiếm", "cooldown": 0.4, "crit": 0.05, "knockback": 10.0},
	"dagger": {"name": "Dao găm", "cooldown": 0.25, "crit": 0.15, "knockback": 6.0},
	"hammer": {"name": "Búa", "cooldown": 0.7, "crit": 0.03, "knockback": 24.0},
	"bow": {"name": "Cung", "cooldown": 0.5, "crit": 0.0, "knockback": 4.0},
}
## Buffs from food (GameState.buffs): name and icon (items.png).
const BUFFS := {
	"attack": {"name": "Tấn công", "icon": 194, "unit": "%"},
	"defense": {"name": "Phòng thủ", "icon": 195, "unit": ""},
	"speed": {"name": "Tốc độ", "icon": 196, "unit": ""},
	"mining": {"name": "Sức cuốc", "icon": 197, "unit": ""},
	"luck": {"name": "May mắn", "icon": 198, "unit": ""},
}

## Quality of fish, crops and forage (the "q" of a bag slot): 0 normal, 1 silver, 2 gold.
const QUALITY_MULT := [1.0, 1.25, 1.5, 2.0]
const QUALITY_NAMES := ["", "Bạc", "Vàng", "Hảo hạng"] # hảo hạng only from the cellar's casks
const QUALITY_COLORS := [Color.WHITE, Color("c8d0d8"), Color("f2c230"), Color("e0503c")]
## Fish quality score (size share + perfect bonus + per level) needed for silver / gold.
const FISH_SILVER := 0.65
const FISH_GOLD := 0.9
const PERFECT_BONUS := 0.15
const FISH_LEVEL_BONUS := 0.01

## Fishing rods (sold at Ông Năm's stall, FishShop): `bar` scales the catch bar of the reeling
## game (smaller = harder), only fish up to `max_difficulty` take the bait, `level` is the
## Fishing level the stall waits for before selling it, `info` its line in the shop.
const RODS := {
	"rod_training": {"bar": 1.0, "max_difficulty": 0.45, "level": 0, "info": "Kéo cá vừa sức · chỉ câu được cá nhỏ"},
	"fishing_rod": {"bar": 0.7, "max_difficulty": 1.0, "level": 0, "info": "Kéo cá rất khó · cá gì cũng cắn"},
	"rod_fiberglass": {"bar": 1.15, "max_difficulty": 1.0, "level": 2, "info": "Kéo cá dễ · cá gì cũng cắn"},
	"rod_tinh_kim": {"bar": 1.3, "max_difficulty": 1.0, "level": 6, "info": "Kéo cá rất dễ · cá gì cũng cắn"},
}

const ITEMS := {
	"hoe": {"name": "Cuốc", "type": TYPE_TOOL, "icon": 0},
	"watering_can": {"name": "Bình tưới", "type": TYPE_TOOL, "icon": 1},
	# Ông Năm's old bamboo rod (FishShop): hard to reel with, any fish bites.
	"fishing_rod": {"name": "Cần trúc", "type": TYPE_TOOL, "icon": 2, "price": 500},
	"rod_training": {"name": "Cần tập sự", "type": TYPE_TOOL, "icon": 298, "price": 25},
	"rod_fiberglass": {"name": "Cần sợi thủy tinh", "type": TYPE_TOOL, "icon": 299, "price": 1800},
	"rod_tinh_kim": {"name": "Cần tinh kim", "type": TYPE_TOOL, "icon": 300, "price": 7500},
	"axe": {"name": "Rìu", "type": TYPE_TOOL, "icon": 7},
	"pickaxe": {"name": "Cuốc chim", "type": TYPE_TOOL, "icon": 17},
	"scythe": {"name": "Liềm", "type": TYPE_TOOL, "icon": 18},
	# The sword, given at the mine on the first visit; the smith upgrades it (SWORD_TIERS).
	"kiem": {"name": "Kiếm rỉ", "type": TYPE_TOOL, "icon": 74, "weapon": "sword"},
	# Thạch Sanh's golden bow, from the first win over the Chằn Tinh: hits the first creature
	# up to `range` cells ahead, weaker than any sword.
	"cung_vang": {"name": "Cung vàng", "type": TYPE_TOOL, "icon": 79, "weapon": "bow", "damage": 2, "range": 5},
	# Weapons found in the mine (MineDB.CHEST_GIFTS, bosses) or bought at the smith's.
	"dao_gam_dong": {"name": "Dao găm đồng", "type": TYPE_TOOL, "icon": 169, "weapon": "dagger", "damage": 4, "price": 1200},
	"dao_gam_bang": {"name": "Dao găm băng", "type": TYPE_TOOL, "icon": 170, "weapon": "dagger", "damage": 11},
	"dao_gam_hoa_ngoc": {"name": "Dao găm hỏa ngọc", "type": TYPE_TOOL, "icon": 171, "weapon": "dagger", "damage": 20},
	"bua_go_lim": {"name": "Búa gỗ lim", "type": TYPE_TOOL, "icon": 172, "weapon": "hammer", "damage": 9, "price": 1500},
	"bua_da_bang": {"name": "Búa đá băng", "type": TYPE_TOOL, "icon": 173, "weapon": "hammer", "damage": 20},
	"bua_nham_thach": {"name": "Búa nham thạch", "type": TYPE_TOOL, "icon": 174, "weapon": "hammer", "damage": 34},
	"kiem_thach_sanh": {"name": "Kiếm Thạch Sanh", "type": TYPE_TOOL, "icon": 168, "weapon": "sword", "damage": 45},
	# Swords from Bác Tám's boss quests (MineDB.BOSS_REWARDS) and from the smith in Xóm Trăng Non
	# (ShopDB.GATED): each a step above the forged sword of its stage (SWORD_TIERS).
	"kiem_dong_den": {"name": "Kiếm đồng đen", "type": TYPE_TOOL, "icon": 199, "weapon": "sword", "damage": 10},
	"kiem_bang_ngoc": {"name": "Kiếm băng ngọc", "type": TYPE_TOOL, "icon": 200, "weapon": "sword", "damage": 18},
	"kiem_hoa_long": {"name": "Kiếm hỏa long", "type": TYPE_TOOL, "icon": 201, "weapon": "sword", "damage": 30},
	"kiem_thep": {"name": "Kiếm thép", "type": TYPE_TOOL, "icon": 202, "weapon": "sword", "damage": 7, "price": 2500},
	"kiem_lam": {"name": "Kiếm lam", "type": TYPE_TOOL, "icon": 203, "weapon": "sword", "damage": 15, "price": 8000},
	"kiem_hac_thiet": {"name": "Kiếm hắc thiết", "type": TYPE_TOOL, "icon": 204, "weapon": "sword", "damage": 26,
		"price": 18000},
	# Armour (one worn) and rings (two worn): GameState.equipment, the Trang bị page.
	"ao_da": {"name": "Áo da", "type": TYPE_TOOL, "icon": 175, "equip": "armor", "defense": 2, "price": 1000},
	"ao_vay_dong": {"name": "Áo vảy đồng", "type": TYPE_TOOL, "icon": 176, "equip": "armor", "defense": 4},
	"giap_vay_bang": {"name": "Giáp vảy băng", "type": TYPE_TOOL, "icon": 177, "equip": "armor", "defense": 7},
	"giap_nham": {"name": "Giáp nham", "type": TYPE_TOOL, "icon": 178, "equip": "armor", "defense": 10},
	"giap_tinh_kim": {"name": "Giáp tinh kim", "type": TYPE_TOOL, "icon": 179, "equip": "armor", "defense": 14},
	"nhan_dom_dom": {"name": "Nhẫn đom đóm", "type": TYPE_TOOL, "icon": 180, "equip": "ring",
		"info": "Một quầng sáng quanh người trong hang tối."},
	"nhan_nam_cham": {"name": "Nhẫn nam châm", "type": TYPE_TOOL, "icon": 181, "equip": "ring",
		"info": "Tự nhặt đồ hái lượm trong 2 ô quanh người khi đi qua."},
	"nhan_hoi_suc": {"name": "Nhẫn hồi sức", "type": TYPE_TOOL, "icon": 182, "equip": "ring",
		"info": "Hồi 1 máu mỗi 3 giây khi không bị đánh."},
	"nhan_chien_binh": {"name": "Nhẫn chiến binh", "type": TYPE_TOOL, "icon": 183, "equip": "ring",
		"info": "+10% sát thương."},
	"nhan_hoa_xa": {"name": "Nhẫn hỏa xà", "type": TYPE_TOOL, "icon": 184, "equip": "ring",
		"info": "Đánh trúng thì hút 10% sát thương thành máu."},
	"nhan_luc_bao": {"name": "Nhẫn ngọc lục bảo", "type": TYPE_TOOL, "icon": 185, "equip": "ring",
		"info": "+1 tốc độ đi."},

	"turnip_seed": {"name": "Hạt củ cải", "type": TYPE_SEED, "icon": 3, "price": 15, "sell": 10, "crop": "turnip"},
	"potato_seed": {"name": "Hạt khoai tây", "type": TYPE_SEED, "icon": 4, "price": 20, "sell": 15, "crop": "potato"},
	"strawberry_seed": {"name": "Hạt dâu tây", "type": TYPE_SEED, "icon": 5, "price": 40, "sell": 30, "crop": "strawberry"},
	"tomato_seed": {"name": "Hạt cà chua", "type": TYPE_SEED, "icon": 6, "price": 25, "sell": 20, "crop": "tomato"},
	"corn_seed": {"name": "Hạt bắp", "type": TYPE_SEED, "icon": 30, "price": 50, "sell": 35, "crop": "corn"},
	"melon_seed": {"name": "Hạt dưa hấu", "type": TYPE_SEED, "icon": 31, "price": 50, "sell": 40, "crop": "melon"},
	"pumpkin_seed": {"name": "Hạt bí đỏ", "type": TYPE_SEED, "icon": 32, "price": 65, "sell": 50, "crop": "pumpkin"},
	"eggplant_seed": {"name": "Hạt cà tím", "type": TYPE_SEED, "icon": 33, "price": 25, "sell": 20, "crop": "eggplant"},
	"green_bean_seed": {"name": "Hạt đậu cô ve", "type": TYPE_SEED, "icon": 118, "price": 40, "sell": 30, "crop": "green_bean"},
	"bok_choy_seed": {"name": "Hạt cải bẹ", "type": TYPE_SEED, "icon": 119, "price": 20, "sell": 15, "crop": "bok_choy"},
	"garlic_seed": {"name": "Hạt tỏi", "type": TYPE_SEED, "icon": 120, "price": 25, "sell": 20, "crop": "garlic"},
	"cauliflower_seed": {"name": "Hạt súp lơ", "type": TYPE_SEED, "icon": 121, "price": 50, "sell": 40, "crop": "cauliflower"},
	"chili_seed": {"name": "Hạt ớt", "type": TYPE_SEED, "icon": 122, "price": 25, "sell": 20, "crop": "chili"},
	"cucumber_seed": {"name": "Hạt dưa leo", "type": TYPE_SEED, "icon": 123, "price": 30, "sell": 25, "crop": "cucumber"},
	"bitter_melon_seed": {"name": "Hạt khổ qua", "type": TYPE_SEED, "icon": 124, "price": 40, "sell": 30, "crop": "bitter_melon"},
	"peanut_seed": {"name": "Hạt đậu phộng", "type": TYPE_SEED, "icon": 125, "price": 30, "sell": 25, "crop": "peanut"},
	"sweet_potato_seed": {"name": "Hạt khoai lang", "type": TYPE_SEED, "icon": 126, "price": 40, "sell": 30, "crop": "sweet_potato"},
	"gourd_seed": {"name": "Hạt bầu", "type": TYPE_SEED, "icon": 127, "price": 45, "sell": 35, "crop": "gourd"},
	"sugarcane_seed": {"name": "Hạt mía", "type": TYPE_SEED, "icon": 128, "price": 50, "sell": 40, "crop": "sugarcane"},
	"napa_cabbage_seed": {"name": "Hạt cải thảo", "type": TYPE_SEED, "icon": 129, "price": 30, "sell": 25, "crop": "napa_cabbage"},

	"turnip": {"name": "Củ cải", "type": TYPE_CROP, "icon": 8, "sell": 25},
	"potato": {"name": "Khoai tây", "type": TYPE_CROP, "icon": 9, "sell": 45},
	"strawberry": {"name": "Dâu tây", "type": TYPE_CROP, "icon": 10, "sell": 30},
	"tomato": {"name": "Cà chua", "type": TYPE_CROP, "icon": 11, "sell": 25},
	"corn": {"name": "Bắp", "type": TYPE_CROP, "icon": 34, "sell": 30,
		"info": "Bán ở thùng gỗ, hoặc xay thành bột bắp ở cối xay nước Bến Ghe (phía Nam làng)."},
	"melon": {"name": "Dưa hấu", "type": TYPE_CROP, "icon": 35, "sell": 160},
	"pumpkin": {"name": "Bí đỏ", "type": TYPE_CROP, "icon": 36, "sell": 210},
	"eggplant": {"name": "Cà tím", "type": TYPE_CROP, "icon": 37, "sell": 40},
	"green_bean": {"name": "Đậu cô ve", "type": TYPE_CROP, "icon": 130, "sell": 25},
	"bok_choy": {"name": "Cải bẹ", "type": TYPE_CROP, "icon": 131, "sell": 40},
	"garlic": {"name": "Tỏi", "type": TYPE_CROP, "icon": 132, "sell": 40},
	"cauliflower": {"name": "Súp lơ", "type": TYPE_CROP, "icon": 133, "sell": 115},
	"chili": {"name": "Ớt", "type": TYPE_CROP, "icon": 134, "sell": 25},
	"cucumber": {"name": "Dưa leo", "type": TYPE_CROP, "icon": 135, "sell": 30},
	"bitter_melon": {"name": "Khổ qua", "type": TYPE_CROP, "icon": 136, "sell": 35},
	"peanut": {"name": "Đậu phộng", "type": TYPE_CROP, "icon": 137, "sell": 20},
	"sweet_potato": {"name": "Khoai lang", "type": TYPE_CROP, "icon": 138, "sell": 50},
	"gourd": {"name": "Bầu", "type": TYPE_CROP, "icon": 139, "sell": 45},
	"sugarcane": {"name": "Mía", "type": TYPE_CROP, "icon": 140, "sell": 130},
	"napa_cabbage": {"name": "Cải thảo", "type": TYPE_CROP, "icon": 141, "sell": 70},
	"bot_bap": {"name": "Bột bắp", "type": TYPE_MATERIAL, "icon": 80, "sell": 80, # from the water mill
		"info": "Xay từ bắp ở cối xay nước Bến Ghe. Làm bánh bắp: 2 bột bắp + 1 trứng."},
	"banh_bap": {"name": "Bánh bắp", "type": TYPE_FOOD, "icon": 85, "sell": 240, "energy": 120}, # 2 corn flour + 1 egg (CraftDB)

	"wild_leek": {"name": "Hành dại", "type": TYPE_FORAGE, "icon": 38, "sell": 60, "energy": 40},
	"wild_daisy": {"name": "Cúc dại", "type": TYPE_FORAGE, "icon": 39, "sell": 30},
	"wild_berry": {"name": "Mâm xôi", "type": TYPE_FORAGE, "icon": 40, "sell": 20, "energy": 25},
	"forest_mushroom": {"name": "Nấm rừng", "type": TYPE_FORAGE, "icon": 41, "sell": 40, "energy": 45},
	"chestnut": {"name": "Hạt dẻ", "type": TYPE_FORAGE, "icon": 42, "sell": 50, "energy": 30},
	"wild_yam": {"name": "Củ từ", "type": TYPE_FORAGE, "icon": 43, "sell": 60, "energy": 50},
	"rau_ma": {"name": "Rau má", "type": TYPE_FORAGE, "icon": 142, "sell": 40, "energy": 30},
	"mang_tre": {"name": "Măng tre", "type": TYPE_FORAGE, "icon": 143, "sell": 70, "energy": 35},
	"sim_rung": {"name": "Sim rừng", "type": TYPE_FORAGE, "icon": 144, "sell": 45, "energy": 25},
	"nam_meo": {"name": "Nấm mèo", "type": TYPE_FORAGE, "icon": 145, "sell": 55, "energy": 30},
	"qua_tram": {"name": "Quả trám", "type": TYPE_FORAGE, "icon": 146, "sell": 60, "energy": 20},
	"nam_linh_chi": {"name": "Nấm linh chi", "type": TYPE_FORAGE, "icon": 147, "sell": 250, "energy": 80},
	"hoa_mai": {"name": "Hoa mai", "type": TYPE_FORAGE, "icon": 148, "sell": 80},
	"moc_nhi": {"name": "Mộc nhĩ", "type": TYPE_FORAGE, "icon": 149, "sell": 65, "energy": 30},
	"rong_bien": {"name": "Rong biển", "type": TYPE_FORAGE, "icon": 150, "sell": 20, "energy": 15},
	"sao_bien": {"name": "Sao biển", "type": TYPE_FORAGE, "icon": 151, "sell": 90},

	"fish_perch": {"name": "Cá rô", "type": TYPE_FISH, "icon": 12, "sell": 20},
	"fish_carp": {"name": "Cá chép", "type": TYPE_FISH, "icon": 13, "sell": 25},
	"fish_catfish": {"name": "Cá trê", "type": TYPE_FISH, "icon": 14, "sell": 35},
	"fish_snakehead": {"name": "Cá lóc", "type": TYPE_FISH, "icon": 15, "sell": 50},
	"fish_golden": {"name": "Cá tầm vàng", "type": TYPE_FISH, "icon": 16, "sell": 100},
	"fish_diec": {"name": "Cá diếc", "type": TYPE_FISH, "icon": 56, "sell": 20},
	"fish_tram": {"name": "Cá trắm", "type": TYPE_FISH, "icon": 57, "sell": 45},
	"fish_bong": {"name": "Cá bống suối", "type": TYPE_FISH, "icon": 68, "sell": 25},
	"fish_anh_vu": {"name": "Cá anh vũ", "type": TYPE_FISH, "icon": 69, "sell": 130},
	"fish_bong_lau": {"name": "Cá bông lau", "type": TYPE_FISH, "icon": 70, "sell": 65},
	"fish_thu": {"name": "Cá thu", "type": TYPE_FISH, "icon": 81, "sell": 50},
	"fish_muc": {"name": "Mực", "type": TYPE_FISH, "icon": 82, "sell": 60},
	"fish_mu": {"name": "Cá mú", "type": TYPE_FISH, "icon": 83, "sell": 130},
	"fish_lang": {"name": "Cá lăng", "type": TYPE_FISH, "icon": 88, "sell": 75},
	"fish_basa": {"name": "Cá ba sa", "type": TYPE_FISH, "icon": 89, "sell": 45},
	"fish_linh": {"name": "Cá linh", "type": TYPE_FISH, "icon": 90, "sell": 15},
	"fish_he": {"name": "Cá he", "type": TYPE_FISH, "icon": 91, "sell": 35},
	"fish_me": {"name": "Cá mè", "type": TYPE_FISH, "icon": 92, "sell": 25},
	"fish_chach": {"name": "Cá chạch", "type": TYPE_FISH, "icon": 93, "sell": 20},
	"fish_luon": {"name": "Lươn", "type": TYPE_FISH, "icon": 94, "sell": 40},
	"fish_tom_cang": {"name": "Tôm càng xanh", "type": TYPE_FISH, "icon": 95, "sell": 50},
	"fish_ho": {"name": "Cá hô", "type": TYPE_FISH, "icon": 96, "sell": 225},
	"fish_ro_phi": {"name": "Cá rô phi", "type": TYPE_FISH, "icon": 97, "sell": 20},
	"fish_troi": {"name": "Cá trôi", "type": TYPE_FISH, "icon": 98, "sell": 25},
	"fish_that_lat": {"name": "Cá thát lát", "type": TYPE_FISH, "icon": 99, "sell": 45},
	"fish_chep_do": {"name": "Cá chép đỏ", "type": TYPE_FISH, "icon": 100, "sell": 80},
	"fish_hoi_suoi": {"name": "Cá hồi suối", "type": TYPE_FISH, "icon": 101, "sell": 65},
	"fish_chinh": {"name": "Cá chình", "type": TYPE_FISH, "icon": 102, "sell": 90},
	"fish_nien": {"name": "Cá niên", "type": TYPE_FISH, "icon": 103, "sell": 35},
	"fish_keo": {"name": "Cá kèo", "type": TYPE_FISH, "icon": 104, "sell": 20},
	"fish_bong_tuong": {"name": "Cá bống tượng", "type": TYPE_FISH, "icon": 105, "sell": 70},
	"fish_chim_trang": {"name": "Cá chim trắng", "type": TYPE_FISH, "icon": 106, "sell": 40},
	"fish_tra_dau": {"name": "Cá tra dầu", "type": TYPE_FISH, "icon": 107, "sell": 200},
	"fish_ngu": {"name": "Cá ngừ", "type": TYPE_FISH, "icon": 108, "sell": 80},
	"fish_com": {"name": "Cá cơm", "type": TYPE_FISH, "icon": 109, "sell": 10},
	"fish_duoi": {"name": "Cá đuối", "type": TYPE_FISH, "icon": 110, "sell": 75},
	"fish_hong": {"name": "Cá hồng", "type": TYPE_FISH, "icon": 111, "sell": 60},
	"fish_chim_den": {"name": "Cá chim đen", "type": TYPE_FISH, "icon": 112, "sell": 55},
	"fish_nham": {"name": "Cá nhám", "type": TYPE_FISH, "icon": 113, "sell": 65},
	"fish_tom_hum": {"name": "Tôm hùm", "type": TYPE_FISH, "icon": 114, "sell": 110},
	"fish_dia": {"name": "Cá dìa", "type": TYPE_FISH, "icon": 115, "sell": 25},
	"fish_doi": {"name": "Cá đối", "type": TYPE_FISH, "icon": 116, "sell": 25},
	"fish_bon": {"name": "Cá bơn", "type": TYPE_FISH, "icon": 117, "sell": 45},

	"wood": {"name": "Gỗ", "type": TYPE_MATERIAL, "icon": 19, "sell": 2, "price": 10},
	"stone": {"name": "Đá", "type": TYPE_MATERIAL, "icon": 20, "sell": 2, "price": 10},
	"fiber": {"name": "Xơ cỏ", "type": TYPE_MATERIAL, "icon": 21, "sell": 1, "price": 5},
	"sap": {"name": "Nhựa cây", "type": TYPE_MATERIAL, "icon": 22, "sell": 3, "price": 15},
	"pine_cone": {"name": "Quả thông", "type": TYPE_MATERIAL, "icon": 23, "sell": 8},
	"egg": {"name": "Trứng gà", "type": TYPE_MATERIAL, "icon": 24, "sell": 50},
	"copper_ore": {"name": "Quặng đồng", "type": TYPE_MATERIAL, "icon": 25, "sell": 6, "price": 40},
	"coal": {"name": "Than", "type": TYPE_MATERIAL, "icon": 26, "sell": 15, "price": 60},
	"quartz": {"name": "Thạch anh", "type": TYPE_MATERIAL, "icon": 62, "sell": 50},
	"amethyst": {"name": "Thạch anh tím", "type": TYPE_MATERIAL, "icon": 63, "sell": 120},
	"hoang_ngoc": {"name": "Hoàng ngọc", "type": TYPE_MATERIAL, "icon": 152, "sell": 80},
	"ngoc_thach": {"name": "Ngọc thạch", "type": TYPE_MATERIAL, "icon": 153, "sell": 150},
	"lam_ngoc": {"name": "Lam ngọc", "type": TYPE_MATERIAL, "icon": 154, "sell": 180},
	"luc_bao": {"name": "Lục bảo", "type": TYPE_MATERIAL, "icon": 155, "sell": 250},
	"hong_ngoc": {"name": "Hồng ngọc", "type": TYPE_MATERIAL, "icon": 156, "sell": 300},
	"kim_cuong": {"name": "Kim cương", "type": TYPE_MATERIAL, "icon": 157, "sell": 750},
	"iron_ore": {"name": "Quặng sắt", "type": TYPE_MATERIAL, "icon": 66, "sell": 12},
	"gold_ore": {"name": "Quặng vàng", "type": TYPE_MATERIAL, "icon": 67, "sell": 30},
	"tinh_kim_ore": {"name": "Quặng tinh kim", "type": TYPE_MATERIAL, "icon": 158, "sell": 60},
	# Dropped by the mine's creatures (MineDB.MONSTERS).
	"vo_bo": {"name": "Vỏ bọ cứng", "type": TYPE_MATERIAL, "icon": 71, "sell": 15},
	"to_nhen": {"name": "Tơ nhện", "type": TYPE_MATERIAL, "icon": 159, "sell": 40},
	"chat_nhon": {"name": "Chất nhờn băng", "type": TYPE_MATERIAL, "icon": 160, "sell": 35},
	"vay_ran": {"name": "Vảy rắn nham", "type": TYPE_MATERIAL, "icon": 161, "sell": 90},
	"tinh_chat_ma": {"name": "Tinh chất ma", "type": TYPE_MATERIAL, "icon": 162, "sell": 150},
	# The deep bosses' trophies (MineDB.BOSS_REWARDS).
	"vay_thuong_luong": {"name": "Vảy Thuồng Luồng", "type": TYPE_MATERIAL, "icon": 163, "sell": 1},
	"nanh_hoa_xa": {"name": "Nanh Hỏa Xà", "type": TYPE_MATERIAL, "icon": 164, "sell": 1},
	"ngoc_ho_ly": {"name": "Ngọc hồ ly", "type": TYPE_MATERIAL, "icon": 165, "sell": 1},
	# Eaten: +10 maximum health for good, up to GameState.MAX_HEARTS.
	"tim_da": {"name": "Tim đá", "type": TYPE_FOOD, "icon": 166, "sell": 1, "energy": 0, "heart": true,
		"info": "Ăn để tăng vĩnh viễn 10 máu tối đa (tối đa 10 quả)."},
	"canh_doi": {"name": "Cánh dơi", "type": TYPE_MATERIAL, "icon": 72, "sell": 30},
	"lan_tinh": {"name": "Lân tinh", "type": TYPE_MATERIAL, "icon": 73, "sell": 60},
	# The Chằn Tinh's fang: first win over the mine's guardian; a trophy to set down at home.
	"nanh_chan_tinh": {"name": "Nanh Chằn Tinh", "type": TYPE_MATERIAL, "icon": 77, "sell": 1},
	# Picked up on the sand at the ferry landing (Forage).
	"vo_so": {"name": "Vỏ sò", "type": TYPE_MATERIAL, "icon": 64, "sell": 25},
	"con_hen": {"name": "Con hến", "type": TYPE_MATERIAL, "icon": 65, "sell": 35},

	# Cooked in the Chế tạo tab ("Món ăn", CraftDB): health heals directly; buff: [kind, amount,
	# game minutes] (GameState.add_buff).
	"canh_rau_ma": {"name": "Canh rau má", "type": TYPE_FOOD, "icon": 186, "sell": 90, "energy": 60, "health": 40},
	"ca_loc_nuong": {"name": "Cá lóc nướng trui", "type": TYPE_FOOD, "icon": 187, "sell": 220, "energy": 80, "health": 80,
		"buff": ["defense", 2, 180]},
	"lau_ca_linh": {"name": "Lẩu cá linh", "type": TYPE_FOOD, "icon": 188, "sell": 160, "energy": 90, "health": 60,
		"buff": ["mining", 1, 240]},
	"ga_nuong": {"name": "Gà nướng sả ớt", "type": TYPE_FOOD, "icon": 189, "sell": 200, "energy": 90, "health": 50,
		"buff": ["attack", 15, 180]},
	"che_dau_xanh": {"name": "Chè đậu xanh", "type": TYPE_FOOD, "icon": 190, "sell": 150, "energy": 70, "health": 30,
		"buff": ["speed", 1, 240]},
	"chao_linh_chi": {"name": "Cháo nấm linh chi", "type": TYPE_FOOD, "icon": 191, "sell": 400, "energy": 120, "health": 150},
	"goi_ca_thu": {"name": "Gỏi cá thu may mắn", "type": TYPE_FOOD, "icon": 192, "sell": 260, "energy": 80, "health": 40,
		"buff": ["luck", 1, 300]},
	"com_nam": {"name": "Cơm nắm muối mè", "type": TYPE_FOOD, "icon": 193, "sell": 25, "price": 60, "energy": 40, "health": 30},
	"ginger_tea": {"name": "Trà gừng", "type": TYPE_FOOD, "icon": 27, "sell": 10, "price": 30, "energy": 75},
	"bread": {"name": "Bánh mì", "type": TYPE_FOOD, "icon": 28, "sell": 20, "price": 60, "energy": 150},
	"fish_rice": {"name": "Cơm cá kho", "type": TYPE_FOOD, "icon": 29, "sell": 50, "price": 150, "energy": 350},
	# Festival food (TownDB): not sold in shops.
	"banh_chung": {"name": "Bánh chưng", "type": TYPE_FOOD, "icon": 44, "sell": 120, "energy": 300},
	"banh_troi": {"name": "Bánh trôi", "type": TYPE_FOOD, "icon": 45, "sell": 40, "energy": 100},
	"ruou_nep": {"name": "Rượu nếp", "type": TYPE_FOOD, "icon": 46, "sell": 60, "energy": 125},
	"banh_trung_thu": {"name": "Bánh trung thu", "type": TYPE_FOOD, "icon": 47, "sell": 100, "energy": 250},
	# Vu Lan: released on the farm's river (FestivalGames.release_lantern).
	"hoa_dang": {"name": "Đèn hoa đăng", "type": TYPE_MATERIAL, "icon": 48, "sell": 5},
	# Gifts from the villagers' 6-heart scenes (TownDB.HEART_GIFTS).
	"non_la": {"name": "Nón lá của làng", "type": TYPE_MATERIAL, "icon": 49, "sell": 1},
	"keo_lac": {"name": "Kẹo lạc", "type": TYPE_FOOD, "icon": 50, "sell": 15, "energy": 60},
	"mat_ong": {"name": "Mật ong", "type": TYPE_FOOD, "icon": 84, "sell": 90, "energy": 80}, # from the beehives
	"canh_chua": {"name": "Canh chua vườn sông", "type": TYPE_FOOD, "icon": 51, "sell": 80, "energy": 250},
	"hop_go": {"name": "Hộp gỗ khắc cá", "type": TYPE_MATERIAL, "icon": 52, "sell": 1},
	"buc_tranh": {"name": "Tranh của Bé Na", "type": TYPE_MATERIAL, "icon": 53, "sell": 1},
	"luoi_cau_dong": {"name": "Lưỡi câu đồng", "type": TYPE_MATERIAL, "icon": 54, "sell": 1,
		"info": "Không cần cầm trên tay: cứ để trong túi khi đi câu là cá hiếm dễ cắn câu hơn. Đừng bán."},
	"so_tay": {"name": "Sổ tay hoa cúc", "type": TYPE_MATERIAL, "icon": 55, "sell": 1},
	# Crafted (CraftDB) and set down on the ground (Placeables).
	"chest": {"name": "Rương gỗ", "type": TYPE_MATERIAL, "icon": 58, "sell": 0},
	"torch": {"name": "Đuốc", "type": TYPE_MATERIAL, "icon": 59, "sell": 1, "price": 25},
	"wood_fence": {"name": "Hàng rào gỗ", "type": TYPE_MATERIAL, "icon": 60, "sell": 1},
	"stone_path": {"name": "Lối đá", "type": TYPE_MATERIAL, "icon": 61, "sell": 0},
	# Family keepsakes (MemoryDB, story TR1).
	"mu_tho_mo": {"name": "Mũ thợ mỏ cũ", "type": TYPE_KEEPSAKE, "icon": 301, "sell": 0,
		"info": "Mũ sắt móp méo, đèn đã tắt. Mép mũ khắc hai chữ B.T."},
	"so_tay_1": {"name": "Sổ tay thợ mỏ, quyển 1", "type": TYPE_KEEPSAKE, "icon": 302, "sell": 0,
		"info": "Từng mốc an toàn trong lò, ghi tỉ mỉ bằng nét chữ nghiêng."},
	"so_tay_2": {"name": "Sổ tay thợ mỏ, quyển 2", "type": TYPE_KEEPSAKE, "icon": 303, "sell": 0,
		"info": "Những trang cuối: chủ mỏ ép đào vượt mốc, người viết không ký."},
	"anh_cu": {"name": "Tấm ảnh cũ", "type": TYPE_KEEPSAKE, "icon": 304, "sell": 0,
		"info": "Một cô gái mười chín tuổi và một ông già cầm mũ thợ mỏ, trước căn nhà trên đồi."},
	"thu_ong_bay": {"name": "Lá thư không gửi", "type": TYPE_KEEPSAKE, "icon": 305, "sell": 0,
		"info": "Thư ông Bảy viết cho Liên, chưa bao giờ gửi."},
	"moi_ra_khoi": {"name": "Mồi tôm Ra Khơi", "type": TYPE_MATERIAL, "icon": 307, "sell": 5, "price": 60,
		"info": "Tôm khô tẩm thính. Có trong túi thì cá hiếm dễ cắn câu hơn. Tiệm cá bán từ Lễ Ra Khơi."},
	"phi_lao_seed": {"name": "Hạt phi lao", "type": TYPE_SEED, "crop": "phi_lao", "icon": 309, "sell": 2, "price": 20,
		"info": "Gieo ở ruộng như hạt giống, tưới đều: năm ngày thành cây phi lao con."},
	"cay_phi_lao": {"name": "Cây phi lao con", "type": TYPE_MATERIAL, "icon": 310, "sell": 10,
		"info": "Góp đủ 30 cây ở tấm biển trên bãi cát nông trại để trồng hàng phi lao chắn gió."},
	# Year 1 of Làng Vĩnh Hy: the bat colony, the shared works, the mine's dark floors.
	"hop_doi": {"name": "Hộp dơi", "type": TYPE_MATERIAL, "icon": 311, "sell": 0, "price": 500,
		"info": "Hộp gỗ Ông Lực đóng cho dơi ở. Cầm vào hang dơi, treo lên vòm hang."},
	"phan_doi": {"name": "Phân dơi", "type": TYPE_FERTILIZER, "icon": 312, "sell": 10,
		"info": "Bón vào cây đang lớn: cây lớn thêm một ngày."},
	"phan_doi_tot": {"name": "Phân dơi tốt", "type": TYPE_FERTILIZER, "icon": 313, "sell": 30,
		"info": "Bón vào cây đang lớn: cây lớn thêm hai ngày."},
	"den_dat_2": {"name": "Đèn đất cấp 2", "type": TYPE_MATERIAL, "icon": 314, "sell": 0, "price": 2500,
		"info": "Đèn đất đất đèn của thợ mỏ, sáng và bền. Có đèn này mới xuống được lò tối từ tầng 41."},
	"bo_ban_ghe": {"name": "Bộ bàn ghế học trò", "type": TYPE_MATERIAL, "icon": 315, "sell": 0, "price": 300,
		"info": "Khung sắt, mặt gỗ. Góp cho điểm trường ở đình."},
	"day_thung": {"name": "Dây thừng", "type": TYPE_MATERIAL, "icon": 329, "price": 40, "sell": 10}, # MQ27: tie the roof down
	"fish_mat_trang": {"name": "Cá Mặt Trăng", "type": TYPE_FISH, "icon": 330, "sell": 1250},
	# Bars from the lò nung (MachineDB): MQ04 opens it, MQ16 and the boatyard ask for them.
	"copper_bar": {"name": "Thỏi đồng", "type": TYPE_MATERIAL, "icon": 331, "sell": 60},
	"iron_bar": {"name": "Thỏi sắt", "type": TYPE_MATERIAL, "icon": 332, "sell": 120},
	"gold_bar": {"name": "Thỏi vàng", "type": TYPE_MATERIAL, "icon": 333, "sell": 300},
	"lo_nung": {"name": "Lò nung", "type": TYPE_MATERIAL, "icon": 334, "sell": 50,
		"info": "5 quặng đồng, sắt hoặc vàng và 1 than: sáng hôm sau có một thỏi."},
	"den_long": {"name": "Đèn lồng", "type": TYPE_MATERIAL, "icon": 336, "sell": 15,
		"info": "Đèn lồng giấy đỏ. Treo dọc bến ghe cho Lễ Cầu Ngư (MQ37)."},
	# MQ19: wrapped with Cô Mai on Tết; its luck lasts the week, through the nights.
	"banh_tet": {"name": "Bánh tét", "type": TYPE_FOOD, "icon": 335, "sell": 150, "energy": 250,
		"buff": ["luck", 1, 7 * 24 * 60, true], "info": "Gói cùng Cô Mai ngày Tết. Ăn vào may mắn cả tuần."},
	"hom_thanh_long": {"name": "Hom thanh long", "type": TYPE_SAPLING, "icon": 316, "price": 1500, "sell": 600, "tree": "thanh_long"},
	"thanh_long": {"name": "Thanh long", "type": TYPE_CROP, "icon": 317, "sell": 70},
	# Fish of Bãi Nam ("surf") and the river mouth ("estuary"), from Hạ 1 of year 1.
	"fish_duc": {"name": "Cá đục", "type": TYPE_FISH, "icon": 318, "sell": 25},
	"fish_nuc": {"name": "Cá nục", "type": TYPE_FISH, "icon": 319, "sell": 25},
	"fish_song": {"name": "Cá sòng", "type": TYPE_FISH, "icon": 320, "sell": 35},
	"fish_be": {"name": "Cá bè", "type": TYPE_FISH, "icon": 321, "sell": 65},
	"fish_mo": {"name": "Cá mó", "type": TYPE_FISH, "icon": 322, "sell": 75},
	"fish_bop": {"name": "Cá bớp", "type": TYPE_FISH, "icon": 323, "sell": 130},
	"fish_dua": {"name": "Cá dứa", "type": TYPE_FISH, "icon": 324, "sell": 35},
	"fish_kinh": {"name": "Cá kình", "type": TYPE_FISH, "icon": 325, "sell": 20},
	"fish_bong_cat": {"name": "Cá bống cát", "type": TYPE_FISH, "icon": 326, "sell": 20},
	"fish_chem": {"name": "Cá chẽm", "type": TYPE_FISH, "icon": 327, "sell": 100},
	"fish_chinh_bong": {"name": "Cá Chình Bông", "type": TYPE_FISH, "icon": 328, "sell": 750},
	"fish_mu_vang": {"name": "Cá Mú Vàng Rạn Sâu", "type": TYPE_FISH, "icon": 337, "sell": 600},
	"fish_bop_bac": {"name": "Cá Bớp Bạc", "type": TYPE_FISH, "icon": 338, "sell": 650},
	"fish_tra_dau_bien": {"name": "Cá Tra Dầu Biển", "type": TYPE_FISH, "icon": 339, "sell": 800},
	"fish_mat_trang_ran": {"name": "Cá Mặt Trăng Rạn", "type": TYPE_FISH, "icon": 340, "sell": 900},
	"fish_chinh_bong_sau": {"name": "Cá Chình Bông Đáy Rạn", "type": TYPE_FISH, "icon": 341, "sell": 1100},
	"dieu_giay": {"name": "Diều giấy", "type": TYPE_MATERIAL, "icon": 308, "sell": 1,
		"info": "Giải Hội Diều Bãi Nam. Đặt ở nông trại làm đồ trang trí."},
	"ban_ve_mo": {"name": "Bản vẽ mỏ gốc", "type": TYPE_KEEPSAKE, "icon": 306, "sell": 0,
		"info": "Bản vẽ lò, có lệnh đào vượt mốc và chữ ký chủ mỏ."},
	# Old things for the Nhà truyền thống (HeritageDB: where each turns up, gifts for giving them).
	"manh_trong_dong": {"name": "Mảnh trống đồng", "type": TYPE_ARTIFACT, "icon": 205, "sell": 300,
		"info": "Mảnh mặt trống còn hình chim bay vòng quanh mặt trời. Các cụ bảo xưa tiếng trống gọi cả vùng ra đồng."},
	"tien_dong_co": {"name": "Tiền đồng cổ", "type": TYPE_ARTIFACT, "icon": 206, "sell": 80,
		"info": "Đồng tiền lỗ vuông đã xỉn. Dân buôn trên sông từng xâu cả chuỗi dài đeo bên hông."},
	"an_go": {"name": "Ấn gỗ", "type": TYPE_ARTIFACT, "icon": 207, "sell": 150,
		"info": "Con dấu gỗ của một lý trưởng ngày trước, chữ khắc đã mòn gần hết."},
	"binh_gom_lam": {"name": "Bình gốm men lam", "type": TYPE_ARTIFACT, "icon": 208, "sell": 220,
		"info": "Bình vẽ hoa sen màu lam. Lò gốm ven sông xưa nung loại này đem xuôi chợ huyện."},
	"tuong_go": {"name": "Tượng gỗ nhỏ", "type": TYPE_ARTIFACT, "icon": 209, "sell": 180,
		"info": "Tượng ông lão chống gậy, gỗ mít đã đen bóng. Chắc từng đặt trên một bàn thờ trong nhà."},
	"luoi_cay": {"name": "Lưỡi cày cũ", "type": TYPE_ARTIFACT, "icon": 210, "sell": 60,
		"info": "Lưỡi cày sắt rèn tay, mòn vẹt một bên. Ai đó đã cày bao mùa trên chính mảnh đất này."},
	"mui_ten_dong": {"name": "Mũi tên đồng", "type": TYPE_ARTIFACT, "icon": 211, "sell": 120,
		"info": "Mũi tên ba cạnh, gọn và sắc. Truyện xưa kể về một cây nỏ bắn một lần trăm mũi."},
	"riu_da": {"name": "Rìu đá", "type": TYPE_ARTIFACT, "icon": 212, "sell": 90,
		"info": "Đá mài nhẵn, lưỡi còn sắc. Người xưa nhất ở vùng này dùng nó phát rừng."},
	"riu_dong": {"name": "Rìu đồng", "type": TYPE_ARTIFACT, "icon": 213, "sell": 160,
		"info": "Lưỡi rìu xòe như cánh hoa, có lỗ tra cán. Đẹp tới mức chắc dùng trong lễ hơn là chặt cây."},
	"bat_men_ngoc": {"name": "Bát men ngọc", "type": TYPE_ARTIFACT, "icon": 214, "sell": 200,
		"info": "Bát men xanh như nước hồ thu. Gõ nhẹ vẫn còn kêu trong."},
	"chuong_dong": {"name": "Chuông đồng nhỏ", "type": TYPE_ARTIFACT, "icon": 215, "sell": 170,
		"info": "Quả chuông bằng nắm tay, quai đúc hình rồng cuộn. Lắc lên tiếng vẫn ngân dài."},
	"den_dau": {"name": "Đèn dầu lạc", "type": TYPE_ARTIFACT, "icon": 216, "sell": 70,
		"info": "Đèn đất nung thắp bằng dầu lạc. Bao đêm học bài của trẻ trong làng nhờ ánh lửa này."},
	"luoc_sung": {"name": "Lược sừng", "type": TYPE_ARTIFACT, "icon": 217, "sell": 60,
		"info": "Lược làm từ sừng trâu, răng thưa đều. Bà ngoại ai đó chải tóc bằng nó mỗi sáng."},
	"tram_bac": {"name": "Trâm cài tóc bạc", "type": TYPE_ARTIFACT, "icon": 218, "sell": 190,
		"info": "Trâm bạc đầu hình bông cúc. Có lẽ rơi xuống sông trong một lần qua đò."},
	"guong_dong": {"name": "Gương đồng", "type": TYPE_ARTIFACT, "icon": 219, "sell": 210,
		"info": "Mặt gương đồng đánh bóng, lưng đúc hoa văn mây. Soi vẫn thấy bóng người mờ mờ."},
	"dieu_cay": {"name": "Điếu cày tre", "type": TYPE_ARTIFACT, "icon": 220, "sell": 40,
		"info": "Ống điếu tre đã ngả màu nâu. Chiều nào các cụ cũng ngồi gốc đa rít một hơi."},
	"quat_nan": {"name": "Quạt nan", "type": TYPE_ARTIFACT, "icon": 221, "sell": 40,
		"info": "Quạt nan tre đan khít, còn vết sơn đỏ. Mùa hè trưa nắng cả nhà chuyền tay nhau."},
	"hu_sanh": {"name": "Hũ sành", "type": TYPE_ARTIFACT, "icon": 222, "sell": 100,
		"info": "Hũ sành nâu đựng mắm hay muối. Lưới quét đáy sông kéo lên còn nguyên nắp."},
	"con_dau": {"name": "Con dấu đất nung", "type": TYPE_ARTIFACT, "icon": 223, "sell": 110,
		"info": "Con dấu nhỏ bằng đất nung, mặt khắc hình con cá. Chắc của một nhà làm nghề chài."},
	"manh_bia_da": {"name": "Mảnh bia đá", "type": TYPE_ARTIFACT, "icon": 224, "sell": 250,
		"info": "Mảnh bia khắc tên những người góp công dựng đình lần đầu. Có cả chữ “Làng Vĩnh Hy”."},
	"ngoi_am_duong": {"name": "Ngói âm dương", "type": TYPE_ARTIFACT, "icon": 225, "sell": 50,
		"info": "Viên ngói cong úp ngửa xen nhau. Mái đình cũ lợp loại ngói này."},
	"nghe_dat_nung": {"name": "Tượng nghé đất nung", "type": TYPE_ARTIFACT, "icon": 226, "sell": 130,
		"info": "Con nghé nằm co chân, nặn vụng mà dễ thương. Đồ chơi của một đứa trẻ trăm năm trước."},
	"voi_gom": {"name": "Voi gốm", "type": TYPE_ARTIFACT, "icon": 227, "sell": 230,
		"info": "Voi gốm men nâu, lưng có bành. Tương truyền dâng lên đình trong một mùa hội lớn."},
	"lu_huong": {"name": "Lư hương đồng", "type": TYPE_ARTIFACT, "icon": 228, "sell": 240,
		"info": "Lư hương ba chân, tai hình đầu lân. Tro trong lòng đã thành đá."},
	"thoi_det": {"name": "Thoi dệt", "type": TYPE_ARTIFACT, "icon": 229, "sell": 70,
		"info": "Con thoi gỗ trơn láng vì tay người. Làng xưa nhà nào cũng có khung cửi."},
	"noi_dong": {"name": "Nồi đồng ba chân", "type": TYPE_ARTIFACT, "icon": 230, "sell": 210,
		"info": "Nồi đồng nấu cỗ ngày hội, đủ cho cả xóm ăn chung."},
	"chuoi_ma_nao": {"name": "Chuỗi hạt mã não", "type": TYPE_ARTIFACT, "icon": 231, "sell": 260,
		"info": "Hạt mã não đỏ sậm xâu bằng dây đã mục. Đếm được hai mươi bảy hạt."},
	"khuyen_tai_da": {"name": "Khuyên tai đá", "type": TYPE_ARTIFACT, "icon": 232, "sell": 120,
		"info": "Đôi khuyên tai đá xanh hình vòng có ngấn. Người đeo nó chắc sống từ thời chưa có đình."},
	"dao_dong_co": {"name": "Dao găm đồng cổ", "type": TYPE_ARTIFACT, "icon": 233, "sell": 230,
		"info": "Chuôi dao đúc hình người đứng chống nạnh. Không ai biết vì sao nó nằm sâu trong hang."},
	"la_ban": {"name": "La bàn thuyền buôn", "type": TYPE_ARTIFACT, "icon": 234, "sell": 200,
		"info": "La bàn gỗ, kim vẫn quay về phương Nam. Thuyền buôn xưa đi biển nhờ nó."},
	"chen_men_ran": {"name": "Chén men rạn", "type": TYPE_ARTIFACT, "icon": 235, "sell": 110,
		"info": "Chén uống trà, men rạn như mạng nhện. Các cụ bảo càng rạn càng quý."},
	"am_dat": {"name": "Ấm đất", "type": TYPE_ARTIFACT, "icon": 236, "sell": 90,
		"info": "Ấm đất nung nhỏ xíu, vòi cong. Pha trà cho một người ngồi ngắm mưa."},
	"ban_khac_go": {"name": "Bản khắc tranh gỗ", "type": TYPE_ARTIFACT, "icon": 237, "sell": 230,
		"info": "Bản gỗ khắc hình đàn lợn ăn cây ráy. Phết màu lên là in được tranh Tết."},
	"mo_neo_da": {"name": "Mỏ neo đá", "type": TYPE_ARTIFACT, "icon": 238, "sell": 80,
		"info": "Hòn đá đẽo có lỗ buộc dây, neo thuyền nan trên sông từ thuở chưa có sắt."},
	"chi_luoi": {"name": "Chì lưới", "type": TYPE_ARTIFACT, "icon": 239, "sell": 30,
		"info": "Một chùm chì lưới nặng trịch. Người làng chài mất lưới chắc tiếc lắm."},
	"tien_kem": {"name": "Tiền kẽm", "type": TYPE_ARTIFACT, "icon": 240, "sell": 50,
		"info": "Xâu tiền kẽm mỏng, mỗi đồng nhẹ như lá. Chợ phiên xưa mua bán bằng thứ này."},
	"vong_ngoc": {"name": "Vòng tay ngọc", "type": TYPE_ARTIFACT, "icon": 241, "sell": 280,
		"info": "Vòng ngọc xanh mờ, trong lòng có vân như khói. Đeo vào thấy mát tay."},
	"dau_rong_da": {"name": "Đầu rồng đá", "type": TYPE_ARTIFACT, "icon": 242, "sell": 270,
		"info": "Đầu rồng tạc đá, từng gắn ở bậc thềm đình. Mắt rồng vẫn còn tinh nhanh."},
	"ong_sac_phong": {"name": "Ống đựng sắc phong", "type": TYPE_ARTIFACT, "icon": 243, "sell": 300,
		"info": "Ống tre sơn son đựng sắc phong của thành hoàng làng. Bên trong còn mảnh giấy vàng."},
	"hop_trau": {"name": "Hộp trầu khảm", "type": TYPE_ARTIFACT, "icon": 244, "sell": 180,
		"info": "Hộp đựng trầu khảm xà cừ hình chim và hoa. Mời trầu là đầu câu chuyện."},
	"dat_set": {"name": "Đất sét", "type": TYPE_MATERIAL, "icon": 245, "sell": 10},
	# Gifts of the Nhà truyền thống (HeritageDB.MILESTONES).
	"nhan_may_man": {"name": "Nhẫn may mắn", "type": TYPE_TOOL, "icon": 246, "equip": "ring",
		"info": "Gấp đôi cơ hội gặp cổ vật; trong mỏ dễ gặp mạch quặng quý."},
	"tuong_dong": {"name": "Tượng đồng ông Đồ", "type": TYPE_MATERIAL, "icon": 247, "sell": 1},
	# Fruit trees (OrchardDB): the young tree from the general store, then its fruit.
	"cay_vai": {"name": "Cây vải non", "type": TYPE_SAPLING, "icon": 249, "price": 3000, "sell": 1500, "tree": "vai"},
	"cay_nhan": {"name": "Cây nhãn non", "type": TYPE_SAPLING, "icon": 250, "price": 2500, "sell": 1250, "tree": "nhan"},
	"cay_xoai": {"name": "Cây xoài non", "type": TYPE_SAPLING, "icon": 251, "price": 4000, "sell": 2000, "tree": "xoai"},
	"cay_buoi": {"name": "Cây bưởi non", "type": TYPE_SAPLING, "icon": 252, "price": 3500, "sell": 1750, "tree": "buoi"},
	"cay_hong": {"name": "Cây hồng non", "type": TYPE_SAPLING, "icon": 253, "price": 3000, "sell": 1500, "tree": "hong"},
	"cay_quat": {"name": "Cây quất non", "type": TYPE_SAPLING, "icon": 254, "price": 2000, "sell": 1000, "tree": "quat"},
	"vai": {"name": "Vải", "type": TYPE_CROP, "icon": 255, "sell": 60},
	"nhan": {"name": "Nhãn", "type": TYPE_CROP, "icon": 256, "sell": 50},
	"xoai": {"name": "Quả xoài", "type": TYPE_CROP, "icon": 257, "sell": 80},
	"buoi": {"name": "Quả bưởi", "type": TYPE_CROP, "icon": 258, "sell": 70},
	"hong": {"name": "Quả hồng", "type": TYPE_CROP, "icon": 259, "sell": 65},
	"quat": {"name": "Quất", "type": TYPE_CROP, "icon": 260, "sell": 40},
	"to_ong": {"name": "Tổ ong", "type": TYPE_MATERIAL, "icon": 261, "sell": 50,
		"info": "Đặt trên trang trại: cứ 4 ngày cho mật (trừ mùa Đông). Gần cây ăn quả thì mật ngon hơn."},
	# The big barn and the coop's ducks (Livestock).
	"sua_bo": {"name": "Sữa bò", "type": TYPE_MATERIAL, "icon": 262, "sell": 125},
	"sua_de": {"name": "Sữa dê", "type": TYPE_MATERIAL, "icon": 263, "sell": 225},
	"trung_vit": {"name": "Trứng vịt", "type": TYPE_MATERIAL, "icon": 264, "sell": 95},
	"long_vit": {"name": "Lông vịt", "type": TYPE_MATERIAL, "icon": 265, "sell": 250},
	# Processed goods (MachineDB); the cellar's casks age the AGEABLE ones up to hảo hạng.
	"nuoc_mam": {"name": "Nước mắm", "type": TYPE_MATERIAL, "icon": 266, "sell": 180},
	"ruou_trai": {"name": "Rượu trái cây", "type": TYPE_MATERIAL, "icon": 267, "sell": 230},
	"ruou_bap": {"name": "Rượu bắp", "type": TYPE_MATERIAL, "icon": 268, "sell": 145},
	"duong_thot_not": {"name": "Đường thốt nốt", "type": TYPE_MATERIAL, "icon": 269, "sell": 490},
	"ca_kho": {"name": "Cá khô", "type": TYPE_FOOD, "icon": 270, "sell": 90, "energy": 250},
	"trai_say": {"name": "Trái cây sấy", "type": TYPE_FOOD, "icon": 271, "sell": 170, "energy": 220},
	"nam_say": {"name": "Nấm sấy", "type": TYPE_FOOD, "icon": 272, "sell": 105, "energy": 200},
	"pho_mai": {"name": "Phô mai", "type": TYPE_MATERIAL, "icon": 273, "sell": 195},
	"pho_mai_de": {"name": "Phô mai dê", "type": TYPE_MATERIAL, "icon": 274, "sell": 290},
	"chum_mam": {"name": "Chum mắm", "type": TYPE_MATERIAL, "icon": 275, "sell": 50, "price": 1500,
		"info": "Đặt xuống rồi cầm 3 con cá bấm vào: 7 ngày sau có nước mắm."},
	"vo_ruou": {"name": "Vò rượu", "type": TYPE_MATERIAL, "icon": 276, "sell": 50, "price": 1500,
		"info": "2 trái cây (hoặc 2 bắp): 5 ngày sau có rượu."},
	"noi_duong": {"name": "Nồi nấu đường", "type": TYPE_MATERIAL, "icon": 277, "sell": 50, "price": 1800,
		"info": "3 cây mía: 2 ngày sau có đường thốt nốt."},
	"lo_say": {"name": "Lò sấy", "type": TYPE_MATERIAL, "icon": 278, "sell": 50, "price": 1500,
		"info": "3 cá, 3 trái cây hoặc 3 nấm: sáng hôm sau có đồ sấy, ăn đi đường rất chắc bụng."},
	"may_pho_mai": {"name": "Khuôn phô mai", "type": TYPE_MATERIAL, "icon": 279, "sell": 50, "price": 2500,
		"info": "1 sữa bò hoặc sữa dê: 3 ngày sau có phô mai."},
	"thung_u": {"name": "Thùng ủ", "type": TYPE_MATERIAL, "icon": 280, "sell": 50, "price": 1200,
		"info": "Chỉ đặt trong hầm. Rượu, phô mai, nước mắm lên một bậc mỗi 14 ngày, tới Hảo hạng."},
	# House upgrades: hardwood for the second one, and the kitchen's dishes (CraftDB "house1").
	"go_lim": {"name": "Gỗ lim", "type": TYPE_MATERIAL, "icon": 281, "sell": 25, "price": 80},
	"ca_kho_to": {"name": "Cá kho tộ", "type": TYPE_FOOD, "icon": 282, "sell": 400, "energy": 450,
		"buff": ["defense", 2, 300]},
	"banh_flan": {"name": "Bánh flan", "type": TYPE_FOOD, "icon": 283, "sell": 380, "energy": 300,
		"buff": ["speed", 1, 300]},
	"che_nhan": {"name": "Chè long nhãn", "type": TYPE_FOOD, "icon": 284, "sell": 300, "energy": 280,
		"buff": ["luck", 1, 600]},
	"goi_buoi": {"name": "Gỏi bưởi", "type": TYPE_FOOD, "icon": 285, "sell": 420, "energy": 320,
		"buff": ["mining", 2, 300]},
	"mut_tet": {"name": "Mứt Tết", "type": TYPE_FOOD, "icon": 286, "sell": 90, "energy": 150}, # Tết gift from year 2
	# Lăng Ông (MountainArea): its stream fish and mountain forage.
	"fish_chien": {"name": "Cá chiên", "type": TYPE_FISH, "icon": 287, "sell": 160},
	"fish_mat": {"name": "Cá mát", "type": TYPE_FISH, "icon": 288, "sell": 85},
	"fish_dam_xanh": {"name": "Cá dầm xanh", "type": TYPE_FISH, "icon": 289, "sell": 110},
	"che_shan": {"name": "Chè Shan tuyết", "type": TYPE_FORAGE, "icon": 290, "sell": 90, "energy": 40},
	"sam_nui": {"name": "Sâm núi", "type": TYPE_FORAGE, "icon": 291, "sell": 450, "energy": 150},
	# Thầy Lục's herbal stall (ShopDB "herbal").
	"thuoc_bo": {"name": "Thuốc bổ", "type": TYPE_FOOD, "icon": 292, "sell": 60, "price": 250, "energy": 300, "health": 30},
	"dau_gio": {"name": "Dầu gió", "type": TYPE_FOOD, "icon": 293, "sell": 40, "price": 200, "energy": 20,
		"buff": ["speed", 1, 480]},
	"cao_sam": {"name": "Cao sâm", "type": TYPE_FOOD, "icon": 294, "sell": 200, "price": 900, "energy": 600, "health": 100},
	# Chị Thoa's pottery (decorations, CraftDB.PLACEABLE).
	"binh_gom": {"name": "Bình gốm men nâu", "type": TYPE_MATERIAL, "icon": 295, "sell": 150},
	"chau_gom": {"name": "Chậu cây gốm", "type": TYPE_MATERIAL, "icon": 296, "sell": 150},
	"tuong_gom": {"name": "Trâu đất nung", "type": TYPE_MATERIAL, "icon": 297, "sell": 150},
}

## days: watered days from seed to ripe. regrow: days to ripen again after harvest (0 = single harvest).
## row: row in crops.png (columns are stages: seed, sprout, growing, ripe).
## seasons: when it grows outdoors (GameTime.SEASONS); the greenhouse grows anything.
const CROPS := {
	"turnip": {"days": 3, "regrow": 0, "produce": "turnip", "yield": 1, "row": 0, "seasons": ["spring"]},
	"potato": {"days": 4, "regrow": 0, "produce": "potato", "yield": 2, "row": 1, "seasons": ["spring"]},
	"strawberry": {"days": 4, "regrow": 2, "produce": "strawberry", "yield": 1, "row": 2, "seasons": ["spring"]},
	"tomato": {"days": 5, "regrow": 3, "produce": "tomato", "yield": 2, "row": 3, "seasons": ["summer"]},
	"corn": {"days": 7, "regrow": 4, "produce": "corn", "yield": 1, "row": 4, "seasons": ["summer", "fall"]},
	"melon": {"days": 8, "regrow": 0, "produce": "melon", "yield": 1, "row": 5, "seasons": ["summer"]},
	"pumpkin": {"days": 9, "regrow": 0, "produce": "pumpkin", "yield": 1, "row": 6, "seasons": ["fall"]},
	"eggplant": {"days": 5, "regrow": 3, "produce": "eggplant", "yield": 1, "row": 7, "seasons": ["fall"]},
	"green_bean": {"days": 9, "regrow": 3, "produce": "green_bean", "yield": 1, "row": 8, "seasons": ["spring"]},
	"bok_choy": {"days": 4, "regrow": 0, "produce": "bok_choy", "yield": 1, "row": 9, "seasons": ["spring"]},
	"garlic": {"days": 4, "regrow": 0, "produce": "garlic", "yield": 1, "row": 10, "seasons": ["spring"]},
	"cauliflower": {"days": 12, "regrow": 0, "produce": "cauliflower", "yield": 1, "row": 11, "seasons": ["spring"]},
	"chili": {"days": 5, "regrow": 3, "produce": "chili", "yield": 1, "row": 12, "seasons": ["summer"]},
	"cucumber": {"days": 6, "regrow": 3, "produce": "cucumber", "yield": 1, "row": 13, "seasons": ["summer"]},
	"bitter_melon": {"days": 7, "regrow": 3, "produce": "bitter_melon", "yield": 1, "row": 14, "seasons": ["summer"]},
	"peanut": {"days": 6, "regrow": 0, "produce": "peanut", "yield": 3, "row": 15, "seasons": ["summer"]},
	"sweet_potato": {"days": 6, "regrow": 0, "produce": "sweet_potato", "yield": 2, "row": 16, "seasons": ["fall"]},
	"gourd": {"days": 8, "regrow": 4, "produce": "gourd", "yield": 1, "row": 17, "seasons": ["fall"]},
	"sugarcane": {"days": 10, "regrow": 0, "produce": "sugarcane", "yield": 1, "row": 18, "seasons": ["fall"]},
	"phi_lao": {"days": 5, "regrow": 0, "produce": "cay_phi_lao", "yield": 1, "row": 20, "seasons": ["spring", "summer", "fall"]},
	"napa_cabbage": {"days": 4, "regrow": 0, "produce": "napa_cabbage", "yield": 1, "row": 19, "seasons": ["fall"]},
}
## Forage by region (farm meadow, forest, shore sand) and season: [[id, weight], ...].
## The shore's "all" list washes up every season.
const FORAGE := {
	"farm": {
		"spring": [["wild_leek", 3], ["wild_daisy", 3], ["rau_ma", 3]],
		"summer": [["wild_berry", 3], ["wild_daisy", 3]],
		"fall": [["forest_mushroom", 3], ["chestnut", 3]],
		"winter": [["wild_yam", 3], ["pine_cone", 2], ["hoa_mai", 2]],
	},
	"mountain": {
		"all": [["che_shan", 4], ["sam_nui", 1]],
		"spring": [["rau_ma", 2]], "summer": [["sim_rung", 2]], "fall": [["qua_tram", 2]], "winter": [["moc_nhi", 2]],
	},
	"forest": {
		"spring": [["wild_leek", 3], ["wild_daisy", 3], ["rau_ma", 2], ["mang_tre", 3]],
		"summer": [["wild_berry", 3], ["wild_daisy", 2], ["sim_rung", 3], ["nam_meo", 2]],
		"fall": [["forest_mushroom", 3], ["chestnut", 3], ["qua_tram", 3], ["nam_linh_chi", 1]],
		"winter": [["wild_yam", 3], ["pine_cone", 2], ["hoa_mai", 2], ["moc_nhi", 3]],
	},
	"shore": {
		"all": [["vo_so", 4], ["con_hen", 2], ["rong_bien", 3]],
		"summer": [["sao_bien", 1]],
		"fall": [["sao_bien", 1]],
	},
}


## The weighted forage list of a region in a season.
static func forage_pool(region: String, season: String) -> Array:
	var r: Dictionary = FORAGE[region]
	return r.get("all", []) + r.get(season, [])


static func pick_weighted(rng: RandomNumberGenerator, pool: Array) -> String:
	var total := 0.0
	for e: Array in pool:
		total += e[1]
	var roll := rng.randf() * total
	for e: Array in pool:
		roll -= e[1]
		if roll <= 0.0:
			return e[0]
	return pool[0][0]

## weight: relative chance. difficulty: 0..1 (fish speed and progress loss).
## motion: smooth (drifts), dart (sudden jumps), sinker (stays low, bursts up).
## size: length range in cm and rarity label, shown in the catch popup only.
const FISH := [
	{"id": "fish_perch", "weight": 40, "difficulty": 0.25, "motion": "smooth", "size": [12, 28], "rarity": 0,
		"where": ["river", "pond", "falls"]},
	{"id": "fish_carp", "weight": 30, "difficulty": 0.4, "motion": "smooth", "size": [25, 60], "rarity": 0, "where": ["river"]},
	{"id": "fish_catfish", "weight": 15, "difficulty": 0.55, "motion": "sinker", "size": [30, 80], "rarity": 1},
	{"id": "fish_snakehead", "weight": 10, "difficulty": 0.7, "motion": "dart", "size": [35, 90], "rarity": 1},
	{"id": "fish_golden", "weight": 5, "difficulty": 0.9, "motion": "dart", "size": [60, 140], "rarity": 2, "where": ["river"]},
	{"id": "fish_diec", "weight": 35, "difficulty": 0.3, "motion": "smooth", "size": [10, 25], "rarity": 0, "where": ["pond"]},
	{"id": "fish_tram", "weight": 12, "difficulty": 0.6, "motion": "sinker", "size": [40, 100], "rarity": 1, "where": ["pond"]},
	{"id": "fish_bong", "weight": 40, "difficulty": 0.35, "motion": "dart", "size": [8, 18], "rarity": 0, "where": ["falls"]},
	{"id": "fish_anh_vu", "weight": 6, "difficulty": 0.95, "motion": "dart", "size": [30, 70], "rarity": 2, "where": ["falls"]},
	# The mountain stream below Lăng Ông (MountainArea).
	{"id": "fish_mat", "weight": 35, "difficulty": 0.4, "motion": "dart", "size": [10, 30], "rarity": 0, "where": ["mountain"]},
	{"id": "fish_dam_xanh", "weight": 22, "difficulty": 0.55, "motion": "dart", "size": [15, 40], "rarity": 1, "where": ["mountain"],
		"seasons": ["spring", "summer", "fall"]},
	{"id": "fish_chien", "weight": 8, "difficulty": 0.85, "motion": "sinker", "size": [40, 120], "rarity": 2, "where": ["mountain"],
		"hours": [18, 26]},
	{"id": "fish_bong_lau", "weight": 14, "difficulty": 0.7, "motion": "sinker", "size": [40, 110], "rarity": 1, "where": ["islet"]},
	{"id": "fish_thu", "weight": 40, "difficulty": 0.45, "motion": "smooth", "size": [30, 70], "rarity": 0, "where": ["sea"]},
	{"id": "fish_muc", "weight": 25, "difficulty": 0.6, "motion": "sinker", "size": [15, 40], "rarity": 1, "where": ["sea", "whale_cave"]},
	{"id": "fish_mu", "weight": 8, "difficulty": 0.9, "motion": "dart", "size": [40, 120], "rarity": 2, "where": ["sea"]},
	# River (farm streams and the big river): by season, rain and night.
	{"id": "fish_lang", "weight": 12, "difficulty": 0.65, "motion": "sinker", "size": [40, 120], "rarity": 1, "where": ["river"], "seasons": ["spring", "fall"]},
	{"id": "fish_basa", "weight": 25, "difficulty": 0.45, "motion": "sinker", "size": [30, 90], "rarity": 0, "where": ["river"], "hours": [18, 26]},
	{"id": "fish_linh", "weight": 45, "difficulty": 0.3, "motion": "smooth", "size": [6, 15], "rarity": 0, "where": ["river"], "seasons": ["fall"], "weather": "rain"},
	{"id": "fish_he", "weight": 30, "difficulty": 0.4, "motion": "smooth", "size": [15, 35], "rarity": 0, "where": ["river"], "seasons": ["summer"]},
	{"id": "fish_me", "weight": 30, "difficulty": 0.35, "motion": "smooth", "size": [25, 70], "rarity": 0, "where": ["river"], "seasons": ["spring", "winter"]},
	{"id": "fish_chach", "weight": 30, "difficulty": 0.5, "motion": "dart", "size": [10, 25], "rarity": 0, "where": ["river"], "weather": "rain"},
	{"id": "fish_luon", "weight": 14, "difficulty": 0.7, "motion": "dart", "size": [30, 80], "rarity": 1, "where": ["river"], "seasons": ["summer", "fall"], "weather": "rain", "hours": [18, 26]},
	{"id": "fish_tom_cang", "weight": 14, "difficulty": 0.6, "motion": "dart", "size": [10, 30], "rarity": 1, "where": ["river"], "seasons": ["summer", "fall"]},
	{"id": "fish_ho", "weight": 3, "difficulty": 0.95, "motion": "sinker", "size": [100, 250], "rarity": 2, "where": ["river"], "seasons": ["winter"], "weather": "rain"},
	# Village pond.
	{"id": "fish_ro_phi", "weight": 35, "difficulty": 0.3, "motion": "smooth", "size": [12, 35], "rarity": 0, "where": ["pond"]},
	{"id": "fish_troi", "weight": 30, "difficulty": 0.35, "motion": "smooth", "size": [20, 50], "rarity": 0, "where": ["pond"], "seasons": ["spring"]},
	{"id": "fish_that_lat", "weight": 12, "difficulty": 0.65, "motion": "dart", "size": [20, 60], "rarity": 1, "where": ["pond"], "seasons": ["fall"]},
	{"id": "fish_chep_do", "weight": 5, "difficulty": 0.85, "motion": "smooth", "size": [30, 80], "rarity": 2, "where": ["pond"], "seasons": ["winter", "spring"], "hours": [6, 10]},
	# The waterfall pool in Rừng Thông.
	{"id": "fish_hoi_suoi", "weight": 14, "difficulty": 0.7, "motion": "dart", "size": [25, 60], "rarity": 1, "where": ["falls"], "seasons": ["winter"]},
	{"id": "fish_chinh", "weight": 12, "difficulty": 0.75, "motion": "sinker", "size": [50, 150], "rarity": 1, "where": ["falls"], "seasons": ["summer", "fall"], "weather": "rain", "hours": [18, 26]},
	{"id": "fish_nien", "weight": 35, "difficulty": 0.4, "motion": "dart", "size": [8, 20], "rarity": 0, "where": ["falls"], "seasons": ["summer"], "weather": "sun"},
	# Round the islet.
	{"id": "fish_keo", "weight": 35, "difficulty": 0.35, "motion": "dart", "size": [10, 25], "rarity": 0, "where": ["islet"], "weather": "sun"},
	{"id": "fish_bong_tuong", "weight": 12, "difficulty": 0.7, "motion": "sinker", "size": [20, 50], "rarity": 1, "where": ["islet"], "hours": [18, 26]},
	{"id": "fish_chim_trang", "weight": 30, "difficulty": 0.45, "motion": "smooth", "size": [20, 45], "rarity": 0, "where": ["islet"], "seasons": ["summer"]},
	{"id": "fish_tra_dau", "weight": 3, "difficulty": 0.95, "motion": "sinker", "size": [120, 280], "rarity": 2, "where": ["islet"], "seasons": ["fall"], "weather": "rain"},
	# The open sea round Hòn Nghê.
	{"id": "fish_ngu", "weight": 12, "difficulty": 0.8, "motion": "dart", "size": [60, 180], "rarity": 1, "where": ["sea"], "seasons": ["summer"]},
	{"id": "fish_com", "weight": 45, "difficulty": 0.25, "motion": "smooth", "size": [5, 12], "rarity": 0, "where": ["sea", "bay"]},
	{"id": "fish_duoi", "weight": 12, "difficulty": 0.7, "motion": "sinker", "size": [40, 150], "rarity": 1, "where": ["sea"], "weather": "rain"},
	{"id": "fish_hong", "weight": 14, "difficulty": 0.6, "motion": "smooth", "size": [25, 70], "rarity": 1, "where": ["sea"], "seasons": ["fall"]},
	{"id": "fish_chim_den", "weight": 30, "difficulty": 0.5, "motion": "smooth", "size": [20, 50], "rarity": 0, "where": ["sea"], "seasons": ["winter"]},
	{"id": "fish_nham", "weight": 12, "difficulty": 0.75, "motion": "dart", "size": [60, 160], "rarity": 1, "where": ["sea", "whale_cave"], "hours": [18, 26]},
	{"id": "fish_tom_hum", "weight": 4, "difficulty": 0.85, "motion": "sinker", "size": [20, 50], "rarity": 2, "where": ["sea", "whale_cave"], "seasons": ["winter"], "hours": [18, 26]},
	# Hang Ông (story MQ32): the sea cave under the mine. Cá Mặt Trăng is its legend.
	{"id": "fish_mat_trang", "weight": 2, "difficulty": 0.98, "motion": "smooth", "size": [80, 180], "rarity": 2, "where": ["whale_cave"], "seasons": ["fall", "winter"], "hours": [18, 26], "legend": true},
	# The bay off the farm's shore (Đảo đá, the pier).
	{"id": "fish_dia", "weight": 30, "difficulty": 0.4, "motion": "smooth", "size": [12, 30], "rarity": 0, "where": ["bay"], "seasons": ["spring"]},
	{"id": "fish_doi", "weight": 30, "difficulty": 0.45, "motion": "dart", "size": [20, 50], "rarity": 0, "where": ["bay"], "seasons": ["summer"]},
	{"id": "fish_bon", "weight": 14, "difficulty": 0.6, "motion": "sinker", "size": [20, 50], "rarity": 1, "where": ["bay"], "seasons": ["fall", "winter"]},
	# Bãi Nam's surf and the river mouth (vịnh Vĩnh Hy). Cá Chình Bông is the river mouth's legend
	# (story 6.4): summer nights only.
	{"id": "fish_duc", "weight": 40, "difficulty": 0.3, "motion": "dart", "size": [12, 30], "rarity": 0, "where": ["surf"]},
	{"id": "fish_nuc", "weight": 40, "difficulty": 0.35, "motion": "smooth", "size": [12, 28], "rarity": 0, "where": ["surf"], "seasons": ["summer", "fall"]},
	{"id": "fish_song", "weight": 28, "difficulty": 0.45, "motion": "smooth", "size": [18, 40], "rarity": 0, "where": ["surf"], "seasons": ["summer"]},
	{"id": "fish_be", "weight": 14, "difficulty": 0.65, "motion": "dart", "size": [30, 80], "rarity": 1, "where": ["surf"], "seasons": ["fall", "winter"]},
	{"id": "fish_mo", "weight": 10, "difficulty": 0.7, "motion": "sinker", "size": [25, 60], "rarity": 1, "where": ["surf"], "hours": [6, 12]},
	{"id": "fish_bop", "weight": 5, "difficulty": 0.85, "motion": "dart", "size": [60, 150], "rarity": 2, "where": ["surf"], "weather": "rain"},
	{"id": "fish_dua", "weight": 35, "difficulty": 0.4, "motion": "sinker", "size": [25, 60], "rarity": 0, "where": ["estuary"], "hours": [16, 26]},
	{"id": "fish_kinh", "weight": 40, "difficulty": 0.3, "motion": "smooth", "size": [8, 20], "rarity": 0, "where": ["estuary"], "seasons": ["spring", "summer"]},
	{"id": "fish_bong_cat", "weight": 40, "difficulty": 0.25, "motion": "smooth", "size": [6, 16], "rarity": 0, "where": ["estuary", "surf"]},
	{"id": "fish_chem", "weight": 12, "difficulty": 0.7, "motion": "dart", "size": [40, 120], "rarity": 1, "where": ["estuary"], "seasons": ["summer", "fall", "winter"]},
	{"id": "fish_chinh_bong", "weight": 2, "difficulty": 0.97, "motion": "sinker", "size": [120, 200], "rarity": 2, "where": ["estuary"], "seasons": ["summer"], "hours": [20, 26], "legend": true},
	# EP02 "Rạn sâu": the deep reef off Bãi Nam (levels 6-10, after the story) brings variants
	# of the legends back, one per level ("reef": the least reef level, "variant_of": the legend).
	{"id": "fish_mu_vang", "weight": 3, "difficulty": 0.9, "motion": "dart", "size": [60, 140], "rarity": 2, "where": ["surf"], "reef": 6, "variant_of": "fish_mu"},
	{"id": "fish_bop_bac", "weight": 3, "difficulty": 0.92, "motion": "dart", "size": [80, 170], "rarity": 2, "where": ["surf"], "reef": 7, "variant_of": "fish_bop", "weather": "rain"},
	{"id": "fish_tra_dau_bien", "weight": 2, "difficulty": 0.94, "motion": "sinker", "size": [140, 300], "rarity": 2, "where": ["surf"], "reef": 8, "variant_of": "fish_tra_dau", "seasons": ["fall", "winter"]},
	{"id": "fish_mat_trang_ran", "weight": 2, "difficulty": 0.97, "motion": "smooth", "size": [90, 200], "rarity": 2, "where": ["surf"], "reef": 9, "variant_of": "fish_mat_trang", "hours": [18, 26]},
	{"id": "fish_chinh_bong_sau", "weight": 1, "difficulty": 0.98, "motion": "sinker", "size": [140, 240], "rarity": 2, "where": ["surf"], "reef": 10, "variant_of": "fish_chinh_bong", "hours": [20, 26]},
]
## "where": the waters a fish lives in: "river" (the farm's rivers, the creek behind Bãi Đá), "bay" (the
## sea off the farm and the ferry landing), "pond" (village pond),
## "falls" (the pool under the forest waterfall), "sea" (round Hòn Nghê, Bãi Đá), "islet" (round the islet; every river fish
## lives there too), "surf" (Bãi Nam), "estuary" (the river mouth), "whale_cave" (Hang Ông).
## Default: river and pond.
## "legend": one of the six legendary fish (story 6.4).
## "reef": bites only once the Bãi Nam reef is at that level or more (EP02; roll_fish `reef`).
## The sword by tier (GameState.tool_power("kiem")): name, icon, damage per hit on the
## mine's creatures.
const SWORD_TIERS := [["Kiếm rỉ", 74, 3], ["Kiếm đồng", 75, 5], ["Kiếm sắt", 76, 8], ["Kiếm vàng", 78, 12],
	["Kiếm tinh kim", 167, 22]]

## The minerals and mine loot on the collection page ("Khoáng & chiến lợi phẩm"):
## where each comes from. Finds are counted in Progress.found.
const MINERALS := [
	{"id": "copper_ore", "from": "Mạch đồng, mỏ tầng 1+"},
	{"id": "coal", "from": "Vỉa than, mỏ tầng 1+"},
	{"id": "quartz", "from": "Đá thạch anh, tầng 4+"},
	{"id": "iron_ore", "from": "Mạch sắt, Hang Băng (tầng 26+)"},
	{"id": "amethyst", "from": "Mạch thạch anh tím, tầng 8+"},
	{"id": "gold_ore", "from": "Mạch vàng, Hang Lửa (tầng 51+)"},
	{"id": "tinh_kim_ore", "from": "Mạch tinh kim, Hang Cổ (tầng 76+)"},
	{"id": "hoang_ngoc", "from": "Mạch đá quý, tầng 6+"},
	{"id": "ngoc_thach", "from": "Mạch đá quý, Hang Băng"},
	{"id": "lam_ngoc", "from": "Mạch đá quý, tầng 30+"},
	{"id": "luc_bao", "from": "Mạch đá quý, Hang Lửa"},
	{"id": "hong_ngoc", "from": "Mạch đá quý, tầng 56+"},
	{"id": "kim_cuong", "from": "Mạch đá quý, Hang Cổ (hiếm), Mắt đá"},
	{"id": "vo_bo", "from": "Bọ hang, khu Đá Ong"},
	{"id": "canh_doi", "from": "Dơi, dơi băng, dơi lửa"},
	{"id": "to_nhen", "from": "Nhện hang, nhện cổ"},
	{"id": "chat_nhon", "from": "Slime băng, Hang Băng"},
	{"id": "lan_tinh", "from": "Ma trơi lạnh, ma trơi"},
	{"id": "vay_ran", "from": "Rắn nham, Hang Lửa"},
	{"id": "tinh_chat_ma", "from": "Bóng ma, Hang Cổ"},
	{"id": "nanh_chan_tinh", "from": "Chằn Tinh, tầng 25"},
	{"id": "vay_thuong_luong", "from": "Thuồng Luồng Băng, tầng 50"},
	{"id": "nanh_hoa_xa", "from": "Hỏa Xà, tầng 75"},
	{"id": "ngoc_ho_ly", "from": "Hồ Tinh Chín Đuôi, tầng 100"},
]
const RARITY_NAMES := ["Thường", "Hiếm", "Huyền thoại"]
const RARITY_COLORS := [Color("e9d3a4"), Color("7ec8ff"), Color("ffd24a")]


static var _icons: Dictionary = {}


static func get_item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


static func get_item_name(id: String) -> String:
	if id == "kiem":
		return _sword_tier()[0]
	if id in TIERED_TOOLS and GameState.tool_power(id) >= 2:
		return "%s %s" % [get_item(id).name, TIER_NAMES[mini(GameState.tool_power(id), TIER_NAMES.size() - 1)]]
	return get_item(id).get("name", id)


## What an upgraded hoe, can, axe or pickaxe does now, for its tooltip and the smith's
## message ("" for the plain tool and anything else). Charged swings: FarmTools.line_length.
static func tool_text(id: String) -> String:
	var power := GameState.tool_power(id)
	if not id in TIERED_TOOLS or power < 2:
		return ""
	var span := 1 + 2 * (power - 1)
	match id:
		"hoe":
			return "Giữ nút dùng để cuốc tới %d ô một lần" % span
		"watering_can":
			return "Giữ nút dùng để tưới tới %s · chứa %d nước" % [
				"vùng 3x3" if power >= 5 else "%d ô" % span, GameState.can_capacity()]
	return "Mỗi nhát tính %d" % power


## Swords, daggers, hammers and the bow: what hits the mine's creatures.
static func is_weapon(id: String) -> bool:
	return get_item(id).has("weapon")


static func weapon_damage(id: String) -> int:
	return _sword_tier()[2] if id == "kiem" else get_item(id).get("damage", 0)


## A weapon's kind, damage, cooldown, crit chance and knockback (WEAPON_KINDS).
static func weapon_stats(id: String) -> Dictionary:
	var out: Dictionary = WEAPON_KINDS[get_item(id).get("weapon", "sword")].duplicate()
	out.kind = get_item(id).get("weapon", "sword")
	out.damage = weapon_damage(id)
	out.range = get_item(id).get("range", 1)
	return out


## What eating it does: "+40 máu · Phòng thủ +2 (3 giờ)".
static func food_text(id: String) -> String:
	var d := get_item(id)
	if d.get("heart", false):
		return "+10 máu tối đa"
	var parts: Array[String] = []
	if d.has("health"):
		parts.append("+%d máu" % d.health)
	elif d.get("energy", 0) > 0:
		parts.append("+%d thể lực" % d.energy)
	if d.has("buff"):
		var b: Array = d.buff
		parts.append("%s +%d%s (%s)" % [BUFFS[b[0]].name, b[1], BUFFS[b[0]].unit, _minutes_text(b[2])])
	return " · ".join(parts)


static func _minutes_text(minutes: int) -> String:
	if minutes >= 24 * 60 and minutes % (24 * 60) == 0:
		return "%d ngày" % (minutes / (24 * 60))
	return "%d giờ" % (minutes / 60) if minutes % 60 == 0 else "%d phút" % minutes


## "armor", "ring" or "" (not worn).
static func equip_slot(id: String) -> String:
	return get_item(id).get("equip", "")


## One line about a weapon, armour or ring for tooltips and the Trang bị page.
static func gear_text(id: String) -> String:
	if is_weapon(id):
		var w := weapon_stats(id)
		return "%s · sát thương %d · hồi %.2fs · chí mạng %d%%" % [w.name, w.damage, w.cooldown, roundi(w.crit * 100)]
	var d := get_item(id)
	if d.get("equip", "") == "armor":
		return "Giáp · phòng thủ %d" % d.defense
	if d.get("equip", "") == "ring":
		return "Nhẫn · %s" % d.get("info", "")
	return ""


static func _sword_tier() -> Array:
	return SWORD_TIERS[clampi(GameState.tool_power("kiem"), 1, SWORD_TIERS.size()) - 1]


static func get_type(id: String) -> String:
	return get_item(id).get("type", "")


## Sell price with the player's profession bonuses.
## Sell price of one item of quality q (professions included).
static func sell_price(id: String, q := 0) -> int:
	return roundi(get_item(id).get("sell", 0) * QUALITY_MULT[q] * Progress.sell_bonus(id))


## Fish, crops and forage come in normal, silver and gold.
static func has_quality(id: String) -> bool:
	return get_type(id) in [TYPE_FISH, TYPE_CROP, TYPE_FORAGE] or id in ["sua_bo", "sua_de"] \
		or id in MachineDB.AGEABLE or id in ["duong_thot_not", "ca_kho", "trai_say", "nam_say"]


## "Cá rô" or "Cá rô (Vàng)".
static func quality_name(id: String, q: int) -> String:
	return get_item_name(id) + (" (%s)" % QUALITY_NAMES[q] if q > 0 else "")


## A fish's quality: how big it is for its kind, a perfect fight and the Fishing level.
static func fish_quality(id: String, size_cm: int, perfect: bool, level: int) -> int:
	var f := get_fish(id)
	var span: float = maxf(1.0, f.size[1] - f.size[0])
	var score := clampf((size_cm - f.size[0]) / span, 0.0, 1.0)
	score += (PERFECT_BONUS if perfect else 0.0) + FISH_LEVEL_BONUS * level
	return 2 if score >= FISH_GOLD else (1 if score >= FISH_SILVER else 0)


## A harvested crop's quality by Farming level: gold 2% + 3% a level, silver twice that (max 75%).
static func crop_quality(rng: RandomNumberGenerator, level: int) -> int:
	var gold := 0.02 + 0.03 * level
	var roll := rng.randf()
	return 2 if roll < gold else (1 if roll < gold + minf(gold * 2.0, 0.75) else 0)


## Forage quality by Foraging level: gold 3% a level, silver 5% a level; botanists find only gold.
static func forage_quality(rng: RandomNumberGenerator, level: int, botanist: bool) -> int:
	if botanist:
		return 2
	var roll := rng.randf()
	return 2 if roll < 0.03 * level else (1 if roll < 0.08 * level else 0)


static func is_stackable(id: String) -> bool:
	return get_type(id) != TYPE_TOOL


static func in_season(crop: String, season: String) -> bool:
	return season in CROPS[crop].seasons


static func season_names(crop: String) -> String:
	var names: Array[String] = []
	for s: String in CROPS[crop].seasons:
		names.append(GameTime.season_name(s))
	return ", ".join(names)


static func is_rod(id: String) -> bool:
	return RODS.has(id)


static func get_icon(id: String) -> Texture2D:
	# The sword's icon follows its tier: cached per icon index.
	var idx: int = _sword_tier()[1] if id == "kiem" else get_item(id).get("icon", 0)
	var key := "kiem:%d" % idx if id == "kiem" else id
	if not _icons.has(key):
		var tex := AtlasTexture.new()
		tex.atlas = ICON_SHEET
		tex.region = Rect2((idx % 8) * 16, (idx / 8) * 16, 16, 16)
		_icons[key] = tex
	return _icons[key]


## Anything that turns up in ItemDB.FORAGE (shells too): counted for the collection.
static func is_forage(id: String) -> bool:
	return forage_ids().has(id)


## Every forage item with where and when it turns up: id -> {"regions": [...], "seasons": [...]}.
static func forage_ids() -> Dictionary:
	var out := {}
	for region: String in FORAGE:
		for season: String in FORAGE[region]:
			for e: Array in FORAGE[region][season]:
				var rec: Dictionary = out.get(e[0], {"regions": [], "seasons": []})
				if not region in rec.regions:
					rec.regions.append(region)
				var ss: Array = ["spring", "summer", "fall", "winter"] if season == "all" else [season]
				for s2: String in ss:
					if not s2 in rec.seasons:
						rec.seasons.append(s2)
				out[e[0]] = rec
	return out


static func is_mineral(id: String) -> bool:
	return MINERALS.any(func(m: Dictionary) -> bool: return m.id == id)


## reach 0..1: how far out the bobber landed. Far casts make rarer fish more likely
## (uncommon x2, rare x3 at full reach).
## season / weather / hour: when the line is in (empty / -1: any). Fish keep to their
## season, weather ("rain": rain or snow, "sun") and hours [from, to) (to may pass 24).
## If nothing fits right now, any fish of the place bites, so no water is ever empty.
static func roll_fish(rng: RandomNumberGenerator, reach := 0.0, place := "river", season := "", weather := "",
		hour := -1.0, max_difficulty := 1.0, reef := 0, level := FishingDB.MAX_LEVEL) -> Dictionary:
	var here := FISH.filter(func(f: Dictionary) -> bool: return lives_in(f, place) and f.get("reef", 0) <= reef)
	if max_difficulty < 1.0: # a beginner's rod: only the small, easy fish bite
		var easy := here.filter(func(f: Dictionary) -> bool: return f.difficulty <= max_difficulty)
		if easy.is_empty():
			here.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.difficulty < b.difficulty)
			easy = [here[0]]
		here = easy
	var pool := here.filter(func(f: Dictionary) -> bool: return fish_active(f, season, weather, hour))
	if pool.is_empty():
		pool = here
	var total := 0.0
	for f in pool:
		total += _fish_weight(f, reach, level)
	var roll := rng.randf() * total
	for f in pool:
		roll -= _fish_weight(f, reach, level)
		if roll <= 0.0:
			return f
	return pool[0]


## Islet waters also hold every river fish; fish without "where" live in rivers and ponds.
static func lives_in(f: Dictionary, place: String) -> bool:
	var where: Array = f.get("where", ["river", "pond"])
	return place in where or (place == "islet" and "river" in where)


static func fish_active(f: Dictionary, season: String, weather: String, hour: float) -> bool:
	if season != "" and f.has("seasons") and not season in f.seasons:
		return false
	if weather != "" and f.has("weather") and (f.weather == "rain") != (weather in ["rain", "snow"]):
		return false
	if hour >= 0.0 and f.has("hours"):
		var h := fmod(hour, 24.0)
		var from: float = f.hours[0]
		var to: float = f.hours[1]
		if not ((h >= from and h < to) or (to > 24.0 and h < to - 24.0)):
			return false
	return true


## When a fish bites, e.g. "Xuân, Thu · trời mưa · 18h–2h" or "quanh năm".
static func fish_when(f: Dictionary) -> String:
	var parts: Array[String] = []
	parts.append(", ".join(f.seasons.map(func(s: String) -> String: return GameTime.SEASON_NAMES[s]))
		if f.has("seasons") else "quanh năm")
	if f.has("weather"):
		parts.append("trời mưa" if f.weather == "rain" else "trời nắng")
	if f.has("hours"):
		parts.append("%dh–%dh" % [f.hours[0], int(f.hours[1]) % 24])
	return " · ".join(parts)


## A fish's chance in the roll: its weight, less for fish beyond the Fishing `level`'s reach
## (FishingDB.weight), more for the rarer ones on a long cast (`reach`).
static func _fish_weight(f: Dictionary, reach: float, level := FishingDB.MAX_LEVEL) -> float:
	return FishingDB.weight(f, level) * (1.0 + reach * f.rarity * FishingDB.RARE_PULL)


static func get_fish(id: String) -> Dictionary:
	for f in FISH:
		if f.id == id:
			return f
	return {}


static func roll_fish_size(id: String, rng: RandomNumberGenerator, reach := 0.0) -> int:
	var f := get_fish(id)
	if f.is_empty():
		return 0
	# Bias toward the middle of the range; big ones are rarer. Far casts shift the roll up.
	var t := (rng.randf() + rng.randf()) * 0.5
	t = lerpf(t, 1.0 - (1.0 - t) * (1.0 - t), reach)
	return roundi(lerpf(f.size[0], f.size[1], t))


## Rough weight of a fish of this length (grams ~ 0.012 x cm^3).
static func fish_weight_kg(size_cm: int) -> float:
	return 0.012 * pow(size_cm, 3.0) / 1000.0
