extends RefCounted
## Item icons from index 88 on (fish, crops, forage, gems), drawn from parameter tables
## instead of one hand-drawn branch per item. Called by tools/generate_art.gd.

const P := preload("res://tools/art_palette.gd")
const FIRST := 88

## Fish icons 88..117 (ItemDB order). shape: fish (default), eel, shrimp, ray, lobster, flat.
## body / belly colours, rx / ry body radii, marks: spots, stripes, whiskers, red_fins, dorsal.
const FISH := [
	{"body": "6a7a8a", "belly": "c8ccd4", "rx": 6.0, "ry": 2.5, "marks": ["whiskers"]}, # cá lăng
	{"body": "8a96a0", "belly": "e0e4e8", "rx": 5.5, "ry": 3.0, "marks": ["whiskers"]}, # cá ba sa
	{"body": "b8c4cc", "belly": "eef2f4", "rx": 3.0, "ry": 1.8}, # cá linh
	{"body": "b0b8c0", "belly": "e8ecef", "rx": 4.5, "ry": 3.0, "marks": ["red_fins"]}, # cá he
	{"body": "a0a8a8", "belly": "dce0dc", "rx": 5.0, "ry": 3.5}, # cá mè
	{"body": "8a6a40", "belly": "c8a870", "shape": "eel", "len": 9}, # cá chạch
	{"body": "8a6a2a", "belly": "d8b050", "shape": "eel", "len": 12}, # lươn
	{"body": "4a7ab0", "belly": "9ac0e0", "shape": "shrimp"}, # tôm càng xanh
	{"body": "3e4650", "belly": "8a949e", "rx": 6.5, "ry": 3.8, "marks": ["dorsal", "whiskers"]}, # cá hô
	{"body": "5a6a5a", "belly": "a8b0a0", "rx": 4.5, "ry": 3.2, "marks": ["stripes"]}, # cá rô phi
	{"body": "8a9478", "belly": "d0d4c0", "rx": 5.0, "ry": 2.8}, # cá trôi
	{"body": "a8b0bc", "belly": "e0e4ea", "rx": 6.0, "ry": 2.6, "marks": ["spots"]}, # cá thát lát
	{"body": "e0603a", "belly": "f4b870", "rx": 5.0, "ry": 3.2, "marks": ["dorsal"]}, # cá chép đỏ
	{"body": "7a8a6a", "belly": "e8b0a0", "rx": 5.0, "ry": 2.6, "marks": ["spots"]}, # cá hồi suối
	{"body": "3e5a3a", "belly": "8aa070", "shape": "eel", "len": 13}, # cá chình
	{"body": "c8a830", "belly": "f0e090", "rx": 3.5, "ry": 2.0}, # cá niên
	{"body": "7a6248", "belly": "b8a080", "rx": 4.0, "ry": 2.2, "marks": ["spots"]}, # cá kèo
	{"body": "6a5438", "belly": "b8a078", "rx": 5.0, "ry": 3.0, "marks": ["spots", "stripes"]}, # cá bống tượng
	{"body": "d4d8dc", "belly": "f4f6f8", "rx": 4.2, "ry": 4.2}, # cá chim trắng
	{"body": "586068", "belly": "9aa2aa", "rx": 6.8, "ry": 3.8, "marks": ["whiskers", "dorsal"]}, # cá tra dầu
	{"body": "2a3e6a", "belly": "c8d0dc", "rx": 6.0, "ry": 3.2, "marks": ["dorsal"]}, # cá ngừ
	{"body": "8aa8c0", "belly": "e4eef4", "rx": 3.0, "ry": 1.4}, # cá cơm
	{"body": "6a6458", "belly": "a8a090", "shape": "ray"}, # cá đuối
	{"body": "d04848", "belly": "f0a8a0", "rx": 5.0, "ry": 3.2, "marks": ["dorsal"]}, # cá hồng
	{"body": "3a3a44", "belly": "7a7a86", "rx": 4.2, "ry": 4.2}, # cá chim đen
	{"body": "6a7888", "belly": "d8dce0", "rx": 6.5, "ry": 2.6, "marks": ["dorsal"]}, # cá nhám
	{"body": "b84a30", "belly": "e8905a", "shape": "lobster"}, # tôm hùm
	{"body": "7a7a4a", "belly": "c8c49a", "rx": 4.5, "ry": 3.0, "marks": ["spots"]}, # cá dìa
	{"body": "7a8a9a", "belly": "d8dee4", "rx": 5.5, "ry": 2.6, "marks": ["stripes"]}, # cá đối
	{"body": "8a7458", "belly": "c8b494", "shape": "flat"}, # cá bơn
]

