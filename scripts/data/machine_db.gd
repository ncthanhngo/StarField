class_name MachineDB
extends RefCounted
## Processing machines (crafted, set down like other placeables) and the cellar's aging
## casks. Hold an input in hand and press the action button on a free machine: it takes the
## input and gives the product after `days` mornings; the action button then takes it out.
## A product keeps the quality of what went in. Casks (only in the cellar) take an AGEABLE
## product and raise its quality one step every AGE_DAYS, up to hảo hạng (q 3), the only
## way to get it.

const FRUIT: Array[String] = ["vai", "nhan", "xoai", "buoi", "hong", "quat", "strawberry", "melon", "wild_berry", "sim_rung"]
const MUSHROOMS: Array[String] = ["forest_mushroom", "nam_meo", "moc_nhi", "nam_linh_chi"]

## machine -> {"days", "rules": [[inputs: Array (item ids, or "fish" for any fish), count, product]],
## optional "fuel": [item, count] taken from the bag with each load}
const MACHINES := {
	"chum_mam": {"days": 7, "rules": [[["fish"], 3, "nuoc_mam"]]},
	"vo_ruou": {"days": 5, "rules": [[FRUIT, 2, "ruou_trai"], [["corn"], 2, "ruou_bap"]]},
	"noi_duong": {"days": 2, "rules": [[["sugarcane"], 3, "duong_thot_not"]]},
	"lo_say": {"days": 1, "rules": [[["fish"], 3, "ca_kho"], [FRUIT, 3, "trai_say"], [MUSHROOMS, 3, "nam_say"]]},
	"may_pho_mai": {"days": 3, "rules": [[["sua_bo"], 1, "pho_mai"], [["sua_de"], 1, "pho_mai_de"]]},
	"lo_nung": {"days": 1, "fuel": ["coal", 1],
		"rules": [[["copper_ore"], 5, "copper_bar"], [["iron_ore"], 5, "iron_bar"], [["gold_ore"], 5, "gold_bar"]]},
}
const CASK := "thung_u"
const AGEABLE: Array[String] = ["ruou_trai", "ruou_bap", "pho_mai", "pho_mai_de", "nuoc_mam"]
const AGE_DAYS := 14
const BEST_Q := 3


static func is_machine(id: String) -> bool:
	return MACHINES.has(id) or id == CASK


## What `machine` makes from `item`: {"count", "out", "days"}, or {} if it does not take it.
static func rule_for(machine: String, item: String) -> Dictionary:
	if machine == CASK:
		return {"count": 1, "out": item, "days": AGE_DAYS} if item in AGEABLE else {}
	for r: Array in MACHINES[machine].rules:
		if item in r[0] or ("fish" in r[0] and ItemDB.get_type(item) == ItemDB.TYPE_FISH):
			return {"count": r[1], "out": r[2], "days": MACHINES[machine].days}
	return {}


## "3 cá → Nước mắm (7 ngày)" lines for a machine's tooltip.
static func rules_text(machine: String) -> String:
	if machine == CASK:
		return "Rượu, phô mai, nước mắm: lên một bậc chất lượng mỗi %d ngày, tới Hảo hạng." % AGE_DAYS
	var parts: Array[String] = []
	for r: Array in MACHINES[machine].rules:
		var what := "cá" if "fish" in r[0] else "trái cây" if r[0] == FRUIT else "nấm" if r[0] == MUSHROOMS \
			else ItemDB.get_item_name(r[0][0]).to_lower()
		parts.append("%d %s → %s" % [r[1], what, ItemDB.get_item_name(r[2])])
	var fuel: Array = MACHINES[machine].get("fuel", [])
	var plus := " (+%d %s)" % [fuel[1], ItemDB.get_item_name(fuel[0]).to_lower()] if not fuel.is_empty() else ""
	return "%s%s (%d ngày)." % [", ".join(parts), plus, MACHINES[machine].days]
