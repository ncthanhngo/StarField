# Gameplay: trồng trọt và câu cá

## Điều khiển

| Phím | Tác dụng |
|---|---|
| WASD / mũi tên | Di chuyển 4 hướng |
| Space / chuột trái / E / chuột phải | Dùng vật phẩm đang cầm, hoặc tương tác với vật trước mặt (cửa nhà, thùng bán, quầy hạt giống, cây chín) |
| 1–9 / lăn chuột / click ô | Chọn ô trên thanh công cụ |
| I / Tab | Mở túi đồ (click 2 ô để đổi chỗ) |
| Esc | Đóng bảng |

Thứ tự ưu tiên khi bấm hành động: đang câu cá → vật tương tác trước mặt → cây chín ở ô trước mặt → dùng vật phẩm đang chọn lên ô trước mặt (ô có viền trắng).

## Bản đồ (48×32 ô, tile 16 px)

- Bắc sông: nhà gỗ (cửa = đi ngủ), xe gỗ bán hàng cạnh nhà, khu đất trồng 20×9 ô.
- Sông chảy ngang (hàng 17–21), có cầu gỗ ở cột 23–24, mặt nước chuyển động bằng tile hoạt ảnh 8 khung.
- Nam sông: cửa hàng hạt giống.

## Trồng trọt

| Hành động | Điều kiện | Thể lực |
|---|---|---|
| Cuốc | Ô đất trồng chưa cuốc | 2 |
| Gieo hạt | Ô đã cuốc còn trống, trừ 1 hạt | 0 |
| Tưới | Ô đã cuốc; đất chuyển màu sẫm | 2 |
| Thu hoạch | Cây chín | 0 |

Khi ngủ, cây được tưới hôm đó lớn thêm 1 ngày, sau đó mọi ô trở về chưa tưới. Giai đoạn hình ảnh: hạt → mầm → cây lớn → chín.

| Cây | Hạt (Gold) | Ngày lớn | Mọc lại | Sản lượng | Giá bán |
|---|---|---|---|---|---|
| Củ cải | 20 | 3 | không | 1 | 40 |
| Khoai tây | 30 | 4 | không | 2 | 70 |
| Dâu tây | 60 | 4 | sau 2 ngày | 1 | 45 |
| Cà chua | 40 | 5 | sau 3 ngày | 2 | 35 |

## Câu cá

1. Cầm cần câu, quay mặt về phía sông (trong vòng 4 ô), bấm hành động: tốn 4 thể lực, phao bay ra kèm dây câu.
2. Sau 1,5–5 giây, phao giật và hiện "!" kèm âm thanh. Bấm hành động trong 0,9 giây để giật câu; bấm sớm sẽ thu cần.
3. Mini-game: giữ nút để thanh xanh nổi lên, thả để chìm. Cá trong thanh thì tiến độ tăng, ra ngoài thì giảm. Đạt 100% bắt được cá, về 0% cá thoát.

| Cá | Tỉ lệ | Độ khó | Kiểu bơi | Giá bán |
|---|---|---|---|---|
| Cá rô | 40% | 0.25 | trôi đều | 30 |
| Cá chép | 30% | 0.4 | trôi đều | 45 |
| Cá trê | 15% | 0.55 | ở đáy, thỉnh thoảng vọt lên | 65 |
| Cá lóc | 10% | 0.7 | lao nhanh | 90 |
| Cá tầm vàng | 5% | 0.9 | lao nhanh | 200 |

## Ngày và kinh tế

- Ngày bắt đầu 6:00, mỗi 7 giây thật = 10 phút. Giai đoạn: Sáng, Trưa, Chiều, Tối, Đêm; trời tối dần từ 17:00.
- Đi ngủ ở cửa nhà: sang ngày mới, hồi đầy thể lực. Thức tới 2:00 sẽ tự ngủ gục.
- Thùng bán hàng: bán ngay cả chồng vật phẩm đang chọn. Quầy hạt giống: mua 1 hoặc 5.
- Bắt đầu với 200 Gold, 100 thể lực, cuốc, bình tưới, cần câu, 10 hạt củ cải, 5 hạt khoai tây.

Số liệu nằm ở `scripts/data/item_db.gd`.