## Crops (ItemDB.CROPS order from row 8): seed icons, then produce icons, after the fish.
## plant: how the growing plant looks (vine on a stake, head, root, bush, cane);
## fruit: the produce shape (pod, long, bumpy, bottle, leafy, curd, bulb, nut, tuber, chili, stalk).
const CROPS := [
	{"id": "green_bean", "plant": "vine", "fruit": "pod", "col": "5cae3a"},
	{"id": "bok_choy", "plant": "head", "fruit": "leafy", "col": "6cc04a"},
	{"id": "garlic", "plant": "root", "fruit": "bulb", "col": "f0e8dc"},
	{"id": "cauliflower", "plant": "head", "fruit": "curd", "col": "f4f0dc"},
	{"id": "chili", "plant": "bush", "fruit": "chili", "col": "d83020"},
	{"id": "cucumber", "plant": "vine", "fruit": "long", "col": "3f8a3a"},
	{"id": "bitter_melon", "plant": "vine", "fruit": "bumpy", "col": "8ccc5a"},
	{"id": "peanut", "plant": "root", "fruit": "nut", "col": "c89a5a"},
	{"id": "sweet_potato", "plant": "root", "fruit": "tuber", "col": "a0486a"},
	{"id": "gourd", "plant": "vine", "fruit": "bottle", "col": "a8c878"},
	{"id": "sugarcane", "plant": "cane", "fruit": "stalk", "col": "7a5a8a"},
	{"id": "napa_cabbage", "plant": "head", "fruit": "leafy", "col": "d8e8a0"},
]
const CROP_SEED_FIRST := 118 # seeds 118..129, produce 130..141
const STEM := Color("4a8a2a")
const GEM_FIRST := 152 # hoàng ngọc .. kim cương (ItemDB order)
const GEMS := ["f2b830", "4aa870", "4aa8f0", "1e9a4a", "d8283a", "e8f4ff"]
const FORAGE_FIRST := 142 # rau má .. sao biển (ItemDB order)
const FORAGE := ["rau_ma", "mang_tre", "sim_rung", "nam_meo", "qua_tram", "nam_linh_chi", "hoa_mai", "moc_nhi",
	"rong_bien", "sao_bien"]

var g # the generator (tools/generate_art.gd), untyped: --script cannot use class_name


func _init(generator) -> void:
	g = generator


func count() -> int:
	return _year2().FIRST + _year2().count()


var _mine_art: RefCounted
var _year2_art: RefCounted


## Icons of the two-year content (artifacts, fruit trees, barn produce) after the mine's.
func _year2() -> RefCounted:
	if _year2_art == null:
		_year2_art = load("res://tools/year2_item_art.gd").new(g)
	return _year2_art


## Icons of the deep mine (gear, food, loot) after the gems.
func _mine() -> RefCounted:
	if _mine_art == null:
		_mine_art = load("res://tools/mine_item_art.gd").new(g)
	return _mine_art


func draw_icon(c: Image, idx: int) -> void:
	var i := idx - FIRST
	if i < FISH.size():
		_fish(c, FISH[i])
	elif idx < CROP_SEED_FIRST + CROPS.size():
		_seed_packet(c, Color(CROPS[idx - CROP_SEED_FIRST].col))
	elif idx < CROP_SEED_FIRST + CROPS.size() * 2:
		_produce(c, CROPS[idx - CROP_SEED_FIRST - CROPS.size()])
	elif idx < FORAGE_FIRST + FORAGE.size():
		_forage(c, FORAGE[idx - FORAGE_FIRST])
	elif idx < GEM_FIRST + GEMS.size():
		_gem(c, Color(GEMS[idx - GEM_FIRST]), idx - GEM_FIRST)
	elif idx >= _year2().FIRST:
		_year2().draw(c, idx - _year2().FIRST)
	elif idx >= _mine().FIRST:
		_mine().draw(c, idx - _mine().FIRST)


