class_name ToolSwing
extends Node2D
## Shows the held tool moving in front of the player: hoe, axe and pickaxe chop down in an
## arc, the scythe sweeps across,
## the watering can tilts and pours, the rod flicks back then forward, seeds are tossed.
## Purely visual; the farm applies the actual effect.

const HAND := Vector2(0, -13)
## Two-handed chop (synced with Player's "chop" frames): where both hands are, from the
## player's feet, while raised over the head and when brought down in front, per facing.
const CHOP_RAISED := {Vector2i.RIGHT: Vector2(-1, -16), Vector2i.LEFT: Vector2(1, -16),
	Vector2i.DOWN: Vector2(0, -17), Vector2i.UP: Vector2(0, -17)}
const CHOP_DOWN := {Vector2i.RIGHT: Vector2(5, -6), Vector2i.LEFT: Vector2(-5, -6),
	Vector2i.DOWN: Vector2(0, -4), Vector2i.UP: Vector2(0, -16)}
## Hands up (2 frames), coming down, the bite, the recover: matches Player.CHOP_FPS.
const CHOP_UP_TIME := 0.11
const CHOP_DOWN_TIME := 0.06
const CHOP_HOLD := 0.11
## Facing the camera or away, a pick or axe swings in the line of sight: its blade is seen
## edge-on, along the handle, not across it as the icon draws it. These tools get an end-on
## sprite (drawn head up, coloured from the icon) for those two facings.
const END_ON_TOOLS := ["pickaxe", "axe"]
## O outline, L/M/D steel light to dark, W/w wood light/dark (head up, handle down).
const END_ON_ART := [
	"...O...",
	"..OLO..",
	"..OLO..",
	".OLMDO.",
	".OLMDO.",
	".OLMDO.",
	".OLMDO.",
	"..OMO..",
	".OWwO..",
	".OWwO..",
	".OWwO..",
	".OWwO..",
	".OWwO..",
	".OWwO..",
	".OWwO..",
	".OWwO..",
	".OOOO..",
]

## The watering can in both hands (Player's "pour" frames), from the feet, per facing, and
## how far it tips: enough that the spout (drawn pointing up-right) points down at the soil.
const POUR_HAND := {Vector2i.RIGHT: Vector2(8, -12), Vector2i.LEFT: Vector2(-8, -12),
	Vector2i.DOWN: Vector2(0, -7), Vector2i.UP: Vector2(0, -13)}
## The can's handle (the arch on top of its icon), from the icon's centre: the sprite is
## offset so the hands hold it there and the can tips around it.
const CAN_HANDLE := Vector2(-1, -5)
const POUR_TILT := 0.8

static var _end_on_cache: Dictionary = {}

var _sprite := Sprite2D.new()
var _tween: Tween
var _hand := HAND
var _end_on := false # the sprite is an end-on tool (head up) rather than an icon
## facing -> where the body's raised hands are against CHOP_RAISED (a sheet character's own
## chop pose; empty for the chibi the swing is drawn for).
var raise_shift: Dictionary = {}


func _ready() -> void:
	add_child(_sprite)
	_sprite.visible = false


## Plays the swing for item `id` toward `facing`. Returns the duration in seconds.
func play(id: String, facing: Vector2i) -> float:
	if _tween:
		_tween.kill()
	_sprite.texture = ItemDB.get_icon(id)
	_sprite.visible = true
	_sprite.modulate.a = 1.0
	_sprite.offset = Vector2.ZERO
	# Behind the body when facing away from the camera: reorder among the player's children
	# (a negative z_index would sink it under the ground layers).
	get_parent().move_child(self, 0 if facing == Vector2i.UP else -1)
	var dir := Vector2(facing)
	var base := dir.angle()
	# Mirror the swing on the left so the tool head leads the motion.
	var side := -1.0 if facing == Vector2i.LEFT else 1.0
	_sprite.flip_h = facing == Vector2i.LEFT
	_tween = create_tween()
	_hand = HAND
	_end_on = facing.x == 0 and id in END_ON_TOOLS
	if _end_on:
		_sprite.texture = _end_on_texture(id)
		_sprite.flip_h = false
	var duration := 0.3
	match id:
		"hoe", "axe", "pickaxe":
			# Held in both hands: raised behind the head, then brought down so the head
			# bites the cell ahead. Sideways the tool turns through the arc; facing up or
			# down it stands straight up over the head and comes straight down (or reaches
			# straight up) onto the cell, never sweeping sideways.
			var vertical := facing.x == 0
			var lift := -PI * 0.5 if vertical else base - side * 2.5
			var hit := base if vertical else base + side * 0.9
			_chop(0.0, facing, lift, hit, side)
			_tween.tween_method(_chop.bind(facing, lift, hit, side), -0.15, 0.0, CHOP_UP_TIME)
			_tween.tween_method(_chop.bind(facing, lift, hit, side), 0.0, 1.0, CHOP_DOWN_TIME) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_tween.tween_interval(CHOP_HOLD)
			duration = CHOP_UP_TIME + CHOP_DOWN_TIME + CHOP_HOLD
		"kiem", "cung_vang":
			_set_arm(base - side * 2.2, side)
			_tween.tween_method(_set_arm.bind(side), base - side * 2.2, base + side * 0.15, 0.16) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_tween.tween_interval(0.12)
			duration = 0.28
		"scythe":
			# A flat sweep across the front.
			_set_arm(base - side * 1.3, side)
			_tween.tween_method(_set_arm.bind(side), base - side * 1.3, base + side * 1.3, 0.18) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			duration = 0.2
		"watering_can":
			# Held out in both hands, then tipped forward until the spout points down. Facing
			# away it is lifted in front of the face (hidden behind the head) and not tipped.
			_sprite.position = POUR_HAND[facing]
			_sprite.offset = -CAN_HANDLE * Vector2(side, 1.0) # flip_h mirrors the icon on the left
			_sprite.rotation = 0.0
			var tilt := 0.0 if facing == Vector2i.UP else side * POUR_TILT
			_tween.tween_property(_sprite, "rotation", tilt, 0.14).set_trans(Tween.TRANS_SINE)
			_tween.tween_interval(0.3)
			_tween.tween_property(_sprite, "rotation", 0.0, 0.1)
			duration = 0.54
		"fishing_rod", "rod_training", "rod_fiberglass", "rod_tinh_kim":
			_set_arm(base - side * 0.4, side)
			_tween.tween_method(_set_arm.bind(side), base - side * 0.4, base - side * 2.4, 0.12)
			_tween.tween_method(_set_arm.bind(side), base - side * 2.4, base - side * 0.2, 0.12) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			duration = 0.24
		_:
			# Seeds / produce: a small toss in front.
			_sprite.position = HAND + dir * 6.0
			_sprite.rotation = 0.0
			_sprite.scale = Vector2(0.7, 0.7)
			_tween.tween_property(_sprite, "position", HAND + dir * 10.0 + Vector2(0, 6), 0.18)
			duration = 0.18
	_tween.tween_property(_sprite, "modulate:a", 0.0, 0.08)
	_tween.tween_callback(_hide)
	return duration


