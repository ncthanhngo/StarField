# Phase 5: Dân thị trấn Long Hải (4 người)

Effort 2.5h · Blocked by: Phase 1 (door cells from phases 2-4) · Status: done (also: Progress.next_heart_event skips levels with no scene)

## Outcome
Four townsfolk arrive with chapter 2 (same gate as the bus), live by their buildings in Long Hải on a daily schedule, can
be talked to and given gifts (2/week, birthdays), and show on the social page. No heart scenes in v1 -> friendship stops at
`TownDB.GATE_HEARTS` (8) by the existing gate (`progress.gd:239-245`) (open question 1).

| id | name | role | door (local, LongHaiArea) |
|---|---|---|---|
| `tai_xe_hung` | Chú Hùng | tài xế xe buýt | `BUS_CELL + Vector2i(0, 2)` (street in front of the shelter; "home" = bus leaves) |
| `chi_ngoc` | Chị Ngọc | bán hạt giống chợ huyện | `BUILDINGS.cho.door` |
| `anh_phat` | Anh Phát | chủ tiệm điện máy | `BUILDINGS.dien_may.door` |
| `co_thu` | Cô Thu | nhân viên bưu điện | `BUILDINGS.buu_dien.door` |

## Mechanism (decided)
`Resident` (`scenes/npc/resident.gd`) as for the newcomers (`newcomer_services.gd:33-41`): TownDB data + `Resident.new(id, "long_hai", door_world_cell, yard, solid, map._entities)`; `Resident.refresh` hides them until `Progress.arrived(id)` (`resident.gd:62-67`, `progress.gd:658-664`). Not in `TownDB.NEWCOMERS` (that list requires 5 heart scenes each, `tests/year2_content_test.gd:523-527`) but in a new `TownDB.TOWNSFOLK` appended in `TownDB.friends()` so talk/gift/social page/birthdays work through existing code (`social.gd`, `social_page.gd:21`).

## Files
| File | Change |
|---|---|
| `scripts/data/town_db.gd` | 4 entries in `VILLAGERS` (after `"hai"`, line ~147); `const TOWNSFOLK: Array[String]`; `friends()` appends it (480-483) |
| `scenes/world/long_hai_area.gd` | `const HOMES := {id: local door cell}` |
| `scenes/world/long_hai_services.gd` | `residents`, create in `setup`, `refresh(hour)` |
| `scenes/world/farm.gd:273` | `long_hai_services.refresh(GameTime.get_day_hour())` after `newcomers.refresh` |
| `scenes/main.gd:240, 263` | tất niên host lists skip TOWNSFOLK (dinner is "ở một nhà trong làng") |
| `tests/progression_test.gd:218` | iterate `TDB.VILLAGER_ORDER + TDB.NEWCOMERS` instead of `TDB.friends()` (comment: townsfolk have no 8/10 scenes, capped at GATE_HEARTS) |
| `tests/long_hai_test.gd` | `[townsfolk]` |
| `docs/gameplay.md` | townsfolk list |

## Steps
1. **TownDB entries** — same shape as the newcomers (`town_db.gd:106-147`): `"name"`, `"role"`, `"house": ""`, `"near": true`, `"arrive": 2` (literal; comment `# LongHaiDB.BUS_CHAPTER`), `"place": "long_hai"`, `"schedule"` (cells relative to the door, e.g. `[[7, Vector2i(2, 1)], [12, Vector2i(-2, 1)], [13, Vector2i(2, 1)], [18, "home"]]`; driver `[[7, …], [19, "home"]]`), `"look"` (3 colours), `"birthday"` (unused date: check against all existing birthdays), `"love"/"like"/"hate"` (existing ItemDB ids only), `"lines"` {0, 3, 6} two Vietnamese lines each (market gossip, electronics, letters/post, bus route).
   Keep schedule spots off the door cell and off the cell in front of each door (the player must reach the door interactable).
2. `const TOWNSFOLK: Array[String] = ["tai_xe_hung", "chi_ngoc", "anh_phat", "co_thu"]` with doc comment; `friends()` -> `out.append_array(TOWNSFOLK)`.
3. **LongHaiArea**: `const HOMES := {"tai_xe_hung": BUS_CELL + Vector2i(0, 2), "chi_ngoc": Vector2i(9, 13), "anh_phat": Vector2i(20, 12), "co_thu": Vector2i(32, 13)}` (keep in sync with `BUILDINGS`; test asserts equality).
4. **Services**: `var residents: Array[Resident] = []`; in `setup`: `var origin := Vector2i(farm.long_hai.position / MapBuilder.TILE)`; for each id `Resident.new(id, "long_hai", origin + LongHaiArea.HOMES[id], Rect2i(-3, 0, 7, 3), {}, farm.map._entities)`; connect `r.villager.area.interacted` to `farm.social.interact.bind(r.villager)` (as `newcomer_services.gd:42-43`). `func refresh(hour: float) -> void: for r in residents: r.refresh(hour, _farm.zone == "long_hai")`.
5. **Farm**: one line after `farm.gd:273`.
6. **main.gd**: line 240 `var people := Progress.friends_here().filter(func(v: String) -> bool: return not v in TownDB.TOWNSFOLK)`; same at 263. (Typed `Array[String].filter` keeps the type in Godot 4.)
7. **progression_test.gd:218**: scope change as above (intentional rule change, not hiding a failure).
8. Known side effects (accepted, documented): townsfolk count in ProjectDB `helpers` (`progress.gd:313`, any villager at N hearts), get kitchen/meeting friendship bonuses (`progress.gd:416`, `year2_story.gd:78`), give lì xì at Tết (`social.gd`). Village score/council unaffected (uses `StoryDB.COUNCIL_WORDS` keys, `progress.gd:532`).

## Tests `[townsfolk]`
- `pr.chapter_open.clear(); pr.chapter_done.clear()`: none of TOWNSFOLK `arrived`; after `farm.long_hai_services.refresh(10.0)` no resident present.
- `pr.chapter_open[2] = 29`: all arrived, all in `pr.friends_here()`; refresh(10.0): each `villager.present` and inside `farm.long_hai.bounds`.
- Every schedule cell: `r.walkable(r.door + cell)`; every door cell PATH in the layout; `HOMES` matches `BUILDINGS` doors.
- Birthdays unique across `TDB.VILLAGERS`; all love/like/hate ids exist in `DB.ITEMS`.
- `pr.talk("chi_ngoc")` adds `TALK_POINTS`; gift of a loved item adds `GIFT_POINTS.love`; `pr.add_friendship("chi_ngoc", 5000)` -> `pr.hearts("chi_ngoc") == TDB.GATE_HEARTS`.
- `farm.social.interact(resident.villager)` with empty hand -> dialogue from that person's lines.
- Regression: `progression_test.gd`, `year2_content_test.gd` (newcomers block 505-540), `year3_story_test.gd` (finale host), `gameplay_test.gd`.

## Risks
| Risk | L x I | Mitigation |
|---|---|---|
| Adding to `friends()` breaks "everyone has 8/10 scenes" test | H x M | step 7 |
| Townsfolk picked as tất niên host in the village | M x L | step 6 |
| Villager blocks a door interactable | M x M | schedule cells off door axis; test checks the cell below each door is free of schedule spots |
| Birthday collision makes `birthday_of` pick the wrong person | L x L | test |

## Rollback
Revert commit; friendship points for removed ids stay in saves harmlessly (`friendship` dict keyed by id).
