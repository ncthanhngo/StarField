---
phase: 7
title: "Món ăn hồi máu và buff"
status: completed
effort: 3h
depends_on: [6]
---

# Phase 7: Món ăn và buff

## Mục tiêu

Có món ăn hồi nhiều máu và món tạo buff tạm thời, nấu từ nông sản, cá và đồ hái lượm của các phase trước, để người chơi chuẩn bị trước khi xuống sâu.

## Hiện trạng

- Đồ ăn hồi thể lực. Máu hồi bằng 20% thể lực (`FOOD_HEAL_SHARE`).
- Tab Chế tạo có `banh_bap`. Không có bếp, không có buff.

## Thiết kế

- Trường mới cho món ăn trong `ItemDB`: `health` (hồi máu trực tiếp, ưu tiên hơn công thức 20%), `buff` = `{"kind", "amount", "minutes"}` (phút trong game).
- `GameState.buffs`: `{kind: {"amount", "until"}}`, với `until` tính bằng giờ game tuyệt đối (ngày × 24 + giờ). Ăn món cùng loại buff thì thay buff cũ. Hết hạn khi qua giờ hoặc khi ngủ.
- Loại buff: `attack` (+% sát thương), `defense` (+phòng thủ), `speed` (+tốc độ đi), `mining` (+1 sức cuốc chim), `luck` (+tỉ lệ quặng và đá quý).
- HUD: dãy icon buff nhỏ dưới đồng hồ, tooltip ghi tên và thời gian còn lại.

Món mới (tab Chế tạo, mục "Món ăn"):

| Món | Nguyên liệu | Hồi | Buff |
|---|---|---|---|
| Canh rau má | 2 rau má, 1 cá cơm | 40 máu | – |
| Cá lóc nướng trui | 1 cá lóc, 1 củ tỏi | 80 máu | phòng thủ +2 trong 3 giờ |
| Lẩu cá linh | 2 cá linh, 1 cải bẹ | 60 máu | sức cuốc +1 trong 4 giờ |
| Gà nướng sả ớt | 2 trứng, 1 ớt, 1 tỏi | 50 máu | tấn công +15% trong 3 giờ |
| Chè đậu xanh | 2 đậu cô ve, 1 mía | 30 máu | tốc độ +1 trong 4 giờ |
| Cháo nấm linh chi | 1 nấm linh chi, 1 khoai lang | 150 máu | – |
| Gỏi cá thu may mắn | 1 cá thu, 1 dưa leo, 1 hoa mai | 40 máu | may mắn trong 5 giờ |

Tạp Hóa Bà Sáu bán thêm "Cơm nắm muối mè" (hồi 30 máu, 60G) để người chơi đầu game có đồ hồi máu.

## File

| File | Thao tác |
|---|---|
| `scripts/data/item_db.gd` | món mới |
| `scripts/data/craft_db.gd` | công thức, mục "Món ăn" |
| `scenes/ui/crafting_page.gd` | chia mục |
| `scripts/autoload/game_state.gd` | `buffs`, `buff(kind)`, hết hạn, lưu |
| `scenes/world/farm_tools.gd` | ăn món: hồi máu và buff |
| `scenes/ui/hud_widgets.gd` | dãy icon buff |
| các chỗ đọc chỉ số | sát thương, phòng thủ, tốc độ (`player.gd`), sức cuốc, tỉ lệ quặng (`MineDB.pick_rock`) cộng buff |
| `tools/item_art_extra.gd` | icon món và buff |

## Kiểm tra

- Test:
  - Ăn cá lóc nướng trui thì `defense()` tăng 2. Qua 3 giờ game thì về như cũ.
  - Ngủ xóa buff.
  - Ăn món cùng loại thì thay buff cũ, không cộng dồn.
  - Món có `health` hồi đúng số máu.
