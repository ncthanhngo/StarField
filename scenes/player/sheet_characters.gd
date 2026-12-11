class_name SheetCharacters
## TRIAL: whole-sheet player characters (not built from LimeZu layers), picked by
## GameState.look.char ("" = the LimeZu look). Their files live outside git; a character
## whose files are missing is not offered.

const FARMER_DIR := "res://assets/stardew_farm_assets/character/"
const ADVENTURER_DIR := "res://assets/The Female Adventurer - Free/"

## id -> name, the file that must exist, sprite offset (feet at the node), scale in the world,
## "hand": where its hands are against the chibi's the tools are drawn for (facing right), and
## "arms": the colours of the arms drawn with the fishing rod (outline, sleeve, skin).
const CHARS := {
	"farmer": {"name": "Nông dân", "probe": FARMER_DIR + "character_idle.png", "offset": Vector2(0, -20), "scale": 0.5},
	"adventurer": {"name": "Nữ phiêu lưu", "probe": ADVENTURER_DIR + "Walk/walk_Down.png", "offset": Vector2(0, -11), "scale": 1.0,
		"hand": Vector2(-2, -3), "arms": [Color("000000"), Color("8f8f8f"), Color("e5959f")]},
}
## DIR_INDEX (right, up, left, down) -> the adventurer's file suffix (no plain left/right).
const ADVENTURER_DIRS := ["Right_Down", "Up", "Left_Down", "Down"]
## Action poses cut from a generated sheet by tools/adventurer_actions.py (Actions/<act>_<dir>.png,
## 48x64 frames): act -> fps. chop (arms up, then down/forward) also winds and flicks the rod;
## pour (arms forward) also holds the rod; plant crouches to sow, pick and harvest.
const ADVENTURER_ACTIONS := {"chop": 21.0, "pour": 8.0, "plant": 20.0}


## The ids that can be picked here: "" (LimeZu) then the characters whose files exist.
static func available() -> Array:
	var out := [""]
	for id: String in CHARS:
		if ResourceLoader.exists(CHARS[id].probe):
			out.append(id)
	return out


static func has(id: String) -> bool:
	return id != "" and id in available()


static func frames(id: String) -> SpriteFrames:
	return _farmer() if id == "farmer" else _adventurer()


## 64x64 frames, columns up, right, down, left; idle 3 rows, walk 4 rows.
static func _farmer() -> SpriteFrames:
	var frames := _empty()
	var col_of := {0: 1, 1: 0, 2: 3, 3: 2}
	for kind: String in ["idle", "walk"]:
		var sheet: Texture2D = load(FARMER_DIR + ("character_idle.png" if kind == "idle" else "character_walking.png"))
		for dir in 4:
			var anim := _add(frames, kind, dir, 8.0 if kind == "walk" else 3.0)
			for row in sheet.get_height() / 64:
				frames.add_frame(anim, _cut(sheet, Rect2(col_of[dir] * 64, row * 64, 64, 64)))
	return frames


## One strip per direction, 48x64 frames: Idle/Idle_<dir>.png and Walk/walk_<dir>.png.
static func _adventurer() -> SpriteFrames:
	var frames := _empty()
	for kind: String in ["idle", "walk"]:
		for dir in 4:
			var path := ADVENTURER_DIR + ("Idle/Idle_%s.png" if kind == "idle" else "Walk/walk_%s.png") % ADVENTURER_DIRS[dir]
			var sheet: Texture2D = load(path)
			var anim := _add(frames, kind, dir, 12.0 if kind == "walk" else 8.0)
			for i in sheet.get_width() / 48:
				frames.add_frame(anim, _cut(sheet, Rect2(i * 48, 0, 48, 64)))
	for act: String in ADVENTURER_ACTIONS:
		for dir in 4:
			var path := ADVENTURER_DIR + "Actions/%s_%s.png" % [act, ADVENTURER_DIRS[dir]]
			if not ResourceLoader.exists(path):
				continue
			var sheet: Texture2D = load(path)
			var anim := _add(frames, act, dir, ADVENTURER_ACTIONS[act])
			frames.set_animation_loop(anim, false)
			for i in sheet.get_width() / 48:
				frames.add_frame(anim, _cut(sheet, Rect2(i * 48, 0, 48, 64)))
	return frames


static func _empty() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	return frames


static func _add(frames: SpriteFrames, kind: String, dir: int, fps: float) -> String:
	var anim := "%s_%d" % [kind, dir]
	frames.add_animation(anim)
	frames.set_animation_speed(anim, fps)
	return anim


static func _cut(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = sheet
	tex.region = region
	return tex
