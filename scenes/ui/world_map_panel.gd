class_name WorldMapPanel
extends PanelContainer
## The whole valley at a glance (M): every outdoor zone drawn small from its own ground picture,
## the ways between them, and a blinking marker where the player is. Zones not open yet are
## shown dark. Indoor places show on the zone they are in. Closed with M or Esc (HUD).

## Zone -> top-left in map cells (1 cell = one 16 px tile of the zone, so the pieces keep their
## real proportions). A sketch of the valley, not a survey: north up, the farm in the middle.
const PLACES := {
	"mountain": Vector2(0, 8), "cua_lach": Vector2(40, 0), "bai_da": Vector2(122, 8), "thac": Vector2(178, 6),
	"forest": Vector2(0, 64), "farm": Vector2(48, 54), "town": Vector2(122, 56), "long_hai": Vector2(184, 64),
	"sea_isle": Vector2(58, 110), "ferry": Vector2(126, 106), "bai_nam": Vector2(176, 106), "hang_ong": Vector2(240, 110),
	"islet": Vector2(126, 136),
}
## The ways between zones: [a, b, by boat or bus (drawn dashed)].
const LINKS := [
	["mountain", "forest", false], ["forest", "farm", false], ["farm", "town", false], ["farm", "sea_isle", true],
	["town", "bai_da", false], ["town", "thac", false], ["town", "ferry", false], ["town", "long_hai", true],
	["bai_da", "cua_lach", false], ["ferry", "islet", true], ["ferry", "bai_nam", false], ["bai_nam", "hang_ong", false],
]
## Zones without a ground picture: their size in cells and a flat colour.
const PLAIN := {"islet": [Vector2(40, 24), Color("d9c48a")], "sea_isle": [Vector2(36, 22), Color("c9b27a")]}
## Indoor places -> the zone they are in.
const INSIDE := {
	"house": "farm", "greenhouse": "farm", "coop": "farm", "barn": "farm", "cellar": "farm", "bat_cave": "farm",
	"shop_general": "town", "shop_blacksmith": "town", "shop_carpenter": "town", "shop_ranch": "town",
	"shop_diner": "town", "cave": "thac", "mine": "thac",
}
const MAP_MAX := Vector2(560, 300) # px of the drawing at most; smaller windows get less (open)
const ROOM := Vector2(24, 64) # panel border, title and hint around the drawing
const GRASS := Color("6a9a5a") # under each zone: its ground picture leaves grass to the tiles
const LINE := Color("6b3d1a")
const FRAME := Color("3a3a50")

var _canvas: Control
var _title: Label
var _cards: Dictionary = {} # zone -> Rect2 on the canvas
var _here := "" # zone the marker is on
var _here_at := Vector2(0.5, 0.5) # where in that zone (fraction of its size)
var _blink := 0.0
var _top: Control
var _size := MAP_MAX


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_canvas = Control.new()
	_canvas.custom_minimum_size = _size
	_canvas.draw.connect(_draw_map)
	box.add_child(_canvas)
	var hint := Label.new()
	hint.text = "M / Esc: đóng bản đồ"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(hint)


## Where a zone (or the indoor place `zone`) shows on the map, "" when nowhere (the opening).
static func place_of(zone: String) -> String:
	return zone if PLACES.has(zone) else INSIDE.get(zone, "")


## Size of a zone in cells: its ground picture's, or PLAIN.
static func cells_of(zone: String) -> Vector2:
	if PLAIN.has(zone):
		return PLAIN[zone][0]
	var tex := _ground(zone)
	return tex.get_size() / 16.0 if tex != null else Vector2(32, 24)


static func _ground(zone: String) -> Texture2D:
	var path := "res://assets/sprites/%s_terrain.png" % zone
	return load(path) if ResourceLoader.exists(path) else null


