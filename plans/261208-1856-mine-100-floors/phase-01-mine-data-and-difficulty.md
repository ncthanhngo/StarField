---
phase: 1
title: "Dữ liệu mỏ và đường cong độ khó"
status: completed
effort: 4h
depends_on: []
---

# Phase 1: Dữ liệu mỏ và đường cong độ khó

## Mục tiêu

Mọi con số của mỏ nằm trong một file dữ liệu mới, `scripts/data/mine_db.gd`. Các phase sau chỉ đọc từ đó.

## Hiện trạng

- `WorldDB.MINE_LEVELS = 20` và `MINE_ELEVATOR_STEP = 5`.
- `pick_cave_rock(rng, level)`: thạch anh từ tầng 4, sắt từ 6, thạch anh tím từ 8, vàng từ 12, đá quý từ 6.
- `MONSTERS`: 3 loài thường và Chằn Tinh. `monster_count(level)` tối đa 6 con.
- `ResourceField.refill_cave`: số đá là `CAVE_ROCK_COUNT + mine_level - 1`.

## Thiết kế

`MineDB` (class_name, RefCounted, chỉ hằng số và hàm static):

| Hằng số | Giá trị |
|---|---|
| `FLOORS` | 100 |
| `LIFT_STEP` | 5 |
| `REGIONS` | 4 vùng, mỗi vùng có `first`, `last`, `name`, `tiles` (frame trong tileset), `tint`, `darkness`, `boss`, `ores`, `monsters` |
| `BOSS_FLOORS` | [25, 50, 75, 100] |

Bốn vùng:

| Vùng | Tầng | Quặng chính | Đá quý | Quái (phase 4) | Trùm |
|---|---|---|---|---|---|
| Hang Đất | 1–25 | đồng, than, thạch anh | hoàng ngọc | bọ hang, dơi, chuột đất, nhện hang | Chằn Tinh (25) |
| Hang Băng | 26–50 | sắt, than, thạch anh băng | ngọc thạch, lam ngọc | dơi băng, slime băng, người tuyết đá, ma trơi lạnh | Thuồng Luồng Băng (50) |
| Hang Lửa | 51–75 | vàng, sắt, than | lục bảo, hồng ngọc | bọ lửa, dơi lửa, rắn nham, ma trơi | Hỏa Xà (75) |
| Hang Cổ | 76–100 | tinh kim (mới), vàng | kim cương, mọi đá quý | lính đá, bóng ma, nhện cổ, mắt đá | Hồ Tinh Chín Đuôi (100) |

**Đường cong độ khó.** `t = (tầng - 1) / 99`, chạy từ 0 tới 1.

- Máu quái: `hp_base × (1 + 0,06 × (tầng - tầng_đầu_loài))`. Quái vùng sau có `hp_base` cao hơn hẳn: khoảng 5, 25, 60, 120.
- Sát thương quái: theo bảng của loài, cộng 2% mỗi tầng tính từ tầng loài xuất hiện.
- Số quái mỗi tầng: `mini(2 + tầng / 6, 14)`. Tầng nghỉ (chia hết cho 5, trừ tầng trùm) có 0–1 con.
- Số đá mỗi tầng: theo diện tích hang, khoảng 18% ô sàn, tối đa 70.
- Máu đá (`hp` của cave rock): ×1 ở Hang Đất, ×1,5 ở Hang Băng, ×2 ở Hang Lửa, ×3 ở Hang Cổ. Mạch quặng vùng sau cần cuốc chim bậc tương ứng (`min_power`): sắt 2, vàng 3, tinh kim 4.
- Tỉ lệ quặng: tỉ lệ mạch quặng trên tổng số đá tăng từ 15% (tầng 1) lên 45% (tầng 100). Số quặng rơi mỗi mạch là 1–2 ở vùng 1 và lên 2–4 ở vùng 4.

Bảng kiểm tra (test phase 9 dùng):

| Tầng | Số quái | Máu quái thường (khoảng) | Sát thương (khoảng) | Máu đá thường | Tỉ lệ quặng |
|---|---|---|---|---|---|
| 5 | 0–1 (tầng nghỉ) | 4–6 | 6–9 | 2 | ~17% |
| 24 | 6 | 8–20 | 10–14 | 2 | ~22% |
| 49 | 10 | 25–45 | 14–24 | 3 | ~29% |
| 74 | 14 | 60–90 | 24–36 | 4 | ~37% |
| 99 | 14 | 120–160 | 36–50 | 6 | ~45% |

## File

| File | Thao tác |
|---|---|
| `scripts/data/mine_db.gd` | tạo: vùng, đường cong, `region_of(floor)`, `is_rest(floor)`, `is_boss(floor)`, `monster_count`, `monster_stats(kind, floor)`, `ore_share(floor)`, `pick_rock(rng, floor)`, `rock_hp_mult(floor)` |
| `scripts/data/world_db.gd` | `MINE_LEVELS` và `MINE_ELEVATOR_STEP` trỏ sang `MineDB`. Chuyển `pick_cave_rock`, `GEMS`, `monster_count` và `pick_monster` sang `MineDB`, giữ hàm cũ làm lớp gọi qua để code hiện tại không vỡ |
| `scripts/data/skill_db.gd` | thành tựu mỏ: giữ `mine_10`, `mine_20`; thêm `mine_50` và `mine_100` |

## Các bước

1. Tạo `MineDB` với bảng vùng và các hàm đường cong.
2. Chuyển dữ liệu mỏ đang có trong `WorldDB` sang và để `WorldDB` gọi qua.
3. `--import` (class_name mới), kiểm tra headless, chạy test cũ: phải PASS mà chưa đổi hành vi tầng 1–20 ngoài con số.

## Kiểm tra

- Test cũ về mỏ vẫn qua, hoặc được sửa lại theo bảng mới (ghi rõ trong phase 9).
- In bảng ở trên bằng một test nhỏ, so với thiết kế.

## Rủi ro

- Test hiện có kiểm tra trùm ở tầng 20 và thang máy đến 20. Phase 9 sửa các test này.
