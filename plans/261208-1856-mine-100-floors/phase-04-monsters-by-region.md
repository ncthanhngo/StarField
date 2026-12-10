---
phase: 4
title: "Quái theo vùng và độ sâu"
status: completed
effort: 6h
depends_on: [1, 2]
---

# Phase 4: Quái theo vùng

## Mục tiêu

Mỗi vùng có 4 loài quái với cách di chuyển khác nhau. Quái mạnh lên theo độ sâu theo đường cong của phase 1.

## Hiện trạng

- Có 3 loài, đều là "đi lang thang, đuổi khi gần, chạm thì trừ máu". Dơi và ma trơi bay qua đá.
- `monsters.png` có 6 cột (2 frame × 3 loài). Chằn Tinh có sheet riêng.

## Thiết kế

Bốn kiểu hành vi trong `MineMonsters`, chọn bằng trường `"ai"` trong dữ liệu:

| AI | Cách chơi | Ví dụ |
|---|---|---|
| `walk` | lang thang, đuổi khi gần (như hiện tại) | bọ hang, chuột đất, người tuyết đá, lính đá |
| `fly` | bay lượn qua đá, lao theo đường cong | dơi, dơi băng, dơi lửa, bóng ma |
| `hop` | nhảy từng cú về phía người chơi, nghỉ giữa các cú | slime băng, bọ lửa |
| `charge` | đứng gồng 0,6 giây (nhấp nháy) rồi lao thẳng, đập tường thì choáng 1 giây | nhện hang, rắn nham, nhện cổ |
| `shoot` | giữ khoảng cách, bắn viên đạn chậm (né được) | ma trơi lạnh, mắt đá |

Bảng loài (máu và sát thương gốc, phase 1 nhân thêm theo tầng):

| Vùng | Loài | AI | Máu gốc | Sát thương | Rơi |
|---|---|---|---|---|---|
| Đất | Bọ hang | walk | 4 | 6 | vỏ bọ, đồng |
| Đất | Dơi | fly | 5 | 8 | cánh dơi, than |
| Đất | Chuột đất | walk (nhanh) | 6 | 7 | đồng, đá |
| Đất | Nhện hang | charge | 10 | 10 | tơ nhện (mới), than |
| Băng | Dơi băng | fly | 22 | 14 | cánh dơi, sắt |
| Băng | Slime băng | hop | 28 | 15 | chất nhờn (mới), ngọc thạch hiếm |
| Băng | Người tuyết đá | walk (chậm, trâu) | 45 | 20 | sắt, thạch anh |
| Băng | Ma trơi lạnh | shoot | 25 | 16 | lân tinh, lam ngọc hiếm |
| Lửa | Bọ lửa | hop | 55 | 24 | than, vàng |
| Lửa | Dơi lửa | fly | 50 | 26 | cánh dơi, vàng |
| Lửa | Rắn nham | charge | 70 | 30 | vảy rắn (mới), hồng ngọc hiếm |
| Lửa | Ma trơi | shoot | 60 | 26 | lân tinh, lục bảo hiếm |
| Cổ | Lính đá | walk | 130 | 38 | tinh kim, đá |
| Cổ | Bóng ma | fly (xuyên tường, mờ hiện) | 100 | 40 | tinh chất ma (mới) |
| Cổ | Nhện cổ | charge | 140 | 44 | tơ nhện, tinh kim |
| Cổ | Mắt đá | shoot (3 viên tỏa) | 120 | 40 | kim cương hiếm |

- Quái mới lần đầu thấy được ghi vào trang "Khoáng & chiến lợi phẩm" của Bộ sưu tập dưới dạng số đã hạ. Thành tựu "hạ 25 con" vẫn tính chung.
- Đạn: một `Node2D` nhỏ trong `MineMonsters`, bay thẳng, mất khi chạm tường hoặc người chơi. Trạng thái game (trừ máu) đổi ngay khi chạm, không chờ tween.
- Sát thương nhận vào đi qua `GameState.hurt_by(raw)` (phase 6): trừ phòng thủ, nhỏ nhất là 1.

**Art:** mở rộng `monsters.png` thành lưới 2 frame × 16 loài (32 cột hoặc 8×4 khung 16×16), đạn 3 màu. Vẽ trong tool hiện có (`tools/world_art.gd` hoặc file monster art đang dùng).

## File

| File | Thao tác |
|---|---|
| `scripts/data/mine_db.gd` | bảng loài theo vùng |
| `scripts/data/world_db.gd` | `MONSTERS` mở rộng (hoặc chuyển hẳn sang `MineDB`) |
| `scenes/world/mine_monsters.gd` | AI theo kiểu, đạn, chỉ số theo tầng |
| `scripts/data/item_db.gd` | vật phẩm rơi mới: tơ nhện, chất nhờn, vảy rắn, tinh chất ma |
| tool art quái | 13 loài mới và đạn |

## Các bước

1. Tách AI hiện tại thành `walk` và `fly`, rồi thêm `hop`, `charge`, `shoot`.
2. Dữ liệu 16 loài, chỉ số theo tầng.
3. Art, generate, kiểm tra không đổi PNG khác.
4. Chơi thử một tầng mỗi vùng ở mức đồ phù hợp, ghi cảm nhận cân bằng vào phase 9.

## Kiểm tra

- Test: `monster_stats` ở tầng 26 và 99 đúng công thức. `charge` dừng khi đập tường. Đạn trừ máu khi chạm và biến mất ở tường.
- Không quái nào sinh trong bán kính 56 px quanh chỗ vào.

## Rủi ro

- `shoot` và `charge` có thể quá khó với máu thấp. Giữ hệ số trong `MineDB` để chỉnh nhanh.
