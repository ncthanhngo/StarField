---
phase: 8
title: "Quặng tinh kim, đá cứng và phần thưởng"
status: completed
effort: 3h
depends_on: [1, 6]
---

# Phase 8: Quặng và phần thưởng

## Mục tiêu

Xuống sâu có lời rõ ràng: quặng nhiều hơn, quặng mới tốt hơn, rương có quà, và một bậc nâng cấp công cụ mới.

## Thiết kế

- **Quặng tinh kim** (`tinh_kim_ore`, bán 60G): mạch tinh kim chỉ ở Hang Cổ, cần cuốc chim vàng.
- **Bậc công cụ thứ 5, "tinh kim":** rìu, cuốc chim, cuốc, bình tưới và kiếm. Giá 10.000G + 5 tinh kim (Lò Rèn, giảm 25% khi xong Gian Lò Rèn). Mỗi nhát tính 5 lần. Bình tưới tinh kim tưới vùng 3×3.
- **Đá cứng hơn theo vùng:** hệ số máu đá ở phase 1. Mạch sắt, vàng và tinh kim cần sức cuốc tối thiểu (`min_power`). Đập bằng cuốc chưa đủ bậc thì có thông báo "Cuốc chim chưa đủ cứng".
- **Mạch quặng lớn** (từ vùng 2): mạch 2×1 ô cho 4–8 quặng. Từ vùng 2, mỗi tầng có một mạch lớn với tỉ lệ 30%.
- **Rương mỏ:**
  - Ở tầng nghỉ: rương có quà cố định ở các tầng có trong bảng phase 6 (vũ khí, giáp, nhẫn, tim đá), mỗi rương nhận một lần (`Progress.mine_chests`).
  - Ở tầng nghỉ còn lại: quặng và đá quý ngẫu nhiên theo vùng, mỗi ngày một lần.
- **Bán và dùng:** đồ rơi của quái mới có giá bán và đều có trong Bộ sưu tập.

## File

| File | Thao tác |
|---|---|
| `scripts/data/item_db.gd` | tinh kim, đồ quái mới |
| `scripts/data/world_db.gd` | `tinh_kim_rock`, mạch lớn, `min_power` |
| `scripts/data/mine_db.gd` | bảng rương |
| `scripts/data/shop_db.gd` | dịch vụ nâng cấp bậc 5 |
| `scripts/autoload/game_state.gd` | `tool_power` tối đa 5, bình tưới 3×3 |
| `scenes/world/farm_tools.gd` | tưới 3×3 |
| `scenes/world/mine.gd` | rương |
| `tools/world_art.gd` | frame đá tinh kim và mạch lớn trong `cave_rocks.png` |
| `tools/item_art_extra.gd` | icon quặng, rương |

## Kiểm tra

- Test:
  - Tầng 80 có mạch tinh kim.
  - Cuốc chim đồng đập mạch tinh kim không vỡ và có thông báo.
  - Rương tầng 10 cho dao găm đồng một lần.
  - Nâng cấp bậc 5 trừ đúng tiền và quặng.
