class_name Mine
extends Node
## The 100-floor mine (numbers in MineDB). Floor 1 is the cave room (CaveInterior): the
## lobby with the lift and the way out. Floors 2-100 are caves grown fresh each day
## (MineGenerator) in the MineFloor zone, in four regions with their own rocks, creatures
## and look. Breaking rocks may uncover a ladder down (always under the last rock); on a
## boss floor (25 / 50 / 75 / 100) the ladder only shows once the boss is down. The rope
## ladder at every floor's entry climbs back to the lobby. The lift (lobby and every 5th
## floor) goes to any 5th floor already reached (Progress.stats.mine_depth) through the
## lift panel (Farm.lift_requested). Rest floors (5, 10 ... not the boss floors) have a
## chest (MineDB.CHEST_GIFTS the first time, then a little ore once a day) and a spring
## (+MineDB.SPRING_HEAL health once a day). Ice floors are slippery, lava burns, worn rings
## work here (glow, regeneration). Back on the farm, or the next morning, the mine starts
## again at floor 1. On the first visit Bác Tám, the old miner by the way in (MineElder), hands over a rusty
## sword and later gives boss quests.

const LADDER_TEX: Texture2D = preload("res://assets/sprites/mine_ladder.png")
const LIFT_TEX: Texture2D = preload("res://assets/sprites/mine_lift.png")
const INDUSTRIAL_LIFT_TEX: Texture2D = preload("res://assets/sprites/mine_lift_industrial.png") # Biển Vàng C
const LADDER_CHANCE := 0.12 # per broken rock, plus LADDER_STEP for each one before it
const LADDER_STEP := 0.03
const LOBBY_LIFT := Vector2(88, 146) # the lift in the cave room (room px)
const LAVA_DAMAGE := 5
const LAVA_MARGIN := 3.0 # px from a lava cell that already burns
const LAVA_COOLDOWN := 1.0
const REGEN_EVERY := 3.0 # nhẫn hồi sức: 1 health this often while not hit
const CHEST_ORE := [3, 6] # daily chest: this many of the region's main ore, and a gem
const PLAYER_GLOW := 40.0

var ladder: Node2D
var ladder_area: Interactable
var lift: Interactable
var lift_sprite: Sprite2D
var elder: MineElder # Bác Tám by the way in of the lobby
var monsters: MineMonsters
var floor_zone: MineFloor
var _farm: Farm
var _broken := 0
var _rng := RandomNumberGenerator.new()
var _lava_cd := 0.0
var _regen := 0.0
var _last_health := 0
var _glow: Sprite2D


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.seed = 5151
	floor_zone = farm.zones.mine
	floor_zone.setup(farm.day_cycle)
	floor_zone.rope_used.connect(_climb_rope)
	floor_zone.lift_used.connect(_open_lift)
	floor_zone.chest_opened.connect(open_chest)
	floor_zone.spring_used.connect(use_spring)
	monsters = MineMonsters.new()
	add_child(monsters)
	monsters.setup(farm)
	monsters.boss_killed.connect(_on_boss_killed)
	ladder = Node2D.new()
	ladder.name = "MineLadder"
	var s := Sprite2D.new()
	s.texture = LADDER_TEX
	s.offset = Vector2(0, -8)
	ladder.add_child(s)
	ladder_area = _area(ladder, "Thang xuống tầng dưới", Vector2(16, 16))
	ladder_area.interacted.connect(descend)
	farm.get_node("Soil").add_sibling(ladder) # flat on the floor
	var cave: Zone = farm.zones.cave
	var post := Node2D.new()
	post.position = cave.position + LOBBY_LIFT
	var ls := Sprite2D.new()
	ls.texture = LIFT_TEX
	ls.offset = Vector2(0, -16)
	post.add_child(ls)
	lift_sprite = ls
	farm.entities.add_child(post)
	lift = _area(post, "Thang máy mỏ", Vector2(20, 16))
	lift.needs_interact = true
	lift.interacted.connect(_open_lift)
	elder = MineElder.new(cave)
	farm.entities.add_child(elder)
	elder.said.connect(func(who: String, text: String) -> void: farm.dialogue_requested.emit(who, text))
	farm.day_cycle.add_glow(elder.position + Vector2(0, -10), 28.0, Color(1.0, 0.85, 0.6), 0.6, 0.0) # his miner's lamp
	farm.resources.broken.connect(_on_broken)
	_glow = farm.day_cycle.add_glow(Vector2.ZERO, PLAYER_GLOW, Color(1.0, 0.95, 0.7), 0.8, 0.0)
	_glow.visible = false
	_show_ladder(false)


