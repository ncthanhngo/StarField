class_name CallDB
extends RefCounted
## The mother's phone calls (story: Liên, in Hà Nội). A call rings when the player goes to bed
## on or after its day, from FROM_HOUR on; going to bed earlier moves it to the next evening
## (MQ10: never missed). Heard calls: Progress.calls_heard (id -> day). A call may teach a family
## memory (MemoryDB id in "memory") or need one first ("needs").

const FROM_HOUR := 20.0
const CALLER := "Mẹ (điện thoại)"

## {"id", "day" (absolute day it can ring from), "text", optional "memory", "needs", "unless"
## (a Progress stat: not when it is above zero), "after" (a stat: only once it is), "stat" (added
## when heard)}.
const CALLS := [
	{"id": "first_night", "day": 1,
		"text": "\"Con đang ở đâu? ... Làng Vĩnh Hy? Sao con lại lên đó?\" Mẹ im lặng rất lâu, rồi chỉ nói: \"Ngủ sớm đi con.\" Rồi cúp máy."},
	{"id": "bat_cave", "day": 40, "memory": "bat_cave_call",
		"text": "Mẹ hỏi chuyện ăn uống, chuyện mưa nắng, rồi buột miệng: \"Cái hang dơi trên đồi còn không con?\" Bạn chưa từng kể với mẹ về hang dơi."},
	{"id": "the_photo", "day": 69, "needs": "photo",
		"text": "\"Ừ. Ông Bảy là ông ngoại con.\" Mẹ nói vậy, rồi không nói gì thêm nữa."},
	{"id": "tet_2", "day": 113,
		"text": "\"Chúc con năm mới.\" Mẹ ngập ngừng: \"Con... cho mẹ gửi lời hỏi thăm Ông Lực.\" Lần đầu mẹ nhắc tới một người trong làng."},
	{"id": "mom_far", "day": 183, "unless": "mom_story", "stat": "mom_story",
		"text": "\"Trung Thu mẹ chưa về được.\" Rồi mẹ kể, giọng rất nhỏ: ông ngoại có giấu một chiếc hộp sắt trong hang dơi, sau tảng đá ở ngách trong. \"Con vào đó ban ngày, đừng làm động đàn dơi.\""},
	{"id": "cleared", "day": 216, "after": "grandfather_cleared",
		"text": "Mẹ nghe bạn kể hết buổi họp ở đình. Rất lâu sau mẹ mới nói: \"Cảm ơn con. Ông ngoại về nhà rồi.\""},
]


## The first call that may ring tonight (on `day` at `hour`), or {}.
static func due(day: int, hour: float, heard: Dictionary, memories: Dictionary) -> Dictionary:
	if hour < FROM_HOUR and hour >= 6.0:
		return {}
	for c: Dictionary in CALLS:
		if heard.has(c.id) or day < c.day:
			continue
		if c.has("needs") and not memories.has(c.needs):
			continue
		if c.has("unless") and Progress.stat_value(c.unless) > 0 or c.has("after") and Progress.stat_value(c.after) == 0:
			continue
		return c
	return {}
