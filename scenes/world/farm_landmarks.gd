class_name FarmLandmarks
extends RefCounted
## Farm landmarks at the layout's markers, part of MapBuilder: the mailbox by the house
## path, the well by the garden, and the old banyan tree (cây đa) with its altar, where
## the player can rest once a day. Fills the builder's mailbox / well / banyan outputs.

const MAILBOX_TEX: Texture2D = preload("res://assets/sprites/mailbox.png")
const WELL_TEX: Texture2D = preload("res://assets/sprites/well.png")
const BANYAN_TEX: Texture2D = preload("res://assets/sprites/banyan.png")
const TILE := 16

var b: MapBuilder


func _init(builder: MapBuilder) -> void:
	b = builder


func build() -> void:
	var mailbox_cell := b.marker("mailbox")
	var well_cell := b.marker("well") # top-left of its 2x2 footprint
	var banyan_cell := b.marker("banyan") # trunk centre
	var foot := Vector2(mailbox_cell * TILE) + Vector2(8, 15)
	var box := b.add_prop("Mailbox", MAILBOX_TEX, foot, Rect2(-4, -4, 8, 4), Rect2(0, 0, 16, 32))
	b.mailbox_sprite = box.get_node("Sprite")
	b.mailbox = b._add_interactable(box, "Hộp thư", Vector2(0, -8), Vector2(14, 16))
	b.mailbox.needs_interact = true
	_claim(Rect2i(mailbox_cell, Vector2i.ONE))

	foot = Vector2((well_cell + Vector2i(1, 2)) * TILE)
	var well := b.add_prop("Well", WELL_TEX, foot, Rect2(-13, -10, 26, 9))
	b.well = b._add_interactable(well, "Giếng nước: múc đầy bình tưới", Vector2(0, -8), Vector2(28, 16))
	_claim(Rect2i(well_cell, Vector2i(2, 2)))

	foot = Vector2(banyan_cell * TILE) + Vector2(8, 16)
	var tree := b.add_prop("Banyan", BANYAN_TEX, foot, Rect2(-14, -10, 28, 9), Rect2(), 70.0)
	(tree.get_node("Sprite") as Sprite2D).material = b.sway(0.5)
	b.banyan = b._add_interactable(tree, "Cây đa: ngồi nghỉ dưới gốc", Vector2(0, -6), Vector2(36, 14))
	_claim(Rect2i(banyan_cell - Vector2i(3, 4), Vector2i(7, 5)))
	b._mark(Rect2i(banyan_cell - Vector2i(1, 0), Vector2i(3, 1)), b._blocked)


## Keeps trees, rocks, weeds and tilling off the landmark's ground.
func _claim(r: Rect2i) -> void:
	b._mark(r, b._reserved)
	b._mark(r, b._no_till)
