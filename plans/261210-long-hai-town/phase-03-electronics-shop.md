# Phase 3: Tiệm điện máy

Effort 1.5h · Blocked by: Phase 2 (`ShopDB.price`, building strip, `_make_building`) · Status: done (door cell is (20, 13), the street branch of the layout, not (20, 12))

## Outcome
"Điện máy Long Hải" (8:00–18:00): ready-made processing machines (no materials) and torches, each machine listed once its
recipe is known (`CraftDB.known`), so story pacing does not change (see open question 2 in plan.md).

## Files
| File | Change |
|---|---|
| `tools/long_hai_art.gd` | `_dien_may()` frame 1 (white plaster, slate roof `P.ROOF_SLATE`, wide shop window `P.GLASS`, board) appended to the strip |
| `scenes/world/long_hai_area.gd` | `BUILDINGS["dien_may"] = {"door": Vector2i(20, 12), "frame": 1, "sign": "Điện máy"}` |
| `scripts/data/shop_db.gd` | `SHOPS["dien_may"]`; `stock_for` branch for recipe items |
| `scripts/data/item_db.gd` | `"price"` on `chum_mam`, `vo_ruou`, `noi_duong`, `lo_say`, `may_pho_mai`, `thung_u` (`item_db.gd:462-473`), `torch` (295) |
| `scenes/world/long_hai_services.gd` | door -> `_farm.enter_shop_now`-like open of panel |
| `tests/long_hai_test.gd` | `[electronics]` |
| `docs/gameplay.md` | bullet |

## Steps
1. Art frame + `--script generate_art` + `--import`.
2. `SHOPS["dien_may"] = {"name": "Điện máy Long Hải", "hours": [8, 18], "stock": ["lo_say", "noi_duong", "chum_mam", "vo_ruou", "may_pho_mai", "thung_u", "torch"]}`.
3. `stock_for`: after the existing item-specific branches, before `GATED` (`shop_db.gd:140`): `if CraftDB.RECIPES.has(item): return CraftDB.known(item)` (verified: no current shop stocks a recipe id, so no behaviour change elsewhere; `CraftDB.known` at `craft_db.gd:76-80`).
4. ItemDB prices (starting values, tune later): lo_say 1500, noi_duong 1800, chum_mam 1500, vo_ruou 1500, may_pho_mai 2500, thung_u 1200, torch 25. `"price"` is only read by shops (`shop_panel.gd`, `ShopDB.buy_item`).
5. Services: `farm.long_hai.doors.dien_may.interacted.connect(func() -> void: _open("dien_may"))`; `_open(id)`: closed -> notify (same text as market); else `Sfx.play("door")`, `_farm.shop_requested.emit(id)` (mirrors `farm._open_shop`, `farm.gd:888-895`; that one is private, so keep this 5-line copy rather than widening Farm's API).

## Tests `[electronics]`
- Fresh Progress (no chapters done): `"chum_mam"` not in `stock_for("dien_may", "spring")`, `"torch"` in it (torch recipe has no gate, `craft_db.gd:11`).
- `pr.chapter_done[3] = 1` -> `"chum_mam"`, `"vo_ruou"`, `"noi_duong"` listed; buy `chum_mam` x1 with 2000G -> bag has it, gold 500.
- `"thung_u"` listed only once `pr.buildings.house2` is built (`Progress.built`, `progress.gd:1097-1098`: set `buildings.house2 = gt.day - ShopDB.BUILD_DAYS`).
- Door cell is PATH and reachable.

## Risks
| Risk | L x I | Mitigation |
|---|---|---|
| Machines bought bypass material sinks (wood/stone/ore) | M x L | priced well above material value; gated by recipe |
| A placeable sold here placed outside allowed zones | L x L | placement rules unchanged (`placeables.gd:30-48`) |

## Rollback
Revert commit.
