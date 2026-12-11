# Phase 4: Bưu điện, gửi quà cho mẹ

Effort 3h · Blocked by: Phase 1 (Phase 2 for the building strip/helper) · Status: done

## Outcome
Once a week (days 1–7, 8–14 … like `Progress.gift_week`), holding an item at the post office (8:00–17:00) the player sends
one to mother for 30G. Two mornings later a letter "Thư của Mẹ" arrives: a line about what was sent (reserved before the
story reveals her past, warm after `mom_story`), with a small gift from Hà Nội that rotates (chè Shan tuyết, kẹo lạc,
seeds, trà gừng, a little money). After mother moves back (`mother_moves_back`, year 3) the clerk says she lives in the
village now (open question 3).

## Loop
```
post_office() -> choice "Gửi 1 <món> cho mẹ (30G)" -> send_parcel(item)
   -> Progress.post = {"week": w, "count": n+1, "reply": day + POST_DAYS, "item": item}
Progress.deliver_mail(day >= post.reply) -> mailbox += "mom:<n>:<item>"; post.reply = 0
farm._read_mail -> Progress.read_letter -> MailDB.letter("mom:…") -> LongHaiDB.mom_letter(id) -> items (gold or bag; overflow -> parcel, existing code progress.gd:735-744)
```

## Files
| File | Change |
|---|---|
| `tools/long_hai_art.gd` | `_buu_dien()` frame 2 (`P.PLASTER_YELLOW` walls, `P.ROOF_CLAY`, board) |
| `scenes/world/long_hai_area.gd` | `BUILDINGS["buu_dien"] = {"door": Vector2i(32, 13), "frame": 2, "sign": "Bưu điện"}` |
| `scripts/data/long_hai_db.gd` | `POST_FEE := 30`, `POST_DAYS := 2`, `POST_HOURS := [8, 17]`, `MOM_GIFTS`, `MOM_LINES`, `static func mom_letter(id)` |
| `scripts/autoload/progress.gd` | `var post`, reset/save/load, reply in `deliver_mail` |
| `scripts/data/mail_db.gd` | `letter()`: `"mom:"` prefix -> `LongHaiDB.mom_letter(id)` |
| `scenes/world/farm.gd:306` | sender name fallback for non-villagers |
| `scenes/world/long_hai_services.gd` | `post_office()`, `send_parcel(item)` |
| `tests/long_hai_test.gd` | `[post office]` |
| `docs/gameplay.md` | bullet; also mention in `## Làng Vĩnh Hy: ký ức gia đình… cuộc gọi của mẹ` (line 631) one line |

## Steps
1. Art frame, generate_art, `--import`.
2. **Progress** (`scripts/autoload/progress.gd`):
   - Var near `calls_heard` (74): `## Parcels to mother from the Long Hải post office: week last sent, how many ever, the day her reply comes (0 none), what was sent.` `var post: Dictionary = {"week": -1, "count": 0, "reply": 0, "item": ""}`.
   - `reset()` (94-145): same literal.
   - `save_state()` (1254): `"post": post.duplicate()`; `load_state()` (1271): `post.merge(s.get("post", {}), true)` after reset (pattern of `colony`, line ~1305). World part of the save automatically (`SaveGame.split`, `save_game.gd:33-43`; not in `PLAYER_PROGRESS`).
   - `deliver_mail()` after the phase-1 bus block:
     ```gdscript
     if post.reply > 0 and day >= post.reply: # mother's answer to the last parcel (LongHaiDB.mom_letter)
         mailbox.append("mom:%d:%s" % [post.count, post.item])
         post.reply = 0
     ```
3. **LongHaiDB**:
   - `MOM_GIFTS := [{"che_shan": 2}, {"keo_lac": 5}, {"cauliflower_seed": 5}, {"ginger_tea": 3}, {"gold": 300}]` (ids verified in `item_db.gd`: che_shan 489, keo_lac 285, cauliflower_seed 124, ginger_tea 273; `"gold"` handled by `read_letter`, `progress.gd:731-733`).
   - `MOM_LINES := {"reserved": {"crop": …, "fish": …, "other": …}, "warm": {…}}`, each with one `%s` for the item name (lowercase). Reserved: short, guarded ("Mẹ nhận được %s rồi. Con lo giữ sức khỏe."). Warm: mentions ông Bảy / the village. Text Vietnamese, ≤ 2 sentences.
   - ```gdscript
     ## Mother's answer to parcel "mom:<n>:<item>" (Progress.post): her words by what came and how far the story is,
     ## and a little something from Hà Nội (MOM_GIFTS in turn).
     static func mom_letter(id: String) -> Dictionary:
         var n := int(id.get_slice(":", 1))
         var item := id.get_slice(":", 2)
         var tier := "warm" if Progress.stat_value("mom_story") > 0 else "reserved"
         var kind := {ItemDB.TYPE_CROP: "crop", ItemDB.TYPE_FISH: "fish"}.get(ItemDB.get_type(item), "other")
         return {"from": "Mẹ", "items": MOM_GIFTS[(n - 1) % MOM_GIFTS.size()].duplicate(),
             "text": MOM_LINES[tier][kind] % ItemDB.get_item_name(item).to_lower()}
     ```
     (`mom_story` is the MQ30 stat, set in `scenes/world/year2_story.gd:74` or by CallDB `mom_far`, `call_db.gd:23`.)
