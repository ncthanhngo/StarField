---
phase: 6
title: "Khai khoáng: đá quý mới theo độ sâu"
status: completed
effort: 2.5h
depends_on: []
---

# Phase 6: Khai khoáng

## Mục tiêu

Xuống sâu có thêm đá quý để tìm, giống Stardew. Khoáng sản không có chất lượng (Stardew cũng không có).

## Đá quý mới (`ItemDB.ITEMS`, `ItemDB.MINERALS`, `WorldDB.RESOURCES`)

| Đá quý | Từ tầng | Giá | Nguồn |
|---|---|---|---|
| Hoàng ngọc | 6 | 80 | mạch đá quý |
| Ngọc thạch | 10 | 150 | mạch đá quý |
| Lam ngọc | 12 | 180 | mạch đá quý |
| Lục bảo | 15 | 250 | mạch đá quý |
| Hồng ngọc | 18 | 300 | mạch đá quý |
| Kim cương | 20 | 750 | mạch đá quý (hiếm), 30% khi hạ Chằn Tinh |

- Thêm một loại đá mới "mạch đá quý" (sprite đá có tinh thể màu), xuất hiện từ tầng 6 với tỉ lệ thấp. Khi đập ra một đá quý ngẫu nhiên trong số các loại đã mở theo tầng, loại sâu hơn hiếm hơn.
- Hàm chọn loại đá theo tầng ở `ResourceField.set_mine_level` thêm mạch đá quý.
- Đá quý có trong bộ sưu tập Khoáng. Thêm vào sở thích tặng quà (ví dụ Chú Tư thích hồng ngọc, Cô Hạnh thích lam ngọc).
- Icon 6 đá quý và sprite mạch đá quý vẽ trong `tools/world_art.gd`.

## Kiểm tra

- Test: tầng 5 không có mạch đá quý. Tầng 20 có thể ra kim cương.
- Test: mọi đá quý có trong `MINERALS` và có icon.
