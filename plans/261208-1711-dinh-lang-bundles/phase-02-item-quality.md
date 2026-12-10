---
phase: 2
title: "Chất lượng vật phẩm: thường, bạc, vàng"
status: completed
effort: 4h
depends_on: [1]
---

# Phase 2: Chất lượng vật phẩm

## Mục tiêu

Cá, nông sản và đồ hái lượm có ba mức chất lượng: thường, bạc, vàng. Giá bán theo chất lượng. Chất lượng cá phụ thuộc chiều dài và cân nặng so với cỡ của loài, cùng với việc kéo hoàn hảo. Vật cùng mã và cùng chất lượng vẫn xếp chồng.

## Mô hình

- Ô túi đồ đổi từ `{"id", "count"}` thành `{"id", "count", "q"}`, với `q` là 0, 1 hoặc 2. Thiếu `q` (bản lưu cũ) thì coi là 0.
- `ItemDB.QUALITY_MULT := [1.0, 1.25, 1.5]`, `ItemDB.QUALITY_NAMES := ["", "Bạc", "Vàng"]`. Chỉ các loại `fish`, `crop`, `forage` có chất lượng (`ItemDB.has_quality(id)`).
- `ItemDB.sell_price(id, q)` = giá gốc × hệ số chất lượng × `Progress.sell_bonus(id)`, làm tròn. Mọi chỗ tính tiền (thùng bán, tooltip, bảng cửa hàng nếu có bán) gọi hàm này.

## API túi đồ (`scripts/autoload/game_state.gd`)

- `add_item(id, count, q := 0)`: gộp vào chồng cùng `id` và cùng `q`.
- `count_of(id, q := -1)`: `-1` đếm mọi chất lượng.
- `remove_item(id, count, q := -1)`: `-1` lấy từ chất lượng thấp trước. Công thức chế tạo, tặng quà, gói đồ và lễ hội đều đi qua hàm này nên tự động nhận mọi chất lượng.
- Thùng bán giữ `q` trong `shipped`. Rương (`placeables.gd`, `chest_panel.gd`) chuyển nguyên ô kèm `q`. Rơi đồ khi ngất giữ `q`.
- Rà mọi chỗ tạo ô bằng tay (`{"id": ..., "count": ...}`) bằng `grep` và thêm `q`.

## Chất lượng cá (`ItemDB.roll_fish_quality`)

- `t` = vị trí chiều dài con cá trong khoảng `size` của loài (0 là nhỏ nhất, 1 là lớn nhất). Cân nặng tính từ chiều dài nên đi cùng chiều.
- Điểm = `t` + 0,15 nếu kéo hoàn hảo + 0,01 mỗi cấp Câu cá.
- Từ 0,9 trở lên là vàng, từ 0,65 trở lên là bạc, còn lại là thường.
- Popup bắt cá hiện sao chất lượng và giá bán của con đó.

## Chất lượng nông sản và đồ hái lượm

Làm sẵn hàm ở phase này. Phase 4 và 5 nối vào lúc thu hoạch và nhặt.

- Nông sản: tỉ lệ vàng = 0,02 + 0,03 × cấp Trồng trọt. Tỉ lệ bạc = gấp đôi tỉ lệ vàng, tối đa 0,75. Cấp 10 thì khoảng 32% vàng.
- Đồ hái lượm: tỉ lệ vàng = 0,03 × cấp Lâm nghiệp, bạc = 0,05 × cấp. Nghề "Nhà thực vật" (cấp 10) cho mọi đồ hái lượm thành vàng, giống Stardew, thay cho hiệu ứng +50% giá hiện tại. Cập nhật thông tin nghề trong `skill_db.gd`.

## Hiển thị (`scenes/ui/item_slot.gd`, tooltip ở hotbar và túi)

- Ô có `q` 1 hoặc 2 vẽ ngôi sao 5×5 px màu bạc `#c8d0d8` hoặc vàng `#f2c230` ở góc dưới bên trái, có viền `#3a3a50`.
- Tooltip ghi "Cá rô (Vàng)" và giá theo chất lượng.

## Kiểm tra

- Test: thêm 3 cá rô thường và 2 cá rô vàng thì có 2 chồng. Bán chồng vàng được 30 × 1,5 × 2 = 90G (chưa tính nghề).
- Test: `remove_item("fish_perch", 4)` lấy 3 thường rồi 1 vàng.
- Test: lưu và tải giữ `q`. Bản lưu cũ không có `q` vẫn tải được.
- Test: cá dài nhất loài kéo hoàn hảo thì ra vàng, cá ngắn nhất kéo không hoàn hảo ở cấp 0 thì ra thường.
