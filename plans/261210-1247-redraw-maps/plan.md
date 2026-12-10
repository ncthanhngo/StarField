# Vẽ lại bản đồ các vùng theo phong cách trang trại

Yêu cầu (12/10/2026): "Vẽ lại map sáng tạo cho các địa điểm khác như làng, nhà dân theo đúng phong cách trang trại đã làm".

## Kết quả mong muốn
Các vùng ngoài trang trại có cùng kiểu với trang trại:
- Địa hình dựng từ ảnh bố cục (`assets/maps/<vùng>_kind.png` + `_height.png`).
- Ảnh mặt đất vẽ bằng `tools/farm_terrain_art.gd`: mép đường lởm chởm, bậc cao thấp có vách đá và bậc thang, suối, thác, đất đỏ.
- Nhà vẽ có khối, mái dốc, đầu hồi, bóng đổ như nhà và chuồng trên trang trại.

## Ràng buộc
- Giữ nguyên toạ độ cửa tiệm, công trình, ô lịch trình dân làng (`TownDB`), quảng trường, ao, chỗ lễ hội. Nếu dời thì dời cả dữ liệu.
- Màu chỉ lấy từ `tools/art_palette.gd`.
- Mọi bộ test phải PASS.

## Ngoài phạm vi
- Không thêm nhà mới vào được, không đổi luật chơi.

## Các phần
| # | Phần | Trạng thái |
|---|------|------------|
| 1 | Làng: bố cục ảnh mới (đồi phía Bắc + vách, suối và thác đổ vào ao, suối phía Đông, thềm cao cho dãy đình + bậc thang, vườn đất đỏ sau nhà); `TownArea` dựng mặt đất, nước, vách, gờ bậc từ ảnh | Xong |
| 2 | Nhà trong làng (5 tiệm, trạm y tế, lớp học, 2 nhà dân, đình) vẽ lại theo kiểu nhà trang trại, giữ khung và điểm cửa | Xong |
| 3 | Phòng trong 5 tiệm: mỗi tiệm một phòng riêng theo kiểu phòng trong nhà | Xong |
| 4 | Bến ghe, Rừng Thông, Cồn Giữa Sông, Lăng Ông, Hòn Nghê dựng từ ảnh bố cục | Xong (bến ghe, rừng, Lăng Ông); Cồn và Hòn Nghê giữ ảnh cát vẽ tay sẵn có `tools/isle_sand_art.gd` vì đã cùng kiểu |
| 5 | Bãi Nam, cửa lạch, Hang Ông: bố cục phong phú hơn | Xong (Bãi Đá giữ bố cục cũ, đã đủ chi tiết) |

## Kiểm tra
- Chụp toàn vùng bằng công cụ tạm (đã xoá) và so với trang trại.
- Chạy mọi bộ test.