func has_crop(id: String) -> bool:
	return CROPS.any(func(k: Dictionary) -> bool: return k.id == id)


# --- gems --------------------------------------------------------------------

## A cut gem: round, oval, square or diamond outline with a light facet and a glint.
func _gem(c: Image, col: Color, k: int) -> void:
	var dark := col.darkened(0.35)
	match k % 3 if k < 5 else 3:
		0:
			g._disc(c, 8, 8.5, 5, dark)
			g._disc(c, 7.5, 8, 4, col)
		1:
			g._ellipse(c, 8, 8.5, 4, 5.5, dark)
			g._ellipse(c, 7.5, 8, 3, 4.5, col)
		2:
			g._rect(c, 3, 4, 10, 9, dark)
			g._rect(c, 4, 5, 8, 7, col)
		3: # diamond: a brilliant, flat top and a point below
			for y in range(4, 14):
				var w := 6 - absi(y - 6) if y < 7 else 13 - y
				g._rect(c, 8 - w, y, w * 2, 1, col if y < 7 else col.darkened(0.12))
			g._line(c, 3, 7, 12, 7, dark)
	g._rect(c, 5, 6, 2, 2, col.lightened(0.5))
	g._px(c, 10, 11, col.lightened(0.3))


# --- forage ------------------------------------------------------------------

func _forage(c: Image, id: String) -> void:
	match id:
		"rau_ma": # round pennywort leaves on thin stalks
			for p: Vector2 in [Vector2(5, 6), Vector2(11, 6), Vector2(8, 9), Vector2(5, 11), Vector2(11, 11)]:
				g._line(c, 8, 15, int(p.x), int(p.y), STEM)
			for p: Vector2 in [Vector2(5, 6), Vector2(11, 6), Vector2(8, 9), Vector2(5, 11), Vector2(11, 11)]:
				g._disc(c, p.x, p.y, 2.4, P.LEAF)
				g._px(c, int(p.x), int(p.y), P.LEAF_DARK)
		"mang_tre": # bamboo shoot: layered sheaths
			for k in 5:
				g._ellipse(c, 8, 13 - k * 2.2, 4.5 - k * 0.8, 2.2, Color("c8a050") if k % 2 == 0 else Color("a07a3a"))
			g._px(c, 8, 2, Color("e8d090"))
		"sim_rung": # purple myrtle berries on a twig
			g._line(c, 3, 3, 12, 12, P.WOOD)
			for p: Vector2 in [Vector2(5, 8), Vector2(8, 6), Vector2(10, 9), Vector2(7, 11), Vector2(12, 6)]:
				g._disc(c, p.x, p.y, 1.9, Color("6a2a6a"))
				g._px(c, int(p.x) - 1, int(p.y) - 1, Color("b070b0"))
		"nam_meo", "moc_nhi": # wood ear fungus: dark ruffled ears
			var col := Color("6a3a2a") if id == "nam_meo" else Color("2e2228")
			g._ellipse(c, 6, 8, 4, 4.5, col)
			g._ellipse(c, 10.5, 10, 4, 3.5, col.lightened(0.12))
			g._ellipse(c, 6, 8, 2, 2.5, col.darkened(0.3))
			g._px(c, 10, 9, col.lightened(0.35))
		"qua_tram": # canarium olives
			for p: Vector2 in [Vector2(6, 9), Vector2(10, 8)]:
				g._ellipse(c, p.x, p.y, 2.8, 4, Color("4a5a2a"))
				g._px(c, int(p.x) - 1, int(p.y) - 2, Color("8a9a5a"))
			g._line(c, 6, 4, 10, 3, P.WOOD)
		"nam_linh_chi": # glossy red-brown fan of reishi
			g._ellipse(c, 8, 8, 6.5, 4.5, Color("8a2a1a"))
			g._ellipse(c, 8, 7, 5, 3, Color("b84a2a"))
			g._ellipse(c, 8, 6, 3, 1.4, Color("e8a050"))
			g._rect(c, 7, 11, 2, 4, Color("6a2a1a"))
		"hoa_mai": # yellow apricot blossoms on a dark branch
			g._line(c, 2, 14, 13, 3, Color("4a3028"))
			for p: Vector2 in [Vector2(5, 10), Vector2(9, 6), Vector2(11, 10)]:
				for d: Vector2 in [Vector2(0, -1.6), Vector2(1.6, 0), Vector2(0, 1.6), Vector2(-1.6, 0)]:
					g._disc(c, p.x + d.x, p.y + d.y, 1.2, Color("f2c230"))
				g._px(c, int(p.x), int(p.y), Color("c86a20"))
		"rong_bien": # wavy seaweed strands
			for k in 3:
				for y in range(3, 15):
					g._px(c, 4 + k * 3 + roundi(sin(y * 0.7 + k) * 1.2), y, Color("4a7a3a") if k != 1 else Color("6a8a3a"))
					g._px(c, 5 + k * 3 + roundi(sin(y * 0.7 + k) * 1.2), y, Color("2e5a2a"))
		"sao_bien": # orange starfish
			for a in 5:
				var dir := Vector2.UP.rotated(a * TAU / 5.0)
				for r in range(0, 7):
					g._disc(c, 8 + dir.x * r, 8.5 + dir.y * r, 1.8 - r * 0.2, Color("e0702a"))
			g._disc(c, 8, 8.5, 2.2, Color("f0904a"))
			g._px(c, 8, 8, Color("f8d0a0"))


