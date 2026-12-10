---
phase: 2
title: "Hang sinh ngẫu nhiên theo vùng"
status: completed
effort: 9h
depends_on: [1]
---

# Phase 2: Hang sinh ngẫu nhiên theo vùng

## Mục tiêu

Tầng 2–100 là một zone mới tên `"mine"`. Mỗi tầng có hình hang riêng, sinh bằng seed. Tầng 1 vẫn là phòng `cave` cũ, đóng vai sảnh mỏ.

## Hiện trạng

- `CaveInterior`: một phòng vẽ sẵn 256×192 (`cave_inside.png`), đá đặt trên `rock_cells` cố định.
- `ResourceField.cave_cells`, `mine_level` và `refill_cave()` dùng các ô đó.
- `MineMonsters` chỉ chạy khi `_farm.zone == "cave"` và chỉ đứng trên `cave_cells`.
- `Zone.build_room` dựng tường từ hình chữ nhật sàn. `paint_ground` dùng TileMapLayer cho khu ngoài trời.

## Thiết kế

**Zone mới `MineFloor`** (`scenes/world/mine_floor.gd`, extends `Zone`):
- Đặt ở `WorldDB.ZONE_ORIGINS["mine"]`, ngoài khu đã dùng (ví dụ `Vector2(10400, 0)`).
- Lưới tối đa 40×28 ô.
- `dark = true`. Độ tối và tông màu lấy từ vùng.
- Hai `TileMapLayer`: sàn và tường. Tileset mới `assets/sprites/mine_tiles.png` có 4 hàng (mỗi vùng một hàng), mỗi hàng gồm sàn (3 biến thể), tường (autotile 16 mặt nạ, giống cách `MapBuilder._terrain_tile` làm với đường) và vài decal.
- Va chạm tường: TileSet có physics layer trên ô tường. Nếu Compatibility renderer hay Web gặp khó thì dựng `StaticBody2D` gộp theo hàng ngang.

**Bộ sinh `MineGenerator`** (`scripts/mine_generator.gd`, RefCounted, thuần dữ liệu để test được không cần scene):
1. `generate(floor, day) -> Dictionary` với seed `hash([day, floor])`, nên trong một ngày quay lại vẫn gặp đúng tầng đó, còn ngày khác thì đổi.
2. Cellular automata: rải 45% tường, làm mượt 4 lần, rồi giữ vùng sàn liên thông lớn nhất (flood fill). Nếu ít hơn 260 ô sàn thì sinh lại với seed + 1, tối đa 5 lần. Sau đó dùng một hang mẫu dự phòng.
3. Chọn ô vào (gần mép trên) và ô thang máy (ở tầng chia hết cho 5).
4. Đánh dấu ô "đặc trưng vùng":
   - Hang Băng: băng trơn. Người chơi trượt thêm một chút khi đi qua (đổi `friction` trong `player.gd` lúc đứng trên ô đó).
   - Hang Lửa: vũng nham thạch, chặn đi lại và trừ 5 máu khi chạm cạnh.
   - Hang Cổ: cột đá cổ (trang trí, chặn đường).
5. Kết quả gồm: `floor_cells`, `wall_cells`, `entry`, `lift_cell` (nếu có), `features`, `rock_cells` (ô sàn trừ đường vào, bán kính 3 quanh entry và ô đặc trưng).

**Nối vào game:**
- `ResourceField`: `cave_cells` thành danh sách đặt lại được (`set_cave_cells(cells)`). `refill_cave` đặt số đá theo `MineDB`. Đá ở tầng 1 vẫn dùng `rock_cells` của `CaveInterior`.
- `Mine.go_to_level(n)`:
  - với n ≥ 2: gọi `MineFloor.build(gen)`, chuyển player tới entry, đặt đá và quái;
  - với n = 1: quay về phòng `cave`.
- `MineMonsters` kiểm tra `_farm.zone in ["cave", "mine"]` và dùng ô sàn của tầng hiện tại.
- Thang xuống: giữ cơ chế hiện có (lộ dưới đá đập, chắc chắn có dưới viên đá cuối). Ở tầng trùm thì không lộ, phase 5 xử lý.
- **Lối lên:** mỗi tầng có thang dây ở ô vào để trở về sảnh tầng 1 (hỏi xác nhận).
- Ánh sáng: đèn treo ở vài ô tường cạnh sàn (dùng `DayCycle.add_glow` như đèn phòng hang). Quái giữ quầng sáng.

**Art** (`tools/mine_art.gd`, gọi từ `tools/world_art.gd`):
- Tileset 4 vùng.
- Thang dây lên.
- Decal: tinh thể băng, đá nham, cột cổ, xương.
- Màu lấy từ `tools/art_palette.gd`, viền `#3a3a50`, theo `docs/art-bible.md`.

## File

| File | Thao tác |
|---|---|
| `scripts/mine_generator.gd` | tạo |
| `scenes/world/mine_floor.gd` | tạo |
| `tools/mine_art.gd` | tạo; `tools/world_art.gd` gọi thêm |
| `scenes/world/mine.gd` | `go_to_level` chọn sảnh hay `MineFloor`, thang lên |
| `scenes/world/resource_field.gd` | `cave_cells` động |
| `scenes/world/mine_monsters.gd` | chạy ở zone `mine`, dùng ô của tầng |
| `scenes/world/farm.gd` | tạo zone `mine`, `go_to` hỗ trợ zone này |
| `scripts/data/world_db.gd` | `ZONE_ORIGINS["mine"]`, `zone_name` |
| `scenes/player/player.gd` | trượt trên băng |

## Các bước

1. Viết `MineGenerator` cùng một test thuần dữ liệu (100 tầng × 3 ngày: đủ ô sàn, liên thông, có entry).
2. Art tileset, chạy `generate_art`, so với bản sao lưu để chắc không đổi PNG khác, rồi `--import`.
3. `MineFloor` dựng từ kết quả sinh. Đi thử, chụp màn hình mỗi vùng.
4. Nối `ResourceField`, `MineMonsters` và thang vào tầng mới.
5. Đặc trưng vùng (băng trơn, nham thạch).

## Kiểm tra

- Test: mỗi tầng từ entry đi tới được mọi ô đá và ô thang.
- Chụp màn hình một tầng ở mỗi vùng, kiểm tra autotile tường không hở.
- Đi qua 10 tầng liên tiếp không lỗi, FPS ổn trên máy dev.

## Rủi ro

- Autotile tường dễ sai ở góc trong. Dùng lại cách tính mặt nạ đã có cho đường đất.
- Va chạm theo ô có thể làm nhân vật kẹt ở góc chéo. Thử với hình va chạm hiện tại của player.
- Zone lớn hơn phòng cũ nên camera phải giới hạn theo `bounds` của zone (kiểm tra `Zone.bounds` đã có).
