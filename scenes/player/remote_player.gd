class_name RemotePlayer
extends Node2D
## Another player in this world (the host, or a visitor): their look, their name above the
## head, walking toward the last position received (packets come about 10 times a second,
## so the figure eases there instead of jumping). Shown only while in the same zone.

const EMOTES := {"wave": "Chào!", "smile": "Hihi", "hello": "Xin chào!", "thanks": "Cảm ơn nhé!",
	"bye": "Hẹn gặp lại!", "pull": "Dô ta!"}
const CATCH_UP := 12.0 # how fast the figure closes on the received position (1/s)
const SNAP := 64.0 # farther than this (a door, a zone change) jumps at once

var peer_id := ""
var display_name := ""
var zone := ""
var facing := Vector2i.DOWN
var moving := false
var target := Vector2.ZERO

var _sprite: AnimatedSprite2D
## Labels over heads are drawn at half size in the world (the camera doubles the world, so the
## text shows as small as the HUD's), and the name's foot sits just above the hair.
const TAG_SCALE := 0.4
const NAME_Y := -17.0

var _name: Label


func setup(id: String, who: String, look: Dictionary) -> void:
	peer_id = id
	display_name = who
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = Player.build_frames(PlayerLook.sheet(look))
	_sprite.offset = Vector2(0, -16)
	_sprite.scale = Player.LIMEZU_SCALE # as big as the local player's LimeZu look
	add_child(_sprite)
	FxTextures.add_shadow(self, 14.0 * Player.LIMEZU_SCALE.x)
	_name = _label(short_name(who), Color("fff2a8"))
	add_child(_name)
	_play()


## A position packet: where they stand, which way they look, whether they walk.
func update(at: Vector2, face: Vector2i, walking: bool, in_zone: String) -> void:
	if in_zone != zone or position.distance_to(at) > SNAP:
		position = at
	zone = in_zone
	target = at
	facing = face if Player.DIR_INDEX.has(face) else Vector2i.DOWN
	moving = walking
	_play()


func emote(kind: String) -> void:
	float_text(self, EMOTES.get(kind, "!"))


## Words rising over `node`'s head (a remote figure, or the local player saying hello).
static func float_text(node: Node2D, text: String) -> void:
	var l := _label(text, Color.WHITE)
	l.position.y -= 6
	node.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 5, 1.2).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


## Lets the local player face this figure and press X: `on_meet` runs (Plaza.meet).
func make_meetable(on_meet: Callable) -> void:
	var area := Interactable.new()
	area.prompt = "Gặp %s" % display_name
	area.needs_interact = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 16)
	shape.shape = rect
	shape.position = Vector2(0, -6)
	area.add_child(shape)
	area.interacted.connect(on_meet)
	add_child(area)


func _process(delta: float) -> void:
	position = position.lerp(target, clampf(CATCH_UP * delta, 0.0, 1.0))


func _play() -> void:
	var anim := "%s_%d" % ["walk" if moving else "idle", Player.DIR_INDEX[facing]]
	if _sprite.animation != anim:
		_sprite.play(anim)


## The name over a head: the last two words ("Vũ Bá Chiến" shows "Bá Chiến").
static func short_name(full: String) -> String:
	var words := full.strip_edges().split(" ", false)
	return " ".join(words.slice(maxi(words.size() - 2, 0)))


## The player's own name over their head (white; the others' are yellow).
static func own_tag() -> Label:
	return _label("", Color.WHITE)


static func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color("2a1a0e"))
	l.size = Vector2(80, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.scale = Vector2.ONE * TAG_SCALE
	l.position = Vector2(-l.size.x * TAG_SCALE / 2.0, NAME_Y)
	l.z_index = 30
	return l
