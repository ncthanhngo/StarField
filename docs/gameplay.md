# Gameplay: trồng trọt và câu cá

## Điều khiển

| Phím | Tác dụng |
|---|---|
| WASD / mũi tên | Di chuyển 4 hướng |
| C / Space / chuột trái / E / chuột phải | Dùng vật phẩm đang cầm (C giống Stardew: cuốc, tưới, quăng cần, giật câu, giữ để kéo cá), hoặc tương tác với vật trước mặt (thùng bán, quầy hạt giống, giường, cây chín). Cửa nhà chỉ mở bằng chuột phải hoặc E |
| 1–9 / lăn chuột / click ô | Chọn ô trên thanh công cụ |
| I / Tab | Mở túi đồ (click 2 ô để đổi chỗ) |
| Esc | Đóng bảng |

Thứ tự ưu tiên khi bấm hành động: đang câu cá → vật tương tác trước mặt → cây chín ở ô trước mặt → dùng vật phẩm đang chọn lên ô trước mặt (ô có viền trắng).

## Bản đồ (64×50 ô, tile 16 px)

Bản đồ được dựng bằng code trong `scenes/world/map_builder.gd` theo một seed cố định, nên lần nào mở cũng giống nhau.

- **Bắc sông:**
  - Nhà gỗ hai tầng mái ngói, có ống khói. Cửa ở cánh trái: đi lên bậc thềm tới hiên, đứng trước cửa rồi nhấn chuột phải (hoặc E) để mở cửa và vào nhà. Ra khỏi nhà thì xuất hiện lại trên hiên, trước cửa.
  - Trong nhà (`scenes/world/house_interior.gd`, nội thất LimeZu Generic Home): phòng khách có lò sưởi, giường tầng và sảnh vào. Tương tác với giường để đi ngủ; đi xuống cửa trước ở cuối sảnh để ra ngoài. Mỗi sáng nhân vật thức dậy cạnh giường.
  - Hòm bán hàng có nắp, đặt cạnh lối đi.
  - Vườn 24×9 ô có hàng rào gỗ, lối vào ở cạnh dưới. Lúc đầu vườn chỉ là cỏ, phủ đầy cỏ dại.
- **Sông:** uốn lượn từ trái sang phải, bờ cong nhờ autotile. Cầu gỗ bắc ở khúc sông thẳng gần giữa bản đồ, hai đầu cầu có cột đèn.
- **Nam sông:** cửa hàng hạt giống ở cuối con đường đất qua cầu.
- **Cảnh vật:**
  - Rìa bản đồ là bìa rừng gồm 19 loại cây.
  - Bên trong có cỏ nhiều sắc độ và hoa dại li ti, cùng khóm hoa, bụi, đá, nấm và gốc cây.
  - Lau sậy mọc dọc bờ sông, lá súng nổi gần bờ.

## Hình ảnh, hiệu ứng và âm thanh

Đây chỉ là lớp trình bày, không thay đổi luật chơi.

- **Ánh sáng theo giờ** (`scenes/fx/day_cycle.gd`):
  - Màu chuyển mượt: sáng sớm trong, trưa sáng rõ, 17–19h nắng vàng cam, sau đó xanh tím về đêm.
  - Từ chạng vạng, cửa sổ nhà và đèn ở hai đầu cầu bật sáng, có quầng sáng ấm.
- **Môi trường:**
  - Mọi nhân vật và vật thể có bóng đổ.
  - Cây và bụi đung đưa theo gió (`scenes/fx/sway.gdshader`).
  - Ống khói tỏa khói.
  - Ban ngày có bướm, ban đêm có đom đóm (`ambient_life.gd`).
- **Sông** (`water_fx.gd`):
  - Vệt sáng trôi theo dòng chảy, bọt trắng ở chân cầu.
  - Bóng cá bơi lờ đờ; khi thả câu, một con sẽ bơi tới phao.
- **Hiệu ứng thao tác** (`scenes/fx/fx.gd`):

  | Thao tác | Hiệu ứng |
  |---|---|
  | Cuốc | Đất văng lên rồi rơi xuống, ô đất nảy nhẹ |
  | Tưới | Giọt nước rơi, đất chuyển sẫm mượt, đất ướt lấp lánh |
  | Gieo, tưới, thu hoạch | Cây nảy lên |
  | Thu hoạch | Nông sản bay về phía nhân vật kèm "+N" |
  | Bán | Nắp hòm mở ra, hiện "+N G" |

- **Câu cá:**
  - Dây câu là đường cong Bézier, chùng khi chờ và căng khi kéo; cần câu cong theo lực cá.
  - Phao tạo vòng gợn sóng.
  - Khi cá cắn, màn hình rung nhẹ, dấu "!" bật nảy và nước bắn tung tóe.
  - Bắt được cá thì hiện popup có hình cá, chiều dài (cm) và độ hiếm.
- **Nhân vật:** vung cuốc, nghiêng bình tưới hoặc giật cần theo hướng nhìn (`scenes/player/tool_swing.gd`). Ô mục tiêu trượt mượt tới ô đích và đổi màu: xanh là làm được, đỏ là không làm được, trắng là trung tính.
- **Giao diện gỗ và giấy da** (`scenes/ui/ui_skin.gd`):
  - Đồng hồ có mặt trời hoặc mặt trăng chạy theo giờ; thanh thể lực dọc có chữ "E".
  - Rê chuột hoặc chọn ô trên hotbar sẽ hiện tooltip có tên và giá bán.
