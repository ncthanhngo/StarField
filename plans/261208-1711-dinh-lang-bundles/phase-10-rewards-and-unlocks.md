---
phase: 10
title: "Phần thưởng gói và mở khóa tiện ích"
status: completed
effort: 4h
depends_on: [8, 9]
---

# Phase 10: Phần thưởng gói và mở khóa tiện ích

## Mục tiêu

Xong gói thì nhận quà. Xong gian thì một tiện ích chạy thật từ sáng hôm sau.

## Trao quà gói

- Nghe `Progress.bundle_completed`. Thêm quà vào túi bằng `GameState.add_item`.
- Túi không đủ chỗ: phần còn lại gửi qua thư. Thêm vào `Progress` một hàng thư động (ví dụ `pending_parcels: Array`), `deliver_mail()` sáng hôm sau đưa vào hộp thư với lời "Đồ của sổ công đức gửi bạn". Lưu cùng game.
- Quà vàng cộng thẳng vào `GameState.gold`.

## Năm tiện ích

Mỗi tiện ích kiểm tra `Progress.room_unlocked(room)`: đúng khi gian đã xong từ một ngày trước trở về trước, nên chạy từ sáng hôm sau. Sáng đầu tiên có thông báo kiểu "Cối xay gió đã quay: vườn rào được tưới mỗi sáng."

| Gian | Tiện ích | Cách làm | File |
|---|---|---|---|
| Ruộng Vườn | **Cối xay gió bơm nước:** mỗi sáng tự tưới mọi ô đất trong vườn rào | Lúc đầu ngày, ngay cạnh chỗ trời mưa tự tưới, tưới thêm các ô `plots` nằm trong `map_builder.garden`. Cánh quạt cối xay gió quay (animation đơn giản bằng xoay sprite hoặc đổi frame) | `scenes/world/farm.gd`, `scenes/world/farm_scenery.gd` |
| Sông Nước | **Ông Năm dạy mẹo câu:** thanh bắt cá cao thêm 25% so với chiều cao theo cấp | Nhân thêm 1,25 trong hàm `catch_height()` do phase 1 tạo | `scenes/fishing/fishing_minigame.gd` |
| Rừng Núi | **Tháp canh:** bấm X vào tháp canh thì mọi đồ hái lượm trên trang trại hôm đó có dấu sáng tới hết ngày | Thêm tương tác cho tháp canh (`"tower"` trong `farm_structures.gd`). `forage.gd` bật hiệu ứng nhấp nháy trên các món đang nằm | `scenes/world/farm_scenery.gd`, `scenes/world/forage.gd` |
| Lò Rèn | **Chú Tư giảm giá:** vàng khi rèn công cụ và kiếm giảm 25% (quặng giữ nguyên) | Giá dịch vụ tính qua một hàm trong `ShopDB` để bảng mua hàng và lúc trừ tiền dùng chung | `scripts/data/shop_db.gd`, `scenes/ui/shop_panel.gd` |
| Quỹ Làng | **Túi đồ 36 ô** | Đổi `GameState.INVENTORY_SIZE` thành kích thước động (`bag_size()`), mở rộng `slots` khi mở khóa. Sửa các chỗ dựng lưới túi trong `inventory_panel.gd`, `chest_panel.gd`, `bundle_panel.gd`. Bản lưu cũ có 27 ô vẫn tải được | `scripts/autoload/game_state.gd`, các panel |

Trước tháp canh và cối xay gió, khi gian chưa xong, bấm X hiện câu gợi ý: "Cối xay gió đã hỏng. Ông Ba bảo đình làng đang góp công đức để sửa."

## Các bước

1. Trao quà gói và hàng thư quà (kèm lưu/tải).
2. Hàm `room_unlocked()` trong `Progress`.
3. Làm từng tiện ích theo bảng, mỗi cái chạy kiểm tra headless và test rồi mới sang cái sau. Làm túi 36 ô sau cùng vì đụng nhiều file nhất.

## Kiểm tra

- Mỗi tiện ích có một test trong phase 12.
- Chơi thử: tạm sửa trạng thái trong một bản lưu thử để mở từng gian, kiểm tra bằng mắt cối xay gió quay, thanh cá dài hơn, dấu sáng đồ hái lượm, giá rèn và túi 36 ô hiển thị đủ.

## Rủi ro

- Túi 36 ô có thể làm vỡ bố cục bảng rương và bảng túi. Nếu lưới 9 cột không vừa thì giữ 9 cột và thêm một hàng (4 hàng × 9).
- Giảm giá rèn phải áp dụng ở cả phần hiển thị và phần trừ tiền, nếu không người chơi sẽ thấy giá khác nhau.
