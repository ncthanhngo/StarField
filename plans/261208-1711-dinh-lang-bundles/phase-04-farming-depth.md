---
phase: 4
title: "Trồng trọt: nông sản có chất lượng và 12 cây mới"
status: completed
effort: 4h
depends_on: [2]
---

# Phase 4: Trồng trọt

## Mục tiêu

Thu hoạch ra nông sản thường, bạc hoặc vàng theo cấp Trồng trọt. Thêm 12 loại cây để mỗi mùa có 6–7 loại, giống nhịp của Stardew.

## Chất lượng khi thu hoạch

- `farm.gd`, ở chỗ thu hoạch: mỗi lần thu hoạch tung chất lượng một lần bằng hàm của phase 2. Sản lượng phụ (yield > 1, Bàn tay xanh gấp đôi) là hàng thường, giống Stardew.
- Hiệu ứng "+N" bay về nhân vật có màu sao theo chất lượng.

## 12 cây mới (`ItemDB.ITEMS`, `ItemDB.CROPS`)

| Cây | Mùa | Hạt (G) | Ngày lớn | Mọc lại | Sản lượng | Giá bán |
|---|---|---|---|---|---|---|
| Đậu cô ve | Xuân | 60 | 9 | 3 | 1 | 40 |
| Cải bẹ | Xuân | 30 | 4 | | 1 | 60 |
| Tỏi | Xuân | 40 | 4 | | 1 | 60 |
| Súp lơ | Xuân | 80 | 12 | | 1 | 175 |
| Ớt | Hạ | 40 | 5 | 3 | 1 | 40 |
| Dưa leo | Hạ | 50 | 6 | 3 | 1 | 45 |
| Khổ qua | Hạ | 60 | 7 | 3 | 1 | 55 |
| Đậu phộng | Hạ | 50 | 6 | | 3 | 30 |
| Khoai lang | Thu | 60 | 6 | | 2 | 80 |
| Bầu | Thu | 70 | 8 | 4 | 1 | 70 |
| Mía | Thu | 80 | 10 | | 1 | 200 |
| Cải thảo | Thu | 50 | 4 | | 1 | 110 |

- Hạt tự xuất hiện ở quầy hạt giống và Tạp Hóa theo mùa vì cùng đi qua `ShopDB.SEEDS`.
- Thêm món mới vào sở thích tặng quà của vài dân làng trong `town_db.gd` cho có ý nghĩa (ví dụ Cô Lan thích khổ qua, Bé Na thích mía).

## Art (`tools/generate_art.gd`, `tools/world_art.gd`)

- Mỗi cây cần một hàng 4 giai đoạn trong `crops.png` (hạt, mầm, đang lớn, chín) và hai icon (hạt, nông sản).
- Thêm 12 hàng vào `CROPS` của `generate_art.gd` và nhánh vẽ trong `_draw_crop`. Gom phần chung (thân, lá theo giai đoạn) thành hàm. Mỗi cây chỉ khai báo quả và màu.
- Chạy `generate_art`, `--import`, soát bằng mắt.

## Kiểm tra

- Test: mọi cây trong `CROPS` có hạt, nông sản, hàng trong `crops.png` và mùa hợp lệ.
- Test: mỗi mùa trừ Đông có từ 6 cây trở lên.
- Test: thu hoạch ở cấp 10 nhiều lần (rng cố định) thì có cả vàng và bạc. Ở cấp 0 tỉ lệ vàng khoảng 2%.
- Thành tựu "trồng đủ 8 loại cây" giữ nguyên mốc 8.
