# Phase 2: Chợ huyện (buy out-of-season seeds/saplings, sell produce x1.15)

Effort 3h · Blocked by: Phase 1 · Status: done

## Outcome
A market hall on Long Hải's main street. X at it (6:00–13:00): choice "Mua hạt giống, cây giống" (shop panel, any season,
saplings without the bat-survey gate, +25% price) / "Bán <món đang cầm> (<n>G)" (crop/fish/forage stack, paid now at
`ItemDB.sell_price * 1.15`) / "Thôi".

## Files
| File | Change |
|---|---|
| `tools/long_hai_art.gd` | `_market()` frame; `make_all` saves `long_hai_buildings.png` = strip of 80x80 frames (frame 0 market) |
| `scenes/world/long_hai_area.gd` | `BUILDINGS` const, `doors`, `_make_building()` |
| `scenes/world/town_area.gd` | extract sign lettering (lines 419-426) to `static func add_sign_text(prop: Node2D, text: String)`; `_make_shop` calls it |
| `scripts/data/shop_db.gd` | `SHOPS.cho_huyen`, `price()`, `mult`/`any_season` in `stock_for`, `buy_item(..., shop_id := "")` |
| `scenes/ui/shop_panel.gd` | prices via `ShopDB.price(shop_id, id)`; pass `shop_id` to `buy_item` |
| `scripts/data/long_hai_db.gd` | `MARKET_MULT`, `SELL_TYPES`, `sell_price()` |
| `scenes/world/long_hai_services.gd` | `market()`, `sell_selected()` |
| `tests/long_hai_test.gd` | `[market]` |
| `docs/gameplay.md` | market bullet |

## Steps
1. **Art** `tools/long_hai_art.gd`: reuse the village helpers instead of copying them: `var v = load("res://tools/village_art.gd").new(w)` then `v._planks_wall`, `v._hip_roof(img, P.ROOF_CLAY)`, `v._corner_posts`, `v._footing`, `v._board(img, …)`, `v._crates`, `v._sack`, `v._finish` (all exist: `tools/village_art.gd:231-547`). Same 80x80 geometry as town shops, so the board sits where `TownArea.SIGN_TEXT` expects. Market look: open front (no wall between posts), produce crates `P.PRODUCE`, striped awnings. `w._save(v._strip([_market()]), "long_hai_buildings.png")`. Run generate_art + `--import`.
2. **Sign helper** `town_area.gd`: move the `SignName` Node2D block (`town_area.gd:419-426`) into `static func add_sign_text(prop: Node2D, text: String) -> void`; `_make_shop` calls `add_sign_text(shop, SHOP_SIGNS[id])`. Pure extraction; town tests must stay green.
3. **Zone** `long_hai_area.gd`:
   ```gdscript
   const BUILDINGS_TEX: Texture2D = preload("res://assets/sprites/long_hai_buildings.png")
   ## id -> door cell (local; the door's bottom-centre is the cell's top-left, on a street cell), frame, sign.
   const BUILDINGS := {"cho": {"door": Vector2i(9, 13), "frame": 0, "sign": "Chợ huyện"}}
   var doors: Dictionary = {} # id -> Interactable
   ```
   `_make_building(map, id)` = trimmed copy of `TownArea._make_shop` (`town_area.gd:404-416`): `map.add_prop("LongHai_" + id, BUILDINGS_TEX, _world(door), Rect2(-37, -46, 74, 43), Rect2(frame * 80, 0, 80, 80), 90.0)`, `_add_interactable(..., Vector2(0, -6), Vector2(16, 12))`, `needs_interact`, `TownArea.add_sign_text(prop, sign)`, `_mark(Rect2i(door.x - 3, door.y - 5, 6, 5))`. Call for every BUILDINGS id in `build()` before trees/decor.