## The lobby lift as the Biển Vàng choice left it (the company's steel cage after C).
func refresh_lift() -> void:
	var industrial: bool = Progress.story.get("bien_vang", "") == "C"
	lift_sprite.texture = INDUSTRIAL_LIFT_TEX if industrial else LIFT_TEX
	lift.prompt = "Thang máy công nghiệp Biển Vàng" if industrial else "Thang máy mỏ"


func level() -> int:
	return _farm.resources.mine_level


## Floor `n` with fresh rocks and creatures, no ladder yet; the player arrives at its entry
## (or, `by_lift`, beside the lift). Floor 1 is the cave room.
func go_to_level(n: int, by_lift := false) -> void:
	n = clampi(n, 1, MineDB.FLOORS)
	_load(n)
	if n == 1:
		var cave: Zone = _farm.zones.cave
		_farm.enter_mine_zone("cave", cave.position + LOBBY_LIFT + Vector2(0, 18) if by_lift else cave.entry_spot)
	else:
		var spot := floor_zone.entry_spot
		if by_lift:
			spot = _farm.cell_center(floor_zone.map.lift_cell + Vector2i.DOWN)
		_farm.enter_mine_zone("mine", spot)
	GameState.notify(MineDB.floor_title(n) + (" (tầng nghỉ)" if MineDB.is_rest(n) else ""))


## The floor's state without moving the player: rocks, creatures, ladder, depth record.
func _load(n: int) -> void:
	_broken = 0
	_show_ladder(false)
	monsters.clear()
	if n == 1:
		var cave: CaveInterior = _farm.zones.cave
		_farm.resources.set_cave_cells(cave.rock_cells, 1)
		var cells := {}
		for c in cave.rock_cells:
			cells[c] = true
		monsters.spawn(1, cells, cave.entry_spot, cave.bounds)
	else:
		floor_zone.build(MineGenerator.generate(n, GameTime.day))
		var map: Dictionary = floor_zone.map
		_farm.resources.set_cave_cells(map.rock_cells, n)
		var den := _farm.cell_center(map.den) if MineDB.is_boss(n) else Vector2.INF
		monsters.spawn(n, map.floor_cells, floor_zone.entry_spot, floor_zone.bounds, den)
	Progress.note_max("mine_depth", n)
	Progress.check_achievements()


func descend() -> void:
	if level() >= MineDB.FLOORS:
		return
	if not MineDB.can_reach(level() + 1):
		GameState.notify(MineDB.reach_block(level() + 1))
		Sfx.play("error")
		return
	Sfx.play("door")
	go_to_level(level() + 1)


## Walking in from the farm: the first time, Bác Tám (MineElder) gives the rusty sword.
func welcome() -> void:
	elder.give_sword()


## Floor 1 again (walking in from the farm, overnight).
func reset() -> void:
	if level() != 1 or _farm.resources.cave_cells != (_farm.zones.cave as CaveInterior).rock_cells:
		_load(1)
	monsters.clear()
	_show_ladder(false)


## The lift panel picked floor `n` (from the lobby or a lift on a deeper floor).
func ride_lift(n: int) -> void:
	if n != 1 and (n % MineDB.LIFT_STEP != 0 or n > MineDB.lift_reach()):
		return
	Sfx.play("door")
	go_to_level(n, true)


