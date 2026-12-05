class_name ShopInterior
extends Zone
## Inside one of the town's shops: shelves on the back wall, a counter across the room.
## The keeper (TownDB "keeper") stands behind its left half during their shop hours:
## facing that part of the counter talks to them (`talk`); the cash box on the right half
## opens the shop window (`register`). Other villagers who drop in stand by the door.
## Leaving through the door at the bottom returns to the town street.

const SHEET: Texture2D = preload("res://assets/sprites/shop_inside.png")
const ROOM := Vector2(192, 144)
const FLOOR := [Rect2i(16, 32, 160, 96), Rect2i(80, 128, 32, 16)]
const COUNTER := Rect2i(48, 64, 96, 16)

var shop_id := ""
var talk: Interactable
var register: Interactable
var keeper_spot := Vector2.ZERO # world
var guest_spot := Vector2.ZERO # world


func _init(id: String) -> void:
	shop_id = id
	super("shop_" + id)
	entry_spot = position + Vector2(96, 120)
	keeper_spot = position + Vector2(72, 58)
	guest_spot = position + Vector2(44, 110)


func _ready() -> void:
	var frame := AtlasTexture.new()
	frame.atlas = SHEET
	frame.region = Rect2(Vector2(TownArea.SHOP_FRAMES.find(shop_id) * ROOM.x, 0), ROOM)
	build_room([frame], FLOOR, [COUNTER], Rect2(80, 136, 32, 8))
	talk = add_interactable("Quầy", Rect2(52, 66, 40, 18))
	talk.needs_interact = true
	register = add_interactable("%s: Mua bán" % ShopDB.shop(shop_id).name, Rect2(100, 66, 40, 18))
	register.needs_interact = true
