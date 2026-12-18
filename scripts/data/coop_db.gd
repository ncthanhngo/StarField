class_name CoopDB
extends RefCounted
## The jobs players do together when they meet out of their farms (CoopNet, through Plaza):
## the seine net at Bãi Nam (kéo lưới rùng) and the đình's daily board (việc làng hôm nay).

## Kéo lưới rùng: 2–4 players at the net on Bãi Nam pull in rhythm (the bả trạo lane, one
## round). Each one's fish grow with the crew and the strokes everyone hit; once a day each.
const SEINE_ZONE := "bai_nam"
const SEINE_CELL := Vector2i(10, 18) # the net's stakes on Bãi Nam's wet sand (zone cells)
const SEINE_CREW := Vector2i(2, 4)
const SEINE_GOLD := 80 # each puller's pay from the village co-op
const SEINE_WAIT := 30.0 # seconds the leader waits for everyone's strokes once the pull starts
const SEINE_MAX_DIFFICULTY := 0.6 # a seine brings in the shoal fish, not the fighters


## Fish for each puller: the strokes all of them hit, more for a bigger crew (1 to 12).
static func seine_share(total_hits: int, crew: int) -> int:
	crew = maxi(crew, 1)
	return clampi(roundi(total_hits * (1.0 + 0.25 * (crew - 1)) / crew / 2.0), 1, 12)


## Việc làng hôm nay: one job a real day on the đình's board, given from the bag while at least
## BOARD_MIN players stand in the village together; done when the goal is in from BOARD_MIN or
## more of them, and everyone who gave gets the pay once. The server keeps the sums (cl_*).
const BOARD_ZONE := "town"
const BOARD_MIN := 2
const BOARD_PER_CALL := 100
const TASKS := [
	{"id": "lan_cho", "name": "Dựng lán chợ phiên", "item": "wood", "goal": 80, "gold": 250,
		"info": "Cột kèo cho lán chợ phiên cuối tuần."},
	{"id": "ke_da", "name": "Kè đá bờ sông", "item": "stone", "goal": 80, "gold": 250,
		"info": "Kè lại đoạn bờ lở trước bến ghe."},
	{"id": "ben_luoi", "name": "Bện lưới cho ghe làng", "item": "fiber", "goal": 60, "gold": 250,
		"info": "Xơ cỏ bện thành lưới mới cho mùa cá."},
	{"id": "mam_com", "name": "Mâm cơm ngày hội", "type": "crop", "goal": 30, "gold": 300,
		"info": "Nông sản nấu mâm cơm chung cho cả làng."},
	{"id": "chuong_dinh", "name": "Đúc lại chuông đình", "item": "copper_ore", "goal": 40, "gold": 350,
		"info": "Quặng đồng đúc chuông mới cho đình."},
]


## The job on the board on real day `day` (days since 1970, the server's count).
static func task(day: int) -> Dictionary:
	return TASKS[posmod(day, TASKS.size())]
