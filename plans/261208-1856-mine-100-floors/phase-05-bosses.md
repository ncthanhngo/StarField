---
phase: 5
title: "Bốn trùm"
status: completed
effort: 6h
depends_on: [4]
---

# Phase 5: Bốn trùm

## Mục tiêu

Mỗi vùng kết thúc bằng một trùm có đòn đánh riêng, báo trước rõ ràng. Thang xuống chỉ hiện khi trùm chết.

## Hiện trạng

- Chằn Tinh ở tầng 20: 60 máu, nện chùy tạo sóng xung kích (`SLAM_*`), lần đầu hạ cho nanh và cung vàng. Trùm sinh lại mỗi lần tới tầng đó.

## Thiết kế

| Tầng | Trùm | Máu | Đòn đặc trưng (đều có báo trước) | Lần hạ đầu tiên |
|---|---|---|---|---|
| 25 | Chằn Tinh | 160 | nện chùy: sóng tròn (đòn hiện có, tăng chỉ số) | nanh Chằn Tinh, cung vàng (như cũ), tim đá |
| 50 | Thuồng Luồng Băng | 420 | thở băng theo một hàng thẳng (vệt xanh hiện 0,8 giây trước), lặn rồi trồi lên ở chỗ khác | vảy thuồng luồng, giáp vảy băng, tim đá |
| 75 | Hỏa Xà | 800 | rải 5 vũng lửa quanh người chơi (vòng đỏ báo trước), cuộn lao theo đường | nanh hỏa xà, nhẫn hỏa xà, tim đá |
| 100 | Hồ Tinh Chín Đuôi | 1400 | bắn 9 quả cầu lửa xoay vòng, tàng hình rồi hiện sau lưng, gọi 2 bóng ma khi còn dưới nửa máu | ngọc hồ ly, kiếm Thạch Sanh, tim đá, thành tựu "Đáy mỏ" |

- Thanh máu trùm hiện ở đầu màn hình khi ở tầng trùm (`hud_widgets.gd`).
- Trùm sinh lại mỗi lần tới tầng đó. Phần thưởng lớn chỉ có lần đầu, lưu trong `Progress.bosses_beaten`. Lần sau thì rơi đồ thường của trùm.
- Tầng trùm: phòng sinh rộng hơn, ít đá, không có thang xuống cho đến khi trùm chết. Thang xuống hiện ở giữa phòng.
- Thua trước trùm: ngất như bị quái hạ hiện nay (mất vài chồng đồ, về nhà).

**Art:** ba trùm mới, mỗi trùm 2 frame khoảng 32×32 (Chằn Tinh giữ sheet hiện có). Thêm hiệu ứng báo trước (vệt băng, vòng lửa, cầu lửa) dùng `scenes/fx/fx.gd`.

## File

| File | Thao tác |
|---|---|
| `scenes/world/mine_monsters.gd` | tách trùm sang `scenes/world/mine_bosses.gd` để file không quá dài; mỗi trùm một hàm `_tick_<id>` |
| `scripts/data/mine_db.gd` | dữ liệu trùm |
| `scripts/autoload/progress.gd` | `bosses_beaten` (lưu, tải bằng `.get`) |
| `scenes/ui/hud_widgets.gd` | thanh máu trùm |
| `scripts/data/item_db.gd` | đồ chiến lợi phẩm trùm |
| tool art | 3 trùm, hiệu ứng |

## Các bước

1. Chuyển Chằn Tinh sang tầng 25 và sang file mới, giữ nguyên hành vi.
2. Làm lần lượt Thuồng Luồng, Hỏa Xà, Hồ Tinh. Mỗi trùm có một test riêng.
3. Thanh máu trùm.

## Kiểm tra

- Test: tầng 25 có Chằn Tinh, thang chưa hiện. Hạ xong thì thang hiện, phần thưởng một lần. Quay lại thì không có phần thưởng lần hai.
- Mỗi đòn có báo trước tối thiểu 0,6 giây. Sát thương chỉ tính khi đòn rơi xuống, không tính lúc báo.
- Bản lưu cũ đã hạ Chằn Tinh ở tầng 20 (`Progress.found["nanh_chan_tinh"] > 0`, cách code hiện tại đánh dấu lần thắng đầu) được tính là đã hạ trùm tầng 25.

## Rủi ro

- Trùm tầng 100 dễ quá dài hoặc quá khó. Mục tiêu: 90–150 giây với đồ vùng 4 và 5 món ăn hồi máu.
