---
phase: 9
title: "Bảng sổ công đức và cửa đình"
status: completed
effort: 4h
depends_on: [8]
---

# Phase 9: Bảng sổ công đức và cửa đình

## Mục tiêu

Người chơi mở sổ công đức ở đình, xem tiến độ và nộp đồ bằng cách click món trong túi.

## File

| File | Thao tác | Nội dung |
|---|---|---|
| `scenes/ui/bundle_panel.gd` | tạo | `class_name BundlePanel`: bảng sổ công đức theo phong cách `ui_skin.gd` |
| `scenes/world/town_services.gd` | sửa | `"dinh"` mở bảng lựa chọn: "Xem bảng tin" / "Sổ công đức" / "Thôi" |
| `scenes/world/farm.gd` | sửa | thêm signal `bundles_requested` (giống `dialogue_requested`, `choice_requested`) |
| `scenes/ui/hud.gd` | sửa | tạo `BundlePanel`, nghe `bundles_requested`, đóng bằng Esc như các bảng khác |
| `scripts/data/mail_db.gd` | sửa | thư giới thiệu của Ông Ba ngày 4 (Xuân 4 năm 1) |

## Bố cục bảng

- Bên trái: danh sách 5 gian. Gian đã xong có dấu đóng mộc đỏ. Gian đang chọn tô sáng.
- Bên phải, phía trên: các gói của gian đang chọn. Mỗi gói một hàng gồm tên, "đã nộp x/N", và một dãy ô món cần nộp. Món đã nộp hiện icon đầy màu, món chưa nộp hiện icon mờ kèm số lượng. Gói đã xong ghi "Đã đủ" và hiện quà đã nhận.
- Bên phải, phía dưới: lưới túi đồ, dùng lại `ItemSlot` và cách dựng lưới của `chest_panel.gd`.
- Gian Quỹ Làng: mỗi gói có nút "Nộp 2.500G". Nút mờ khi không đủ vàng.
- Rê chuột lên ô món cần nộp thì hiện tooltip có tên và nơi tìm (lấy mô tả nguồn có sẵn trong `ItemDB`/bộ sưu tập nếu có, không thì chỉ hiện tên).

## Tương tác

- Click một ô trong túi: tìm gói đầu tiên trong gian đang mở còn cần món này, gọi `Progress.donate()`. Thành công thì phát âm thanh (dùng `Sfx` có sẵn), ô món nhảy nhẹ, thông báo "+ Đã nộp <tên>". Không gói nào cần thì báo "Gian này không cần món đó."
- Click ô thiếu số lượng (ví dụ có 50 gỗ mà cần 99): báo "Cần 99 gỗ, bạn có 50." và không trừ gì.
- Esc hoặc nút đóng thì đóng bảng.

## Các bước

1. Thêm nhánh `"dinh"` trong `TownServices.use()` dùng `farm.choice_requested` với ba lựa chọn. Chọn "Xem bảng tin" gọi lại `board_text()` như cũ.
2. Viết `BundlePanel` theo mẫu `chest_panel.gd` (dựng bằng code, không cần `.tscn`).
3. Nối vào `hud.gd`: tạo một lần, ẩn mặc định, `open()` khi nhận signal. Trong lúc bảng mở thì dừng điều khiển nhân vật giống các bảng khác.
4. Thêm thư `"dinh_intro"` vào `MailDB.LETTERS`: Ông Ba kể đình xuống cấp và nhờ góp sổ công đức.

## Kiểm tra

- Chạy game, vào làng, bấm X ở cửa đình, mở sổ, nộp một món, đóng và mở lại thấy món vẫn đã nộp.
- Chụp màn hình bảng bằng `tools/capture_shots.gd` (hoặc chụp tay) để soát bố cục ở độ phân giải mặc định.
- Test gameplay vẫn `PASS`.

## Rủi ro

Bảng chứa 5 gian, tối đa 4 gói mỗi gian và túi đồ có thể chật. Nếu không đủ chỗ thì cuộn danh sách gói thay vì thu nhỏ ô.
