class_name ApartmentInterior
extends Zone
## The opening (MQ00, story "Lá bưu thiếp", lines StoryDB.PROLOGUE_*): mother's rented flat in
## Hà Nội, a few minutes before a new game. Mother asks for help packing, takes a call and goes
## out on the balcony, where she stays (seen through the glass door, overheard at it). The player
## carries the things lying about (THINGS: books, clothes, dishes) one at a time to the box of
## their kind; with the three boxes taped shut mother's drawer opens on the postcard of Làng Vĩnh
## Hy; then the laptop, past the work mail, finds the "Về Làng" notice and the player applies.
## main._prologue takes over from `applied`: the application form (name), the character screen,
## the coach ride. No exit: the way out is the application. Rects in room px
## (= tools/prologue_art.gd).

signal said(who: String, text: String)
signal asked(title: String, text: String, options: Array, done: Callable)
signal picture(tex: Texture2D, caption: String)
signal applied

const TEX: Texture2D = preload("res://assets/sprites/apartment_inside.png")
const PROPS_TEX: Texture2D = preload("res://assets/sprites/apartment_props.png")
const BOXES_TEX: Texture2D = preload("res://assets/sprites/apartment_boxes.png")
const POSTCARD_TEX: Texture2D = preload("res://assets/sprites/postcard.png")
const FLOOR := [Rect2i(16, 40, 200, 120)]
const BED := Rect2i(20, 46, 30, 46)
const SHELF := Rect2i(58, 20, 30, 20)
const DRESSER := Rect2i(140, 26, 32, 22)
const COUNTER := Rect2i(180, 22, 34, 22)
const DESK := Rect2i(20, 122, 36, 24)
const CHAIR := Rect2i(58, 128, 9, 10)
const GLASS_DOOR := Rect2i(216, 70, 8, 52)
const PROP := 16
const BOX_SIZE := Vector2i(24, 20)
## The kinds to pack: id, name of the thing, name of its box (the box rows of apartment_boxes.png).
const KINDS := [["sach", "chồng sách", "Thùng sách"], ["ao", "quần áo", "Thùng quần áo"], ["bat", "bát đĩa", "Thùng bát đĩa"]]
## The things lying about: [kind index, foot (room px)], the order of StoryDB.PROLOGUE_THINGS.
const THINGS := [[0, Vector2(70, 46)], [0, Vector2(62, 100)], [1, Vector2(36, 74)], [1, Vector2(184, 150)],
	[2, Vector2(188, 46)], [2, Vector2(204, 46)]]
const BOX_FEET: Array[Vector2] = [Vector2(92, 148), Vector2(118, 152), Vector2(144, 126)]
const PER_BOX := 2
## Mother: where she stands to ask, the glass door, her spot on the balcony (room px).
const MOTHER_LOOK := [Color("2a1a14"), Color("c86a8a"), Color("3a3a48")]
const MOTHER_START := Vector2(124, 110)
const MOTHER_DOOR := Vector2(208, 98)
const MOTHER_BALCONY := Vector2(238, 98)
const WALK_SPEED := 40.0

var things: Array[Interactable] = []
var boxes: Array[Interactable] = []
var drawer: Interactable
var laptop: Interactable
var glass_door: Interactable
var carrying := -1 # index in THINGS, -1 empty-handed
var packed: Array[int] = [0, 0, 0] # per KINDS
var postcard := false
var read_notice := false
var done := false
var follow: Node2D # the player, for the thing carried over their head
var mother: AnimatedSprite2D
var _thing_sprites: Array[Sprite2D] = []
var _box_sprites: Array[Sprite2D] = []
var _held: Sprite2D
var _overheard := 0
var _pace: Tween


func _init() -> void:
	super("apartment")
	entry_spot = position + Vector2(100, 120)


func _ready() -> void:
	var solids: Array = [BED, SHELF, DRESSER, COUNTER, DESK, CHAIR]
	for f in BOX_FEET:
		solids.append(Rect2i(Vector2i(f) - Vector2i(10, 8), Vector2i(20, 8)))
	build_room([TEX], FLOOR, solids, Rect2())
	get_node("Exit").free() # the way out is the application, not a door
	for i in THINGS.size():
		var s := _sprite(PROPS_TEX, Rect2(THINGS[i][0] * PROP, 0, PROP, PROP), THINGS[i][1])
		_thing_sprites.append(s)
		var a := add_interactable("Nhặt %s" % KINDS[THINGS[i][0]][1], Rect2(THINGS[i][1] - Vector2(10, 18), Vector2(20, 22)))
		a.needs_interact = true
		a.interacted.connect(pick.bind(i))
		things.append(a)
	for k in KINDS.size():
		_box_sprites.append(_sprite(BOXES_TEX, Rect2(0, k * BOX_SIZE.y, BOX_SIZE.x, BOX_SIZE.y), BOX_FEET[k]))
		var b := add_interactable(KINDS[k][2], Rect2(BOX_FEET[k] - Vector2(14, 22), Vector2(28, 30)))
		b.needs_interact = true
		b.interacted.connect(put.bind(k))
		boxes.append(b)
	drawer = add_interactable("Ngăn kéo tủ của mẹ", Rect2(Rect2i(DRESSER.position, DRESSER.size + Vector2i(0, 8))))
	drawer.needs_interact = true
	drawer.interacted.connect(open_drawer)
	laptop = add_interactable("Laptop", Rect2(Rect2i(DESK.position, DESK.size + Vector2i(14, 8))))
	laptop.needs_interact = true
	laptop.interacted.connect(open_laptop)
	glass_door = add_interactable("Cửa kính ra ban công", Rect2(GLASS_DOOR.grow(6)))
	glass_door.needs_interact = true
	glass_door.interacted.connect(listen)
	_held = Sprite2D.new()
	_held.texture = AtlasTexture.new()
	(_held.texture as AtlasTexture).atlas = PROPS_TEX
	_held.visible = false
	_held.z_index = 2
	add_child(_held)
	mother = AnimatedSprite2D.new()
	mother.sprite_frames = Player.build_frames(Villager._sheet("prologue_mother", MOTHER_LOOK))
	mother.offset = Vector2(0, -16)
	mother.scale = Player.CHAR_SCALE
	add_child(mother)
	start()


