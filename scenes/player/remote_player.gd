class_name RemotePlayer
extends Node2D
## Another player in this world (the host, or a visitor): their look, their name above the
## head, walking toward the last position received (packets come about 10 times a second,
## so the figure eases there instead of jumping). Shown only while in the same zone.

const EMOTES := {"wave": "Chào!", "smile": "Hihi"}
const CATCH_UP := 12.0 # how fast the figure closes on the received position (1/s)
const SNAP := 64.0 # farther than this (a door, a zone change) jumps at once

var peer_id := ""
var display_name := ""
var zone := ""
var facing := Vector2i.DOWN
var moving := false
var target := Vector2.ZERO

var _sprite: AnimatedSprite2D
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
	_name = _label(who, Color("fff2a8"))
	_name.position = Vector2(-40, -44)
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
	var l := _label(EMOTES.get(kind, "!"), Color.WHITE)
	l.position = Vector2(-40, -58)
	add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 8, 1.2).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


func _process(delta: float) -> void:
	position = position.lerp(target, clampf(CATCH_UP * delta, 0.0, 1.0))


func _play() -> void:
	var anim := "%s_%d" % ["walk" if moving else "idle", Player.DIR_INDEX[facing]]
	if _sprite.animation != anim:
		_sprite.play(anim)


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color("2a1a0e"))
	l.size = Vector2(80, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 30
	return l
