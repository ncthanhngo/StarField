extends SceneTree
## Writes assets/maps/cua_lach_kind.png + cua_lach_height.png (Vịnh Vĩnh Hy) from the ASCII
## map below, one pixel per cell, colours read from FarmLayout (docs/level-design-spec.md, 2).
## Run: $GODOT --headless --path . --script res://tools/cua_lach_layout.gd, then --import and generate_art.
## F woods, . grass, = path, S stairs, # pier / bridge planks, r red soil, s sand, w wet sand,
## R rock, p rock pool, ~ river, O sea, o reef, X the way back to Bãi Đá, @ the spawn marker.
## The village terrace (HIGH, height 1) sits above the harbour; the river falls off it into the
## bay. BayArea puts the harbour office on the quay square (its door at BayArea.OFFICE_DOOR) and
## moors the boats along the piers (BayArea.BOATS).
const W := 72
const H := 46
const HIGH := Rect2i(0, 0, 36, 10)
const ROWS: Array[String] = [
		"FFFFFFFFFFFFFFFFFFFFFF~~FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"FFFFFFFFFFFFFFFFFFFFFF~~FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F.....................~~............FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F.====================##==========..FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F..rrrrrrrr..rrrrrr...~~......==....FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F..rrrrrrrr..rrrrrr...~~..rrrr==rr..FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F..rrrrrrrr..rrrrrr...~~..rrrr==rr..FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F............rrrrrr...~~..rrrr==rr..FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F.....................~~......==....FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"F.....................~~......==....FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"......................~~......SS....FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"......................~~......SS....FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		"......................~~.=====================RRRRRRRRRRFFFFFFFFFFFFFFFF",
		"......................~~.=====================RRRRRRRRRRFFFFFFFFFFFFFFFF",
		"X==@==================##.=====================OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"======================##.=====================OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"......................~~.=====================OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"......................~~.=...=============...=OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"ssssww................~~.=...=============...=OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"ssssssssww.....sssssss~~.=...=============...=OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"ssssssssssssww.sssssss~~.=====================OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"ssssssssssssssssssssss~~.=====================OOOOOOOOOOFFFFFFFFFFFFFFFF",
		"ssssssssssssssssswwwwwwwOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOOOORFFFFFFFFFFFF",
		"sssssssssssssssssswwOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOOOORFFFFFFFFFFFF",
		"sssssssssssssssssswwOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOoooRFFFFFFFFFFFF",
		"sssssssssssssssssswwOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOoooRFFFFFFFFFFFF",
		"sssssssssssssssssww############OOO###OOOOOOOOOOOOOOOOOOOoooRFFFFFFFFFFFF",
		"ssssssssssssssssswwOOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOoooRFFFFFFFFFFFF",
		"sssssssssssssssswwOOOOOOOO###################OOOOOOOOOOOOOORFFFFFFFFFFFF",
		"sssssssssssssssswwOOOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOOOORFFFFFFFFFFFF",
		"ssssssssssssssswwOOOOOOOOOOOOOOOOO###OOOOOOOOOOOORRRRROOOOORFFFFFFFFFFFF",
		"sssssssssssssswwOOOOOOOOOOOOOOOOOO###OOOOOOOOOOOORRpRROOOOOOOOORFFFFFFFF",
		"ssssssssssssswwOOOOOOOOOOOOOOOOOOO###OOOOOOOOOOOORRpRROOOOOOOOORFFFFFFFF",
		"ssssssssssswwOOOOOOOOOOOOOOOOOOOOO###OOOOOOOOOOOORRRRROOOOOOOOORFFFFFFFF",
		"sssssssswwOOOOOOOOOOOOOOOOOOOOOOOO###OOOOOOOOOOOOORRROOOOOOOOOORFFFFFFFF",
		"ssssswwO##OOOOOOOOOOOOOOOOOO###############OOOOOOOOOOOOOOOOOOOORFFFFFFFF",
		"OOOOOOOO##OOOOOOOOOOOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOOOOOOOORFFFFFFFF",
		"OOOOOOOO##OOOOOOOOOOOOOOOOOOOOOOOO###OOOOOOOOOOOOOOOOOOOOOOOOOORFFFFFFFF",
		"OOOOOOOO##OOOOOOOOOOOOOOOOOOOOOOOO###OOOOOOOoooooooooOOOOOOOOOORFFFFFFFF",
		"OOOOOOOO##OOOOOOOOOOOOOOOOOOOOOOOO###OOOOOOOoooooooooOOOOOOOOOOOOORFFFFF",
		"OOOOOOOO##OOOOOOOOOOooooooooOOOOOO###OOOOOOOoooooooooOOOOOOOOOOOOORFFFFF",
		"OOOOOOOO##OOOOOOOOOOooooooooOOOOOOOOOOOOOOOOoooooooooOOOOOOOOOOOOORFFFFF",
		"OOOOOOOOOOOOOOOOOOOOooooooooOOOOOOOOOOOOOOOOoooooooooOOOOOOOOOOOOORFFFFF",
		"OOOOOOOOOOOOOOOOOOOOooooooooOOOOOOOOOOOOOOOOoooooooooOOOOOOOOOOOOORFFFFF",
		"OOOOOOOOOOOOOOOOOOOOooooooooOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOORFFFFF",
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOORFFFFF",
]


func _init() -> void:
	var L = load("res://scripts/data/farm_layout.gd") # no class_name here: --script compiles first
	var kind_of := {"F": L.FOREST, ".": L.GRASS, "=": L.PATH, "S": L.STAIRS, "#": L.BRIDGE, "r": L.RED_SOIL,
		"s": L.SAND, "w": L.WET_SAND, "R": L.ROCK, "p": L.POOL, "~": L.WATER, "O": L.SEA, "o": L.REEF}
	var marker_of := {"X": "exit_bai_da", "@": "spawn"}
	var hex_of := {}
	for hex: String in L.KINDS:
		hex_of[L.KINDS[hex]] = hex
	for hex: String in L.MARKERS:
		for ch: String in marker_of:
			if L.MARKERS[hex] == marker_of[ch]:
				hex_of[ch] = hex
	if ROWS.size() != H:
		push_error("cua_lach_layout: %d rows, want %d" % [ROWS.size(), H])
		quit(1)
		return
	var kind := Image.create(W, H, false, Image.FORMAT_RGB8)
	var height := Image.create(W, H, false, Image.FORMAT_RGB8)
	height.fill(Color.BLACK)
	var high := Color.from_hsv(0.0, 0.0, 1.0 / L.MAX_HEIGHT)
	for y in H:
		if ROWS[y].length() != W:
			push_error("cua_lach_layout: row %d is %d wide, want %d" % [y, ROWS[y].length(), W])
			quit(1)
			return
		for x in W:
			var ch := ROWS[y][x]
			if marker_of.has(ch):
				kind.set_pixel(x, y, Color.html(hex_of[ch]))
			elif kind_of.has(ch):
				kind.set_pixel(x, y, Color.html(hex_of[kind_of[ch]]))
			else:
				push_error("cua_lach_layout: unknown '%s' at %d,%d" % [ch, x, y])
				quit(1)
				return
			if HIGH.has_point(Vector2i(x, y)):
				height.set_pixel(x, y, high)
	kind.save_png("res://assets/maps/cua_lach_kind.png")
	height.save_png("res://assets/maps/cua_lach_height.png")
	quit()
