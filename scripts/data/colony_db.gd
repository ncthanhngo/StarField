class_name ColonyDB
extends RefCounted
## The bat colony in the farm's cave (story 6.2, TR5 "Đàn dơi"): level 0 (a few bats left) to 5.
## Hải surveys the cave with the player from SURVEY_DAY (story MQ09); after that the forge sells
## the bat box and the general store the fruit-tree saplings. The colony reaches level 1
## FIRST_DAYS after the box goes up once FIRST_TREES fruit trees are planted; every level after
## takes a season: on the first morning of a season it gains one if the box is up and the farm
## has planted trees_for(level) fruit trees (Progress.stats "trees_planted"). It never loses a
## level. State: Progress.colony. There are no chemical sprays in the game, so the story's
## "no pesticide" rule always holds.

const SURVEY_DAY := 36 # Hạ 8, year 1
const FIRST_DAYS := 7
const FIRST_TREES := 3
const MAX_LEVEL := 5
## What each level brings (quest page, the roost).
const PERKS := ["Còn vài con dơi.",
	"Mỗi tuần vào hang lấy phân dơi một lần (bón cho cây lớn thêm một ngày).",
	"Dơi thụ phấn ban đêm: thanh long đậu trái.",
	"Dơi mang hạt về: dưới hang có trái rừng; hoàng hôn đàn dơi bay ra.",
	"Phân dơi tốt (cây lớn thêm hai ngày).",
	"Dơi tìm ra ngách sâu nối hang với mỏ tầng 40."]
const SHORTCUT_FLOOR := 40
const DRAGON_FRUIT_LEVEL := 2
const GUANO_DAYS := 7 # the roost is gleaned once a week

## Hải's survey (MQ09), told the first time the player comes in from SURVEY_DAY.
const SURVEY_LINES := [
	["hai", "Hang này từng có cả nghìn con. Tôi đếm được hơn chục."],
	["hai", "Dơi bỏ đi vì cây trái quanh đồi bị chặt, người ta phun thuốc diệt sâu. Không còn gì ăn."],
	["hai", "Treo một cái hộp dơi trong hang, trồng ba cây ăn trái quanh nhà, đừng phun thuốc. Một tuần là chúng quay lại."],
	["hai", "Dơi thụ phấn cho thanh long ban đêm. Cô Mai có bán hom, Ông Lực rèn được hộp dơi."],
]


## Fruit trees the farm needs for the colony to grow from `level` to the next.
static func trees_for(level: int) -> int:
	return FIRST_TREES + level * 2


## Guano and wild fruit the roost gives on a visit (once a week) at `level`: {item: count}.
static func gleaning(level: int) -> Dictionary:
	var out := {}
	if level >= 4:
		out["phan_doi_tot"] = 1 + (level - 4)
	elif level >= 1:
		out["phan_doi"] = 1 + level / 2
	if level >= 3:
		out["sim_rung"] = 2
	return out


## Days a dose of `fertilizer` adds to a growing crop.
static func growth_days(fertilizer: String) -> int:
	return {"phan_doi": 1, "phan_doi_tot": 2}.get(fertilizer, 0)
