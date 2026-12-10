extends SceneTree
## Writes assets/maps/long_hai_kind.png + long_hai_height.png (Thị trấn Long Hải) from the
## ASCII map below, one pixel per cell, colours read from FarmLayout (docs/level-design-spec.md, 2).
## Run: $GODOT --headless --path . --script res://tools/long_hai_layout.gd, then --import and generate_art.
## F woods, . grass, = path, s sand, @ the spawn marker (where the bus drops you).
## Lots (LongHaiArea.LOTS): market x6-11, electronics x17-22, post office x29-34, rows 6-12;
## their doors open on the street at row 13; the bus shelter stands at x2-4 (foot 3,13).
const W := 40
const H := 26
const ROWS: Array[String] = [
	"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
	"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F......................................F",
	"F........==.........==..........==.....F",
	"F======================================F",
	"F==@===================================F",
	"F...................==.................F",
	"F...................==.................F",
	"F...................==.................F",
	"F...................==.................F",
	"F................========..............F",
	"F................========..............F",
	"F......................................F",
	"F......................................F",
	"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
	"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
]


func _init() -> void:
	var L = load("res://scripts/data/farm_layout.gd") # no class_name here: --script compiles first
	var kind_of := {"F": L.FOREST, ".": L.GRASS, "=": L.PATH, "s": L.SAND}
	var hex_of := {}
	for hex: String in L.KINDS:
		hex_of[L.KINDS[hex]] = hex
	var spawn_hex := ""
	for hex: String in L.MARKERS:
		if L.MARKERS[hex] == "spawn":
			spawn_hex = hex
	if ROWS.size() != H:
		push_error("long_hai_layout: %d rows, want %d" % [ROWS.size(), H])
		quit(1)
		return
	var kind := Image.create(W, H, false, Image.FORMAT_RGB8)
	var height := Image.create(W, H, false, Image.FORMAT_RGB8)
	height.fill(Color.BLACK) # flat town
	for y in H:
		if ROWS[y].length() != W:
			push_error("long_hai_layout: row %d is %d wide, want %d" % [y, ROWS[y].length(), W])
			quit(1)
			return
		for x in W:
			var ch := ROWS[y][x]
			if ch == "@":
				kind.set_pixel(x, y, Color.html(spawn_hex))
			elif kind_of.has(ch):
				kind.set_pixel(x, y, Color.html(hex_of[kind_of[ch]]))
			else:
				push_error("long_hai_layout: unknown '%s' at %d,%d" % [ch, x, y])
				quit(1)
				return
	kind.save_png("res://assets/maps/long_hai_kind.png")
	height.save_png("res://assets/maps/long_hai_height.png")
	quit()
