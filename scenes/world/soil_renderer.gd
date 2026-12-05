class_name SoilRenderer
extends Node2D
## Draws tilled ground as organic patches of plain brown earth instead of square tiles. Neighbouring tilled
## cells merge into one patch; edges facing grass are ragged (noise along the world
## coordinate, so edges line up across cells) with rounded outer corners. Each cell is a
## small generated texture, rebuilt together with its neighbours when anything changes.
## Purely visual: the farm owns the soil state.

const TILE := 16
const PALETTE := {
	false: {"base": Color("8a5a33"), "furrow": Color("5e3b1f"), "ridge": Color("a8703f"),
		"shadow": Color("4a2e1c"), "lip": Color("b8844f")},
	true: {"base": Color("553521"), "furrow": Color("341f12"), "ridge": Color("6c452a"),
		"shadow": Color("26160c"), "lip": Color("7a5236")},
}
const GRASS := [Color("5aa64a"), Color("3f8f2f"), Color("6cbc52")]

## cell -> {"wet": bool, "green": int (0..2, how far grass has crept back)}
var _cells: Dictionary = {}
var _sprites: Dictionary = {}
var _noise := FastNoiseLite.new()


func _init() -> void:
	_noise.seed = 77
	_noise.frequency = 0.11
	_noise.fractal_octaves = 2


func set_soil(cell: Vector2i, wet: bool, green: int) -> void:
	_cells[cell] = {"wet": wet, "green": green}
	if not _sprites.has(cell):
		var s := Sprite2D.new()
		s.centered = false
		s.position = Vector2(cell * TILE)
		add_child(s)
		_sprites[cell] = s
	_refresh_around(cell)


func erase_soil(cell: Vector2i) -> void:
	if not _cells.has(cell):
		return
	_cells.erase(cell)
	_sprites[cell].queue_free()
	_sprites.erase(cell)
	_refresh_around(cell)


func has_soil(cell: Vector2i) -> bool:
	return _cells.has(cell)


func is_wet(cell: Vector2i) -> bool:
	return _cells.has(cell) and _cells[cell].wet


## Texture of `cell` as it would look with the given state (used for pop/fade overlays).
func make_texture(cell: Vector2i, wet: bool, green: int) -> ImageTexture:
	var img := Image.create_empty(TILE, TILE, false, Image.FORMAT_RGBA8)
	var ox := cell.x * TILE
	var oy := cell.y * TILE
	for y in TILE:
		for x in TILE:
			if not _inside(cell, x, y):
				continue
			var wx := ox + x
			var wy := oy + y
			var pal: Dictionary = PALETTE[_wet_at(cell, wet, x, y)]
			var c: Color
			# Rim: grass casts a shadow on the top edge; the bottom edge catches light.
			if not _inside(cell, x, y - 1):
				c = pal.shadow
			elif not _inside(cell, x, y + 1):
				c = pal.lip
			elif not _inside(cell, x - 1, y) or not _inside(cell, x + 1, y):
				c = pal.base.darkened(0.15)
			else:
				# Plain brown earth: soft, blotchy shading in world space (so it continues
				# across cells) and a few scattered crumbs. No furrows.
				var blot := _noise.get_noise_2d(wx * 2.2 + 300.0, wy * 2.2)
				c = pal.base.lerp(pal.ridge, 0.35) if blot > 0.25 else (pal.base.darkened(0.08) if blot < -0.25 else pal.base)
				var h := _hash(wx, wy)
				if h < 0.05:
					c = pal.furrow
				elif h > 0.975:
					c = pal.ridge.lightened(0.1)
			if green > 0 and _hash(wx + 911, wy + 37) < green * 0.14:
				c = GRASS[int(_hash(wx, wy + 5) * GRASS.size())]
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


## Wet and dry soil meet along a wavy line: the shared cell border shifted by noise,
## evaluated the same way from both cells so the two halves agree.
func _wet_at(cell: Vector2i, wet: bool, x: int, y: int) -> bool:
	var ox := cell.x * TILE
	var oy := cell.y * TILE
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var n: Vector2i = cell + d
		if not _cells.has(n) or _cells[n].wet == wet:
			continue
		var shift := roundi(_noise.get_noise_2d(float(oy + y if d.x != 0 else ox + x) * 1.3, 500.0 + d.x * 70.0 + d.y * 140.0) * 3.0)
		match d:
			Vector2i.LEFT:
				if x < shift:
					return _cells[n].wet
			Vector2i.RIGHT:
				if x >= TILE + shift:
					return _cells[n].wet
			Vector2i.UP:
				if y < shift:
					return _cells[n].wet
			Vector2i.DOWN:
				if y >= TILE + shift:
					return _cells[n].wet
	return wet


func _refresh_around(cell: Vector2i) -> void:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var c := cell + Vector2i(dx, dy)
			if _cells.has(c):
				_sprites[c].texture = make_texture(c, _cells[c].wet, _cells[c].green)


## Whether pixel (x, y) of `cell` is soil. Coordinates may step one pixel outside the cell,
## in which case the neighbouring cell decides.
func _inside(cell: Vector2i, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= TILE or y >= TILE:
		var step := Vector2i(-1 if x < 0 else (1 if x >= TILE else 0), -1 if y < 0 else (1 if y >= TILE else 0))
		return _cells.has(cell + step)
	var n := _cells.has(cell + Vector2i.UP)
	var s := _cells.has(cell + Vector2i.DOWN)
	var w := _cells.has(cell + Vector2i.LEFT)
	var e := _cells.has(cell + Vector2i.RIGHT)
	var ox := cell.x * TILE
	var oy := cell.y * TILE
	# Ragged edges toward grass: inset 1..3 px, varying smoothly along the edge.
	if not n and y < _jag(ox + x, oy, 0):
		return false
	if not s and TILE - 1 - y < _jag(ox + x, oy + TILE, 1):
		return false
	if not w and x < _jag(oy + y, ox, 2):
		return false
	if not e and TILE - 1 - x < _jag(oy + y, ox + TILE, 3):
		return false
	# Rounded outer corners.
	var r := 7
	if (not n and not w and x + y < r) or (not n and not e and (TILE - 1 - x) + y < r) \
			or (not s and not w and x + (TILE - 1 - y) < r) or (not s and not e and (TILE - 1 - x) + (TILE - 1 - y) < r):
		return false
	# Small notch where the patch turns an inside corner.
	if n and w and not _cells.has(cell + Vector2i(-1, -1)) and x + y < 2:
		return false
	if n and e and not _cells.has(cell + Vector2i(1, -1)) and (TILE - 1 - x) + y < 2:
		return false
	if s and w and not _cells.has(cell + Vector2i(-1, 1)) and x + (TILE - 1 - y) < 2:
		return false
	if s and e and not _cells.has(cell + Vector2i(1, 1)) and (TILE - 1 - x) + (TILE - 1 - y) < 2:
		return false
	return true


func _jag(along: int, line: int, side: int) -> int:
	var v := _noise.get_noise_2d(float(along), float(line) * 3.7 + side * 131.0)
	return 1 + clampi(roundi((v + 0.6) * 3.0), 0, 4)


func _hash(x: int, y: int) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0)
