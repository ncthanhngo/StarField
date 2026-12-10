class_name MemoryDB
extends RefCounted
## "Ký ức gia đình" (story TR1): seven pieces of the family's past, each from a thing or a
## person (story pillar 4), never from narration. A piece is a keepsake found somewhere (a mine
## chest, the attic, the bat cave) and shown to someone who knows it, or a phone call.
## State: Progress.memories (id -> day). Keepsakes are ItemDB type "keepsake": not sold, not given.
##
## Memory: {"id", "title", "item" (keepsake, or "" for a call), "found" (where, for the quest
## page), "show_to" (villager id who explains it, or ""), "line" (what they say), "mine" (floor
## whose chest holds the keepsake, 0 if not in the mine), optional "after" (memory id: the chest
## holds it only once that one is known)}.

const MEMORIES := [
	{"id": "helmet", "title": "Chữ B.T.", "item": "mu_tho_mo", "mine": 10, "found": "Rương tầng 10 của mỏ",
		"show_to": "chu_tu", "line": "Ông Lực xoay chiếc mũ trong tay rất lâu, ngón cái miết lên hai chữ khắc. \"Của ông Bảy đấy. Ông Bảy Thiếc, cai mỏ ngày trước.\" Ông đặt mũ xuống, không nói gì thêm."},
	{"id": "bat_cave_call", "title": "Câu hỏi của mẹ", "item": "", "mine": 0, "found": "Cuộc gọi của mẹ, mùa Hạ",
		"show_to": "", "line": "Mẹ hỏi bâng quơ: \"Cái hang dơi trên đồi còn không con?\" Bạn chưa từng kể với mẹ về hang dơi."},
	{"id": "notebook_1", "title": "Sổ tay thợ mỏ, quyển 1", "item": "so_tay_1", "mine": 40, "found": "Rương tầng 40 của mỏ",
		"show_to": "chu_tu", "line": "\"Nét chữ ông Bảy. Mốc an toàn nào ông cũng ghi, tới từng tấc.\" Ông Lực gấp sổ lại, trả cho bạn: \"Cháu giữ lấy.\""},
	{"id": "photo", "title": "Tấm ảnh trên gác", "item": "anh_cu", "mine": 0, "found": "Gác nhà, mùa Thu",
		"show_to": "", "line": "Một cô gái mười chín tuổi đứng trước chính căn nhà này, cạnh một ông già cầm mũ thợ mỏ. Cô gái là mẹ. Nông trại là nhà ông ngoại."},
	{"id": "notebook_2", "title": "Sổ tay thợ mỏ, quyển 2", "item": "so_tay_2", "mine": 80, "found": "Rương tầng 80 của mỏ",
		"show_to": "chu_tu", "line": "\"Chủ mỏ ép đào vượt mốc, ông Bảy không ký.\" Ông Lực đọc đi đọc lại một trang. \"Lời ông tự ghi thì chưa đủ, cháu ạ. Phải có giấy tờ có chữ ký.\""},
	{"id": "letter", "title": "Lá thư không gửi", "item": "thu_ong_bay", "mine": 0, "found": "Hộp sắt trong hang dơi",
		"show_to": "", "line": "\"Ba không cãi vì ba không có gì trong tay. Nhưng ba đã giấu bản vẽ gốc ở chỗ sâu nhất.\""},
	{"id": "mine_map", "title": "Bản vẽ mỏ gốc", "item": "ban_ve_mo", "mine": 120, "after": "letter", "found": "Tầng sâu nhất của mỏ",
		"show_to": "ong_ba", "line": "Bà Thào trải bản vẽ lên bàn, dò tới chữ ký ở góc. \"Lệnh đào vượt mốc. Chữ ký chủ mỏ.\" Bà ngẩng lên: \"Ba mươi năm rồi, cháu.\""},
]


static func count() -> int:
	return MEMORIES.size()


static func get_memory(id: String) -> Dictionary:
	for m: Dictionary in MEMORIES:
		if m.id == id:
			return m
	return {}


## The memory whose keepsake is `item`, or {}.
static func by_item(item: String) -> Dictionary:
	for m: Dictionary in MEMORIES:
		if m.item == item and item != "":
			return m
	return {}


## The keepsake in the chest of mine floor `n`, or "".
static func mine_keepsake(n: int) -> String:
	for m: Dictionary in MEMORIES:
		if m.mine == n and (not m.has("after") or Progress.memories.has(m.after)):
			return m.item
	return ""
