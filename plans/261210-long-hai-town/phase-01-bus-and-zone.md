# Phase 1: Bus stop, unlock letter, empty Long Hải zone

Effort 5h · Blocked by: - · Status: done (letter is sent in `deliver_mail` before `_open_chapters`, i.e. the morning after chapter 2 opens, so `progression_test` still reads the chapter letter last)

## Outcome
Chapter 2 open -> letter "bus" -> X at the stop by Cô Mai's store -> choice (50G) -> fade -> Long Hải (empty town: streets,
grass, trees, its own bus stop) -> X there -> choice -> fade -> back on the village road below the stop.

## Files
| File | Change |
|---|---|
| `scripts/data/long_hai_db.gd` | NEW `class_name LongHaiDB`: `BUS_CHAPTER := 2`, `FARE := 50`, `BUS_HOURS := [7, 19]`, `NOT_YET` text, `SIZE := Vector2i(40, 26)` |
| `tools/long_hai_layout.gd` | NEW `extends SceneTree`: ASCII -> `assets/maps/long_hai_kind.png` + `long_hai_height.png` |
| `assets/maps/long_hai_kind.png`, `long_hai_height.png` (+ .import) | generated |
| `tools/farm_terrain_art.gd:15` | append `"long_hai"` to `ZONES` -> paints `assets/sprites/long_hai_terrain.png` |
| `tools/long_hai_art.gd` | NEW: `make_all()` saves `bus_stop.png` (48x48) |
| `tools/world_art.gd:~60` | `load("res://tools/long_hai_art.gd").new(self).make_all()` next to ferry/forest art |
| `scripts/data/world_db.gd:85-123` | `ZONE_ORIGINS["long_hai"] = Vector2(1600, 2800)`; `ZONE_NAMES["long_hai"] = "Thị trấn Long Hải"`. NOT in `LAYOUT_ZONES` (plan D1) |
| `scenes/world/long_hai_area.gd` | NEW `class_name LongHaiArea extends LayoutZone` |
| `scenes/world/long_hai_services.gd` | NEW `class_name LongHaiServices extends Node` (bus only in this phase) |
| `scenes/world/town_area.gd` | `BUS_CELL`, `bus_stop: Interactable`, `bus_spot`, prop in `build()` |
| `scenes/world/farm.gd` | vars, `_build_zones`, `_ready` setup, `go_to` branch |
| `scripts/autoload/progress.gd` | `bus_runs()`, letter in `deliver_mail` |
| `scripts/data/mail_db.gd` | letter `"bus"` |
| `tests/long_hai_test.gd` | NEW: `[bus]`, `[long hai map]` |
| `CLAUDE.md`, `docs/gameplay.md`, `docs/level-design-spec.md` §2.7 | docs |

## Steps

