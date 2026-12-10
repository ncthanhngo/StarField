---
phase: 1
title: "Câu cá khó hơn theo cấp và popup không che nhân vật"
status: completed
effort: 2h
depends_on: []
---

# Phase 1: Câu cá khó hơn và popup bắt cá

## Mục tiêu

Đầu game câu cá khó hơn hiện tại một chút. Mỗi cấp Câu cá làm dễ lại dần. Popup "câu được cá" không bao giờ che nhân vật.

## Độ khó (`scenes/fishing/fishing_minigame.gd`, `scenes/fishing/fishing.gd`)

| Thông số | Hiện tại | Mới |
|---|---|---|
| Chiều cao thanh bắt | 54 px cố định | `catch_height()` = 42 px + 2,4 px mỗi cấp Câu cá (cấp 10 = 66 px) |
| Tốc độ tối đa của cá | 28–75 px/s | 32–88 px/s |
| Gia tốc của cá | 70–170 | 80–200 |
| Tiến độ mất khi cá ra ngoài | 0,07–0,14 mỗi giây | 0,09–0,18 mỗi giây |
| Thời gian giật câu sau khi cá cắn | 1,3 s | 1,0 s |

- `catch_height()` là hàm tĩnh đọc `Progress.level("fishing")`. Phase 10 nhân thêm 1,25 khi mở khóa gian Sông Nước.
- Theo dõi **kéo hoàn hảo** (cá không lần nào ra khỏi thanh). Phase 2 dùng cờ này để tăng chất lượng cá. `finished` truyền thêm `perfect: bool`.

## Popup bắt cá (`scenes/ui/hud.gd`, `scenes/ui/hud_widgets.gd`)

- Hiện popup nằm trong `CenterContainer` phủ toàn màn hình nên đè lên nhân vật, vì camera luôn đặt nhân vật ở giữa màn hình.
- Chuyển popup thành thẻ nằm ngang, gọn, neo **góc trên bên trái** dưới mép 8 px (đồng hồ và thể lực nằm bên phải). Thẻ gồm icon cá, tên, chiều dài, cân nặng, độ hiếm. Phase 2 thêm sao chất lượng và giá.
- Popup tự ẩn sau 3 giây, trượt vào và trượt ra. Bắt con mới thì thay nội dung, không chồng nhiều thẻ.
- Không chặn input và không nhận chuột.

## Kiểm tra

- Test: khung popup không cắt hình chữ nhật 32×48 px ở giữa viewport 640×360.
- Test: `catch_height()` cấp 0 bằng 42, cấp 10 bằng 66.
- Test: mini-game chạy với `step()` mô phỏng giữ đúng vị trí cá thì vẫn bắt được, và `perfect` đúng.
- Chạy thử bằng mắt: câu vài con ở cấp 0, thấy khó hơn nhưng vẫn câu được cá rô.
