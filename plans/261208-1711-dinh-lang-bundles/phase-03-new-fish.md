---
phase: 3
title: "30 loài cá mới theo vùng nước, mùa, thời tiết và giờ"
status: completed
effort: 5h
depends_on: [2]
---

# Phase 3: 30 loài cá mới

## Mục tiêu

Từ 13 lên 43 loài cá. Mỗi loài sống ở vùng nước riêng, có mùa, có loài chỉ cắn khi mưa và có loài chỉ cắn ban đêm. Bộ sưu tập cho biết nơi và lúc câu được.

## Dữ liệu (`scripts/data/item_db.gd`)

Thêm vào mỗi mục `FISH` các khóa tùy chọn:

- `seasons`: thiếu là quanh năm.
- `weather`: `"rain"` (mưa hoặc tuyết), `"sun"`, hoặc thiếu là mọi thời tiết.
- `hours`: `[từ, tới)` theo giờ trong ngày, có thể qua nửa đêm (ví dụ `[18, 26]`). Thiếu là cả ngày.

`roll_fish(rng, reach, place)` lọc thêm theo `GameTime.season()`, `GameTime.weather`, giờ hiện tại. Nếu lọc xong rỗng thì dùng các loài chỉ lọc theo nơi, để vùng nào cũng luôn có cá.

## Vùng nước

Vùng hiện có: `river` (suối và hồ trang trại, sông ở bến đò), `pond` (ao làng), `falls` (hồ thác Rừng Thông), `islet` (quanh cồn), `sea` (quanh Hòn Đảo Xa). Thêm `bay`: nước biển ven bờ trang trại (vịnh, quanh đảo đá và cầu tàu). Cần tách ô nước biển trang trại khỏi ô suối trong `farm_terrain.gd`/`farm_layout.gd`, rồi `fishing.gd` chọn `bay` khi phao rơi vào ô biển.

## 30 loài mới (giá và độ khó là bản đầu)

| Vùng | Loài | Mùa | Thời tiết | Giờ | Hiếm | Giá |
|---|---|---|---|---|---|---|
| Sông | Cá lăng | Xuân, Thu | | | 1 | 140 |
| Sông | Cá ba sa | quanh năm | | 18–2 | 0 | 75 |
| Sông | Cá linh | Thu | mưa | | 0 | 25 |
| Sông | Cá he | Hạ | | | 0 | 55 |
| Sông | Cá mè | Xuân, Đông | | | 0 | 40 |
| Sông | Cá chạch | quanh năm | mưa | | 0 | 30 |
| Sông | Lươn | Hạ, Thu | mưa | 18–2 | 1 | 70 |
| Sông | Tôm càng xanh | Hạ, Thu | | | 1 | 90 |
| Sông | Cá hô (huyền thoại) | Đông | mưa | | 2 | 450 |
| Ao làng | Cá rô phi | quanh năm | | | 0 | 30 |
| Ao làng | Cá trôi | Xuân | | | 0 | 40 |
| Ao làng | Cá thát lát | Thu | | | 1 | 85 |
| Ao làng | Cá chép đỏ | Đông, Xuân | | 6–10 | 2 | 160 |
| Thác | Cá hồi suối | Đông | | | 1 | 120 |
| Thác | Cá chình | Hạ, Thu | mưa | 18–2 | 1 | 160 |
| Thác | Cá niên | Hạ | nắng | | 0 | 60 |
| Cồn | Cá kèo | quanh năm | nắng | | 0 | 30 |
| Cồn | Cá bống tượng | quanh năm | | 18–2 | 1 | 130 |
| Cồn | Cá chim trắng | Hạ | | | 0 | 65 |
| Cồn | Cá tra dầu (huyền thoại) | Thu | mưa | | 2 | 400 |
| Biển xa | Cá ngừ | Hạ | | | 1 | 150 |
| Biển xa | Cá cơm | quanh năm | | | 0 | 15 |
| Biển xa | Cá đuối | quanh năm | mưa | | 1 | 140 |
| Biển xa | Cá hồng | Thu | | | 1 | 110 |
| Biển xa | Cá chim đen | Đông | | | 0 | 90 |
| Biển xa | Cá nhám | quanh năm | | 18–2 | 1 | 120 |
| Biển xa | Tôm hùm | Đông | | 18–2 | 2 | 220 |
| Vịnh | Cá dìa | Xuân | | | 0 | 45 |
| Vịnh | Cá đối | Hạ | | | 0 | 40 |
| Vịnh | Cá bơn | Thu, Đông | | | 1 | 85 |

Mỗi loài có `difficulty` từ 0,25 đến 0,95 (huyền thoại 0,9 trở lên), `motion` (`smooth`, `sinker`, `dart`), `size` theo cm hợp với loài thật.

## Icon (`tools/world_art.gd`)

- Viết một hàm vẽ cá theo tham số (màu thân, màu bụng, dài, cao, kiểu đuôi, hoa văn: chấm, sọc, vây lưng, râu). 30 loài là 30 dòng tham số, không vẽ tay từng con. Tôm, lươn, đuối, tôm hùm có hình riêng.
- Ô icon mới tiếp nối chỉ số lớn nhất hiện có trong `items.png`. Tăng chiều cao ảnh nếu cần.
- Chạy `generate_art` rồi `--import`. Soát bằng mắt toàn bộ sheet icon.

## Bộ sưu tập (`scenes/ui/collection_page.gd`)

Trang Cá hiện 43 loài. Mỗi loài ghi nơi sống, mùa, thời tiết và giờ. Loài chưa câu thì hiện bóng đen và chỉ ghi nơi sống. Thêm chất lượng tốt nhất từng câu được (`Progress.fish_log[id].q`).

## Kiểm tra

- Test: mọi loài trong `FISH` có mục trong `ITEMS` và icon nằm trong sheet.
- Test: ở mỗi vùng, mỗi mùa, mỗi kiểu thời tiết và mỗi giờ, `roll_fish` trả về ít nhất một loài.
- Test: cá linh chỉ ra khi mưa mùa Thu ở sông. Lươn không ra lúc 12:00.
- Test: phao rơi vào ô biển trang trại thì vùng là `bay`.
