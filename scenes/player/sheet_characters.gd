class_name SheetCharacters
## TRIAL: whole-sheet player characters (not built from LimeZu layers), picked by
## GameState.look.char ("" = the LimeZu look). Their files live outside git; a character
## whose files are missing is not offered.

const FARMER_DIR := "res://assets/stardew_farm_assets/character/"
const ADVENTURER_DIR := "res://assets/The Female Adventurer - Free/"
## The same pack's boy, laid out like the girl (Idle/, Walk/, Actions/).
const MALE_ADVENTURER_DIR := "res://assets/The Male Adventurer/"
## A boy built from a generated sheet by tools/gemini_character.py: <idle|walk|run>_<dir>.png.
const BOY_DIR := "res://assets/Farmer Boy/"

## id -> name, the file that must exist, sprite offset (feet at the node), scale in the world,
## "hand": where its hands are against the chibi's the tools are drawn for (facing right), and
## "arms": the colours of the arms drawn with the fishing rod (outline, sleeve, skin).
const CHARS := {
	"farmer": {"name": "Nông dân", "probe": FARMER_DIR + "character_idle.png", "offset": Vector2(0, -20), "scale": 0.5},
	"adventurer": {"name": "Nữ phiêu lưu", "probe": ADVENTURER_DIR + "Walk/walk_Down.png", "offset": Vector2(0, -11), "scale": 1.0,
		"hand": Vector2(-2, -3), "arms": [Color("000000"), Color("8f8f8f"), Color("e5959f")],
		# Where its raised hands are in the chop poses against the chibi's (ToolSwing.raise_shift).
		"raise": {Vector2i.RIGHT: Vector2(1, 3), Vector2i.LEFT: Vector2(-1, 3)}},
	"male_adventurer": {"name": "Nam phiêu lưu", "probe": MALE_ADVENTURER_DIR + "Walk/walk_Down.png", "offset": Vector2(0, -11), "scale": 1.0,
		"hand": Vector2(-2, -3), "arms": [Color("000000"), Color("d13e34"), Color("f2af7f")]},
	"boy": {"name": "Chàng nông dân", "probe": BOY_DIR + "walk_Down.png", "offset": Vector2(0, -11), "scale": 1.0,
		"hand": Vector2(-2, -3), "arms": [Color("30191c"), Color("9b1b1d"), Color("f2af7f")]},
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
	if id == "boy":
		return _strips(BOY_DIR)
	if id == "farmer":
		return _farmer()
	return _adventurer(MALE_ADVENTURER_DIR if id == "male_adventurer" else ADVENTURER_DIR)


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


## One strip per direction, 48x64 frames: Idle/Idle_<dir>.png, Walk/walk_<dir>.png, and optional Run/run_<dir>.png.
static func _adventurer(dir_path: String) -> SpriteFrames:
	var frames := _empty()
	for kind: String in ["idle", "walk", "run"]:
		for dir in 4:
			var sub := "Idle/Idle_%s.png" if kind == "idle" else ("Walk/walk_%s.png" if kind == "walk" else "Run/run_%s.png")
			var path := dir_path + sub % ADVENTURER_DIRS[dir]
			if kind == "run" and not ResourceLoader.exists(path):
				continue
			var sheet: Texture2D = load(path)
			var anim := _add(frames, kind, dir, {"idle": 8.0, "walk": 12.0, "run": 14.0}[kind])
			for i in sheet.get_width() / 48:
				frames.add_frame(anim, _cut(sheet, Rect2(i * 48, 0, 48, 64)))
	_add_actions(frames, dir_path + "Actions/")
	return frames


## idle, walk and (when present) run from <base><kind>_<dir>.png strips of 48x64 frames.
static func _strips(base: String) -> SpriteFrames:
	var frames := _empty()
	for kind: String in ["idle", "walk", "run"]:
		for dir in 4:
			var path := base + "%s_%s.png" % [kind, ADVENTURER_DIRS[dir]]
			if not ResourceLoader.exists(path):
				continue
			var sheet: Texture2D = load(path)
			var anim := _add(frames, kind, dir, {"idle": 4.0, "walk": 8.0, "run": 10.0}[kind])
			for i in sheet.get_width() / 48:
				frames.add_frame(anim, _cut(sheet, Rect2(i * 48, 0, 48, 64)))
	return frames


## The one-shot action strips <dir><act>_<facing>.png that exist (ADVENTURER_ACTIONS).
static func _add_actions(frames: SpriteFrames, dir_path: String) -> void:
	for act: String in ADVENTURER_ACTIONS:
		for dir in 4:
			var path := dir_path + "%s_%s.png" % [act, ADVENTURER_DIRS[dir]]
			if not ResourceLoader.exists(path):
				continue
			var sheet: Texture2D = load(path)
			var anim := _add(frames, act, dir, ADVENTURER_ACTIONS[act])
			frames.set_animation_loop(anim, false)
			for i in sheet.get_width() / 48:
				frames.add_frame(anim, _cut(sheet, Rect2(i * 48, 0, 48, 64)))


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
