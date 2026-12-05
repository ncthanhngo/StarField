class_name DecorCatalog
extends RefCounted
## LimeZu decoration sprites copied by tools/import_limezu_assets.sh.
## Paths are listed explicitly (no directory scanning) so they also work in exported builds.

const DIR := "res://assets/limezu/"

## [file, weight, trunk width px]
const TREES := [
	["trees/tree_1.png", 4, 14], ["trees/tree_13.png", 4, 14], ["trees/tree_49.png", 3, 14],
	["trees/tree_16.png", 2, 14], ["trees/tree_52.png", 1, 14], ["trees/tree_7.png", 2, 14],
	["trees/tree_4.png", 1, 14], ["trees/tree_97.png", 2, 10], ["trees/tree_99.png", 2, 10],
	["trees/tree_157.png", 1, 18], ["trees/tree_145.png", 2, 10], ["trees/tree_147.png", 2, 10],
	["trees/tree_170.png", 2, 6], ["trees/tree_171.png", 2, 6], ["trees/tree_207.png", 3, 8],
	["trees/tree_213.png", 3, 8], ["trees/tree_231.png", 2, 8], ["trees/tree_254.png", 2, 10],
	["trees/tree_258.png", 2, 10],
]
const BUSHES := ["decor/bush_1.png", "decor/bush_3.png", "decor/bush_18.png", "decor/bush_19.png",
	"decor/bush_20.png", "decor/bush_22.png", "decor/bush_23.png"]
const FLOWERS := ["decor/flower_pink.png", "decor/flower_red.png", "decor/flower_white.png",
	"decor/flower_yellow.png", "decor/flower_light_blue.png", "decor/flower_sunflower.png"]
const TUFTS := ["decor/tuft_1.png", "decor/tuft_2.png", "decor/tuft_5.png", "decor/tuft_6.png",
	"decor/tuft_7.png", "decor/sprout_1.png", "decor/sprout_2.png", "decor/sprout_3.png", "decor/sprout_4.png"]
const REEDS := ["decor/tuft_2.png", "decor/tuft_6.png", "decor/tuft_7.png"]
const GRASS_PATCHES := ["decor/grass_patch_8.png", "decor/grass_patch_9.png", "decor/grass_patch_10.png",
	"decor/grass_patch_11.png", "decor/grass_patch_12.png", "decor/grass_patch_13.png"]
const ROCKS := ["decor/rock_2.png", "decor/rock_3.png", "decor/rock_5.png", "decor/rock_6.png",
	"decor/rock_7.png", "decor/rock_8.png"]
const MUSHROOMS := ["decor/mushrooms_1.png", "decor/mushrooms_2.png", "decor/mushrooms_3.png",
	"decor/mushrooms_5.png", "decor/moss.png"]
const LOGS := ["decor/stump.png", "decor/log_pile.png"]

const FENCE := {
	"top_left": "fence/top_left.png", "top_middle": "fence/top_middle.png", "top_right": "fence/top_right.png",
	"middle_left": "fence/middle_left.png", "middle_right": "fence/middle_right.png",
	"bottom_left": "fence/bottom_left.png", "bottom_middle": "fence/bottom_middle.png",
	"bottom_right": "fence/bottom_right.png",
}

static var _cache: Dictionary = {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load(DIR + file)
	return _cache[file]


static func pick(list: Array, rng: RandomNumberGenerator) -> String:
	return list[rng.randi() % list.size()]


static func pick_tree(rng: RandomNumberGenerator) -> Array:
	var total := 0
	for t in TREES:
		total += t[1]
	var roll := rng.randi_range(1, total)
	for t in TREES:
		roll -= t[1]
		if roll <= 0:
			return t
	return TREES[0]
