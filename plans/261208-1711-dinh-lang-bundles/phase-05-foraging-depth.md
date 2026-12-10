---
phase: 5
title: "Hái lượm: chất lượng và đồ mới theo vùng, mùa"
status: completed
effort: 3h
depends_on: [2]
---

# Phase 5: Hái lượm

## Mục tiêu

Đồ hái lượm có chất lượng theo cấp Lâm nghiệp. Thêm 10 món mới, mỗi vùng có món riêng: trang trại, Rừng Thông và bờ biển.

## Chất lượng

- `forage.gd` → `collect()`: tung chất lượng bằng hàm của phase 2. Nghề Nhà thực vật cho vàng 100%.
- Đồ biển ven bờ (vỏ sò, con hến và đồ mới) cũng có chất lượng.

## Dữ liệu

Đổi `ItemDB.FORAGE` từ `{mùa: [...]}` sang `{vùng: {mùa: [...]}}` với vùng là `farm`, `forest`, `shore`. Giữ món cũ ở cả farm và forest như hiện nay. Rải đồ ở `shore` thay cho `SHORE_POOL` cố định.

| Món mới | Vùng | Mùa | Giá | Thể lực |
|---|---|---|---|---|
| Rau má | trang trại, rừng | Xuân | 40 | +30 |
| Măng tre | rừng | Xuân | 70 | +35 |
| Sim rừng | rừng | Hạ | 45 | +25 |
| Nấm mèo | rừng | Hạ | 55 | +30 |
| Quả trám | rừng | Thu | 60 | +20 |
| Nấm linh chi (hiếm, 10%) | rừng | Thu | 250 | +80 |
| Hoa mai | trang trại, rừng | Đông | 80 | |
| Mộc nhĩ | rừng | Đông | 65 | +30 |
| Rong biển | bờ biển | quanh năm | 20 | +15 |
| Sao biển | bờ biển | Hạ, Thu | 90 | |

- Món hiếm có `weight` nhỏ trong lúc rải.
- Thêm icon cho 10 món trong `tools/world_art.gd`.
- Bộ sưu tập: thêm mục "Hái lượm" với nơi và mùa của từng món, giống trang Cá. Đếm qua `Progress.found`.

## Kiểm tra

- Test: mỗi vùng ở mỗi mùa có ít nhất 2 món, trừ bờ biển (tối thiểu 2 quanh năm).
- Test: nhặt ở cấp 0 luôn ra thường. Có nghề Nhà thực vật thì luôn ra vàng.
- Test: bản lưu cũ chứa đồ hái lượm theo kiểu cũ vẫn tải được.
