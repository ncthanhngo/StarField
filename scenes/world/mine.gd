class_name Mine
extends Node
## The cave is floor 1 of a mine WorldDB.MINE_LEVELS deep. Breaking rocks may uncover a
## ladder (always under the last rock); taking it clears the floor and fills it with the
## next floor's rocks (ResourceField.set_mine_level: more ore deeper, quartz from 4,
## amethyst from 8), and the room grows darker. The lift by the entrance goes down to
## every 5th floor already reached (Progress.stats.mine_depth). Back on the farm, or the
## next morning, the mine starts again at floor 1. From floor 2 creatures roam each floor
## (MineMonsters). On the first visit an old miner hands over a rusty sword (welcome).

const LADDER_TEX: Texture2D = preload("res://assets/sprites/mine_ladder.png")
const LIFT_TEX: Texture2D = preload("res://assets/sprites/mine_lift.png")
const LADDER_CHANCE := 0.12 # per broken rock, plus LADDER_STEP for each one before it
const LADDER_STEP := 0.03
const DEEP_TINT := Color(0.5, 0.55, 0.85)

var ladder: Node2D
var ladder_area: Interactable
var lift: Interactable
var monsters: MineMonsters
var _farm: Farm
var _broken := 0
var _rng := RandomNumberGenerator.new()


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.seed = 5151
	monsters = MineMonsters.new()
	add_child(monsters)
	monsters.setup(farm)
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
	post.position = cave.position + Vector2(88, 146)
	var ls := Sprite2D.new()
	ls.texture = LIFT_TEX
	ls.offset = Vector2(0, -16)
	post.add_child(ls)
	farm.entities.add_child(post)
	lift = _area(post, "Thang máy mỏ", Vector2(20, 16))
	lift.needs_interact = true
	lift.interacted.connect(_ask_lift)
	farm.resources.broken.connect(_on_broken)
	_show_ladder(false)


func level() -> int:
	return _farm.resources.mine_level


## Floor `n`: fresh rocks, no ladder yet, darker the deeper.
func go_to_level(n: int) -> void:
	_farm.resources.set_mine_level(n)
	monsters.spawn(n)
	_broken = 0
	_show_ladder(false)
	(_farm.zones.cave as Zone).modulate = Color.WHITE.lerp(DEEP_TINT, float(n - 1) / (WorldDB.MINE_LEVELS - 1))
	Progress.note_max("mine_depth", n)


func descend() -> void:
	if level() >= WorldDB.MINE_LEVELS:
		return
	go_to_level(level() + 1)
	_farm.player.global_position = (_farm.zones.cave as Zone).entry_spot
	Sfx.play("door")
	GameState.notify("Mỏ — tầng %d%s" % [level(), " (đáy mỏ)" if level() == WorldDB.MINE_LEVELS else ""])


## Walking in from the farm: the first time, Bác Tám the old miner gives a rusty sword
## (again next time if the bag is full).
func welcome() -> void:
	if Progress.stats.get("sword_given", 0) > 0:
		return
	if GameState.add_item("kiem", 1) > 0:
		_farm.dialogue_requested.emit("Bác Tám thợ mỏ", "Túi cháu đầy rồi. Lần sau vào đây bác đưa cho thứ này.")
		return
	Progress.add_stat("sword_given")
	_farm.dialogue_requested.emit("Bác Tám thợ mỏ", "Dưới kia có bọ hang, dơi, sâu nữa còn ma trơi. Cầm thanh kiếm rỉ "
		+ "này của bác mà phòng thân. Có quặng thì mang lên Lò Rèn Đá Đỏ, chú Tư rèn lại cho sắc.")


## Floor 1 again (walking in from the farm, overnight).
func reset() -> void:
	if level() != 1:
		go_to_level(1)
	monsters.clear()
	_show_ladder(false)
	(_farm.zones.cave as Zone).modulate = Color.WHITE


func _on_broken(_kind: String, cell: Vector2i) -> void:
	if not _farm.resources.cave_cells.has(cell) or ladder.visible or level() >= WorldDB.MINE_LEVELS:
		return
	_broken += 1
	if _farm.resources.cave_rocks_left() == 0 or _rng.randf() < LADDER_CHANCE + LADDER_STEP * (_broken - 1):
		ladder.position = _farm.cell_center(cell) + Vector2(0, 8)
		_show_ladder(true)
		GameState.notify("Lộ ra một cái thang xuống tầng dưới!")


func _ask_lift() -> void:
	var depth: int = Progress.stats.get("mine_depth", 1)
	var options: Array = [["1", "Tầng 1", ""]]
	for n in range(WorldDB.MINE_ELEVATOR_STEP, depth + 1, WorldDB.MINE_ELEVATOR_STEP):
		options.append([str(n), "Tầng %d" % n, ""])
	if options.size() == 1:
		GameState.notify("Thang máy chỉ dừng ở các tầng 5, 10, 15... đã xuống tới.")
		return
	options.append(["", "Thôi", ""])
	_farm.choice_requested.emit("Thang máy mỏ", "Đang ở tầng %d. Đi tới tầng nào?" % level(), options,
		func(k: String) -> void:
			if k != "":
				go_to_level(int(k))
				GameState.notify("Mỏ — tầng %s" % k))


func _show_ladder(on: bool) -> void:
	ladder.visible = on
	ladder_area.set_deferred("monitorable", on)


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