### 1. Data — `scripts/data/long_hai_db.gd`
`class_name LongHaiDB extends RefCounted`, doc comment (bus from the village west gate, opens with chapter 2).
```gdscript
const BUS_CHAPTER := 2 # Hạ năm 1 ("Biển và hang"); the bus runs from the morning it opens
const FARE := 50 # each way
const BUS_HOURS := [7, 19] # boarding, both stops
const NOT_YET := "Tấm biển xe buýt đã bạc màu: \"Tuyến Vĩnh Hy – Long Hải tạm ngưng\". Bà con nói huyện sắp cho chạy lại."
```
Later phases add to this file (shop numbers, post office, mother's replies).

### 2. Layout tool — `tools/long_hai_layout.gd`
- `extends SceneTree`; `_init()`: `var L = load("res://scripts/data/farm_layout.gd")` (no class_name refs, CLAUDE.md rule).
- Legend char -> kind enum: `F` FOREST, `.` GRASS, `=` PATH, `s` SAND (spare); marker `@` -> hex of `"spawn"` in `L.MARKERS` (`a0ffa0`). Get kind hex by reverse lookup of `L.KINDS` (no hard-coded colours, DRY).
- `const ROWS: Array[String]` = 26 strings of 40 chars. Indicative map (adjust freely; the test enforces the rules):
```
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF   0
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF   1
F......................................F   2   building lots on grass, rows 6-12:
F......................................F       market   x6..11  (door 9,13)
...                                            điện máy x17..22 (door 20,12)
F......................................F  11    bưu điện x29..34 (door 32,13)
F..................==..................F  12    bus stop x2..4, foot (3,13)
F.......==..===============....==......F  13
F=====================================.F  14   main street, 2 wide, steps 1 row up mid-town,
F==@=========.......==....============.F  15   short branches up to each door (level-design-spec §2.0)
F...................==.................F  16-19 lane south
F................========..............F  20-21 small square
F......................................F  22-23
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF  24-25
```
- Height: all 0 (black `Image.FORMAT_RGB8`), flat town (no faces, no ledges).
- `img.save_png("res://assets/maps/long_hai_kind.png")`, height likewise; `quit()`.
- Assert in tool: every row length == 40, count == 26 (push_error + quit(1)).

### 3. Generate + import (order matters: `FarmLayout.load_zone` uses `load()` of imported textures)
```
$GODOT --headless --path . --script res://tools/long_hai_layout.gd
$GODOT --headless --path . --import
# step 4 + 5 code, then:
$GODOT --headless --path . --script res://tools/generate_art.gd   # long_hai_terrain.png, bus_stop.png
$GODOT --headless --path . --import
```
`farm_terrain_art.make_all` (`tools/farm_terrain_art.gd:36-39`) only paints zones whose kind PNG exists, so appending `"long_hai"` to `ZONES` is enough. Check `git status` after generate_art: only expected PNGs should change (if others churn, generator is non-deterministic — note it, do not "fix" here).

### 4. Art — `tools/long_hai_art.gd`
Pattern: `tools/ferry_art.gd` (holds `w` = world_art, `w.g` shape helpers, `w._save`, `w._img`).
- `bus_stop.png` 48x48: two posts (`P.STONE_DARK`), corrugated roof strip (`P.ROOF_BLUE` ramp), bench (`P.WOOD`, `P.WOOD_HI`), blue sign plate on a pole at right with a white bus pictogram (no text), finish like `village_art._finish` (`tools/village_art.gd:543-547`: `w.shade_volume`, `w.outline`, `w.bake_shadow(img, Vector2i(4, 2))`). Colours only from `tools/art_palette.gd`.
- Wire: `tools/world_art.gd` `make_all()` near line 60.

### 5. Zone — `scenes/world/long_hai_area.gd`
```gdscript
class_name LongHaiArea
extends LayoutZone
## Thị trấn Long Hải (assets/maps/long_hai_kind.png from tools/long_hai_layout.gd): reached only by bus.
const BUS_TEX: Texture2D = preload("res://assets/sprites/bus_stop.png")
const BUS_CELL := Vector2i(3, 13) # bottom-centre of the shelter, on grass north of the street
var bus_stop: Interactable
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()
func _init() -> void: super("long_hai"); _rng.seed = 4646   # entry_spot = "spawn" marker (LayoutZone._init)
func build(map: MapBuilder, ground: TileMapLayer) -> void:
	super(map, ground)          # ground, art, edges, woods (FOREST cells get trees: layout_zone.gd:189-201)
	# mark non-grass as taken (copy of ferry_area.gd:58-62), add the shelter prop + interactable,
	# a few trees / flower decals on free grass (ferry_area.gd:93-102 pattern, avoid lots)
```
- Prop: `map.add_prop("BusStop", BUS_TEX, _world(BUS_CELL) + Vector2(8, 15), Rect2(-18, -8, 36, 7), Rect2(), 40.0)`; `bus_stop = map._add_interactable(prop, "Trạm xe buýt về Làng Vĩnh Hy", Vector2(0, 4), Vector2(36, 12))`; `bus_stop.needs_interact = true`.
- Keep building lots (rects in step 2) free of trees: `_mark` them now (`const LOTS: Array[Rect2i]`), later phases place buildings there.
- `_world`, `_mark`, `_hits`: same small helpers as `ferry_area.gd:155-177` (accept the 3-func duplication; they are private to each area today).
- No exits, no water -> nothing else from LayoutZone fires.

### 6. Village stop — `scenes/world/town_area.gd`
- Consts: `const BUS_TEX: Texture2D = preload("res://assets/sprites/bus_stop.png")`, `const BUS_CELL := Vector2i(4, 9)` (grass north of the farm road; verified cells (3..5, 7..9) are GRASS height 2 in `town_kind.png`; road row 10 at x 0..5 is PATH).
- Vars: `var bus_stop: Interactable`, `var bus_spot := Vector2.ZERO`.
- In `build()` before `_plant_trees(map)` (`town_area.gd:166`): `_mark(Rect2i(3, 7, 3, 3))`, add prop + interactable "Trạm xe buýt đi Long Hải" (needs_interact), `bus_spot = _world(Vector2i(4, 10)) + Vector2(8, 8)`.
- Do not touch `SIGNS`, `DOORS`, schedules.

### 7. Services — `scenes/world/long_hai_services.gd`
```gdscript
class_name LongHaiServices
extends Node
var _farm: Farm
func setup(farm: Farm) -> void:
	_farm = farm
	farm.town.bus_stop.interacted.connect(ask_bus.bind("long_hai"))
	farm.long_hai.bus_stop.interacted.connect(ask_bus.bind("town"))
## The bus to `to`: a word when it does not run yet, else the fare asked (choice).
func ask_bus(to: String) -> void   # guest -> notify "Xe buýt chỉ chở người trong làng." ; not Progress.bus_runs() -> dialogue_requested("Trạm xe buýt", LongHaiDB.NOT_YET); else choice_requested("Trạm xe buýt", "Xe về %s. Vé %dG, chạy %d:00–%d:00.", [["go", "Lên xe (%dG)", ""], ["", "Thôi", ""]], func(k): if k == "go" and pay_bus(): _farm.travel_requested.emit(to))
## Pays the fare. False (with a message) out of hours or short of money.
func pay_bus() -> bool             # copy of FerryArea.pay_fare (ferry_area.gd:131-142) with LongHaiDB.BUS_HOURS / FARE
```
Callers verified: `choice_requested(title, text, options, done)` `farm.gd:21`; option format `[key, label, ""]` as `farm.gd:961`.

### 8. Farm wiring — `scenes/world/farm.gd`
- Vars next to `newcomers` (`farm.gd:73`): `var long_hai: LongHaiArea`, `var long_hai_services: LongHaiServices`.
- `_build_zones()` (`farm.gd:1069`): `long_hai = LongHaiArea.new()` after `mountain = MountainArea.new()` (1083); append `long_hai` to the array at `farm.gd:1095`; `long_hai.build(map, ground)` after `mountain.build(map, ground)` (1112).
- `_ready()`: after `newcomers.setup(self)` (`farm.gd:250`): create node `LongHaiServices` named "LongHai", `add_child`, `setup(self)`.
- `go_to()` (`farm.gd:707`): add `elif target == "town" and zone == "long_hai": _set_zone("town", town.bus_spot, Vector2i.DOWN)` before the generic `else`. Arrival in long_hai uses the generic branch: `z.spot_from("town")` -> no spot -> `entry_spot` (spawn marker). Verified `layout_zone.gd:118-120`.

### 9. Unlock — `scripts/autoload/progress.gd` + `scripts/data/mail_db.gd`
- `progress.gd`, near `arrived()` (658):
```gdscript
## The bus to Long Hải runs once its story chapter has opened (LongHaiDB.BUS_CHAPTER).
func bus_runs() -> bool:
	return chapter_open.has(LongHaiDB.BUS_CHAPTER) or chapter_done.has(LongHaiDB.BUS_CHAPTER)
```
- `deliver_mail()` (690): right after `_open_chapters(day)` (705):
```gdscript
	if bus_runs() and not mail_seen.has("bus"):
		mail_seen["bus"] = true
		mailbox.append("bus")
```
  (after the chapter letter, so it reads second; old saves already past chapter 2 get it next morning — intended).
- `mail_db.gd` LETTERS: `"bus": {"day": 1 << 30, "from": "ong_ba", "text": "...", "items": {}}` — Vietnamese text: tuyến xe buýt Vĩnh Hy – Long Hải chạy lại; trạm ở đầu làng phía Tây cạnh tạp hóa Cô Mai; 7:00–19:00, 50G một chiều; trên thị trấn có chợ huyện, tiệm điện máy, bưu điện (gửi quà cho mẹ). `day: 1 << 30` keeps `MailDB.due` from ever sending it by date (`mail_db.gd:74-81`).

### 10. Import + compile
`$GODOT --headless --path . --import` (new class_names), then `$GODOT --headless --path . --quit-after 300` — no errors.

### 11. Test — `tests/long_hai_test.gd`
Boot like `tests/year1_test.gd:1-50` (Backend.enabled=false, main.show_title=false, `farm = main.get_node("Farm")`, record `travel_requested`, `dialogue_requested`, `choice_requested` with auto-answer). Only `load()` DBs, no static class_name refs.
`[bus]`
- `pr.chapter_open.clear(); pr.chapter_done.clear()` -> `farm.long_hai_services.ask_bus("long_hai")` -> dialogue == `NOT_YET`, no travel.
- `pr.chapter_open[2] = 29; gt.day = 29; pr.mail_seen.erase("bus"); pr.deliver_mail(29)` -> `"bus" in pr.mailbox`; deliver again -> only once.
- hour 6.5 -> `pay_bus()` false, gold unchanged; hour 10, gold 10 -> false; gold 500 -> true and gold 450.
- choice auto "go" -> travel recorded `"long_hai"`; `farm.go_to("long_hai")` -> `farm.zone == "long_hai"`, player inside `farm.long_hai.bounds`, at `entry_spot`.
- From long_hai: `farm.go_to("town")` -> zone town, player within 1px of `farm.town.bus_spot`; bus_spot cell is walkable in town (`town.walkable`).
- Guest: `root.get_node("Visit").mode = "guest"` (`visit.gd:71-72` reads `mode`) -> ask_bus refuses, no travel; reset `mode = ""`.
`[long hai map]`
- `ResourceLoader.exists("res://assets/sprites/long_hai_terrain.png")`; layout size == `LongHaiDB.SIZE`.
- Flood fill from `spawn_cell()` reaches every walkable cell (copy of `gameplay_test.gd:2096-2110`).
- `BUS_CELL + Vector2i(0, 1)` walkable (player can stand in front of the shelter).
- `ZONE_ORIGINS.long_hai` rect does not overlap any other zone's bounds (`farm.zones[*].bounds.intersects`).
- Print `RESULT: PASS` / `RESULT: FAIL`, `quit(fails)` (same tail as other suites).

### 12. Docs
- `CLAUDE.md` (Lệnh, ≤3 lines): `- Test Thị trấn Long Hải (xe buýt từ cổng Tây làng, chợ huyện, điện máy, bưu điện gửi quà cho mẹ, dân thị trấn): \`$GODOT --headless --path . --script res://tests/long_hai_test.gd\`; dữ liệu \`scripts/data/long_hai_db.gd\`, vùng \`scenes/world/long_hai_area.gd\` + \`long_hai_services.gd\`; bố cục sinh bằng \`tools/long_hai_layout.gd\` rồi \`--import\` → generate_art`.
- `docs/gameplay.md`: new `## Thị trấn Long Hải` after `## Người mới tới làng và Lăng Ông` (line 536): bus stop place, chapter 2, fare/hours, return trip, last bus -> pass-out rule applies.
- `docs/level-design-spec.md` §2.7 table: row `(Làng) trạm xe buýt cổng Tây | Thị trấn Long Hải | bấm X, trả vàng, mờ màn hình | town (4,9)`.

## Verification
- `long_hai_test.gd` PASS; `gameplay_test.gd` PASS (town map tests `gameplay_test.gd:1530-1550` still green: bus stop is on grass, not on streets/doors); `year2_content_test.gd`, `year1_test.gd` PASS.
- Window run: `capture_shots.gd` or manual — stop sprite reads at 1x, outline #3a3a50, shadow right-down.

## Risks
| Risk | L x I | Mitigation |
|---|---|---|
| PNG not imported before first `load()` -> crash in `FarmLayout.load_zone` | H x H | step 3 order; CLAUDE.md line says it |
| generate_art churns unrelated PNGs | M x L | inspect `git status`; commit only intended files if output is deterministic for others |
| Bus stop interact area too small / behind collision | M x M | test via `bus_stop.interacted.emit()` + manual check from road row 10 facing up |
| Stranded after 19:00 in Long Hải | M x L | existing pass-out at 2:00 sends home (`main.gd:78` `GameState.collapsed -> sleep(true)`); stated in docs; choice text shows hours |

## Rollback
Revert the commit; delete generated `long_hai_*` PNGs if left; `--import`.
