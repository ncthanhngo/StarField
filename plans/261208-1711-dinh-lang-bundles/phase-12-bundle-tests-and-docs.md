---
phase: 12
title: "Kiểm thử và tài liệu"
status: completed
effort: 1.5h
depends_on: [8, 9, 10, 11]
---

# Phase 12: Kiểm thử và tài liệu

## Mục tiêu

Test gameplay phủ toàn bộ tính năng. Tài liệu gameplay mô tả đúng những gì đã làm.

## Test thêm vào `tests/gameplay_test.gd`

Theo mẫu các hàm test có sẵn trong file (22 hàm hiện tại):

1. **Dữ liệu hợp lệ:** mọi mã vật phẩm trong `BundleDB.BUNDLES` có trong `ItemDB`. Mọi gói thuộc đúng một gian. `need` không lớn hơn số món.
2. **Nộp đồ:** có 120 gỗ, nộp gói Gỗ đá thì còn 21 gỗ. Có 50 gỗ thì không trừ gì.
3. **Gói N trong M:** nộp 3 trong 4 cá sông thì gói xong. Món thứ 4 không nộp được nữa.
4. **Quà gói:** xong gói thì quà vào túi. Túi đầy thì quà vào hàng thư và sáng hôm sau nằm trong hộp thư.
5. **Gói vàng:** không đủ vàng thì không nộp. Đủ thì trừ đúng số.
6. **Mở khóa từ sáng hôm sau:** xong Ruộng Vườn, cùng ngày vườn chưa tự tưới. Sang ngày thì ô đất trong vườn rào được tưới, ô ngoài vườn không.
7. **Các tiện ích còn lại:** thanh cá cao gấp 1,25 lần chiều cao theo cấp, giá rèn rìu đồng còn 375G, túi có 36 ô, tháp canh bật dấu sáng.
8. **Lưu và tải:** nộp vài món, lưu, tải lại, tiến độ giữ nguyên. Trạng thái rỗng (bản lưu cũ) tải không lỗi.
9. **Khánh thành:** xong 5 gian thì `all_rooms_done()` đúng, cảnh phát một lần, thành tựu mở, thư tới hôm sau.

## Tài liệu

- `docs/gameplay.md`: thêm mục "Đình làng và sổ công đức" (cách mở, bảng 5 gian và gói, 5 tiện ích, lễ khánh thành). Sửa dòng "Cối xay gió và tháp canh hiện chỉ để trang trí". Cập nhật số thành tựu (18 thành 19). Cập nhật mục Đình làng trong phần "Đường thứ ba".
- `CLAUDE.md`: thêm `scripts/data/bundle_db.gd` và `scenes/ui/bundle_panel.gd` vào phần Cấu trúc.

## Kiểm tra cuối

- `$GODOT --headless --path . --quit-after 300` không lỗi.
- `$GODOT --headless --path . --script res://tests/gameplay_test.gd` in `RESULT: PASS`.
- Đối chiếu 8 tiêu chí hoàn thành trong `plan.md`.