# --- crops -------------------------------------------------------------------

func _seed_packet(c: Image, col: Color) -> void:
	g._rect(c, 3, 2, 10, 12, Color("e8d9b0"))
	g._rect(c, 3, 2, 10, 2, col)
	g._disc(c, 8, 9, 3, col)
	g._px(c, 7, 8, col.lightened(0.4))


## The produce icon, centred in 16x16.
func _produce(c: Image, k: Dictionary) -> void:
	_fruit(c, k.fruit, Color(k.col), Vector2(8, 8), 1.0)


## Draws one fruit of a shape at `at`; s scales it (1 = icon, ~0.5 = on the plant).
func _fruit(c: Image, shape: String, col: Color, at: Vector2, s: float) -> void:
	var dark := col.darkened(0.3)
	var hi := col.lightened(0.35)
	match shape:
		"pod":
			for k in 3:
				g._ellipse(c, at.x - 3 * s + k * 3 * s, at.y + (k - 1) * 1.5 * s, 1.4 * s + 0.3, 4.5 * s, col if k != 1 else dark)
		"long":
			g._ellipse(c, at.x, at.y, 2.2 * s + 0.4, 6 * s, col)
			g._ellipse(c, at.x - 0.8 * s, at.y - 1 * s, 0.8 * s + 0.2, 4 * s, hi)
		"bumpy":
			g._ellipse(c, at.x, at.y, 2.6 * s + 0.4, 6 * s, col)
			for y in range(int(at.y - 5 * s), int(at.y + 5 * s), 2):
				g._px(c, int(at.x - s), y, hi)
				g._px(c, int(at.x + s), y + 1, dark)
		"bottle":
			g._disc(c, at.x, at.y + 2.5 * s, 4.2 * s + 0.4, col)
			g._disc(c, at.x, at.y - 2.5 * s, 2.6 * s + 0.4, col)
			g._px(c, int(at.x - s), int(at.y + 2 * s), hi)
			g._rect(c, int(at.x), int(at.y - 6 * s), 1, 2, P.WOOD)
		"leafy":
			g._ellipse(c, at.x, at.y + s, 5 * s + 0.4, 6 * s, col)
			g._ellipse(c, at.x, at.y + 3 * s, 3 * s, 3 * s, Color("f4f4e8"))
			g._line(c, int(at.x), int(at.y - 4 * s), int(at.x), int(at.y + 5 * s), hi)
		"curd":
			g._ellipse(c, at.x, at.y + 2 * s, 6 * s + 0.4, 4 * s, P.LEAF_DARK)
			g._disc(c, at.x, at.y, 4 * s + 0.4, col)
			for p: Vector2 in [Vector2(-1.5, -1), Vector2(1.5, 0), Vector2(0, 1.5)]:
				g._px(c, int(at.x + p.x * s), int(at.y + p.y * s), col.darkened(0.12))
		"bulb":
			g._disc(c, at.x, at.y + 2 * s, 4.5 * s + 0.4, col)
			g._line(c, int(at.x), int(at.y - 6 * s), int(at.x), int(at.y - 2 * s), P.LEAF)
			g._line(c, int(at.x - 2 * s), int(at.y + 2 * s), int(at.x - 2 * s), int(at.y + 5 * s), col.darkened(0.15))
			g._line(c, int(at.x + 2 * s), int(at.y + 2 * s), int(at.x + 2 * s), int(at.y + 5 * s), col.darkened(0.15))
		"nut":
			for k in 2:
				var o := Vector2(-2 + k * 4, -1 + k * 2) * s
				g._ellipse(c, at.x + o.x, at.y + o.y, 2.2 * s + 0.3, 3.5 * s, col)
				g._px(c, int(at.x + o.x), int(at.y + o.y), dark)
		"tuber":
			g._ellipse(c, at.x, at.y, 5.5 * s + 0.4, 3 * s + 0.4, col)
			g._px(c, int(at.x - 2 * s), int(at.y - s), hi)
			g._line(c, int(at.x + 5 * s), int(at.y), int(at.x + 7 * s), int(at.y + s), dark)
		"chili":
			g._line(c, int(at.x - 2 * s), int(at.y - 5 * s), int(at.x + 2 * s), int(at.y + 5 * s), col)
			g._line(c, int(at.x - 1 * s), int(at.y - 5 * s), int(at.x + 3 * s), int(at.y + 4 * s), col)
			g._px(c, int(at.x - 2 * s), int(at.y - 6 * s), P.LEAF)
		"stalk":
			for k in 2:
				var x := int(at.x - 2 * s + k * 4 * s)
				g._rect(c, x, int(at.y - 7 * s), maxi(1, int(2 * s)), int(14 * s), col if k == 0 else col.lightened(0.15))
				for y in range(int(at.y - 4 * s), int(at.y + 7 * s), maxi(2, int(4 * s))):
					g._px(c, x, y, Color("e8d890"))


