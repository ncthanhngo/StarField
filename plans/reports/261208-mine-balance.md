# Mine balance report (100 floors)

Date: 2026-12-08. Numbers come from `scripts/data/mine_db.gd`, measured headless (`MineDB.monster_stats`,
`MineGenerator.generate` averaged over days 1–3). Checked by `tests/gameplay_test.gd` ("floor N creatures match
the balance table").

## Creatures per checkpoint floor

| Floor | Count | Creature health | Contact damage | Ore share | Rock health | Plan table (health / damage) |
|---|---|---|---|---|---|---|
| 5 (rest) | 1 | 5 | 7–8 | 16% | ×1 | 4–6 / 6–9 ✓ |
| 24 | 6 | 8–18 | 10–14 | 22% | ×1 | 8–20 / 10–14 ✓ |
| 26 | 6 | 13–21 | 9–13 | 23% | ×1.5 | — |
| 49 | 10 | 26–43 | 15–22 | 30% | ×1.5 | 25–45 / 14–24 ✓ |
| 51 | 10 | 30–42 | 15–20 | 30% | ×2 | — |
| 74 | 14 | 61–85 | 25–34 | 37% | ×2 | 60–90 / 24–36 ✓ |
| 76 | 14 | 66–76 | 22–28 | 38% | ×3 | — |
| 99 | 14 | 134–155 | 37–47 | 45% | ×3 | 120–160 / 36–50 ✓ |

Growth: health +4.5% and damage +3% per floor below the region's first floor (the plan's draft said 6% / 2%;
those rates could not meet its own checkpoint table with the plan's base stats, so the rates and bases were
tuned to the table, which the plan names as the test reference).

Average creature health always rises at a region boundary (24→26, 49→51, 74→76). Average damage dips slightly
at each boundary (for example 11.75 → 10.75 at 24→26): with 1.69× damage growth inside a region, a strict rise
would push the last floors of the next region out of the table's damage range. The new region's creatures hit
a little softer and have far more health, and the player usually arrives with new armour. Health
(bóng ma 66, mắt đá 70) was raised so the Hang Cổ entry is not easier than floor 74.

Caves: 410–520 floor cells; 58–70 rocks on normal floors (cap 70), about 38 on rest floors. The fallback cave
was used in fewer than 10 of 297 generations (test bound).

## Player side

Max health = 100 + 5 × Mining level + 10 × stone hearts. There are 12 hearts to find (rest-floor chests 10, 20,
30, 40, 60, 70, 80, 90 and the 4 bosses); at most 10 can be eaten.

| Arrival at | Expected kit | Swings per creature | Hits taken to fall (no food) |
|---|---|---|---|
| 24 | copper sword 5, áo da 2, ~125 health | 2–4 | ~11 (8–12 per hit) |
| 49 | iron sword 8 / dao găm băng 11, áo vảy đồng 4, ~170 health | 3–6 | ~10 (11–18 per hit) |
| 74 | gold sword 12 / búa đá băng 20, giáp vảy băng 7, ~200 health | 4–7 | ~9 (18–27 per hit) |
| 99 | tinh kim sword 22 / búa nham thạch 34, giáp nham 10–14, ~250 health | 5–7 | ~9 (23–37 per hit) |

Weapon damage per second (single target): sword 12/0.4 s = 30, dao găm băng 11/0.25 s = 44, búa đá băng
20/0.7 s ≈ 29, but it hits up to 5 cells. Daggers lead on single targets and hammers on crowds, as intended.

## Bosses

| Boss | Health | Attacks (warning ≥ 0.6 s) | Swings with the expected weapon |
|---|---|---|---|
| Chằn Tinh (25) | 160 | slam 26 within 44 px | 32 copper / 20 iron |
| Thuồng Luồng Băng (50) | 420 | breath line 34, dive 32 | 35 gold sword / 38 dao găm băng |
| Hỏa Xà (75) | 800 | fire pools 40, dash 44 | 40 búa đá băng / 67 gold sword |
| Hồ Tinh Chín Đuôi (100) | 1400 | 9 fireballs 40, blink 50, 2 ghosts at half health | 64 tinh kim / 42 búa nham thạch |

The fights should take 1–3 minutes with dodging. Every boss attack lands only if the player is still inside the
warned area.

## Economy

- New sell prices: tinh kim 60G, tơ nhện 40G, chất nhờn 35G, vảy rắn 90G, tinh chất ma 150G. Trophies sell for 1G
  (keepsakes).
- Tier-5 tools: 10000G + 5 tinh kim each (smith discount 25% once Lò Rèn is restored). Tinh kim armour: 5000G + 10
  tinh kim.
- A Hang Cổ floor gives about 70 × 0.4 × 26/82 ≈ 9 tinh kim veins × 2–4 ore, plus a 30% big vein (4–8). One deep
  trip pays for a tier-5 upgrade's ore.

## Watch in play

- The damage dip at region starts (see above): if Hang Băng feels too easy at first, raise its base damage by 1–2.
  Floor 49 has 2 points of headroom in the table.
- Hồ Tinh's 9 fireballs at 40 each: two hits nearly halve a 250-health player wearing giáp nham. Consider 32 if it
  feels unfair.
- Lifesteal ring (10%) with búa nham thạch on a group of 5: up to 17 health per swing. Strong, but late.
