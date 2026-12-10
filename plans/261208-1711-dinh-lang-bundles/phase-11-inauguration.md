---
phase: 11
title: "Lễ khánh thành"
status: completed
effort: 2.5h
depends_on: [10]
---

# Phase 11: Lễ khánh thành

## Mục tiêu

Xong cả 5 gian thì có một khoảnh khắc kết thúc rõ ràng: cảnh chuyện ở đình, đình đổi diện mạo, thành tựu và thư cảm ơn.

## File

| File | Thao tác | Nội dung |
|---|---|---|
| `tools/town_buildings_art.gd` | sửa | vẽ thêm `dinh_restored.png`: mái ngói mới, cột sơn đỏ, câu đối, đèn lồng (cùng khung 128×96 với `dinh.png`) |
| `scenes/world/town_area.gd` | sửa | chọn `DINH_TEX` hay texture trùng tu theo `Progress.all_rooms_done()` |
| `scripts/data/town_db.gd` | sửa | thêm lời thoại cảnh khánh thành (dạng giống `HEART_EVENTS`) |
| `scenes/main.gd` | sửa | khi vào làng, nếu xong 5 gian mà `inauguration_seen` còn false thì phát cảnh, rồi đặt cờ |
| `scripts/data/skill_db.gd` | sửa | thành tựu `"dinh_restored"`: "Trùng tu đình làng" |
| `scripts/data/mail_db.gd` | sửa | thư cảm ơn của Ông Ba, tới sáng hôm sau lễ, kèm quà |

## Cảnh khánh thành

- Phát bằng cùng cơ chế với cảnh tim trong `main.gd` (`play_heart_event`): từng dòng, lời dẫn in nghiêng.
- Nội dung gợi ý: Ông Ba cắt băng, Bà Sáu mang mâm xôi, Chú Tư treo biển đồng, Bé Na đánh trống, Ông Ba cảm ơn người chơi trước cả làng.
- Trong lúc cảnh chạy thì dừng đồng hồ, giống trò chơi lễ hội.
- Phần chọn texture đình đặt trong hàm dựng đình nên sprite mới hiện ngay lần dựng làng tiếp theo. Cảnh phát khi người chơi đang ở làng thì dựng lại riêng prop đình sau khi cảnh kết thúc.

## Quà trong thư cảm ơn

Đề xuất: 5.000G và 5 bánh chưng. Đây là quà lớn nhưng không phá cân bằng, vì lúc này người chơi đã qua năm đầu.

## Các bước

1. Vẽ sprite đình trùng tu trong tool art, chạy `generate_art`, rồi `--import`.
2. Chọn texture theo trạng thái trong `town_area.gd`.
3. Thêm lời thoại, cờ, thành tựu, thư.
4. Nối cảnh vào lúc vào làng trong `main.gd`.

## Kiểm tra

- Bản lưu thử đã xong 5 gian: vào làng thấy cảnh đúng một lần. Ra vào lại không phát nữa. Đình đổi sprite. Thành tựu mở. Sáng hôm sau có thư.
- Chụp màn hình đình trước và sau trùng tu để so.
