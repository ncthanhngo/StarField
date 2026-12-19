class_name Fishing
extends Node2D
## Fishing flow: hold to charge -> release to cast -> wait -> bite ("!") -> hook within the
## window -> reel mini-game. A stronger cast lands further out, where heavier and rarer fish
## bite more often. The rod is drawn in the player's hands (RodPose); line, bobber and the
## power bar are drawn here in world space.

## Emitted when a fish is landed and fits in the bag; size in centimetres (presentation only).
signal fish_caught(id: String, size_cm: int, q: int)

enum State { IDLE, CASTING, WAITING, BITE, MINIGAME, CHARGING }

const CAST_RANGE := 6 # cells in front of the player at full power
const CHARGE_SPEED := 0.85 # power bar sweeps 0 -> 1 -> 0 this many times per second
const ENERGY_CAST := 20
const WIND_UP := 0.3 # s to bring the rod back over the shoulder once the button is held
const FLICK_TIME := 0.22 # s for the rod to whip forward on release
const SETTLE_TIME := 0.4 # s for the rod to come back up to the waiting pose after the flick
const NIBBLE_TIME := 0.35 # s the bobber stays dipped on a nibble
## A perfect catch (the fish never left the bar) earns this many times the usual XP.
const PERFECT_XP := 2.4
const ALERT_REGION := Rect2(32, 128, 16, 16) # "!" bubble in objects.png

var state := State.IDLE
var farm: Farm
var player: Player
var rng := RandomNumberGenerator.new()

var _bobber := Vector2.ZERO
var _cast_from := Vector2.ZERO
var _cast_to := Vector2.ZERO
var _target_cell := Vector2i.ZERO # water cell the bobber lands on
var _timer := 0.0
## The wait for a bite (FishingDB, by Fishing level): its length, and when the false bites come
## (seconds into it, earliest first); _dip runs down while the bobber is dipped by one.
var _wait := 0.0
var _nibbles: Array[float] = []
var _dip := 0.0
var _anim_t := 0.0
var _fish: Dictionary = {}
var _tween: Tween
var _ripple_timer := 0.0
var _power := 0.0
var _charge_t := 0.0
var _reach := 0.0 # 0..1, how far out the bobber landed
var _rod := RodPose.new()

@onready var alert: Sprite2D = $Alert
var _rod_id := "fishing_rod" # the rod this cast was made with (ItemDB.RODS)
@onready var minigame: FishingMinigame = $MinigameLayer/Minigame


func _ready() -> void:
	rng.randomize()
	var tex := AtlasTexture.new()
	tex.atlas = preload("res://assets/sprites/objects.png")
	tex.region = ALERT_REGION
	alert.texture = tex
	alert.visible = false
	minigame.finished.connect(_on_minigame_finished)


func setup(farm_node: Farm, player_node: Player) -> void:
	farm = farm_node
	player = player_node
	player.add_child(_rod)


func is_active() -> bool:
	return state != State.IDLE


## True when the player faces water within casting range (used for the cursor hint).
func can_cast() -> bool:
	return _find_water_target() != null


## Starts charging a cast: the player holds the button while the power bar swings.
func start_charge() -> void:
	if _find_water_target(1.0) == null:
		_no_water()
		return
	GameState.fishing = true
	state = State.CHARGING
	_charge_t = 0.0
	_power = 0.0
	_show_rod()