## Back to the beginning: everything lying about, mother in the room facing the player.
func start() -> void:
	carrying = -1
	packed = [0, 0, 0]
	postcard = false
	read_notice = false
	done = false
	for i in THINGS.size():
		_thing_sprites[i].visible = true
		things[i].collision_layer = 4
	for k in KINDS.size():
		_refresh_box(k)
	_held.visible = false
	if _pace:
		_pace.kill()
	mother.position = MOTHER_START
	mother.play("idle_3")


func _process(_delta: float) -> void:
	if follow != null and _held.visible:
		_held.position = follow.global_position - position + Vector2(0, -22)


## Mother takes her call out on the balcony (presentation only: the room works without it).
func mother_to_balcony() -> void:
	if _pace:
		_pace.kill()
	_pace = create_tween()
	_walk(_pace, mother.position, MOTHER_DOOR, 0)
	_walk(_pace, MOTHER_DOOR, MOTHER_BALCONY, 0)
	_pace.tween_callback(func() -> void: _pace_balcony())


func _pace_balcony() -> void:
	_pace = create_tween().set_loops()
	_walk(_pace, MOTHER_BALCONY, MOTHER_BALCONY + Vector2(0, -40), 1) # sheet directions: 0 right, 1 up, 2 left, 3 down
	_pace.tween_callback(mother.play.bind("idle_0"))
	_pace.tween_interval(3.0)
	_walk(_pace, MOTHER_BALCONY + Vector2(0, -40), MOTHER_BALCONY, 3)
	_pace.tween_callback(mother.play.bind("idle_0"))
	_pace.tween_interval(4.0)


func _walk(tw: Tween, from: Vector2, to: Vector2, dir: int) -> void:
	tw.tween_callback(mother.play.bind("walk_%d" % dir))
	tw.tween_property(mother, "position", to, from.distance_to(to) / WALK_SPEED)


func _sprite(tex: Texture2D, region: Rect2, foot: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.region_enabled = true
	s.region_rect = region
	s.offset = Vector2(0, -region.size.y / 2.0)
	s.position = foot
	add_child(s)
	return s


func boxes_done() -> bool:
	return packed.all(func(n: int) -> bool: return n >= PER_BOX)


## Picks thing `i` up (one at a time).
func pick(i: int) -> void:
	if not _thing_sprites[i].visible:
		return
	if carrying >= 0:
		said.emit("", StoryDB.PROLOGUE_HANDS_FULL % KINDS[THINGS[carrying][0]][1])
		return
	carrying = i
	_thing_sprites[i].visible = false
	things[i].collision_layer = 0
	(_held.texture as AtlasTexture).region = Rect2(THINGS[i][0] * PROP, 0, PROP, PROP)
	_held.visible = true
	Sfx.play("pick")
	said.emit("", StoryDB.PROLOGUE_THINGS[i])


## Puts what is carried into box `k`, if it is that box's kind.
func put(k: int) -> void:
	if carrying < 0:
		said.emit("", StoryDB.PROLOGUE_BOX % [KINDS[k][2], packed[k], PER_BOX])
		return
	var kind: int = THINGS[carrying][0]
	if kind != k:
		var thing: String = KINDS[kind][1]
		said.emit("", StoryDB.PROLOGUE_WRONG_BOX % [thing[0].to_upper() + thing.substr(1), KINDS[k][2].to_lower()])
		return
	carrying = -1
	_held.visible = false
	packed[k] += 1
	_refresh_box(k)
	Sfx.play("door" if packed[k] >= PER_BOX else "pick")
	if boxes_done():
		said.emit("", StoryDB.PROLOGUE_PACKED_ALL)


func _refresh_box(k: int) -> void:
	_box_sprites[k].region_rect = Rect2(mini(packed[k], 2) * BOX_SIZE.x, k * BOX_SIZE.y, BOX_SIZE.x, BOX_SIZE.y)
	boxes[k].prompt = "%s (%d/%d)" % [KINDS[k][2], packed[k], PER_BOX]


## Mother's drawer: shut until the boxes are done, then the postcard.
func open_drawer() -> void:
	if not boxes_done():
		said.emit("", StoryDB.PROLOGUE_NOT_YET)
		return
	if not postcard:
		postcard = true
		Sfx.play("pick")
	picture.emit(POSTCARD_TEX, StoryDB.PROLOGUE_POSTCARD)


## The laptop: the work mail; after the postcard, the search and the "Về Làng" notice.
func open_laptop() -> void:
	if not postcard:
		said.emit("", StoryDB.PROLOGUE_LAPTOP_IDLE)
		return
	read_notice = true
	asked.emit("Xã Vĩnh Hy · Chương trình \"Về Làng\"", StoryDB.PROLOGUE_NOTICE,
		[["apply", "Nộp đơn", ""], ["", "Để nghĩ thêm", ""]],
		func(k: String) -> void:
			if k == "apply" and not done:
				done = true
				applied.emit())


## At the glass door: what mother says on the phone, a line at a time.
func listen() -> void:
	said.emit("Mẹ", StoryDB.PROLOGUE_MOTHER[_overheard % StoryDB.PROLOGUE_MOTHER.size()])
	_overheard += 1
