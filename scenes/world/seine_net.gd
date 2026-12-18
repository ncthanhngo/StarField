class_name SeineNet
extends Node2D
## The seine net (lưới rùng) on Bãi Nam's wet sand: two stakes and the net piled between them,
## spread out while a crew is gathering (CoopNet). X at it goes to Plaza.coop.use_net.

const NET := Color("c8b48a")
const ROPE := Color("8a6a40")
const STAKE := Color("6e4a2c")
const FLOAT := Color("e0583a")
const EDGE := Color("3a3a50")

var spread := false
var spot: Interactable


static func put(zone: Zone) -> SeineNet:
	var net := SeineNet.new()
	net.name = "SeineNet"
	net.position = Vector2(CoopDB.SEINE_CELL * 16) + Vector2(8, 8)
	zone.add_child(net)
	net.spot = zone.add_interactable("Lưới rùng (kéo cùng 2–4 người)", Rect2(net.position - Vector2(28, 14), Vector2(56, 28)))
	net.spot.needs_interact = true
	return net


func _ready() -> void:
	Plaza.coop.crew_changed.connect(_refresh)


func _refresh() -> void:
	spread = Plaza.coop.leader != ""
	spot.prompt = Plaza.coop.net_prompt()
	queue_redraw()


func _draw() -> void:
	for x in [-24.0, 24.0]:
		draw_rect(Rect2(x - 1, -14, 3, 16), EDGE)
		draw_rect(Rect2(x - 0.5, -13.5, 2, 15), STAKE)
	if spread: # stretched between the stakes, floats along the top rope
		draw_line(Vector2(-23, -10), Vector2(23, -10), ROPE, 1.0)
		draw_line(Vector2(-23, 0), Vector2(23, 0), ROPE, 1.0)
		for i in range(-22, 23, 4):
			draw_line(Vector2(i, -10), Vector2(i + 2, 0), NET, 1.0)
			draw_line(Vector2(i + 2, -10), Vector2(i, 0), NET, 1.0)
		for i in range(-20, 21, 8):
			draw_rect(Rect2(i - 1, -12, 3, 3), FLOAT)
	else: # piled at the foot of the left stake
		draw_rect(Rect2(-22, -4, 16, 6), EDGE)
		draw_rect(Rect2(-21, -3, 14, 4), NET)
		draw_line(Vector2(-21, -1), Vector2(-7, -1), ROPE, 1.0)
		draw_rect(Rect2(-18, -6, 3, 3), FLOAT)
		draw_rect(Rect2(-12, -5, 3, 3), FLOAT)
