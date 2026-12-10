class_name OrchardDB
extends RefCounted
## Fruit trees and beehives on the farm (Orchard). A young tree from the general store (on
## sale once story chapter OPEN_CHAPTER is done) needs the 8 cells round it free, grows for
## GROW_DAYS and then bears up to MAX_FRUIT fruit, one more each morning of its season. Fruit
## gets a quality step better each year the tree has been grown (gold at most). A beehive
## gives honey every HIVE_DAYS days outside winter, more with grown fruit trees nearby.

const OPEN_CHAPTER := 4
const GROW_DAYS := 28
const MAX_FRUIT := 3
const YEAR_DAYS := 112
## tree -> fruit item, season it bears in, row in fruit_trees.png (tools/year2_world_art.gd).
const TREES := {
	"vai": {"fruit": "vai", "season": "summer", "row": 0},
	"nhan": {"fruit": "nhan", "season": "summer", "row": 1},
	"xoai": {"fruit": "xoai", "season": "summer", "row": 2},
	"buoi": {"fruit": "buoi", "season": "fall", "row": 3},
	"hong": {"fruit": "hong", "season": "fall", "row": 4},
	"quat": {"fruit": "quat", "season": "winter", "row": 5},
	# Dragon fruit climbs a post and flowers at night: it bears only once the bats pollinate it.
	"thanh_long": {"fruit": "thanh_long", "season": "summer", "row": 6, "bats": ColonyDB.DRAGON_FRUIT_LEVEL},
}
const SAPLINGS := ["cay_vai", "cay_nhan", "cay_xoai", "cay_buoi", "cay_hong", "cay_quat"]
const HIVE_DAYS := 4
const HIVE_RANGE := 4 # cells: grown fruit trees this near add honey
const HIVE_MAX_BONUS := 2


## The sapling item that grows into `tree`.
static func sapling_of(tree: String) -> String:
	for id: String in SAPLINGS + ["hom_thanh_long"]:
		if ItemDB.get_item(id).get("tree", "") == tree:
			return id
	return ""


static func tree_of(sapling: String) -> String:
	return ItemDB.get_item(sapling).get("tree", "")


## Sprite frame 0 young, 1 growing, 2 grown, 3 in fruit.
static func stage(age: int, fruit: int) -> int:
	if age < GROW_DAYS / 3:
		return 0
	if age < GROW_DAYS:
		return 1
	return 3 if fruit > 0 else 2


## Quality of a grown tree's fruit: one step for each full year since it was grown.
static func fruit_quality(age: int) -> int:
	return clampi((age - GROW_DAYS) / YEAR_DAYS, 0, 2)