## Opens the map with the marker on `zone` at `at` (fraction of the zone, used only for outdoor
## zones; indoors the marker sits in the middle of the zone they are in).
func open(zone: String, at: Vector2) -> void:
	_here = place_of(zone)
	_here_at = at if _here == zone else Vector2(0.5, 0.5)
	_title.text = "Bản đồ · Bạn đang ở: %s" % WorldDB.zone_name(zone) if _here != "" else "Bản đồ"
	var room: Vector2 = (get_parent() as Control).size if get_parent() is Control else get_viewport_rect().size # HUD units
	_size = MAP_MAX.min(room - ROOM).max(Vector2(200, 120))
	_canvas.custom_minimum_size = _size
	reset_size()
	_build()


func _process(delta: float) -> void:
	if visible and _top != null:
		_blink += delta
		_top.queue_redraw()


func _build() -> void:
	for c in _canvas.get_children():
		c.queue_free()
	_cards.clear()
	var extent := Vector2.ZERO
	for z: String in PLACES:
		extent = extent.max(PLACES[z] + cells_of(z))
	var k := minf(_size.x / extent.x, _size.y / extent.y)
	var pad := (_size - extent * k) * 0.5
	for z: String in PLACES:
		var r := Rect2(pad + PLACES[z] * k, cells_of(z) * k)
		_cards[z] = r
		var open := _is_open(z)
		var tex := _ground(z)
		if tex != null:
			var pic := TextureRect.new()
			pic.texture = tex
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_SCALE
			pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR # many texels per pixel: smooth, not noisy
			pic.position = r.position
			pic.size = r.size
			pic.modulate = Color.WHITE if open else Color(0.35, 0.33, 0.4)
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_canvas.add_child(pic)
		var label := Label.new()
		label.text = WorldDB.zone_name(z) if open else "???"
		label.add_theme_font_size_override("font_size", UiSkin.FONT)
		label.add_theme_color_override("font_color", UiSkin.CREAM)
		label.add_theme_color_override("font_outline_color", UiSkin.OUTLINE)
		label.add_theme_constant_override("outline_size", 4)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.position = Vector2(r.position.x - 20, r.end.y - 14)
		label.size = Vector2(r.size.x + 40, 12)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_canvas.add_child(label)
	var top := Control.new() # frames and the marker, over the pictures and names
	top.size = _size
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.draw.connect(_draw_top.bind(top))
	_canvas.add_child(top)
	_top = top
	_canvas.queue_redraw()


func _is_open(zone: String) -> bool:
	if WorldDB.ZONE_NEEDS.has(zone) and Progress.stat_value(WorldDB.ZONE_NEEDS[zone][0]) == 0:
		return false
	return WorldDB.zone_open(zone, GameTime.day)


## Under the pictures: the water around it all, the ways between zones, the plain islands.
func _draw_map() -> void:
	_canvas.draw_rect(Rect2(Vector2.ZERO, _size), Color("4f86b8"))
	for link: Array in LINKS:
		if not (_cards.has(link[0]) and _cards.has(link[1])):
			continue
		var a: Vector2 = _cards[link[0]].get_center()
		var b: Vector2 = _cards[link[1]].get_center()
		if link[2]:
			_canvas.draw_dashed_line(a, b, UiSkin.CREAM, 2.0, 5.0)
		else:
			_canvas.draw_line(a, b, Color("c8a070"), 5.0)
			_canvas.draw_line(a, b, LINE, 1.0)
	for z: String in _cards:
		var ground: Color = PLAIN[z][1] if PLAIN.has(z) else GRASS
		_canvas.draw_rect(_cards[z], ground if _is_open(z) else Color(0.3, 0.3, 0.35))


## Over the pictures: a frame round each zone and the blinking marker.
func _draw_top(top: Control) -> void:
	for z: String in _cards:
		top.draw_rect((_cards[z] as Rect2).grow(1), FRAME, false, 2.0)
	if _cards.has(_here):
		var r: Rect2 = _cards[_here]
		var at := r.position + r.size * _here_at.clamp(Vector2.ZERO, Vector2.ONE)
		var pulse := 1.0 + 0.3 * sin(_blink * 6.0)
		top.draw_circle(at, 6.0 * pulse, Color(1, 1, 1, 0.5))
		top.draw_circle(at, 4.0, UiSkin.OUTLINE)
		top.draw_circle(at, 3.0, Color("e04a3a"))