4. **MailDB.letter** (`mail_db.gd:57-70`): before the final `return {}` add `if id.begins_with("mom:"): return LongHaiDB.mom_letter(id)`.
5. **Farm._read_mail** (`farm.gd:306`): `var who: String = TownDB.VILLAGERS[l.from].name if TownDB.VILLAGERS.has(l.from) else l.from` then `dialogue_requested.emit("Thư của " + who, text)`. Only caller indexing `l.from` (grep: `farm.gd:306`; `collection_page.gd:104` is unrelated `m.from`).
6. **Services**:
   - `setup`: `farm.long_hai.doors.buu_dien.interacted.connect(post_office)`.
   - `## Why parcel item cannot go to mother now ("" when it can): she lives here now, already sent this week, her answer still on the way, nothing fit to send in hand, no money for the stamp.`
     `func post_block(item: String) -> String` — checks in that order: `Progress.stat_value("mother_moves_back") > 0`; `Progress.post.week == (GameTime.day - 1) / 7`; `Progress.post.reply > 0` (prevents overwriting an undelivered reply across a week boundary); `item == ""` or type in `[TYPE_TOOL, TYPE_KEEPSAKE]`; `GameState.gold < POST_FEE`.
   - `func send_parcel(item: String) -> String`: `post_block` else `GameState.spend_gold(POST_FEE)`, `GameState.remove_at(GameState.selected, 1)`, set `Progress.post` (week, count+1, reply day + POST_DAYS, item), return "".
   - `post_office()`: guest -> notify; out of `POST_HOURS` -> notify; `why := post_block(held)`; if why != "" -> `dialogue_requested("Bưu điện", why + " (Mỗi tuần gửi được một món.)")`; else choice `[["send", "Gửi 1 %s cho mẹ (%dG)", ""], ["", "Thôi", ""]]` -> on send: `send_parcel`, notify "Đã gửi. Vài hôm nữa mẹ hồi âm.", `Sfx.play("coin")`.

## Tests `[post office]`
- Day 30 (week 4), hour 10, gold 100, slot selected `tomato` x3: `send_parcel("tomato") == ""`, count 2 left, gold 70, `post.reply == 32`, `post.count == 1`.
- Same week again -> refused; day 36 (week 5) but reply pending -> refused.
- `deliver_mail(31)` -> no `mom:` id; `deliver_mail(32)` -> mailbox has `"mom:1:tomato"`, `post.reply == 0`.
- `MailDB.letter("mom:1:tomato")`: from "Mẹ", items `{"che_shan": 2}`, text contains "cà chua"; with `stats.mom_story = 1` the text differs (warm).
- Read through `farm._read_mail()` with the letter first in the mailbox: captured dialogue title == "Thư của Mẹ", bag has 2 che_shan.
- `stats.mother_moves_back = 1` -> `post_block` non-empty.
- Save: `var s = pr.save_state(); pr.load_state(s)` -> `pr.post == s.post`; `load_state` of a state without `"post"` -> default `{"week": -1, …}`; `SaveGame.split(...)` puts `post` in `world.progress` (pattern `gameplay_test.gd:2075-2078`).

## Risks
| Risk | L x I | Mitigation |
|---|---|---|
| `TownDB.VILLAGERS["Mẹ"]` crash in mail reader | H x H (if step 5 missed) | step 5 + test reads via `_read_mail` |
| Reply lost when sending again before it arrives | M x M | `post.reply > 0` blocks sending |
| Free item duplication via full bag | L x L | gifts overflow to `parcels` (existing `read_letter`) |

## Rollback
Revert commit. Saves with `post` load fine on old code (unknown key ignored by `load_state`).
