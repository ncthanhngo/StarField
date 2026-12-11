class_name LongHaiDB
extends RefCounted
## Thị trấn Long Hải: the bus from the village's west gate (opens with its story chapter).
## Later parts of the town (market, shops, post office, townsfolk) add their numbers here.

const BUS_CHAPTER := 2 # Hạ năm 1 ("Biển và hang"); the bus runs from the morning it opens
const FARE := 50 # each way
const BUS_HOURS := [7, 19] # boarding, at both stops
const SIZE := Vector2i(40, 26) # = the layout pictures' size
const NOT_YET := "Tấm biển xe buýt đã bạc màu: \"Tuyến Vĩnh Hy – Long Hải tạm ngưng\". Bà con nói huyện sắp cho chạy lại."

const MARKET_MULT := 1.15 # what the district market pays over the village's shipping price
const SELL_TYPES: Array[String] = [ItemDB.TYPE_CROP, ItemDB.TYPE_FISH, ItemDB.TYPE_FORAGE]


## What the market pays for one `id` of quality `q` (professions included in ItemDB.sell_price).
static func sell_price(id: String, q: int) -> int:
	return roundi(ItemDB.sell_price(id, q) * MARKET_MULT)

# --- the post office: a parcel a week to mother, her answer two days later --------------------
const POST_FEE := 30
const POST_DAYS := 2 # her letter comes this many days after the parcel
const POST_HOURS := [8, 17]
## What she sends back, in turn (parcel number 1, 2, ...); "gold" is money, the rest bag items.
const MOM_GIFTS: Array[Dictionary] = [{"che_shan": 2}, {"keo_lac": 5}, {"cauliflower_seed": 5}, {"ginger_tea": 3}, {"gold": 300}]
## Her words, one %s each for what was sent: reserved until the story brings her past out
## (stat mom_story), warm after. Keyed by tier, then kind of item.
const MOM_LINES := {
	"reserved": {
		"crop": "Mẹ nhận được %s con gửi rồi. Con lo giữ sức khỏe, đừng làm quá sức nhé.",
		"fish": "Mẹ nhận được %s con gửi rồi, tươi lắm. Con nhớ ăn uống đủ bữa.",
		"other": "Mẹ nhận được %s rồi. Mẹ vẫn khỏe, con đừng lo.",
	},
	"warm": {
		"crop": "Mẹ nhận được %s con trồng, ăn mà nhớ vườn nhà ông Bảy. Mẹ sẽ về thăm làng sớm thôi.",
		"fish": "Mẹ nhận được %s con câu, ngon như hồi ông Bảy dắt mẹ ra sông. Gửi lời hỏi thăm bà con trong làng nhé.",
		"other": "Mẹ nhận được %s rồi, cảm ơn con đã nhớ tới mẹ. Cầm món quà mà mẹ thấy gần làng hơn.",
	},
}


## Mother's answer to parcel "mom:<n>:<item>" (Progress.post): her words by what came and how far
## the story is, and a little something from Hà Nội (MOM_GIFTS in turn).
static func mom_letter(id: String) -> Dictionary:
	var n := maxi(int(id.get_slice(":", 1)), 1)
	var item := id.get_slice(":", 2)
	var tier := "warm" if Progress.stat_value("mom_story") > 0 else "reserved"
	var kind: String = {ItemDB.TYPE_CROP: "crop", ItemDB.TYPE_FISH: "fish"}.get(ItemDB.get_type(item), "other")
	return {"from": "Mẹ", "items": MOM_GIFTS[(n - 1) % MOM_GIFTS.size()].duplicate(),
		"text": MOM_LINES[tier][kind] % ItemDB.get_item_name(item).to_lower()}