## Growing (stage 2) and ripe (stage 3) plants; stages 0-1 are shared seeds and sprouts.
func draw_crop(c: Image, id: String, stage: int) -> void:
	var k: Dictionary = CROPS.filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	var col := Color(k.col)
	var ripe := stage == 3
	match k.plant:
		"vine":
			g._line(c, 12, 1, 12, 15, P.WOOD)
			g._line(c, 8, 3, 8, 15, STEM)
			for y in [3, 6, 9, 12]:
				g._ellipse(c, 6, y, 2.2, 1.3, P.LEAF)
				g._ellipse(c, 10, y + 1, 2.2, 1.3, P.LEAF_DARK)
			if ripe:
				_fruit(c, k.fruit, col.lightened(0.1), Vector2(5, 10), 0.6)
				_fruit(c, k.fruit, col.lightened(0.1), Vector2(10, 6), 0.6)
		"head":
			g._ellipse(c, 4, 11, 3, 2.2, P.LEAF_DARK)
			g._ellipse(c, 12, 11, 3, 2.2, P.LEAF_DARK)
			g._ellipse(c, 8, 10 if ripe else 11, 4 if ripe else 3, 4 if ripe else 3, P.LEAF)
			if ripe:
				_fruit(c, k.fruit, col, Vector2(8, 10), 0.6)
		"root":
			for x in [5, 8, 11]:
				g._line(c, x, 13, x + (x - 8) / 2, 5, P.LEAF if x != 8 else P.LEAF_DARK)
			g._ellipse(c, 8, 7, 3, 2, P.LEAF)
			if ripe:
				_fruit(c, k.fruit, col, Vector2(8, 12), 0.6)
		"bush":
			g._disc(c, 8, 9, 5.5, P.LEAF_DARK)
			g._disc(c, 7, 8, 4, P.LEAF)
			if ripe:
				for p: Vector2 in [Vector2(5, 9), Vector2(10, 7), Vector2(9, 12)]:
					_fruit(c, k.fruit, col, p, 0.35)
		"cane":
			var top := 1 if ripe else 6
			for x in [5, 8, 11]:
				g._rect(c, x, top + (x % 2), 2, 15 - top - (x % 2), col if ripe else STEM)
				g._line(c, x, top + 3, x - 3, top + 6, P.LEAF)
				g._line(c, x + 1, top + 2, x + 4, top + 5, P.LEAF_DARK)


