class_name GroundItems
extends Node2D
## Things lying on the ground because the bag was full when they dropped (felled trees,
## broken rocks, dug spots, monsters, a harvest): as in Stardew they stay where they fell and
## jump into the bag once the player walks up with room for them. Those on the farm map are
## saved; any left elsewhere (the mine, the forest...) are gone the next morning.

const PICK_RADIUS := 18.0 # px from the player's feet
const SCATTER := 10.0 # px: drops of one break spread a little

var items: Array[Dictionary] = [] # {"id", "n", "q", "pos": Vector2, "node": Sprite2D}
var _farm: Farm
var _rng := RandomNumberGenerator.new()
var _t := 0.0


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.seed = 4242
	y_sort_enabled = true


## Puts `n` of `id` (quality `q`) for the bag; what does not fit lies on the ground at `pos`.
## Returns how many went into the bag.
func give(id: String, n: int, pos: Vector2, q := 0) -> int:
	var left := GameState.add_item(id, n, q)
	if left > 0:
		drop(id, left, pos, q)
		GameState.notify("%s %d %s nằm lại trên đất." % [GameState.bag_full_text(), left, ItemDB.get_item_name(id)])
	return n - left


func drop(id: String, n: int, pos: Vector2, q := 0) -> void:
	var at := pos + Vector2(_rng.randf_range(-SCATTER, SCATTER), _rng.randf_range(-SCATTER * 0.5, SCATTER * 0.5))
	var s := Sprite2D.new()
	s.texture = ItemDB.get_icon(id)
	s.position = at
	s.offset = Vector2(0, -6)
	add_child(s)
	FxTextures.add_shadow(s, 10.0)
	items.append({"id": id, "n": n, "q": q, "pos": at, "node": s})


func _process(delta: float) -> void:
	if items.is_empty():
		return
	_t += delta
	for it in items: # a gentle bob, presentation only
		(it.node as Sprite2D).offset.y = -6.0 - 1.5 * (0.5 + 0.5 * sin(_t * 4.0 + it.pos.x))
	if GameState.is_input_locked():
		return
	var feet := _farm.player.global_position
	for it in items.duplicate():
		if it.pos.distance_to(feet) < PICK_RADIUS and GameState.can_fit(it.id, it.q):
			pick(it)


## Takes as much of `it` into the bag as fits.
func pick(it: Dictionary) -> void:
	var left := GameState.add_item(it.id, it.n, it.q)
	if left == it.n:
		return
	_farm.fx.fly_item(ItemDB.get_icon(it.id), it.pos, _farm.player, "+%d %s" % [it.n - left, ItemDB.get_item_name(it.id)])
	Sfx.play("pick")
	if left > 0:
		it.n = left
		return
	(it.node as Node).queue_free()
	items.erase(it)


func clear() -> void:
	for it in items:
		(it.node as Node).queue_free()
	items.clear()


## Morning: only what lies on the farm map is still there.
func on_new_day() -> void:
	for it in items.duplicate():
		if not _on_farm(it.pos):
			(it.node as Node).queue_free()
			items.erase(it)


func save_state() -> Array:
	var out := []
	for it in items:
		if _on_farm(it.pos):
			out.append([it.id, it.n, it.q, it.pos.x, it.pos.y])
	return out


func load_state(saved: Array) -> void:
	clear()
	for e: Array in saved:
		drop(e[0], e[1], Vector2(e[3], e[4]), e[2])
		items[-1].pos = Vector2(e[3], e[4])
		(items[-1].node as Sprite2D).position = items[-1].pos


func _on_farm(pos: Vector2) -> bool:
	return Rect2(Vector2.ZERO, Vector2(MapBuilder.SIZE * MapBuilder.TILE)).has_point(pos)
