class_name MineElder
extends Node2D
## Bác Tám, the old miner who stands by the way in of the mine's lobby (the cave room).
## The first time the player walks in (Mine.welcome) or talks to him he hands over the
## rusty sword; after that he gives the boss quests (MineDB.QUESTS) one at a time and pays
## for each once its boss is beaten. The quest's sword drops from the boss itself
## (MineDB.BOSS_REWARDS); a save that beat the boss before swords dropped gets it from him.

const NAME := "Bác Tám thợ mỏ"
const SPOT := Vector2(168, 150) # room px in the cave, right of the way in (the lift is left)
const LOOK := [Color("c8c8c8"), Color("6a7a8a"), Color("4a3a2a")] # grey hair, work shirt, brown trousers

signal said(speaker: String, text: String)

var area := Interactable.new()


func _init(cave: Zone) -> void:
	name = "MineElder"
	position = cave.position + SPOT
	var body := StaticBody2D.new()
	body.collision_layer = 1 # the player bumps into him
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	shape.shape = rect
	shape.position = Vector2(0, -3)
	body.add_child(shape)
	add_child(body)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = Player.build_frames(Villager._sheet("bac_tam", LOOK))
	sprite.offset = Vector2(0, -16)
	sprite.scale = Player.CHAR_SCALE # characters keep their on-screen size (Player.VIEW_ZOOM)
	sprite.play("idle_%d" % Player.DIR_INDEX[Vector2i.DOWN])
	add_child(sprite)
	FxTextures.add_shadow(self, 12.0)
	area.prompt = "Nói chuyện với Bác Tám (thợ mỏ già)"
	area.needs_interact = true
	var ashape := CollisionShape2D.new()
	var arect := RectangleShape2D.new()
	arect.size = Vector2(14, 18)
	ashape.shape = arect
	ashape.position = Vector2(0, -9)
	area.add_child(ashape)
	add_child(area)
	area.interacted.connect(talk)


## The quest he has given now (MineDB.QUESTS), or {} before the sword and after the last.
static func quest() -> Dictionary:
	var i: int = Progress.stats.get("mine_quest", 0)
	if Progress.stats.get("sword_given", 0) == 0 or i >= MineDB.QUESTS.size():
		return {}
	return MineDB.QUESTS[i]


## The rusty sword, once (again next time if the bag is full). Returns whether it was given.
func give_sword() -> bool:
	if Progress.stats.get("sword_given", 0) > 0:
		return false
	if GameState.add_item("kiem", 1) > 0:
		said.emit(NAME, "Túi cháu đầy rồi. Lần sau vào đây bác đưa cho thứ này.")
		return true
	Progress.add_stat("sword_given")
	said.emit(NAME, "Mỏ này sâu cả trăm tầng: hang đất, hang băng, hang lửa rồi hang cổ, cuối mỗi vùng có con "
		+ "quái lớn canh giữ. Cầm thanh kiếm rỉ này của bác mà phòng thân. Có quặng thì mang lên lò rèn Ông Lực ở "
		+ "Làng Vĩnh Hy, ông ấy rèn lại cho sắc, mà ông ấy cũng bán kiếm tốt. Khi nào sẵn sàng thì nói với bác, "
		+ "bác giao việc cho.")
	return true


## Talking to him: the sword first, then hand in a finished quest or hear the current one.
func talk() -> void:
	if give_sword():
		return
	var q := quest()
	if q.is_empty():
		said.emit(NAME, "Cháu đã hạ cả bốn con quái lớn. Giờ bác chỉ ngồi đây canh cửa mỏ thôi. Đi đào cho cẩn thận nhé!")
		return
	if not Progress.boss_beaten(q.boss):
		said.emit(NAME, "Việc của cháu: hạ %s ở tầng %d. %s" % [_boss_name(q.boss), q.boss, q.ask])
		return
	if Progress.stats.get("boss_gifts_%d" % q.boss, 0) == 0 and GameState.count_of(q.sword) == 0:
		# Beaten before the bosses dropped quest swords: he brings it up himself.
		if GameState.add_item(q.sword, 1) > 0:
			said.emit(NAME, "Bác có thứ cho cháu mà túi đầy rồi. Dọn một ô rồi quay lại nhé.")
			return
		Progress.add_stat("boss_gifts_%d" % q.boss)
	GameState.add_gold(q.gold)
	Progress.add_stat("mine_quest")
	Sfx.play("coin")
	var next := quest()
	var more: String = "" if next.is_empty() else " Việc tiếp theo: hạ %s ở tầng %d. %s" % [
		_boss_name(next.boss), next.boss, next.ask]
	said.emit(NAME, "%s Bác gửi cháu %dG tiền công.%s" % [q.done, q.gold, more])


static func _boss_name(floor_n: int) -> String:
	for id: String in MineDB.MONSTERS:
		if MineDB.MONSTERS[id].get("boss", 0) == floor_n:
			return MineDB.MONSTERS[id].name
	return ""
