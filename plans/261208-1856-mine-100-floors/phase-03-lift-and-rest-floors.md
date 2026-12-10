---
phase: 3
title: "Thang máy 20 điểm dừng và các tầng nghỉ"
status: completed
effort: 3h
depends_on: [2]
---

# Phase 3: Thang máy và tầng nghỉ

## Mục tiêu

Thang máy ghi nhớ mọi tầng chia hết cho 5 đã xuống tới, chọn nhanh được trong một bảng gọn. Các tầng 5, 10, 15... là chỗ nghỉ chân.

## Hiện trạng

- Thang máy chỉ ở sảnh tầng 1 (`Mine._ask_lift`). Nó dùng `choice_requested` với danh sách dọc, 100 tầng sẽ ra 21 dòng và tràn màn hình.
- Độ sâu ghi nhớ là `Progress.stats.mine_depth` (dùng `note_max`).

## Thiết kế

- **Bảng thang máy mới** `scenes/ui/mine_lift_panel.gd`:
  - Lưới 5 cột × 4 hàng nút tầng (5 … 100), cộng nút "Tầng 1 (sảnh)".
  - Tầng chưa tới thì nút mờ. Tầng trùm có viền đỏ, tầng có trùm đã hạ có dấu.
  - Màu tiêu đề theo vùng.
  - Mở qua tín hiệu `farm.lift_requested`, theo cách `bundles_requested` đang làm.
- **Thang máy có mặt ở sảnh và ở mọi tầng nghỉ.** Tầng nghỉ đặt thang máy ở ô `lift_cell` do phase 2 sinh.
- **Ghi nhớ:** dừng ở tầng `n` thì ghi `note_max("mine_depth", n)` như hiện tại. Điểm dừng là `range(5, mine_depth + 1, 5)`. Tới tầng 7 thì đã mở điểm dừng 5.
- **Tầng nghỉ** (chia hết cho 5, trừ 25/50/75/100):
  - 0–1 quái, ít đá;
  - một **rương gỗ** (phase 8 định nghĩa quà);
  - một **mạch nước** hồi 25 máu mỗi lần ghé tầng (mỗi tầng nghỉ dùng một lần trong ngày).
- Thông báo khi tới tầng: "Mỏ — tầng 35 · Hang Băng".

## File

| File | Thao tác |
|---|---|
| `scenes/ui/mine_lift_panel.gd` | tạo |
| `scenes/ui/hud.gd` | `open_lift()`, thêm vào danh sách panel |
| `scenes/main.gd` | nối `farm.lift_requested` |
| `scenes/world/farm.gd` | thêm `signal lift_requested` |
| `scenes/world/mine.gd` | đặt thang máy ở tầng nghỉ, bỏ `_ask_lift` cũ, mạch nước |

## Các bước

1. Bảng thang máy dựng bằng code, theo `UiSkin`, chỉ dùng cỡ chữ `UiSkin.FONT` và `UiSkin.FONT_BIG`.
2. Thang máy trên tầng nghỉ, rương và mạch nước.
3. Chụp màn hình bảng khi `mine_depth` là 7, 48 và 100.

## Kiểm tra

- `mine_depth = 20` (bản lưu cũ): có 4 điểm dừng.
- Bấm một tầng thì tới đúng tầng đó, đứng cạnh thang máy.
- Bảng vừa 640×360.

## Rủi ro

- Nếu người chơi đang ở tầng trùm mà gọi thang máy thì phải cho đi, để không bị kẹt khi trùm quá khó.
