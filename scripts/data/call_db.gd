class_name CallDB
extends RefCounted
## The mother's phone calls (story: Liên, in Hà Nội). A call rings when the player goes to bed
## on or after its day, from FROM_HOUR on; going to bed earlier moves it to the next evening
## (MQ10: never missed). Heard calls: Progress.calls_heard (id -> day). A call may teach a family
## memory (MemoryDB id in "memory") or need one first ("needs").

const FROM_HOUR := 20.0
const CALLER := "Mẹ (điện thoại)"

## {"id", "day" (absolute day it can ring from), "text", optional "memory", "needs"}.
const CALLS := [
	{"id": "first_night", "day": 1,
		"text": "\"Con đang ở đâu? ... Làng Gành? Sao con lại lên đó?\" Mẹ im lặng rất lâu, rồi chỉ nói: \"Ngủ sớm đi con.\" Rồi cúp máy."},
	{"id": "bat_cave", "day": 40, "memory": "bat_cave_call",
		"text": "Mẹ hỏi chuyện ăn uống, chuyện mưa nắng, rồi buột miệng: \"Cái hang dơi trên đồi còn không con?\" Bạn chưa từng kể với mẹ về hang dơi."},
	{"id": "the_photo", "day": 69, "needs": "photo",
		"text": "\"Ừ. Ông Bảy là ông ngoại con.\" Mẹ nói vậy, rồi không nói gì thêm nữa."},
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
		return c
	return {}
