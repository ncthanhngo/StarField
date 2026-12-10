---
title: "Chiều sâu kiểu Stardew: nghề nghiệp có chất lượng và trùng tu Đình làng"
description: "Làm câu cá khó hơn theo cấp, thêm chất lượng thường/bạc/vàng, 30 loài cá theo vùng-mùa-thời tiết-giờ, thêm cây trồng, đồ hái lượm, đá quý và thành tựu theo cấp, rồi thêm mục tiêu dài hạn trùng tu Đình làng."
status: completed
priority: P1
effort: 41h
branch: main
tags: [feature, gameplay, ui]
blockedBy: []
blocks: []
created: 2026-12-08
---

# Chiều sâu kiểu Stardew

## Kết quả mong muốn

**Phần A, nghề nghiệp (phase 1–7):** cả bốn nghề có chiều sâu giống Stardew.
- Câu cá khó hơn lúc đầu và dễ dần theo cấp.
- Popup câu được cá không che nhân vật.
- Cá, nông sản và đồ hái lượm có chất lượng thường, bạc, vàng. Giá bán theo chất lượng. Chất lượng cá dựa trên chiều dài và cân nặng.
- Có 43 loài cá theo vùng nước, mùa, thời tiết và giờ. Thêm 12 cây trồng, 10 đồ hái lượm theo vùng và 6 đá quý theo độ sâu mỏ.
- Mỗi nghề có thành tựu ở cấp 3, 5 và 10.

**Phần B, trùng tu Đình làng (phase 8–12):** người chơi nộp đồ vào sổ công đức ở đình qua 5 gian. Xong mỗi gian thì mở khóa một tiện ích. Xong cả 5 gian thì có lễ khánh thành.

## Quyết định đã chốt (người dùng chọn ngày 2026-12-08)

- Đình: nộp qua bảng sổ công đức, mỗi gian mở khóa tiện ích, cuối cùng là lễ khánh thành.
- Chiều dài và cân nặng ảnh hưởng giá cá **qua chất lượng**, nên cá vẫn xếp chồng.
- Thêm **30 loài cá mới** (tổng 43).
- Câu cá khó hơn, **cấp Câu cá làm dễ dần**.
- Các nghề khác làm tương tự Stardew. Cụ thể do plan chọn: nông sản và đồ hái lượm có chất lượng; khoáng sản không có chất lượng (như Stardew); thêm cây, đồ hái lượm và đá quý; thêm thành tựu theo cấp.

## Ràng buộc

- Godot 4.7, GDScript. Theo mẫu sẵn có: dữ liệu ở `scripts/data/*_db.gd`, trạng thái ở autoload `Progress`/`GameState`, art vẽ bằng code trong `tools/`.
- Bản lưu cũ phải mở được: khóa mới đọc bằng `.get(key, mặc định)`, ô túi thiếu `q` coi là thường.
- Sau mỗi phase: `$GODOT --headless --path . --quit-after 300` không lỗi, và test gameplay in `RESULT: PASS`.

## Ngoài phạm vi

- Chất lượng cho trứng, quặng và đồ chế biến. Phân bón, máy chế biến, bình tưới tự động dạng đặt được.
- Cảnh bên trong đình, NPC mới.

## Các phase

| # | Phase | Ước lượng | Phụ thuộc | Trạng thái |
|---|---|---|---|---|
| 1 | [Câu cá khó hơn theo cấp, popup không che nhân vật](phase-01-fishing-difficulty-and-popup.md) | 2h | — | completed |
| 2 | [Chất lượng vật phẩm thường/bạc/vàng](phase-02-item-quality.md) | 4h | 1 | completed |
| 3 | [30 loài cá mới theo vùng, mùa, thời tiết, giờ](phase-03-new-fish.md) | 5h | 2 | completed |
| 4 | [Trồng trọt: chất lượng và 12 cây mới](phase-04-farming-depth.md) | 4h | 2 | completed |
| 5 | [Hái lượm: chất lượng và đồ mới theo vùng](phase-05-foraging-depth.md) | 3h | 2 | completed |
| 6 | [Khai khoáng: đá quý theo độ sâu](phase-06-mining-depth.md) | 2.5h | — | completed |
| 7 | [Thành tựu cấp kỹ năng và tài liệu phần nghề](phase-07-skill-achievements-and-docs.md) | 1.5h | 1–6 | completed |
| 8 | [Dữ liệu gói đồ và trạng thái](phase-08-bundle-data-and-state.md) | 2h | 1–7 | completed |
| 9 | [Bảng sổ công đức và cửa đình](phase-09-bundle-panel-ui.md) | 4h | 8 | completed |
| 10 | [Phần thưởng gói và mở khóa tiện ích](phase-10-rewards-and-unlocks.md) | 4h | 8, 9 | completed |
| 11 | [Lễ khánh thành](phase-11-inauguration.md) | 2.5h | 10 | completed |
| 12 | [Kiểm thử và tài liệu phần đình](phase-12-bundle-tests-and-docs.md) | 1.5h | 8–11 | completed |

## Tiêu chí hoàn thành

Phần A:
1. Ở cấp 0, thanh bắt cá ngắn hơn trước (42 px so với 54 px), cá nhanh hơn và thời gian giật câu ngắn hơn. Ở cấp 10, thanh dài 66 px.
2. Popup bắt cá nằm ở góc trên bên trái, không che vùng nhân vật ở giữa màn hình, tự ẩn sau 3 giây.
3. Cá, nông sản và đồ hái lượm có sao bạc hoặc vàng trên ô. Giá bán ×1,25 với bạc và ×1,5 với vàng. Khác chất lượng thì không gộp chồng.
4. Cá to hơn (so với loài) và kéo hoàn hảo thì chất lượng cao hơn.
5. Có 43 loài cá. Mỗi vùng ở mọi mùa, thời tiết và giờ đều có cá. Bộ sưu tập ghi nơi và lúc câu.
6. Có 20 cây trồng, 16 đồ hái lượm theo vùng và 6 đá quý mới theo độ sâu mỏ.
7. Có 12 thành tựu theo cấp kỹ năng.

Phần B: xem 8 tiêu chí ở phase 12 và tóm tắt dưới đây.
8. Mở sổ công đức ở đình, nộp đúng số lượng, gói "N trong M" chạy đúng. Quà vào túi, túi đầy thì quà gửi qua thư.
9. Xong gian thì từ sáng hôm sau tiện ích chạy và còn giữ sau khi tải lại. Xong 5 gian thì có lễ khánh thành một lần, đình đổi sprite, có thành tựu và thư.
10. Bản lưu cũ tải lên không lỗi.

## Rủi ro chính

- **Đổi cấu trúc ô túi đồ (phase 2)** đụng tới nhiều file: túi, rương, thùng bán, tặng quà, lưu game. Phải rà bằng `grep` mọi chỗ tạo ô.
- **Art:** khoảng 70 icon và 12 hàng cây trồng mới. Vẽ theo tham số, không vẽ tay từng cái, và soát bằng mắt sau khi sinh.
- **Túi 36 ô (phase 10)** đụng tới bố cục các bảng.
- **Cân bằng:** giá và tỉ lệ là bản đầu, cần chơi thử để chỉnh.