## Casts toward the river in front of the player. power 0..1 sets the distance.
func try_cast(power := 1.0) -> void:
	var target: Variant = _find_water_target(power)
	if target == null:
		_no_water()
		_reset()
		return
	if not GameState.use_energy(Progress.energy_cost("fishing_rod", ENERGY_CAST)):
		_reset()
		return
	GameState.fishing = true
	state = State.CASTING
	_show_rod()
	Sfx.play("cast")
	var feet := player.global_position
	_target_cell = target
	_cast_to = farm.cell_center(target)
	_reach = clampf((feet.distance_to(_cast_to) / 16.0 - 1.0) / (CAST_RANGE - 1.0), 0.0, 1.0)
	if _tween:
		_tween.kill()
	# The flick: from over the shoulder the rod whips forward past the waiting pose, the line
	# leaves the tip as it passes the front, then the rod settles back up to wait.
	_rod.wind = maxf(_rod.wind, 0.6)
	_tween = create_tween()
	_tween.tween_property(_rod, "wind", -0.3, FLICK_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(_rod, "wind", 0.0, SETTLE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var flight := create_tween()
	# Until the line lets go, the bobber dangles from the moving tip.
	flight.tween_method(func(_t: float) -> void: _bobber = _rod.tip_global() + Vector2(0, 7), 0.0, 1.0,
		FLICK_TIME * 0.75)
	flight.tween_callback(func() -> void: _cast_from = _bobber)
	flight.tween_method(_set_cast_progress, 0.0, 1.0, 0.3 + 0.2 * _reach)
	flight.tween_callback(_on_landed)


func _no_water() -> void:
	GameState.notify("Hãy đứng gần sông và quay mặt về phía nước.")
	Sfx.play("error")


func _show_rod() -> void:
	_rod.set_facing(player.facing)
	_rod.scale = player.body_scale()
	_rod.position = player.hand_shift()
	_rod.toward = Vector2(player.facing)
	_rod.pull = 0.0
	_rod.visible = true


func on_action() -> void:
	match state:
		State.WAITING:
			_finish("Cá mới rỉa mồi thôi, giật sớm quá! Đợi phao chìm hẳn và hiện \"!\"." if _dip > 0.0
				else "Bạn thu cần lại.")
		State.BITE:
			alert.visible = false
			state = State.MINIGAME
			Sfx.play("reel")
			farm.fx.splash(_bobber, 8)
			minigame.start(_fish, _rod_id)


## Aborts fishing without a result (e.g. the day ends).
func cancel() -> void:
	if _tween:
		_tween.kill()
	minigame.stop()
	_reset()


func _process(delta: float) -> void:
	if state == State.IDLE:
		return
	_anim_t += delta
	match state:
		State.CHARGING:
			_charge_t += delta
			_power = 1.0 - absf(fmod(_charge_t * CHARGE_SPEED * 2.0, 2.0) - 1.0)
			# Both hands bring the rod up and back over the shoulder, then hold it there while
			# the power bar swings (a little sway with the power).
			_rod.wind = minf(1.0, _charge_t / WIND_UP) * (0.92 + 0.08 * _power)
			_rod.queue_redraw()
			if not (Input.is_action_pressed("use_tool") or Input.is_action_pressed("interact")):
				try_cast(_power)
		State.WAITING:
			_timer -= delta
			_dip = maxf(0.0, _dip - delta)
			while not _nibbles.is_empty() and _wait - _timer >= _nibbles[0]:
				_nibbles.pop_front()
				_nibble()
			_ripple_timer -= delta
			if _ripple_timer <= 0.0:
				_ripple_timer = 1.1
				farm.fx.ripple(_bobber + Vector2(0, 1), 8.0, 1.4)
			if _timer <= 0.0:
				_start_bite()
		State.BITE:
			_timer -= delta
			if _timer <= 0.0:
				_finish("Cá ăn mồi rồi bỏ đi mất...")
	alert.global_position = player.global_position + Vector2(0, -40 - absf(sin(_anim_t * 12.0)) * 3.0)
	if state == State.MINIGAME and fmod(_anim_t, 0.5) < delta:
		farm.fx.ripple(_bobber + Vector2(0, 1), 6.0, 0.6)
	# The rod bends toward the fish while it pulls.
	match state:
		State.BITE:
			_rod.pull = 3.0 + sin(_anim_t * 30.0)
		State.MINIGAME:
			_rod.pull = 5.0 + sin(_anim_t * 12.0) * 1.5
		_:
			_rod.pull = 0.0
	if state != State.CHARGING:
		_rod.toward = (_bobber - _rod.tip_global()).normalized()
	_pose_body()
	_rod.queue_redraw()
	queue_redraw()


## A body with action poses follows the rod: arms up while it is wound back, thrown forward
## on the flick, held out while waiting and reeling. The rod then draws no arms of its own.
func _pose_body() -> void:
	if _rod.wind > 0.3:
		_rod.body_posed = player.hold_pose("chop", 1)
	elif _rod.wind < -0.05:
		_rod.body_posed = player.hold_pose("chop", 2)
	else:
		_rod.body_posed = player.hold_pose("pour", -1)


func _set_cast_progress(t: float) -> void:
	_bobber = _cast_from.lerp(_cast_to, t) + Vector2(0, -sin(t * PI) * 28.0)
	queue_redraw()


func _on_landed() -> void:
	state = State.WAITING
	_rod_id = GameState.selected_id() if ItemDB.is_rod(GameState.selected_id()) else "fishing_rod"
	var level := Progress.level("fishing")
	var reef: float = StoryDB.REEF_REACH * Progress.story.reef if water_place() in ["surf", "sea"] else 0.0
	_fish = ItemDB.roll_fish(rng, _reach + Progress.rare_fish_bonus() + reef, water_place(), GameTime.season(),
		GameTime.weather, GameTime.get_day_hour(), ItemDB.RODS[_rod_id].max_difficulty,
		Progress.story.reef if water_place() == "surf" else 0, level)
	_wait = FishingDB.wait_time(rng, level, _fish.difficulty, GameState.count_of("moi_ra_khoi") > 0,
		GameTime.weather in ["rain", "snow"])
	_timer = _wait
	_nibbles = FishingDB.nibble_times(rng, FishingDB.nibbles(rng, level), _wait)
	_dip = 0.0
	_ripple_timer = 0.4
	Sfx.play("splash")
	farm.fx.splash(_bobber)
	farm.water_fx.lure(_bobber)


## The sea waters by zone, and the fresh ones (other zones: "river").
const SALT_PLACES := {"farm": "bay", "ferry": "bay", "sea_isle": "sea", "bai_da": "sea", "bai_nam": "surf",
	"cua_lach": "estuary", "hang_ong": "whale_cave"}
const FRESH_PLACES := {"town": "pond", "forest": "falls", "islet": "islet", "mountain": "mountain"}


## Which waters the bobber is in (ItemDB.FISH "where"), by the cell it landed on: a river
## running through a seaside zone is river water down to the sea's edge.
func water_place() -> String:
	if SALT_PLACES.has(farm.zone):
		return "river" if farm.map.fresh_cells.has(_target_cell) else SALT_PLACES[farm.zone]
	return FRESH_PLACES.get(farm.zone, "river")


## A fish only nibbles at the bait: the bobber dips and rings, no "!" (striking now loses it).
func _nibble() -> void:
	_dip = NIBBLE_TIME
	farm.fx.ripple(_bobber + Vector2(0, 1), 6.0, 0.8)
	Sfx.play("reel_tick")


func _start_bite() -> void:
	state = State.BITE
	_timer = FishingDB.strike_window(Progress.level("fishing"))
	alert.visible = true
	Sfx.play("bite")
	farm.fx.shake(player.get_node("Camera2D"), 1.5, 0.25)
	farm.fx.splash(_bobber, 10)
	alert.scale = Vector2(0.3, 1.6)
	var tw := alert.create_tween()
	tw.tween_property(alert, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_minigame_finished(success: bool, perfect := false) -> void:
	if success:
		var id: String = _fish.id
		var size_cm := ItemDB.roll_fish_size(id, rng, _reach)
		var q := ItemDB.fish_quality(id, size_cm, perfect, Progress.level("fishing"))
		if GameState.add_item(id, 1, q) > 0:
			GameState.notify("Túi đầy! %s đã nhảy về nước." % ItemDB.get_item_name(id))
		else:
			GameState.notify("Bắt được %s! Giá bán: %d Gold" % [ItemDB.quality_name(id, q), ItemDB.sell_price(id, q)]
				+ (" · Kéo hoàn hảo! Kinh nghiệm x2,4" if perfect else ""))
			farm.fx.splash(_bobber, 14)
			farm.fx.fly_item(ItemDB.get_icon(id), _bobber, player)
			Progress.note_fish(id, size_cm, q)
			fish_caught.emit(id, size_cm, q)
			Progress.add_stat("fish")
			if id == "fish_golden":
				Progress.add_stat("golden_fish")
			Progress.add_xp("fishing", catch_xp(_fish.difficulty, perfect))
		Sfx.play("catch")
	else:
		GameState.notify("Cá đã thoát mất!")
		Sfx.play("escape")
	_reset()


## Fishing XP for a catch of `difficulty`: x PERFECT_XP when it was perfect.
static func catch_xp(difficulty: float, perfect: bool) -> int:
	var base := 10 + roundi(difficulty * 40.0)
	return roundi(base * PERFECT_XP) if perfect else base


func _finish(message: String) -> void:
	GameState.notify(message)
	_reset()


func _reset() -> void:
	state = State.IDLE
	alert.visible = false
	_rod.visible = false
	_rod.wind = 0.0
	_rod.body_posed = false
	if player:
		player.hold_pose("")
	if farm:
		farm.water_fx.lure(Vector2.INF)
	GameState.fishing = false
	queue_redraw()


## The furthest water cell the cast reaches with this power (at least the nearest water
## cell in front); null when there is no water within full range.
func _find_water_target(power := 1.0) -> Variant:
	var feet := Vector2i(floori(player.global_position.x / 16.0), floori((player.global_position.y - 2.0) / 16.0))
	var reach := lerpf(1.0, CAST_RANGE, clampf(power, 0.0, 1.0))
	var best: Variant = null
	for k in range(1, CAST_RANGE + 1):
		var cell := feet + player.facing * k
		if not farm.is_fishable(cell):
			continue
		if best == null or k <= reach + 0.5:
			best = cell
	return best


func _bobber_offset() -> Vector2:
	match state:
		State.WAITING:
			return Vector2(0, sin(_anim_t * 3.0) * 0.8 + sin(_dip / NIBBLE_TIME * PI) * 2.5)
		State.BITE:
			return Vector2(sin(_anim_t * 40.0), absf(sin(_anim_t * 18.0)) * 3.0)
		State.MINIGAME:
			return Vector2(sin(_anim_t * 20.0) * 1.5, 2.0)
	return Vector2.ZERO


func _draw() -> void:
	if state == State.IDLE:
		return
	var tip := to_local(_rod.tip_global())
	if state == State.CHARGING:
		_draw_power_bar()
		var hang := tip + Vector2(0, 7)
		draw_line(tip, hang, Color(1, 1, 1, 0.9), 1.0)
		_draw_bobber(hang)
		return
	var bob := to_local(_bobber + _bobber_offset())
	# Line: a cubic Bezier that sags while slack and straightens under tension.
	var sag := 10.0
	match state:
		State.CASTING:
			sag = 4.0
		State.BITE:
			sag = 1.5 + sin(_anim_t * 40.0)
		State.MINIGAME:
			sag = 0.5
	var c1 := tip.lerp(bob, 0.33) + Vector2(0, sag)
	var c2 := tip.lerp(bob, 0.7) + Vector2(0, sag * 0.9)
	_draw_curve([tip, c1, c2, bob], Color(0, 0, 0, 0.18), 1.0, Vector2(1, 1))
	_draw_curve([tip, c1, c2, bob], Color(1, 1, 1, 0.9), 1.0)
	if state != State.CASTING:
		var r := 4.0 + fmod(_anim_t * 4.0, 4.0)
		draw_arc(bob + Vector2(0, 1), r, 0, TAU, 16, Color(1, 1, 1, 0.5 - r / 16.0), 1.0)
	_draw_bobber(bob)


## Bobber: red top, white band, with a dark rim so it reads on bright water.
func _draw_bobber(bob: Vector2) -> void:
	draw_circle(bob, 3.2, Color("2a1a0e"))
	draw_circle(bob, 2.5, Color("e03c3c"))
	draw_rect(Rect2(bob + Vector2(-2.5, 0), Vector2(5, 1.5)), Color.WHITE)
	draw_rect(Rect2(bob + Vector2(-1, -2.5), Vector2(1, 1)), Color(1, 1, 1, 0.8))


## Vertical bar beside the player, opposite the rod: fills with power, green (near) to red (far).
func _draw_power_bar() -> void:
	var side := 1.0 if player.facing == Vector2i.LEFT else -1.0
	var base := to_local(player.global_position) + Vector2(side * 13.0 - 3.0, -34.0)
	var h := 28.0
	draw_rect(Rect2(base - Vector2(1, 1), Vector2(8, h + 2)), UiSkin.OUTLINE)
	draw_rect(Rect2(base, Vector2(6, h)), UiSkin.WOOD_DARK)
	var fill := roundf(h * _power)
	var col := Color("6ccf4a").lerp(Color("f2c94c"), minf(_power * 2.0, 1.0)).lerp(Color("e0553c"), maxf(_power * 2.0 - 1.0, 0.0))
	draw_rect(Rect2(base + Vector2(1, h - fill), Vector2(4, fill)), col)
	draw_rect(Rect2(base + Vector2(1, h - fill), Vector2(4, 1)), Color(1, 1, 1, 0.6))


func _draw_curve(points: Array, color: Color, width: float, shift := Vector2.ZERO) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		var u := 1.0 - t
		var p: Vector2 = points[0] * u * u * u + points[1] * 3.0 * u * u * t \
			+ points[2] * 3.0 * u * t * t + points[3] * t * t * t
		pts.append(p + shift)
	draw_polyline(pts, color, width)
