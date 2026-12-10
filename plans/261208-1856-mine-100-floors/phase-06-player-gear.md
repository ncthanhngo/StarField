---
phase: 6
title: "Máu tối đa, vũ khí, giáp và nhẫn"
status: completed
effort: 7h
depends_on: [1]
---

# Phase 6: Người chơi mạnh lên

## Mục tiêu

Người chơi có đủ cách để theo kịp độ khó: máu tối đa cao hơn, vũ khí mạnh và đa dạng hơn, giáp giảm sát thương, nhẫn có tác dụng đặc biệt.

## Hiện trạng

- `GameState.max_health()` = 100 + 5 × cấp Khai khoáng (tối đa 150).
- Kiếm `kiem` có 4 bậc theo `GameState.tool_power("kiem")`, sát thương 3/5/8/12, nâng ở lò rèn. Cung vàng sát thương 2, tầm 5.
- Rìu và cuốc chim đánh quái `TOOL_DAMAGE` = 1.
- Không có giáp hay nhẫn. Không có ô trang bị.

## Thiết kế

**Máu tối đa:**
- Giữ +5 mỗi cấp Khai khoáng.
- **Tim đá** (`tim_da`): dùng (ăn) để tăng vĩnh viễn 10 máu tối đa, tối đa 10 quả (+100). Có ở rương tầng nghỉ (mỗi tầng 10, 20... nhận một lần) và ở lần hạ đầu mỗi trùm. Lưu `Progress.stats.hearts_used`.
- Máu tối đa cuối game: 100 + 50 + 100 = 250.

**Vũ khí.** Ba loại, mỗi loại có `damage`, `speed` (thời gian hồi giữa hai nhát) và `crit` (tỉ lệ chí mạng ×2):

| Loại | Cảm giác | Tầm |
|---|---|---|
| Kiếm | cân bằng | ô trước mặt và hai ô chéo (như hiện tại) |
| Dao găm | nhanh (hồi 0,25 s), crit cao, sát thương thấp | chỉ ô trước mặt |
| Búa | chậm (hồi 0,7 s), sát thương cao, đẩy lùi xa | ô trước mặt và hai bên |

Bảng vũ khí (`ItemDB`, type tool, trường `weapon`):

| Vũ khí | Loại | Sát thương | Nguồn |
|---|---|---|---|
| Kiếm rỉ → đồng → sắt → vàng | kiếm | 3 / 5 / 8 / 12 | như hiện tại (lò rèn) |
| Kiếm tinh kim | kiếm | 22 | lò rèn, cần quặng tinh kim (phase 8) |
| Dao găm đồng | dao găm | 4 | rương tầng 10 |
| Dao găm băng | dao găm | 11 | rương tầng 40 |
| Dao găm hỏa ngọc | dao găm | 20 | rương tầng 70 |
| Búa gỗ lim | búa | 9 | rương tầng 15 |
| Búa đá băng | búa | 20 | rương tầng 45 |
| Búa nham thạch | búa | 34 | rương tầng 65 |
| Kiếm Thạch Sanh | kiếm | 45 | trùm tầng 100 |

Lò Rèn bán thêm dao găm và búa cấp đầu khi `mine_depth` ≥ 30 (mỗi món một lần). Giảm giá của Gian Lò Rèn (đình) áp dụng cho dịch vụ rèn.

**Giáp và nhẫn:**
- Thêm **trang "Trang bị"** trong menu E (cạnh Túi đồ): 1 ô giáp và 2 ô nhẫn. Click món trong túi để mặc, click ô để tháo. Đồ đang mặc nằm ngoài túi.
- `GameState.equipment = {"armor": id|"", "ring1": id|"", "ring2": id|""}`.
- Giáp có `defense`. Sát thương nhận vào là `max(1, raw - defense)` qua `GameState.hurt_by(raw)`.

| Giáp | Phòng thủ | Nguồn |
|---|---|---|
| Áo da | 2 | Lò Rèn 1.000G (mine_depth ≥ 10) |
| Áo vảy đồng | 4 | rương tầng 20 |
| Giáp vảy băng | 7 | trùm tầng 50 |
| Giáp nham | 10 | rương tầng 80 |
| Giáp tinh kim | 14 | lò rèn: 10 tinh kim + 5.000G |

| Nhẫn | Tác dụng | Nguồn |
|---|---|---|
| Nhẫn đom đóm | quầng sáng quanh người trong hang | rương tầng 5 |
| Nhẫn nam châm | hút vật rơi xa hơn | rương tầng 30 |
| Nhẫn hồi sức | hồi 1 máu mỗi 3 giây khi không bị đánh | rương tầng 35 |
| Nhẫn chiến binh | +10% sát thương | rương tầng 55 |
| Nhẫn hỏa xà | 10% hút máu khi đánh trúng | trùm tầng 75 |
| Nhẫn ngọc lục bảo | +1 tốc độ đi | chế tạo: 3 lục bảo + 2 vàng |

## File

| File | Thao tác |
|---|---|
| `scripts/data/item_db.gd` | vũ khí, giáp, nhẫn, tim đá; `weapon_stats(id)` thay cho `weapon_damage` (giữ hàm cũ gọi qua) |
| `scripts/autoload/game_state.gd` | `equipment`, `defense()`, `hurt_by(raw)`, `max_health()` cộng tim, lưu và tải bằng `.get` |
| `scenes/world/farm_tools.gd` | tốc độ và tầm theo loại vũ khí, chí mạng, nhẫn chiến binh và hút máu |
| `scenes/world/mine_monsters.gd` | gọi `hurt_by` |
| `scenes/ui/equipment_page.gd` | tạo trang Trang bị |
| `scenes/ui/game_menu.gd` | thêm tab |
| `scripts/data/shop_db.gd` | hàng lò rèn theo độ sâu |
| `scripts/data/craft_db.gd` | nhẫn ngọc lục bảo |
| `tools/item_art_extra.gd` | icon vũ khí, giáp, nhẫn, tim đá |

## Các bước

1. Dữ liệu và icon.
2. `GameState`: trang bị, phòng thủ, máu tối đa. Đổi mọi chỗ gọi `hurt` từ quái sang `hurt_by`.
3. Chiến đấu: tốc độ, tầm và chí mạng theo loại.
4. Trang Trang bị. Chụp màn hình kiểm tra.
5. Hiệu ứng nhẫn.

## Kiểm tra

- Test:
  - Tim đá tăng 10 máu tối đa, không quá 10 quả.
  - Giáp phòng thủ 7 nhận đòn 20 thì mất 13; đòn 5 thì mất 1.
  - Mặc và tháo không làm mất đồ, kể cả khi túi đầy (khi đó không cho tháo).
  - Dao găm đánh được hai nhát trong thời gian búa đánh một.
  - Bản lưu cũ (không có `equipment`) tải được.