func _fish(c: Image, f: Dictionary) -> void:
	var body := Color(f.body)
	var belly := Color(f.belly)
	var marks: Array = f.get("marks", [])
	match f.get("shape", "fish"):
		"eel":
			var n: int = f.len
			for k in n:
				var x := 2 + k
				var y := 8 + roundi(sin(k * 0.8) * 2.0)
				g._rect(c, x, y - 1, 1, 3, body)
				g._px(c, x, y + 1, belly)
			g._px(c, 2, 7 + roundi(sin(0.0) * 2.0), P.OUTLINE)
		"shrimp":
			for k in 6:
				g._disc(c, 4 + k * 1.6, 8 + sin(k * 0.6) * 2.0, 2.2 - k * 0.2, body if k % 2 == 0 else belly)
			g._line(c, 3, 6, 0, 2, body)
			g._line(c, 4, 6, 6, 1, body)
			g._line(c, 12, 10, 14, 13, belly)
			g._px(c, 3, 7, P.OUTLINE)
		"ray":
			g._ellipse(c, 8, 7, 6.5, 4.0, body)
			g._ellipse(c, 8, 7.5, 4.0, 2.2, belly)
			g._line(c, 8, 11, 9, 15, body)
			g._px(c, 6, 5, P.OUTLINE)
			g._px(c, 10, 5, P.OUTLINE)
		"lobster":
			g._ellipse(c, 8, 9, 2.5, 5, body)
			g._disc(c, 4, 4, 2.2, body)
			g._disc(c, 12, 4, 2.2, body)
			g._line(c, 6, 6, 4, 5, body)
			g._line(c, 10, 6, 12, 5, body)
			for y in [8, 10, 12]:
				g._rect(c, 6, y, 5, 1, belly)
			g._rect(c, 6, 14, 5, 1, body)
		"flat":
			g._ellipse(c, 8, 8, 6.0, 4.5, body)
			g._ellipse(c, 8, 8.5, 4.5, 3.0, belly)
			for p: Vector2i in [Vector2i(6, 7), Vector2i(10, 9), Vector2i(8, 10)]:
				g._px(c, p.x, p.y, body.darkened(0.3))
			g._px(c, 4, 6, P.OUTLINE)
			g._px(c, 5, 5, P.OUTLINE)
		_:
			var rx: float = minf(f.rx, 5.5) # 16 px: room for the tail
			var ry: float = f.ry
			var tail_w := clampi(roundi(rx * 0.6), 2, 4)
			var cx := clampf(15.0 - tail_w - rx, rx + 1.5, 7.5) # big fish shift right to fit
			g._ellipse(c, cx, 8, rx, ry, body)
			g._ellipse(c, cx, 8 + ry * 0.45, rx - 1, maxf(1.0, ry * 0.4), belly)
			var tail_x := int(cx + rx) - 1
			var tail_col := Color("d04030") if "red_fins" in marks else body.darkened(0.15)
			for x in range(tail_x, mini(tail_x + tail_w, 16)):
				var h := x - tail_x + 1
				g._rect(c, x, 8 - h, 1, h * 2 + 1, tail_col)
			if "dorsal" in marks:
				g._line(c, int(cx - 2), int(8 - ry), int(cx + 2), int(8 - ry - 2), body.darkened(0.25))
			if "stripes" in marks:
				for x in range(int(cx - rx + 3), int(cx + rx - 1), 2):
					g._rect(c, x, int(8 - ry + 1), 1, int(ry), body.darkened(0.3))
			if "spots" in marks:
				for p: Vector2i in [Vector2i(-2, -1), Vector2i(1, 0), Vector2i(3, -1), Vector2i(0, -2)]:
					g._px(c, int(cx) + p.x, 8 + p.y, body.darkened(0.4))
			if "red_fins" in marks:
				g._px(c, int(cx), int(8 + ry), Color("d04030"))
			var eye_x := int(cx - rx) + 1
			g._px(c, eye_x, 7, P.OUTLINE)
			if "whiskers" in marks:
				g._line(c, eye_x, 9, eye_x, 12, body.darkened(0.4))
				g._line(c, eye_x + 1, 10, eye_x + 2, 12, body.darkened(0.4))