- **Âm thanh tổng hợp bằng code** (`scripts/audio/sound_bank.gd`):
  - Mỗi lần phát có cao độ ngẫu nhiên nhẹ.
  - Bước chân phát âm khác nhau trên cỏ, đất và cầu gỗ.
  - Có tiếng cuốc, tưới, phao rơi tõm, guồng cần câu, cùng nhạc hiệu khi bắt cá và khi sang ngày mới.
  - Âm nền nhẹ nhàng: một đoạn nhạc nền chậm (hợp âm êm và giai điệu kiểu kalimba), tiếng chim ban ngày, tiếng dế về đêm, tiếng suối nhỏ chỉ nghe rõ khi đứng gần sông. Vào nhà thì âm ngoài trời nhỏ lại.

## Trồng trọt

Không có ruộng đất sẵn. Mọi ô cỏ trống đều cuốc được: trong vườn hoặc ngoài đồng, miễn không phải đường đất, sông, nhà, cửa hàng, hàng rào, gốc cây, đá hay bụi. Các ô đất cạnh nhau liền thành một vùng đất có mép ngoằn ngoèo (`scenes/world/soil_renderer.gd`).

| Hành động | Điều kiện | Thể lực |
|---|---|---|
| Dọn cỏ dại | Cuốc vào ô có cỏ dại | 1 |
| Cuốc | Ô cỏ trống đã dọn cỏ | 2 |
| Gieo hạt | Ô đã cuốc còn trống, trừ 1 hạt | 0 |
| Tưới | Ô đã cuốc; đất chuyển màu sẫm | 2 |
| Thu hoạch | Cây chín | 0 |

Khi ngủ, cây được tưới hôm đó lớn thêm 1 ngày, sau đó mọi ô trở về chưa tưới. Giai đoạn hình ảnh: hạt → mầm → cây lớn → chín.

- **Đất bỏ không:** ô đất không có cây và không được tưới thì mỗi đêm xanh thêm một chút. Sau 3 ngày nó trở lại thành cỏ, và có 50% khả năng mọc cỏ dại. Gieo hạt hoặc tưới sẽ giữ đất lại.
- **Cỏ dại lan:** mỗi đêm cỏ dại mọc thêm trên ô cỏ trống, trong vườn với tỉ lệ 3% mỗi ô, ngoài đồng 0,4% mỗi ô.

| Cây | Hạt (Gold) | Ngày lớn | Mọc lại | Sản lượng | Giá bán |
|---|---|---|---|---|---|
| Củ cải | 20 | 3 | không | 1 | 40 |
| Khoai tây | 30 | 4 | không | 2 | 70 |
| Dâu tây | 60 | 4 | sau 2 ngày | 1 | 45 |
| Cà chua | 40 | 5 | sau 3 ngày | 2 | 35 |

## Câu cá

1. Cầm cần câu, quay mặt về phía sông (trong vòng 6 ô). Giữ nút hành động: nhân vật cầm cần bằng hai tay và vung cần ra sau, một thanh lực bên cạnh nhấp nhô lên xuống. Thả nút để quăng (tốn 4 thể lực). Lực càng cao thì phao bay càng xa, từ 1 đến 6 ô, dừng ở ô nước xa nhất trong tầm.
   - Quăng càng xa thì cá hiếm càng dễ cắn câu: ở tầm xa nhất, tỉ lệ cá hiếm vừa gấp 2, cá rất hiếm gấp 3. Cá câu được ở xa cũng thường dài và nặng hơn. Popup bắt cá hiện chiều dài và cân nặng.
2. Sau 1,5–5 giây, phao giật và hiện "!" kèm âm thanh. Bấm hành động trong 1,3 giây để giật câu; bấm sớm sẽ thu cần.
3. Mini-game: giữ nút để thanh xanh nổi lên, thả để chìm. Cá trong thanh thì tiến độ tăng, ra ngoài thì giảm chậm. Đạt 100% bắt được cá, về 0% cá thoát. Cá bơi lướt với tốc độ và gia tốc có giới hạn, không nhảy giật; thanh bắt cao 54 px. Một trận kéo mất khoảng 4 giây với cá dễ và 6 giây với cá khó nhất. Sau khi cá cắn có 1,3 giây để giật câu.

| Cá | Tỉ lệ | Độ khó | Kiểu bơi | Giá bán |
|---|---|---|---|---|
| Cá rô | 40% | 0.25 | trôi đều | 30 |
| Cá chép | 30% | 0.4 | trôi đều | 45 |
| Cá trê | 15% | 0.55 | ở đáy, thỉnh thoảng vọt lên | 65 |
| Cá lóc | 10% | 0.7 | lao nhanh | 90 |
| Cá tầm vàng | 5% | 0.9 | lao nhanh | 200 |

## Ngày và kinh tế

- Ngày bắt đầu 6:00, mỗi 7 giây thật = 10 phút. Giai đoạn: Sáng, Trưa, Chiều, Tối, Đêm; trời tối dần từ 17:00.
- Đi ngủ ở giường trong nhà: sang ngày mới, hồi đầy thể lực. Thức tới 2:00 sẽ tự ngủ gục.
- Thùng bán hàng: bán ngay cả chồng vật phẩm đang chọn. Quầy hạt giống: mua 1 hoặc 5.
- Bắt đầu với 200 Gold, 100 thể lực, cuốc, bình tưới, cần câu, 10 hạt củ cải, 5 hạt khoai tây.

Số liệu nằm ở `scripts/data/item_db.gd`.