func _open_lift() -> void:
	if MineDB.lift_stops(MineDB.lift_reach()).is_empty() and level() == 1:
		GameState.notify("Thang máy chỉ dừng ở các tầng 5, 10, 15... đã xuống tới.")
		return
	_farm.lift_requested.emit()


## The rope ladder: straight up to the hall (floor 1), no question asked.
func _climb_rope() -> void:
	Sfx.play("door")
	go_to_level(1)


## The chest on a rest floor: its gift the first time (Progress.mine_chests), afterwards a
## little of the region's ore and a gem, once a day.
func open_chest() -> void:
	var n := level()
	var keepsake := MemoryDB.mine_keepsake(n)
	var gifts: Array = MineDB.CHEST_GIFTS.get(n, []).duplicate()
	var want_keepsake := keepsake != "" and GameState.count_of(keepsake) == 0 \
		and not Progress.memories.has(MemoryDB.by_item(keepsake).id)
	if want_keepsake and not Progress.mine_chests.has(n) and not gifts.is_empty():
		gifts.append(keepsake) # the family keepsake lies under the chest's first gift
	elif want_keepsake:
		if not GameState.can_fit(keepsake):
			GameState.notify("Túi đầy! Dưới đáy rương có gì đó, dọn một ô rồi mở lại.")
			Sfx.play("error")
			return
		GameState.add_item(keepsake, 1)
		Progress.found_keepsake(keepsake)
		_chest_open_fx()
		GameState.notify("Dưới đáy rương có %s. Ai trong làng biết nó của ai?" % ItemDB.get_item_name(keepsake))
		if keepsake == "ban_ve_mo":
			_farm.story.plan_found()
		return
	if not gifts.is_empty() and not Progress.mine_chests.has(n):
		if GameState.slots.count(null) < gifts.size():
			GameState.notify("Túi cần %d ô trống để nhận đồ trong rương." % gifts.size())
			Sfx.play("error")
			return
		var names: Array[String] = []
		for id: String in gifts:
			GameState.add_item(id, 1)
			Progress.found_keepsake(id)
			names.append(ItemDB.get_item_name(id))
		Progress.mine_chests[n] = true
		Progress.chest_days[n] = GameTime.day
		_chest_open_fx()
		GameState.notify("Trong rương có: %s!" % ", ".join(names))
		return
	if Progress.chest_days.get(n, 0) == GameTime.day:
		GameState.notify("Rương trống. Mai quay lại xem.")
		return
	var ore: String = WorldDB.resource(MineDB.region_of(n).ores[0][0]).drops[0][0]
	var count := _rng.randi_range(CHEST_ORE[0], CHEST_ORE[1])
	var gem := MineDB.pick_gem(_rng, n)
	var room := GameState.slots.count(null)
	var stacks := (0 if GameState.count_of(ore) > 0 else 1) + (0 if GameState.count_of(gem) > 0 else 1)
	if not GameState.can_fit(ore) or not GameState.can_fit(gem) or room < stacks:
		GameState.notify(GameState.bag_full_text())
		return
	GameState.add_item(ore, count)
	GameState.add_item(gem, 1)
	Progress.note_found(ore, count)
	Progress.note_found(gem, 1)
	Progress.chest_days[n] = GameTime.day
	_chest_open_fx()
	var text := "Trong rương có %d %s và 1 %s" % [count, ItemDB.get_item_name(ore).to_lower(), ItemDB.get_item_name(gem)]
	if _rng.randf() < Progress.artifact_chance(HeritageDB.MINE_CHANCE):
		var old := Progress.find_artifact("mine")
		if old != "":
			text += ", cả %s nữa" % ItemDB.get_item_name(old)
	GameState.notify(text + ".")


func _chest_open_fx() -> void:
	Sfx.play("lid")
	if floor_zone.chest_sprite:
		floor_zone.chest_sprite.frame = 1


