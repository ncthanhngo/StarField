class_name LookDB
extends RefCounted
## The player's look, picked on the character screen when a new game starts (GameState.look).
## Every part is a layer of the LimeZu Character Generator (assets/limezu/character/, copied
## by tools/import_limezu_assets.sh) chosen by number: skin (body sheet), eyes, hair style and
## its colour, outfit and its colour, and an accessory with its colour. The nón lá is drawn
## in code (PlayerLook). PlayerLook stacks the layers into the player's sheet.

const DIR := "res://assets/limezu/character/"
## Body sheets kept (the pack's numbering), light to dark.
const SKINS := [2, 3, 7, 5, 1, 4]
const EYES := 7
## Hair styles 1..29 in HAIR_COLORS colours each (the last three in one fewer).
const HAIR_STYLES := 29
const HAIR_COLORS := 7
const HAIR_SHORT := [27, 28, 29]
## Outfits that suit a village (the pack's numbering) -> how many colours each comes in.
const OUTFITS := {1: 10, 2: 4, 3: 4, 4: 3, 10: 5, 11: 4, 12: 3, 13: 4, 14: 5, 17: 3, 18: 4, 21: 4, 23: 4,
	24: 4, 29: 4, 33: 3}
## Accessories: id -> [name, colours]. "non_la" is drawn by PlayerLook, the rest are pack layers.
const ACCESSORIES := {"": ["Không", 1], "non_la": ["Nón lá", 1], "snapback": ["Mũ lưỡi trai", 6],
	"detective_hat": ["Mũ phớt", 3], "beanie": ["Mũ len", 5], "glasses": ["Kính", 6],
	"backpack": ["Ba lô", 10], "mustache": ["Ria mép", 5], "beard": ["Râu quai nón", 5]}

const DEFAULT := {"char": "", "skin": 2, "eyes": 1, "hair": 4, "hair_color": 2, "outfit": 23, "outfit_color": 1, "acc": "non_la",
	"acc_color": 1}

## The rows of the character screen: key in the look, label.
const ROWS := [["char", "Nhân vật"], ["skin", "Màu da"], ["eyes", "Màu mắt"], ["hair", "Kiểu tóc"], ["hair_color", "Màu tóc"],
	["outfit", "Bộ đồ"], ["outfit_color", "Màu đồ"], ["acc", "Phụ kiện"], ["acc_color", "Màu phụ kiện"]]


## What row `key` picks from for this look (numbers, or accessory ids).
static func choices(look: Dictionary, key: String) -> Array:
	match key:
		"char": # "" = built from the layers below; else a whole-sheet character (TRIAL)
			return SheetCharacters.available()
		"skin":
			return SKINS
		"eyes":
			return range(1, EYES + 1)
		"hair":
			return range(1, HAIR_STYLES + 1)
		"hair_color":
			return range(1, HAIR_COLORS + (0 if look.hair in HAIR_SHORT else 1))
		"outfit":
			return OUTFITS.keys()
		"outfit_color":
			return range(1, OUTFITS[look.outfit] + 1)
		"acc":
			return ACCESSORIES.keys()
	return range(1, ACCESSORIES[look.acc][1] + 1) # acc_color


## A full look from `look`: missing keys get defaults, choices that do not exist the first.
static func normalized(look: Dictionary) -> Dictionary:
	var out := DEFAULT.duplicate()
	out.merge(look, true)
	for row: Array in ROWS: # in order, so a colour is checked after its style
		var list := choices(out, row[0])
		if not out[row[0]] in list:
			out[row[0]] = list[0]
	return out


## The look with row `key` stepped by `dir` (wrapping).
static func stepped(look: Dictionary, key: String, dir: int) -> Dictionary:
	var out := look.duplicate()
	var list := choices(out, key)
	out[key] = list[posmod(list.find(out[key]) + dir, list.size())]
	return normalized(out)


## A random look.
static func random(rng: RandomNumberGenerator) -> Dictionary:
	var out := DEFAULT.duplicate()
	for row: Array in ROWS:
		var list := choices(out, row[0])
		out[row[0]] = list[rng.randi() % list.size()]
	return normalized(out)


## The text a row shows: the accessory's name, else "n/N" ("-" when there is nothing to pick).
static func label(look: Dictionary, key: String) -> String:
	if key == "acc":
		return ACCESSORIES[look.acc][0]
	if key == "char":
		return SheetCharacters.CHARS[look.char].name if SheetCharacters.has(look.char) else "Tùy chỉnh"
	var list := choices(look, key)
	if list.size() == 1:
		return "-"
	return "%d/%d" % [list.find(look[key]) + 1, list.size()]


## The layer files of a look, bottom to top (the nón lá is not a file).
static func layers(look: Dictionary) -> Array[String]:
	var out: Array[String] = [DIR + "body_%d.png" % look.skin, DIR + "eyes_%d.png" % look.eyes,
		DIR + "outfit_%d_%d.png" % [look.outfit, look.outfit_color],
		DIR + "hair_%d_%d.png" % [look.hair, look.hair_color]]
	if look.acc != "" and look.acc != "non_la":
		out.append(DIR + "acc_%s_%d.png" % [look.acc, look.acc_color])
	return out