4. **ShopDB** `scripts/data/shop_db.gd`:
   - `SHOPS["cho_huyen"] = {"name": "Chợ huyện Long Hải", "hours": [6, 13], "mult": 1.25, "any_season": true, "stock": SEEDS + OrchardDB.SAPLINGS + ["hom_thanh_long"]}` (village already sells every seed in season; the town's value is out-of-season seeds for the greenhouse / next season and saplings before the bat survey).
   - `## Price of item id at shop (its "mult", 1 by default).` `static func price(shop_id: String, id: String) -> int: return roundi(ItemDB.get_item(id).price * shop(shop_id).get("mult", 1.0))`.
   - `stock_for`: `var any_season: bool = shop(id).get("any_season", false)` at top; sapling branch (`shop_db.gd:144-145`) `return any_season or …`; last line (146) `… != ItemDB.TYPE_SEED or any_season or ItemDB.in_season(...)`. Other branches untouched.
   - `buy_item(id: String, n: int, shop_id := "") -> String`: `var cost: int = price(shop_id, id) * n`. Existing callers (`shop_panel.gd:102`, tests `gameplay_test.gd:2737-2750`, `year1_test.gd:153`) keep working (default "" -> mult 1).
5. **ShopPanel** `scenes/ui/shop_panel.gd`: `_describe` line 86 uses `ShopDB.price(shop_id, id)`; `_buy` line 101 `var cost := ShopDB.price(shop_id, id) * n`, line 102 `ShopDB.buy_item(id, n, shop_id)`.
6. **LongHaiDB**: `const MARKET_MULT := 1.15`; `const SELL_TYPES: Array[String] = [ItemDB.TYPE_CROP, ItemDB.TYPE_FISH, ItemDB.TYPE_FORAGE]`; `static func sell_price(id: String, q: int) -> int: return roundi(ItemDB.sell_price(id, q) * MARKET_MULT)` (quality + profession bonus already inside `ItemDB.sell_price`, `item_db.gd:769-770`).
7. **Services** `long_hai_services.gd`:
   - `setup`: `farm.long_hai.doors.cho.interacted.connect(market)`.
   - `market()`: guest -> notify; `not ShopDB.is_open("cho_huyen", hour)` -> notify "%s đã đóng cửa. Giờ mở cửa: %s." (same wording as `farm.gd:889-891`); options `buy`, `sell` (only if the selected item's type is in SELL_TYPES; label shows total), `""`. `buy` -> `_farm.shop_requested.emit("cho_huyen")`; `sell` -> `sell_selected()` + notify "Bán %d %s được %dG." + `Sfx.play("coin")`.
   - `## Sells the whole selected stack (crops, fish, forage) for gold now. Returns the gold, 0 if it does not buy it.` `sell_selected() -> int`: `id := GameState.selected_id()`; refuse if type not in SELL_TYPES; `s = GameState.slots[GameState.selected]`, `q := GameState.q_of(s)`, `total := LongHaiDB.sell_price(id, q) * s.count`; `GameState.remove_at(GameState.selected, s.count)`; `GameState.add_gold(total)`; `Progress.add_stat("earned", total)` (as `collect_shipping`, `game_state.gd:261-266`).

## Tests `[market]` (tests/long_hai_test.gd)
- `SDB.price("cho_huyen", "turnip_seed") == 25` and `SDB.price("general", "turnip_seed") == 20`.
- winter: `"turnip_seed"` and `"cay_vai"` in `stock_for("cho_huyen", "winter")` with `bat_survey` 0; neither in `stock_for("general", "winter")`.
- gold 1000: `buy_item("turnip_seed", 5, "cho_huyen") == ""` and gold == 875.
- slot `{"id": "tomato", "count": 3, "q": 1}` selected: `sell_selected() == roundi(DB.sell_price("tomato", 1) * 1.15) * 3`, slot null, gold up by that, `stats.earned` up.
- `"wood"` selected -> 0, slot unchanged.
- hour 15 -> `market()` notifies closed, no choice emitted; hour 9 -> choice has `sell` only with a crop in hand.
- door cell of `cho` is PATH and reached by the phase-1 flood fill.
- Regression: `gameplay_test.gd` (shop/stock tests 2737-2750), `year1_test.gd` (den_dat_2 buy).

## Risks
| Risk | L x I | Mitigation |
|---|---|---|
| Buying at x1.25 then shipping at x1 is pointless; selling x1.15 undercuts chợ phiên (x1.1 / x1.3 liked, `market_db.gd:12-13`) | L x M | bus fare 100G round trip + time offsets it; numbers in LongHaiDB for tuning |
| `add_sign_text` extraction breaks shop signs | L x L | pure move; compare screenshot |
| Out-of-season seeds bought but cannot be planted outside | M x L | already refused at `farm_tools.gd:308` except greenhouse beds; docs say so |

## Rollback
Revert commit; ShopDB defaults keep other shops identical.