## The spring on a rest floor: MineDB.SPRING_HEAL health, once a day on each floor.
func use_spring() -> void:
	var n := level()
	if Progress.rest_springs_used.get(n, 0) == GameTime.day:
		GameState.notify("Mạch nước đã cạn, mai mới đầy lại.")
		return
	Progress.rest_springs_used[n] = GameTime.day
	var gained := GameState.heal(MineDB.SPRING_HEAL)
	Sfx.play("water")
	if floor_zone.spring_sprite:
		floor_zone.spring_sprite.frame = 1
	GameState.notify("Uống nước mát từ mạch nước: +%d máu." % gained)


func _on_broken(_kind: String, cell: Vector2i) -> void:
	var n := level()
	if not _farm.resources.cave_cells.has(cell) or ladder.visible or n >= MineDB.FLOORS or MineDB.is_boss(n):
		return
	_broken += 1
	if _farm.resources.cave_rocks_left() == 0 or _rng.randf() < LADDER_CHANCE + LADDER_STEP * (_broken - 1):
		_put_ladder(_farm.cell_center(cell) + Vector2(0, 8))
		GameState.notify("Lộ ra một cái thang xuống tầng dưới!")


## The boss is down: the way on opens in its den (none under the bottom floor).
func _on_boss_killed(floor_n: int) -> void:
	if floor_n != level() or floor_n >= MineDB.FLOORS:
		if floor_n >= MineDB.FLOORS:
			GameState.notify("Bạn đã chinh phục đáy mỏ! Không còn tầng nào sâu hơn.")
		return
	_put_ladder(_farm.cell_center(floor_zone.map.den) + Vector2(0, 8))
	GameState.notify("Thang xuống tầng dưới đã hiện ra giữa hang!")


func _put_ladder(pos: Vector2) -> void:
	ladder.position = pos
	_show_ladder(true)


func _show_ladder(on: bool) -> void:
	ladder.visible = on
	ladder_area.set_deferred("monitorable", on)


## Lava burns, worn rings work (glow round the player in the dark, slow healing).
func _physics_process(delta: float) -> void:
	if _farm == null:
		return
	var in_mine := _farm.zone == "mine" or _farm.zone == "cave"
	_glow.visible = in_mine and GameState.has_ring("nhan_dom_dom")
	if _glow.visible:
		_glow.position = _farm.player.global_position + Vector2(0, -10)
	_regen_tick(delta)
	if _farm.zone != "mine" or GameState.ui_open:
		return
	_lava_cd = maxf(_lava_cd - delta, 0.0)
	if _lava_cd <= 0.0 and floor_zone.near_lava(_farm.player.global_position + Vector2(0, -2), LAVA_MARGIN):
		_lava_cd = LAVA_COOLDOWN
		GameState.hurt(LAVA_DAMAGE)
		GameState.notify("Nóng quá! Nham thạch bỏng chân (-%d máu)." % LAVA_DAMAGE)
		_farm.fx.sparks(_farm.player.global_position)


## Nhẫn hồi sức: +1 health every REGEN_EVERY seconds with no hit taken meanwhile.
func _regen_tick(delta: float) -> void:
	if GameState.health < _last_health:
		_regen = 0.0
	_last_health = GameState.health
	if not GameState.has_ring("nhan_hoi_suc") or GameState.health >= GameState.max_health() or GameState.ui_open:
		return
	_regen += delta
	if _regen >= REGEN_EVERY:
		_regen = 0.0
		GameState.heal(1)
		_last_health = GameState.health


## True when the player stands on ice (the player slides there).
func on_ice() -> bool:
	return _farm.zone == "mine" and floor_zone.is_ice(Vector2i(((_farm.player.global_position - Vector2(0, 2)) / 16.0).floor()))


func _area(parent: Node2D, prompt: String, size: Vector2) -> Interactable:
	var area := Interactable.new()
	area.prompt = prompt
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -8)
	area.add_child(shape)
	parent.add_child(area)
	return area