## The chop at progress `t` (0 raised .. 1 down; below 0 still lifting): the hands move
## from CHOP_RAISED to CHOP_DOWN and the tool turns from `lift` to `hit` around them.
func _chop(t: float, facing: Vector2i, lift: float, hit: float, side: float) -> void:
	var k := clampf(t, 0.0, 1.0)
	_hand = (CHOP_RAISED[facing] + raise_shift.get(facing, Vector2.ZERO)).lerp(CHOP_DOWN[facing], k)
	# Raised, the tool is behind the head; brought down it is in front (facing up it stays
	# behind the back).
	get_parent().move_child(self, 0 if k < 0.5 or facing == Vector2i.UP else -1)
	if facing.x == 0:
		# Facing up, the raised tool is foreshortened: only its head shows over the head.
		# Raised over the head (facing down) it stands high enough to show above it.
		var reach := lerpf(2.0, 9.0, k) if facing == Vector2i.UP else lerpf(13.0, 9.0, k)
		_set_arm(lift if k < 0.5 else hit, side, reach)
	else:
		# The icon's handle end sits ~11 px from its centre along the diagonal: at that reach
		# the hands hold the end of the handle, not its middle.
		_set_arm(lerpf(lift, hit, k) - side * minf(t, 0.0), side, lerpf(9.0, 11.0, k))


## Places the tool on a circle around the hand, pointing outward.
func _set_arm(angle: float, side: float, reach := 9.0) -> void:
	_sprite.scale = Vector2.ONE
	_sprite.position = _hand + Vector2.RIGHT.rotated(angle) * reach
	if _end_on:
		_sprite.rotation = angle + PI * 0.5 # drawn head up
		return
	# Icons are drawn with the head toward the upper right (45 degrees), the flipped ones
	# toward the upper left (135 degrees): turn so the head points along `angle`.
	_sprite.rotation = angle + (PI * 0.75 if side < 0.0 else PI * 0.25)


func _hide() -> void:
	_sprite.visible = false


## The end-on sprite of tool `id` (END_ON_ART), in the steel and wood of its icon: the
## icon's grey pixels light to dark, its brown ones for the handle.
static func _end_on_texture(id: String) -> Texture2D:
	if _end_on_cache.has(id):
		return _end_on_cache[id]
	var icon := ItemDB.get_icon(id) as AtlasTexture
	var src := icon.atlas.get_image().get_region(Rect2i(icon.region))
	var steel: Array[Color] = []
	var wood: Array[Color] = []
	for y in src.get_height():
		for x in src.get_width():
			var c := src.get_pixel(x, y)
			if c.a < 0.5 or c.v < 0.35:
				continue # clear, or the outline
			if c.r - c.b > 0.15:
				wood.append(c)
			else:
				steel.append(c)
	var by_light := func(a: Color, b: Color) -> bool: return a.get_luminance() > b.get_luminance()
	steel.sort_custom(by_light)
	wood.sort_custom(by_light)
	var pick := func(ramp: Array[Color], f: float, fallback: Color) -> Color:
		return ramp[clampi(int(f * ramp.size()), 0, ramp.size() - 1)] if not ramp.is_empty() else fallback
	var colors := {"O": Color("3a3a50"), "L": pick.call(steel, 0.0, Color("e0e0e8")),
		"M": pick.call(steel, 0.5, Color("a0a0b0")), "D": pick.call(steel, 0.95, Color("686878")),
		"W": pick.call(wood, 0.2, Color("e0a060")), "w": pick.call(wood, 0.8, Color("b0683c"))}
	var img := Image.create(END_ON_ART[0].length(), END_ON_ART.size(), false, Image.FORMAT_RGBA8)
	for y in END_ON_ART.size():
		var row: String = END_ON_ART[y]
		for x in row.length():
			if colors.has(row[x]):
				img.set_pixel(x, y, colors[row[x]])
	var tex := ImageTexture.create_from_image(img)
	_end_on_cache[id] = tex
	return tex
