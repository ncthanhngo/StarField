---
phase: 8
title: "Dữ liệu gói đồ và trạng thái"
status: completed
effort: 2h
depends_on: [1, 2, 3, 4, 5, 6, 7]
---

# Phase 8: Dữ liệu gói đồ và trạng thái

## Mục tiêu

Định nghĩa 5 gian và các gói đồ bằng dữ liệu, lưu tiến độ nộp trong `Progress`, có API nộp đồ để UI và test dùng chung.

## File

| File | Thao tác | Nội dung |
|---|---|---|
| `scripts/data/bundle_db.gd` | tạo | `class_name BundleDB`: `ROOMS`, `BUNDLES`, `ROOM_ORDER`, hàm tra cứu |
| `scripts/autoload/progress.gd` | sửa | thêm `bundle_given`, `rooms_done`, `inauguration_seen`; hàm `donate()`, `bundle_done()`, `room_done()`, `all_rooms_done()`; nối vào `reset()`, `save_state()`, `load_state()` |

## Cấu trúc dữ liệu

```gdscript
# BundleDB
const ROOMS := {
	"ruong_vuon": {"name": "Gian Ruộng Vườn", "bundles": ["spring", "summer", "fall", "produce"], "unlock": "windmill"},
	...
}
const BUNDLES := {
	"spring": {"name": "Gói Xuân", "need": 3, # số món phải nộp (chọn N trong M)
		"items": [["turnip", 1], ["potato", 1], ["strawberry", 1]],
		"reward": {"strawberry_seed": 10}},
	"gold_1": {"name": "Quỹ 2.500G", "gold": 2500, "reward": {...}}, # gói vàng: không có items
}
```

Trạng thái trong `Progress`:

- `bundle_given: Dictionary`: bundle id → mảng chỉ số các món đã nộp (gói vàng lưu `[0]` khi đã nộp).
- `rooms_done: Dictionary`: room id → ngày hoàn thành. Phase 3 dùng ngày này để tiện ích chạy từ sáng hôm sau.
- `inauguration_seen: bool`.

`donate(bundle, index) -> int`: kiểm tra gói chưa xong và món chưa nộp, trừ đúng số lượng trong túi bằng `GameState.remove_item`, ghi lại, trả về số món đã trừ (0 nếu không nộp được). Gói vàng dùng `donate_gold(bundle)`. Sau khi nộp, nếu gói vừa xong thì phát signal `bundle_completed(bundle)`. Nếu cả gian vừa xong thì phát `room_completed(room)`. Phase 3 nghe hai signal này để trao thưởng.

## Danh sách gói (bản đầu, chỉnh sau khi chơi thử)

Phase 1–7 thêm cá, cây trồng, đồ hái lượm và khoáng mới. Khi làm phase này, thay một phần món trong bảng dưới bằng món mới để gói đồ dẫn người chơi đi khắp các vùng, mùa và thời tiết (ví dụ gói "Cá mưa", gói "Cá đêm"). Gói chỉ đếm mã vật phẩm, chất lượng nào cũng nộp được.

| Gian (mở khóa) | Gói | Cần nộp | Quà gói |
|---|---|---|---|
| **Ruộng Vườn** (cối xay gió tưới vườn) | Gói Xuân | củ cải, khoai tây, dâu tây | 10 hạt dâu tây |
| | Gói Hạ | cà chua, bắp, dưa hấu | 5 hạt dưa hấu |
| | Gói Thu | bí đỏ, cà tím, bắp | 5 hạt bí đỏ |
| | Gói Sản vật | 5 trứng, 5 bột bắp | 3 bánh bắp |
| **Sông Nước** (thanh bắt cá dài hơn) | Cá sông | 3 trong 4: rô, chép, trê, lóc | 3 cơm cá kho |
| | Cá ao và thác | diếc, trắm, bống suối | 5 trà gừng |
| | Biển và bãi | cá thu, mực, 3 vỏ sò, 3 con hến | 500G |
| | Cá quý | 1 trong 3: tầm vàng, bông lau, anh vũ | 2 bánh chưng |
| **Rừng Núi** (tháp canh soi đồ hái lượm) | Xuân – Hạ | hành dại, cúc dại, mâm xôi | 20 nhựa cây |
| | Thu – Đông | nấm rừng, hạt dẻ, củ từ | 3 canh chua |
| | Gỗ đá | 99 gỗ, 99 đá, 10 nhựa cây | 1 rương gỗ |
| **Lò Rèn** (giảm 25% vàng khi rèn) | Quặng | 10 quặng đồng, 10 quặng sắt, 5 quặng vàng, 10 than | 10 than |
| | Đá quý | 3 thạch anh, 2 thạch anh tím | 5 quặng vàng |
| | Chiến lợi phẩm | 5 vỏ bọ, 3 cánh dơi, 1 lân tinh | 3 cơm cá kho |
| **Quỹ Làng** (túi đồ 36 ô) | Quỹ 1 | 2.500G | 5 bánh mì |
| | Quỹ 2 | 5.000G | 10 quặng sắt |
| | Quỹ 3 | 10.000G | 1 lưỡi câu đồng |

Mã vật phẩm lấy từ `scripts/data/item_db.gd` (ví dụ `fish_perch`, `wild_leek`, `vo_bo`, `bot_bap`). Thêm một hàm kiểm tra trong test: mọi mã trong `BUNDLES` phải có trong `ItemDB`.

## Các bước

1. Tạo `bundle_db.gd` với dữ liệu trên và các hàm `bundle(id)`, `room_of(bundle)`, `is_gold(bundle)`.
2. Thêm trạng thái và hàm vào `progress.gd`. Khai báo hai signal `bundle_completed` và `room_completed`.
3. Trong `load_state()` đọc khóa mới bằng `.get(..., {})` để bản lưu cũ vẫn tải được.
4. Chạy `--import` vì có `class_name` mới.

## Kiểm tra

- `$GODOT --headless --path . --quit-after 300` không lỗi.
- Test của phase 12 về dữ liệu (mã hợp lệ, nộp đúng số, gói N trong M, lưu/tải) có thể viết ngay ở phase này nếu tiện.

## Rủi ro

Gói "Cá quý" và "Thu – Đông" cần chơi tới mùa Đông, nên thời gian hoàn thành tối thiểu là gần một năm. Đây là chủ ý của thiết kế.
