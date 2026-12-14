---
title: "Hoàn thiện cốt truyện Làng Vĩnh Hy: MQ00, Tết năm 2, Cầu Ngư năm 3, hệ quả Biển Vàng, hậu truyện"
status: done
created: 2026-12-14
sources: story/Lang-Ganh_Nhiem-vu-chinh.md, story/Lang-Ganh_Cot-truyen-va-Dong-thoi-gian.md
---

# Hoàn thiện cốt truyện

## Kết quả mong muốn
Các nhiệm vụ chính và hậu truyện còn ghi "chưa làm" trong `plans/261209-2330-lang-ganh/plan.md` chơi được trong game, đúng tài liệu cốt truyện, mỗi phần có test.

## Quyết định đã chốt (người dùng, 2026-12-14)
- MQ00 là căn phòng chơi được (đi lại, ngăn kéo có bưu thiếp, laptop, nộp đơn → tạo nhân vật → cảnh xe khách).
- Làm lò luyện: thỏi đồng/sắt/vàng; MQ16 và xưởng ghe (MQ20) đòi thỏi. Rạn nhân tạo vẫn nhận quặng sắt.
- Hát bả trạo (MQ37) là minigame theo nhịp, 3 lượt.
- EP01–EP03 làm đầy đủ: EP01 ba công trình cho làng bên; EP02 rạn cấp 6–10 + cá huyền thoại biến thể; EP03 tour mỏ di sản với Đạt khi đã chọn B.

## Ràng buộc
- Nội dung mở theo chương/cờ truyện, không rải `GameTime.year()`.
- Màu art chỉ lấy từ `tools/art_palette.gd`; cỡ chữ `UiSkin.FONT`/`FONT_BIG`.
- Trạng thái game đổi ngay, hiệu ứng chỉ trình bày.
- Mọi bộ test hiện có phải PASS; save cũ phải tải được (trường mới có giá trị mặc định).

## Ngoài phạm vi
- Thuốc sâu, mưa bão riêng, đồng bộ vật nuôi/quái khi chơi nhiều người, cảnh tim cho dân thị trấn.

## Các phần
| # | Phần | Trạng thái |
|---|------|------------|
| 1 | Lò luyện + thỏi đồng/sắt/vàng; Ông Lực mở lò ở MQ06; MQ16 nộp 10 thỏi sắt; xưởng ghe 30 thỏi đồng + 20 thỏi sắt | Xong |
| 2 | MQ19 Tết năm 2: gói bánh tét với Cô Mai (bánh tét: buff cả tuần), xông đất một nhà (+1 tim), lì xì, mẹ gọi | Xong |
| 3 | MQ37: minigame bả trạo, treo 20 đèn lồng dọc bến, mời 3 người thân nhất đứng cạnh trong cảnh Ông Về | Xong |
| 4 | Lăng Ông đổi hình sau trùng tu; bức tranh của Khuê sau MQ38 | Xong |
| 5 | Hệ quả Biển Vàng: C thu hẹp Bãi Nam (mất một vùng câu), thang máy công nghiệp; B Ông Quyền ở lại + khách du lịch; A Ông Quyền rời đi | Xong |
| 6 | MQ00 căn hộ Hà Nội → tạo nhân vật → xe khách | Xong |
| 7 | EP01 làng bên (3 công trình), EP02 rạn cấp 6–10 + cá biến thể, EP03 tour mỏ di sản | Xong |
| 8 | Tài liệu (`docs/gameplay.md`, CLAUDE.md, plan Làng Gành) và chạy toàn bộ test | Xong |

## Kiểm tra
- Mỗi phần thêm ca vào bộ test của năm tương ứng (`year1_test`, `year2_story_test`, `year3_story_test`), hậu truyện vào `year3_story_test`.
- Chạy toàn bộ 11 bộ test sau mỗi phần chạm dữ liệu chung.
