# Gameplay: trồng trọt, câu cá, khai thác, chăn nuôi, thị trấn, mùa vụ, thời tiết, dân làng và kỹ năng

## Điều khiển

| Phím | Tác dụng |
|---|---|
| WASD / mũi tên | Di chuyển 4 hướng |
| C / Space / chuột trái | Dùng vật phẩm đang cầm (cuốc, tưới, rìu, cuốc chim, liềm, quăng cần, giật câu, giữ để kéo cá; ăn đồ ăn; đặt rương/đồ trang trí xuống ô trước mặt), hoặc thao tác với vật trước mặt (thùng bán, quầy hạt giống, giường, máng ăn, cây chín, trứng). Chuột trái vào ô sát bên (kể cả chéo) thì nhân vật tự quay về phía đó và dùng lên ô đó (vd. đứng cạnh đá trong mỏ, click viên đá là gõ cuốc chim) |
| X / chuột phải | Tương tác (giống Stardew): mở cửa, vào tiệm, nói chuyện / tặng quà, mở rương, quầy hàng, lồng đèn. X dùng vật trước mặt; chuột phải dùng vật dưới con trỏ nếu nó trong tầm với (khoảng 2,5 ô), không cần quay mặt về phía nó |
| E / I / Tab | Mở **menu** (giống Stardew): Túi đồ · Trang bị · Chế tạo · Kỹ năng · Dân làng · Bộ sưu tập · Nhiệm vụ |
| Q | Mở thẳng **bảng nhiệm vụ** (trang Nhiệm vụ); bấm Q lần nữa để đóng |
| K | Mở menu ở trang Kỹ năng |
| M | Mở **bản đồ** cả vùng (giống Stardew): mỗi vùng vẽ thu nhỏ từ ảnh mặt đất của nó, đường đi và đường thuyền/xe buýt (nét đứt) nối các vùng, chấm đỏ nhấp nháy là chỗ bạn đang đứng (trong nhà, tiệm, mỏ thì chấm ở vùng chứa nó); vùng chưa mở tối và ghi "???". Bấm M hoặc Esc để đóng. Bố cục ở `scenes/ui/world_map_panel.gd` (`PLACES`, `LINKS`) |
| 1–9 / lăn chuột / click ô | Chọn ô trên thanh công cụ |
| Esc | Đóng bảng |
| F11 / Alt+Enter | Bật/tắt toàn màn hình (nhớ cho lần sau). Như Stardew, màn hình lớn thấy được nhiều bản đồ hơn chứ không phóng to (1280×720 thấy 640×360 điểm ảnh, 1920×1080 thấy 960×540, 2560×1440 thấy 853×480), không kéo giãn, không viền đen; phòng nhỏ nằm giữa nền đen |

Khi mở game: màn hình tiêu đề "Nông Trại Bến Sông" với **Chơi tiếp** (nếu có bản lưu, ghi mùa/ngày/năm và vàng) và **Chơi mới**. Chơi mới không xóa bản lưu cũ ngay; bản lưu chỉ bị ghi đè khi ngủ đêm đầu tiên.

Chơi mới mở màn **Tạo nhân vật** (nhân vật ghép từ bộ Character Generator của LimeZu, cùng nét với dân làng), có hình xem trước xoay bốn hướng. Mỗi dòng đổi bằng nút < > (hoặc lên/xuống chọn dòng, trái/phải đổi, Enter bắt đầu):
- màu da (6), màu mắt (7);
- kiểu tóc (29) và màu tóc (6–7);
- bộ đồ (16 bộ hợp làng quê) và màu đồ (3–10 tùy bộ);
- phụ kiện: không, nón lá, mũ lưỡi trai, mũ phớt, mũ len, kính, ba lô, ria mép, râu quai nón, kèm màu.

"Ngẫu nhiên" chọn tất cả một lúc. Kiểu dáng lưu cùng bản lưu; bản lưu cũ giữ dáng mặc định.

Thứ tự ưu tiên khi bấm hành động: đang câu cá → vật tương tác trước mặt → trứng → đồ hái lượm → cây chín ở ô trước mặt → dùng vật phẩm đang chọn lên ô trước mặt (ô có viền trắng).

Gợi ý ở cuối màn hình: vật tương tác trước mặt ("[E] …"), cây/đá trước mặt kèm công cụ cần dùng, hoặc tên chỗ đặc biệt khi đứng gần (cửa các công trình, hòm bán, lối ra bản đồ).

## Bản đồ (64×44 ô, tile 16 px)

Bố cục vẽ trong hai ảnh `assets/maps/farm_kind.png` (loại ô + điểm đánh dấu công trình) và `farm_height.png` (độ cao 0–3), mỗi pixel là một ô (`scripts/data/farm_layout.gd`). `scenes/world/map_builder.gd` dựng bản đồ theo hai ảnh đó; cây và trang trí rải theo seed cố định, nên lần nào mở cũng giống nhau.

Bố cục kiểu "trang trại châu thổ": hai con sông từ rừng đổ ra biển, các nhánh sông chia vùng giữa thành nhiều đảo nối bằng cầu gỗ; các bậc đất ngăn bằng vách đá, nối bằng bậc thang đá. Chỉ có ba công trình, mỗi cái một dáng, đặt ở ba góc khác nhau và quay cửa ba hướng: nhà chính (cửa hướng Nam), chuồng gà (cửa ở đầu hồi phía Đông), chuồng bò (cửa đôi ở đầu hồi phía Tây). Chuồng gà và chuồng bò vẽ góc nhìn chéo, thấy cả mặt trước và đầu hồi (`tools/farm_building_art.gd`).

- **Rừng (trên cùng):** dải rừng rậm không chặt được chạy suốt mép Bắc, dưới là vách đá. Sông Tây chảy ra từ chân vách, sông Đông đổ thác từ rừng xuống rồi chảy chéo về phía Tây Nam; cả hai rộng, uốn qua trang trại rồi đổ ra biển.
- **Chuồng bò (góc Tây Bắc):** lô đất chuồng bò dưới chân vách (xây ở Xưởng Mộc từ chương 2); cửa đôi ở đầu hồi phía Tây, lối đi vòng phía Nam xuống đường chính.
- **Đồng cỏ phía Tây (bậc 1):** đất trống nhiều cây. Cuối đường có tảng đá kẹt giữa bụi rậm chắn **lối ra Rừng Thông**: phải đập đá mới đi được.
- **Vùng giữa (bậc 1), chia bởi các nhánh sông, nối bằng cầu gỗ:**
  - Bờ nhà kính: nhà kính đổ nát phía trên bên trái: kính vỡ, khung mục, cửa đóng ván. Xưởng mộc nhà Đạt nhận sửa (10.000G, 200 gỗ, 100 đá, xong sau 3 ngày); sửa xong mới vào được.
  - Bán đảo nhà: nhà gỗ mái đỏ giữa vườn cây, nối liền bờ nhà kính phía trên; giếng nước, hộp thư và hòm bán hàng quanh sân trước, hồ nước ngay dưới đường. Ra khỏi nhà thì đứng trên bậc đá trước cửa; sân trước cửa không có cây đá. Đường chính chạy ngang trước sân, từ lối ra Rừng ở mép Tây tới lối ra Làng ở mép Đông.
  - Đảo trống bên trái (giữa sông Tây và hai nhánh) và đảo ruộng phía dưới (qua cầu gỗ dài trước nhà). Trên đảo ruộng có một mảnh đất nhỏ đã dọn sẵn. Phần còn lại của trang trại phủ cây chặt lấy gỗ, đá, cành khô, gốc cây và cỏ dại; không có vườn rào, người chơi tự chọn chỗ dọn và trồng.
  - Vài gốc cây lớn (2×2 ô) rải trên trang trại. Rìu thường không chặt nổi, cần Rìu đồng.
- **Cao nguyên Đông Bắc (bậc 2):** cửa hang dơi ở vách trên, một tảng đá lớn chắn gờ đá bên cạnh; lên bằng bậc thang đá. Nông trại không có cửa mỏ: Mỏ Vĩnh Hy vào từ Thác Mây, phía Bắc làng.
- **Bậc giữa phía Đông (bậc 1):** cây đa; đường chính đi tiếp ra mép Đông: lối ra **Làng Vĩnh Hy**.
- **Bãi chuồng gà (Đông Nam, bậc 0):** chuồng gà đỏ đứng trên cạnh trên của bãi cỏ rào, cửa gà mở thẳng xuống bãi; người vào bằng cửa ở đầu hồi phía Đông, xuống bằng bậc thang đá từ đường chính.
- **Bờ biển (bậc 0):** bãi cát dưới vách, vũng nước trên bãi phía Tây, cầu tàu gỗ có thuyền neo dưới đảo ruộng, cầu gỗ nhỏ bắc qua chỗ sông đổ ra biển.
- **Cảnh vật:** rừng trên đồi và các bìa không chặt được; cây rải bên trong thì chặt được. Bên trong có cỏ nhiều sắc độ, hoa dại, khóm hoa, bụi, đá, nấm và gốc cây. Lá súng nổi trên suối và hồ.
- **Hải đăng** trên Hòn Nghê: bấm vào để ông gác hải đăng báo thời tiết ngày mai (kèm lễ hội, đổi mùa).
- **Cối xay nước** ở bến ghe, bánh xe quay dưới sông: bỏ bắp vào (tối đa 20, lấy từ túi), sáng hôm sau ra bấy nhiêu **bột bắp** (80G). Mỗi lần một mẻ; trạng thái lưu cùng game. Chế tạo **bánh bắp** = 2 bột bắp + 1 trứng (ăn +120 thể lực, bán 240G). Lần thu bắp đầu tiên game nhắc chỗ cối xay; mô tả của bắp và bột bắp (tooltip, hoặc bấm dùng khi cầm) cũng ghi chỗ này.
- **Thuyền ở cầu tàu:** chèo ra **Hòn Nghê** (`scenes/world/sea_isle_area.gd`, tốn 20 thể lực): đảo đá giữa biển, sáng ra có vỏ sò/hến trên bãi. Biển quanh đảo có cá riêng: cá thu (thường), mực (hiếm), cá mú (huyền thoại). Lên thuyền ở bến đảo để về cầu tàu.
- Trang trại không có hàng xóm.

## Hình ảnh, hiệu ứng và âm thanh

Đây chỉ là lớp trình bày, không thay đổi luật chơi.

- **Ánh sáng theo giờ** (`scenes/fx/day_cycle.gd`):
  - Màu chuyển mượt: sáng sớm trong, trưa sáng rõ, 17–19h nắng vàng cam, sau đó xanh tím về đêm.
  - Từ chạng vạng, cửa sổ nhà, vách kính nhà kính, cửa sổ chuồng gà, cột đèn và đèn treo cửa hang bật sáng (ngoài trang trại: đèn hải đăng, cối xay nước), có quầng sáng ấm.
  - Trong hang luôn tối, đèn trên cột chống luôn sáng.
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
  | Chặt cây | Cây rung lắc, vụn gỗ và lá văng; đủ nhát thì cây đổ nghiêng về phía xa người chơi, rung màn hình, lá và bụi tung lên |
  | Đập đá | Đá rung, mảnh đá và tia lửa văng; tảng đá lớn nứt dần theo máu (3 mức), vỡ thì rung màn hình |
  | Rơi đồ | Icon gỗ/đá/nhựa… bay về nhân vật kèm "+N tên" |
  | Cắt cỏ dại | Lá và bụi văng |

- **Câu cá:**
  - Dây câu là đường cong Bézier, chùng khi chờ và căng khi kéo; cần câu cong theo lực cá.
  - Phao tạo vòng gợn sóng.
  - Khi cá cắn, màn hình rung nhẹ, dấu "!" bật nảy và nước bắn tung tóe.
  - Bắt được cá thì hiện một thẻ nhỏ ở **góc trên bên trái** (không che nhân vật): hình cá, tên kèm chất lượng, độ hiếm, chiều dài (cm), cân nặng và giá bán; tự ẩn sau 3 giây.
- **Nhân vật:** vung cuốc/rìu/cuốc chim, quét liềm, nghiêng bình tưới hoặc giật cần theo hướng nhìn (`scenes/player/tool_swing.gd`). Ô mục tiêu trượt mượt tới ô đích và đổi màu: xanh là làm được, đỏ là không làm được, trắng là trung tính.
- **Giao diện gỗ và giấy da** (`scenes/ui/ui_skin.gd`):
  - Đồng hồ có mặt trời hoặc mặt trăng chạy theo giờ; thanh thể lực dọc có chữ "E".
  - Rê chuột hoặc chọn ô trên hotbar sẽ hiện tooltip có tên và giá bán.
- **Âm thanh tổng hợp bằng code** (`scripts/audio/sound_bank.gd`):
  - Mỗi lần phát có cao độ ngẫu nhiên nhẹ.
  - Bước chân phát âm khác nhau trên cỏ, đất và cầu gỗ.
  - Có tiếng cuốc, tưới, phao rơi tõm, guồng cần câu, chặt gỗ, cây đổ, cuốc chim gõ đá, đá vỡ, liềm, gà cục tác, nhặt trứng, cùng nhạc hiệu khi bắt cá và khi sang ngày mới. Chạy headless (test) thì không phát âm thanh.
  - Âm nền nhẹ nhàng: một đoạn nhạc nền chậm (hợp âm êm và giai điệu kiểu kalimba), tiếng chim ban ngày (đêm thì im), tiếng suối nhỏ chỉ nghe rõ khi đứng gần sông. Vào nhà thì âm ngoài trời nhỏ lại.

## Điểm nhấn trên trang trại

- **Hộp thư** (cạnh lối vào nhà): cờ đỏ dựng lên khi có thư. Dưới số vàng ở góc phải trên có phong bì kèm số thư chưa đọc. Thư tới buổi sáng được báo cùng tin đầu ngày ("Bạn có 2 thư mới trong hộp thư cạnh nhà."); thư tới giữa ngày (quà bạn bè, quà không vừa túi) thì báo ngay. Các thông báo hiện lần lượt, cái sau chờ cái trước. Bấm X để đọc từng lá. Thư đến theo ngày, có lá gửi kèm quà (hạt củ cải, gỗ, cơm nắm), và Bà Thào gửi thư nhắc vào hôm trước mỗi lễ hội. Dữ liệu ở `scripts/data/mail_db.gd`.
- **Giếng nước** (cạnh sân trước nhà): bấm vào để múc đầy bình tưới, khỏi phải ra sông.
- **Cây đa** (bờ nam, cạnh đường lớn): ngồi nghỉ dưới gốc hồi 60 thể lực, mỗi ngày một lần.
- Trang trại lúc đầu đầy đá, cành khô, gốc cây, cây non và cỏ dại để dọn và khai thác.

## Bến Ghe

- Từ đình làng đi theo lối xuống phía Nam (có biển chỉ đường) là tới **Bến Ghe** (`scenes/world/ferry_area.gd`): lối qua đồi cây rồi xuống bậc đá, đường đất chạy dọc bờ trên bãi cát, con suối đổ thác xuống chảy qua cầu ván ra sông lớn, cầu tàu gỗ và con đò neo bên cạnh, vườn rau cạnh quán nước.
- Câu cá được từ bờ và từ cầu tàu (cá biển ven bờ).
- Mỗi sáng sóng đánh **vỏ sò** (25G) và **con hến** (35G) lên bãi bến ghe, quanh cồn, trên bãi cát trang trại: 5 món mỗi sáng, tối đa 14, có quanh năm.
- **Quán nước**: trà đá 30G, hồi 50 thể lực.
- **Người lái đò** ngồi trên con đò cạnh cầu tàu: đứng cuối cầu tàu bấm X, trả 40G để sang **Cồn Giữa Sông** (`scenes/world/islet_area.gd`). Đò chạy 6:00–18:00; chiều về miễn phí, giờ nào cũng được (lên đò ở bờ Bắc của cồn, về tới cuối cầu tàu).
- Cồn: bãi cát viền quanh, cỏ và vài cây ở giữa, sông bao quanh. Câu được mọi loại cá sông và **cá bông lau** (hiếm, 65G) chỉ có quanh cồn.
- **Miếu Cồn** giữa đảo: thắp nhang (X) mỗi ngày một lần, cả ngày hôm đó dễ câu cá hiếm hơn (cộng như ném câu xa thêm 30%), ở mọi nơi.

## Mỏ 100 tầng

Số liệu ở `scripts/data/mine_db.gd`; điều khiển ở `scenes/world/mine.gd`, hang sinh ngẫu nhiên ở `scripts/mine_generator.gd`, vẽ tầng ở `scenes/world/mine_floor.gd`.

- **Bốn vùng:** Đá Ong (tầng 1–25), Hang Băng (26–50, sàn **băng** trơn trượt), Hang Lửa (51–75, ô **nham thạch** chạm vào mất 5 máu mỗi giây), Hang Cổ (76–100, cột đá cổ). Mỗi vùng có màu, quái và quặng riêng; xuống sâu trong một vùng thì phòng tối dần.
- **Tầng 1** là căn hang cũ (sảnh mỏ): 12 cục đá mỗi sáng, thang máy, lối ra trang trại, và **Bác Tám thợ mỏ** đứng bên phải lối vào (`scenes/npc/mine_elder.gd`). **Tầng 2–100** là hang sinh mới **mỗi ngày** (cùng ngày cùng tầng thì giống nhau), luôn là một khoảng nối liền; đến nơi ở đầu thang dây.
- Mỗi hòn đá đập vỡ có cơ hội lộ ra **thang xuống** (hòn cuối cùng chắc chắn có). **Thang dây** ở chỗ đến (bấm X) leo về sảnh. Ra khỏi mỏ hoặc sang ngày mới thì mỏ quay về tầng 1.
- **Thang máy** ở sảnh và mọi tầng chia hết cho 5: bảng chọn 20 điểm dừng (5, 10 … 100) và sảnh; tầng chưa tới bị mờ, tầng trùm viền đỏ (có dấu * khi đã hạ trùm).
- **Tầng nghỉ** (5, 10, 15 … trừ tầng trùm): ít đá, tối đa 1 con quái, một **rương gỗ** và một **mạch nước**. Rương mở lần đầu có quà cố định (nhẫn, vũ khí, áo giáp, tim đá: `MineDB.CHEST_GIFTS`), những lần sau mỗi ngày một ít quặng của vùng và 1 đá quý. Mạch nước hồi 25 máu, mỗi ngày một lần ở mỗi tầng.
- **Đá và quặng:** số đá theo diện tích hang (~18% ô sàn, tối đa 70; tầng nghỉ 8%, hang trùm 5%). Tỉ lệ mạch quặng tăng từ 15% (tầng 1) lên 45% (tầng 100). Máu đá ×1 / ×1,5 / ×2 / ×3 theo vùng. Đá Ong: đồng, than, thạch anh (4+), mạch đá quý (6+), thạch anh tím (8+). Hang Băng: **sắt**. Hang Lửa: **vàng**. Hang Cổ: **tinh kim** (quặng mới, 60G). Từ Hang Băng mỗi tầng có 30% một **mạch lớn** 2×1 (4–8 quặng). Mạch sắt / vàng / tinh kim cần cuốc chim đồng / sắt / vàng trở lên (công cụ yếu hơn không làm sứt mẻ). Số quặng mỗi mạch 1–2 ở Đá Ong lên 2–4 ở Hang Cổ.
- **Đá quý** trong mạch đá quý theo vùng: hoàng ngọc (Đá Ong), ngọc thạch, lam ngọc (Hang Băng), lục bảo, hồng ngọc (Hang Lửa), **kim cương** chỉ ở Hang Cổ. Khoáng sản không có chất lượng.

### Quái

Từ tầng 2 mỗi tầng có `2 + tầng/6` con (tối đa 14; tầng nghỉ 1; tầng trùm chỉ có trùm), không ở gần chỗ đến. Máu quái tăng 4,5%, sức cắn 3% mỗi tầng tính từ đầu vùng; vùng sau quái khỏe hơn hẳn. Chạm vào người thì mất máu (trừ phòng thủ, ít nhất 1), sau đó được yên 1,2 giây.

| Vùng | Quái | Kiểu |
|---|---|---|
| Đá Ong | bọ hang (2+), dơi (4+), chuột đất (8+), nhện hang (12+) | đi / bay qua đá / đi nhanh / lao tới |
| Hang Băng | dơi băng, slime băng, người tuyết đá, ma trơi lạnh | bay / nhảy cóc / đi chậm, máu trâu / bắn đạn |
| Hang Lửa | bọ lửa, dơi lửa, rắn nham, ma trơi | nhảy / bay / lao tới / bắn đạn |
| Hang Cổ | lính đá, bóng ma, nhện cổ, mắt đá | đi / bay xuyên tường, chập chờn / lao tới / bắn 3 viên |

- **Lao tới:** đứng nhấp nháy đỏ 0,6 giây rồi lao thẳng; đâm vào vách thì choáng 1 giây. **Nhảy:** nghỉ rồi nhảy về phía bạn. **Bắn:** giữ khoảng cách, cứ 2,2 giây bắn một viên đạn chậm; đạn tan khi chạm vách hoặc sau 4 giây.
- Rơi: vỏ bọ, cánh dơi, tơ nhện (40G), chất nhờn (35G), vảy rắn (90G), lân tinh, tinh chất ma (150G), quặng của vùng, đôi khi đá quý. Hạ một con: XP Khai khoáng (6 ở Đá Ong, thêm 3 mỗi vùng sâu hơn).

### Bác Tám và nhiệm vụ diệt trùm

- Lần đầu vào mỏ Bác Tám tặng **kiếm rỉ** (túi đầy thì lần sau đưa). Nói chuyện với bác (X) để nhận nhiệm vụ.
- Nhiệm vụ lần lượt (`MineDB.QUESTS`): hạ trùm tầng 25 → 50 → 75 → 100. Lần thắng đầu, trùm rơi một **thanh kiếm tốt hơn**: kiếm đồng đen 10, kiếm băng ngọc 18, kiếm hỏa long 30, Kiếm Thạch Sanh 45. Quay lại báo bác để nhận tiền công (1000 / 2500 / 5000 / 10000G) và nhiệm vụ kế tiếp.
- Bản lưu đã hạ trùm từ trước khi trùm rơi kiếm: báo bác thì bác đưa thanh kiếm đó.

### Trùm

Tầng 25, 50, 75, 100 là hang trùm: trùm đứng giữa hang, thanh máu hiện trên đầu màn hình, **thang xuống chỉ hiện khi trùm đã gục** (tầng 100 không có). Mọi đòn của trùm đều báo trước (vùng sáng trên sàn ít nhất 0,6 giây), chỉ trúng nếu bạn còn đứng trong vùng đó khi đòn tới.

| Tầng | Trùm | Máu | Đòn | Lần thắng đầu tiên |
|---|---|---|---|---|
| 25 | Chằn Tinh | 160 | giơ gậy 0,7 giây rồi đập: sóng chấn 26 trong 44 px | Nanh Chằn Tinh, Cung vàng, Kiếm đồng đen (10), tim đá; thành tựu "Thạch Sanh" |
| 50 | Thuồng Luồng Băng | 420 | hơi thở băng theo một đường thẳng (34); lặn xuống sàn (không đánh được) rồi trồi lên chỗ vòng tròn (32) | Vảy Thuồng Luồng, Giáp vảy băng, Kiếm băng ngọc (18), tim đá |
| 75 | Hỏa Xà | 800 | 5 vũng lửa quanh bạn (40); cuộn mình rồi lao thẳng (44) | Nanh Hỏa Xà, Nhẫn hỏa xà, Kiếm hỏa long (30), tim đá |
| 100 | Hồ Tinh Chín Đuôi | 1400 | 9 quả cầu lửa tỏa ra (40); biến mất rồi hiện sau lưng bạn (50); dưới nửa máu gọi 2 bóng ma (một lần) | Ngọc hồ ly, Kiếm Thạch Sanh (45), tim đá; thành tựu "Đáy mỏ" |

Phần thưởng lần đầu cần đủ ô trống cho mọi món (4 ô ở tầng 25–75, 3 ô ở tầng 100); túi không đủ thì lần sau hạ lại vẫn nhận. Trùm hạ lại lần nữa chỉ rơi quặng và đá quý. Lưu lại tầng trùm đã hạ (`Progress.bosses_beaten`); bản lưu cũ đã có Nanh Chằn Tinh tính là đã hạ trùm tầng 25.

### Máu, trang bị, đồ ăn

- **Máu** (thanh đỏ "H", hiện trong mỏ hoặc khi bị thương): 100, thêm 5 mỗi cấp Khai khoáng, thêm 10 mỗi **tim đá** đã ăn (tối đa 10 quả, từ trùm và rương tầng nghỉ). Hết máu thì ngất (đưa về nhà, mất tiền thuốc) và tối đa 3 chồng đồ trong túi mất một nửa, không bao giờ mất công cụ. Trạm y tế hồi đầy; sáng nào cũng đầy lại.
- **Vũ khí** (vung không tốn thể lực):

| Loại | Trúng | Nghỉ giữa hai nhát | Chí mạng (×2) | Đẩy lùi |
|---|---|---|---|---|
| Kiếm | ô trước mặt và hai ô chéo hai bên | 0,4 giây | 5% | vừa |
| Dao găm | chỉ ô trước mặt | 0,25 giây | 15% | ít |
| Búa | ô trước mặt, hai ô bên nó và hai ô sát người | 0,7 giây | 3% | mạnh |
| Cung vàng | con đầu tiên trong 5 ô thẳng phía trước, trừ 2 | 0,5 giây | 0 | ít |

  Kiếm của Bác Tám (lần đầu vào mỏ) rèn ở Lò Rèn: rỉ 3 → đồng 5 (1600G + 5 quặng đồng) → sắt 8 (4000G + 5 quặng sắt) → vàng 12 (10000G + 5 quặng vàng) → **tinh kim 22** (20000G + 5 tinh kim). Lò Rèn ở Làng Vĩnh Hy cũng **bán kiếm**, mỗi loại một chiếc: kiếm thép 7 (2500G, bán ngay từ đầu), kiếm lam 15 (8000G, từ tầng 40), kiếm hắc thiết 26 (18000G, từ tầng 70). Dao găm: đồng 4 (Lò Rèn 1200G từ khi xuống tầng 30, hoặc rương tầng 10), băng 11 (rương tầng 40), hỏa ngọc 20 (rương tầng 70). Búa: gỗ lim 9 (Lò Rèn 1500G từ tầng 30, hoặc rương tầng 15), đá băng 20 (tầng 45), nham thạch 34 (tầng 65). Rìu / cuốc chim vung trúng quái trừ 1.
- **Trang bị** (menu E → **Trang bị**, hoặc cầm rồi bấm C): một ô giáp, hai ô nhẫn. Giáp trừ bớt mỗi đòn: áo da 2 (Lò Rèn 1000G từ tầng 10), áo vảy đồng 4 (rương tầng 20), giáp vảy băng 7 (trùm 50), giáp nham 10 (rương tầng 80), giáp tinh kim 14 (Lò Rèn rèn: 5000G + 10 tinh kim). Nhẫn: **đom đóm** (sáng quanh người trong mỏ, rương 5), **nam châm** (tự nhặt đồ hái lượm trong 2 ô, rương 30), **hồi sức** (+1 máu mỗi 3 giây không bị đánh, rương 35), **chiến binh** (+10% sát thương, rương 55), **hỏa xà** (hút 10% sát thương gây ra thành máu, trùm 75), **lục bảo** (đi nhanh hơn, chế tạo: 3 lục bảo + 2 quặng vàng).
- **Đồ ăn** (menu → Chế tạo → **Món ăn**): hồi thể lực và máu, nhiều món có **hiệu ứng** tính theo giờ trong game (icon dưới đồng hồ, rê chuột xem còn bao lâu; ăn món cùng loại thì thay; đi ngủ là hết). Canh rau má (2 rau má + 1 cá cơm): +40 máu. Cá lóc nướng trui (cá lóc + tỏi): +80 máu, phòng thủ +2 trong 3 giờ. Lẩu cá linh (2 cá linh + cải bẹ): sức cuốc +1 trong 4 giờ. Gà nướng sả ớt (2 trứng + ớt + tỏi): tấn công +15% trong 3 giờ. Chè đậu xanh (2 đậu xanh + mía): tốc độ +1 trong 4 giờ. Cháo nấm linh chi (nấm linh chi + khoai lang): +150 máu. Gỏi cá thu may mắn (cá thu + dưa leo + hoa mai): may mắn (thêm mạch quặng) trong 5 giờ. **Cơm nắm muối mè** bán ở Tạp hóa Cô Mai (60G): +30 máu.
- **Công cụ tinh kim** (bậc 5, Lò Rèn, cần bậc vàng trước): rìu, cuốc chim, cuốc, bình tưới, kiếm, mỗi món 20000G + 5 tinh kim (Ông Lực giảm 25% tiền khi đã trùng tu Lò Rèn). Mỗi nhát tính 5; cuốc tích đủ lực cuốc 9 ô; bình tưới tích đủ lực tưới vùng 3×3 phía trước.

## Chế tạo, rương và đồ trang trí

- Menu (E) → **Chế tạo**: **Rương gỗ** (50 gỗ, làm được ngay từ đầu game), **Đuốc** (1 gỗ + 2 nhựa cây, sáng về đêm), **Hàng rào gỗ** (2 gỗ), **Lối đá** (1 đá, lát phẳng dưới chân), **Nhẫn ngọc lục bảo** (3 lục bảo + 2 quặng vàng). Cột bên phải là **Món ăn** (xem Mỏ 100 tầng). Dữ liệu ở `scripts/data/craft_db.gd`.
- Cầm đồ chế tạo (hoặc đồ kỷ niệm: nón lá, hộp gỗ, tranh, sổ tay) rồi bấm C vào ô trống trước mặt để đặt xuống, trên trang trại hoặc sàn nhà. Đất có đồ đặt thì không cuốc được. Rìu / cuốc chim nhặt lại (rương phải trống).
- Rương: X để mở, 27 ô. Click một ô để chuyển cả chồng giữa rương và túi. Rương, đồ bên trong và mọi đồ đã đặt được lưu.
- **Tổ ong** (40 gỗ + 8 nhựa cây + 1 than): xem Cây ăn quả và tổ ong.

## Cây ăn quả và tổ ong

Số liệu ở `scripts/data/orchard_db.gd`, logic ở `scenes/world/orchard.gd`.

- Cây non bán ở Tạp Hóa sau khi xong chương 4: vải 3.000G, nhãn 2.500G, xoài 4.000G (quả mùa Hạ), bưởi 3.500G, hồng 3.000G (mùa Thu), quất 2.000G (mùa Đông).
- Cầm cây non, bấm C trên đất trống ngoài trang trại. 8 ô xung quanh không được có cây ăn quả khác, đồ đã đặt, cây rừng hay đá.
- Cây lớn sau 28 ngày. Từ đó, mỗi sáng trong mùa của nó thêm 1 quả, tối đa 3. Sang mùa khác thì quả rụng hết. Hái bằng nút hành động.
- Quả tốt lên theo tuổi cây: năm đầu thường, sau một năm bạc, sau hai năm vàng.
- Rìu hoặc cuốc chim bứng được cây chưa lớn về túi. Cây đã lớn thì không bứng được.
- **Tổ ong:** đặt trên đất trống ngoài trang trại. Cứ 4 ngày có mật (mùa Đông ong ngủ). Mỗi cây ăn quả đã lớn trong vòng 4 ô thêm 1 hũ, tối đa 3 hũ một lần. Rìu hoặc cuốc chim nhặt tổ lại.

## Nhà truyền thống

Số liệu ở `scripts/data/heritage_db.gd`, 40 cổ vật ở `ItemDB` (loại `artifact`, mỗi món có một câu chuyện), ô đất xáo ở `scenes/world/dig_spots.gd`.

- Cổ vật tìm được từ đầu game:
  - **ô đất xáo** (vệt đất lật trên mặt đất): mỗi sáng có 2 ô trên trang trại, 2 ô trong Rừng Thông, 1 ô trên bãi cát; dùng cuốc đào, 45% ra cổ vật, còn lại là đất sét, đá, than hoặc quặng đồng;
  - rương tầng nghỉ ở mỏ (lần mở hằng ngày): 25%;
  - câu cá: 3% mỗi con cá câu được.
- Món chưa từng gặp dễ ra hơn món đã có (nặng gấp 4).
- Gõ cửa đình, chọn **Nhà truyền thống** (có sau khi xong chương 5): mỗi loại cổ vật trong túi được góp một món; món trùng giữ lại trong túi để bán.
- Quà theo mốc: 10 món 2.000G + 2 tổ ong; 20 món nhẫn may mắn (gấp đôi cơ hội gặp cổ vật, trong mỏ dễ gặp mạch quặng quý); 30 món tượng đồng ông Đồ (đặt trang trí); 40 món 10.000G.
- Bộ sưu tập → **Cổ vật**: nơi gặp từng món, câu chuyện của món đã tìm, món nào đình đã có.

## Bộ sưu tập

Menu → **Bộ sưu tập**, các mục bấm chọn ở trên (thêm **Cổ vật**, xem Nhà truyền thống). **Khoáng & chiến lợi phẩm**: quặng, đá quý, đồ rơi từ quái trong mỏ và chiến lợi phẩm của trùm (`ItemDB.MINERALS`), nguồn gốc và số đã tìm (`Progress.found`, lưu cùng game); sau đó là 20 loại quái và trùm (vùng, số đã hạ; chưa gặp thì "???"). **Cá**: mọi loại cá, nơi sống (sông / ao làng / thác Rừng Thông / cồn giữa sông), độ hiếm; cá đã câu hiện số lần câu và cỡ lớn nhất, chưa câu thì hiện bóng đen "???".

## Trồng trọt

Không có ruộng đất sẵn. Mọi ô cỏ trống đều cuốc được, ở bất cứ đâu trên trang trại, miễn không phải đường đất, sông, nhà, cửa hàng, hàng rào, gốc cây, đá hay bụi. Các ô đất cạnh nhau liền thành một vùng đất có mép ngoằn ngoèo (`scenes/world/soil_renderer.gd`).

| Hành động | Điều kiện | Thể lực |
|---|---|---|
| Dọn cỏ dại | Cuốc hoặc rìu vào ô có cỏ dại (liềm: xem bên dưới). Mỗi bụi cho 1 xơ cỏ | 5 |
| Cuốc | Ô cỏ trống đã dọn cỏ | 10 |
| Gieo hạt | Ô đã cuốc còn trống, trừ 1 hạt | 0 |
| Tưới | Ô đã cuốc; đất chuyển màu sẫm. Mỗi lần tưới tốn 1 nước trong bình (đầy 40); ô đã ướt vẫn tưới lại được (vẫn tốn nước và thể lực) | 10 |
| Múc nước | Cầm bình tưới, quay mặt vào sông hoặc suối (không phải cầu): bình đầy lại. Thanh xanh dưới ô bình tưới trên hotbar cho biết còn bao nhiêu nước | 0 |
| Thu hoạch | Cây chín | 0 |

Khi ngủ, cây được tưới hôm đó lớn thêm 1 ngày, sau đó mọi ô trở về chưa tưới. Giai đoạn hình ảnh: hạt → mầm → cây lớn → chín.

- **Dọn đất trước khi cuốc:** bãi cỏ trang trại lúc đầu phủ kín cỏ dại (chỉ chừa mảnh đất dọn sẵn và sân nhà), xen đá, cành khô và gốc cây. Phải cắt cỏ dại (liềm hoặc cuốc), chặt cành/gốc (rìu), đập đá (cuốc chim) thì mới cuốc đất được.
- **Đất bỏ không:** ô đất cuốc rồi mà không gieo hạt thì mỗi đêm xanh thêm một chút, tưới cũng không giữ được. Sau 2 đêm nó mọc lại cỏ dại. Chỉ gieo hạt mới giữ đất.
- **Cỏ dại lan:** mỗi đêm cỏ dại mọc thêm trên ô cỏ trống, tỉ lệ 0,4% mỗi ô.

| Cây | Hạt (Gold) | Ngày lớn | Mọc lại | Sản lượng | Giá bán |
|---|---|---|---|---|---|
| Củ cải (Xuân) | 15 | 3 | không | 1 | 25 |
| Khoai tây (Xuân) | 20 | 4 | không | 2 | 45 |
| Dâu tây (Xuân) | 40 | 4 | sau 2 ngày | 1 | 30 |
| Cà chua (Hạ) | 25 | 5 | sau 3 ngày | 2 | 25 |
| Bắp (Hạ, Thu) | 50 | 7 | sau 4 ngày | 1 | 30 |
| Dưa hấu (Hạ) | 50 | 8 | không | 1 | 160 |
| Bí đỏ (Thu) | 65 | 9 | không | 1 | 210 |
| Cà tím (Thu) | 25 | 5 | sau 3 ngày | 1 | 40 |
| Đậu cô ve (Xuân) | 40 | 9 | sau 3 ngày | 1 | 25 |
| Cải bẹ (Xuân) | 20 | 4 | không | 1 | 40 |
| Tỏi (Xuân) | 25 | 4 | không | 1 | 40 |
| Súp lơ (Xuân) | 50 | 12 | không | 1 | 115 |
| Ớt (Hạ) | 25 | 5 | sau 3 ngày | 1 | 25 |
| Dưa leo (Hạ) | 30 | 6 | sau 3 ngày | 1 | 30 |
| Khổ qua (Hạ) | 40 | 7 | sau 3 ngày | 1 | 35 |
| Đậu phộng (Hạ) | 30 | 6 | không | 3 | 20 |
| Khoai lang (Thu) | 40 | 6 | không | 2 | 50 |
| Bầu (Thu) | 45 | 8 | sau 4 ngày | 1 | 45 |
| Mía (Thu) | 50 | 10 | không | 1 | 130 |
| Cải thảo (Thu) | 30 | 4 | không | 1 | 70 |

**Chất lượng nông sản:** mỗi lần thu hoạch, một nông sản được tung chất lượng theo cấp Trồng trọt: vàng 2% + 3% mỗi cấp, bạc gấp đôi tỉ lệ vàng (tối đa 75%). Sản lượng phụ (cây cho nhiều trái, Bàn tay xanh) là hàng thường. Xem mục Chất lượng ở phần Ngày và kinh tế.

## Mùa vụ

- Một năm có 4 mùa Xuân, Hạ, Thu, Đông, mỗi mùa 28 ngày. Đồng hồ hiện "Xuân 5 · Sáng"; thông báo sáng sớm ghi "Xuân 5, năm 1".
- Mỗi loại cây chỉ gieo ngoài trời được trong mùa của nó (xem bảng). Nhà kính trồng được mọi cây, mọi mùa.
- Đêm cuối mùa, cây trái mùa ngoài trời héo chết (đất cuốc vẫn còn); cây trong nhà kính không sao.
- **Nhổ cây:** cầm cuốc bấm vào ô đang có cây (ngoài ruộng hay trong nhà kính) để nhổ bỏ. Game hỏi xác nhận trước, vì cây mất luôn và không được gì; luống đất vẫn giữ để gieo hạt khác ngay. Cây đã chín thì phải hái trước rồi mới nhổ. Khách sang thăm chỉ nhổ được khi chủ nhà cho toàn quyền (`WorldCommand` op `uproot`).
- Cửa hàng chỉ bán hạt của mùa hiện tại; mùa Đông không có hạt nào.
- Ánh sáng ngoài trời đổi màu theo mùa: Hạ hơi vàng, Thu ấm cam, Đông lạnh xanh.
- **Mùa Đông:** tuyết phủ cỏ, cỏ dại và tán cây (shader `snow.gdshaderinc`: điểm ảnh xanh lá thành tuyết; đất, gỗ, đá giữ màu). Các con suối đóng băng: không câu cá, không múc nước ở suối; sông lớn vẫn chảy.

## Thời tiết

- Mỗi ngày có thời tiết cố định theo số ngày (`GameTime.weather_for`, không cần lưu): Nắng, Mưa (Xuân 20%, Hạ 12%, Thu 25%) hoặc Tuyết (Đông 35%). Ngày đầu tiên và ngày lễ hội luôn nắng.
- **Trời mưa tự tưới mọi luống ngoài trời** ngay đầu ngày; sáng sớm có thông báo. Đồng hồ ghi thời tiết ("Xuân 5 · Sáng · Mưa").
- Mưa/tuyết rơi (hạt) chỉ hiện ngoài trời; trời mưa ánh sáng tối và xám hơn.
- **Gió cát** (`ProjectDB.sand_wind`, `Progress.sand_wind_today`): Xuân và Hạ ngày 4, 11, 18, 25, tới khi có hàng phi lao. Sáng có tin báo, hạt cát bay ngang màn hình; đêm đó cây ngoài ruộng không lớn (không chết). Nhà kính không bị.

## Đồ hái lượm

Mỗi sáng có thêm vài món đồ hái lượm của mùa ở ba vùng: 2 món trên bãi cỏ trống của trang trại (tối đa 6), 4 món trong Rừng Thông (tối đa 14), 5 món trên bãi cát (bến ghe, cồn, bãi cát trang trại, Hòn Nghê; tối đa 14). Mỗi vùng có món riêng, món hiếm ra ít hơn (`ItemDB.FORAGE`). Đứng trước và bấm hành động để nhặt (+7 XP Lâm nghiệp). Sang mùa mới thì đồ của mùa cũ biến mất. Đồ có ghi thể lực thì ăn được.

| Mùa | Trang trại | Rừng Thông (thêm) |
|---|---|---|
| Xuân | Hành dại 60G (+40), Cúc dại 30G, Rau má 40G (+30) | Măng tre 70G (+35) |
| Hạ | Mâm xôi 20G (+25), Cúc dại 30G | Sim rừng 45G (+25), Nấm mèo 55G (+30) |
| Thu | Nấm rừng 40G (+45), Hạt dẻ 50G (+30) | Quả trám 60G (+20), **Nấm linh chi** 250G (+80, hiếm) |
| Đông | Củ từ 60G (+50), Quả thông 8G, Hoa mai 80G | Mộc nhĩ 65G (+30) |

Bãi cát quanh năm: vỏ sò 25G, con hến 35G, rong biển 20G (+15); Hạ và Thu thêm sao biển 90G (hiếm).

**Chất lượng đồ hái lượm** theo cấp Lâm nghiệp: vàng 3% mỗi cấp, bạc 5% mỗi cấp. Nghề Nhà thực vật: mọi đồ hái lượm đều vàng. Vỏ sò, con hến và quả thông là vật liệu, không có chất lượng. Bộ sưu tập có trang **Hái lượm** ghi nơi, mùa và số đã nhặt.

## Kỹ năng và nghề

Số liệu ở `scripts/data/skill_db.gd`, trạng thái ở autoload `Progress`. Xem trong sổ tay (K).

| Kỹ năng | Nhận XP khi | Công cụ được giảm thể lực |
|---|---|---|
| Trồng trọt | Thu hoạch: 3 + giá bán/8 mỗi lần | Cuốc, bình tưới, liềm |
| Câu cá | Bắt được cá: 10 + 40 × độ khó | Cần câu |
| Lâm nghiệp | Chặt cây 12 (cây non 6, gốc 4, cành khô 1, gốc lớn 25), nhặt đồ hái lượm 7 | Rìu |
| Khai khoáng | Đá 3, tảng đá 15, mạch đồng/vỉa than 7 | Cuốc chim |

- Cấp 0–10; tổng XP cần: 100, 380, 770, 1300, 2150, 3300, 4800, 6900, 10000, 15000.
- Mỗi cấp làm công cụ của kỹ năng đó tốn ít hơn 3% thể lực.
- Cấp 5 và cấp 10: đêm đó sau khi ngủ dậy hiện bảng chọn 1 trong 2 nghề.
- **Đổi nghề** (như Tượng Bất Định của Stardew Valley): ở đình làng, chọn "Xin Thành hoàng đổi nghề" (hiện khi Nhà truyền thống đã mở, sau chương 5). Chỉ được khi tủ trưng bày đã có **20 cổ vật**. Dâng **10.000G** để bỏ cả hai nghề (cấp 5 và 10) của một kỹ năng; tác dụng mất ngay, đêm đó ngủ dậy chọn lại từ nghề cấp 5. Mỗi ngày chỉ đổi được một kỹ năng (`SkillDB.RESPEC_*`, `Progress.respec`).

| Kỹ năng | Cấp 5 | Cấp 10 |
|---|---|---|
| Trồng trọt | Nhà vườn: nông sản +10% giá / Chủ trại gà: trứng +20% giá | Thương lái: nông sản thêm +15% / Bàn tay xanh: 20% thu hoạch gấp đôi |
| Câu cá | Ngư dân: cá +25% giá / Kiên nhẫn: quăng câu tốn nửa thể lực | Săn cá hiếm: dễ gặp cá hiếm / Lái cá: cá thêm +25% |
| Lâm nghiệp | Tiều phu: +25% gỗ / Người hái lượm: 20% nhặt gấp đôi | Thợ rừng: rìu tốn nửa thể lực / Nhà thực vật: đồ hái lượm luôn chất lượng vàng |
| Khai khoáng | Thợ mỏ: +1 quặng (đồng, sắt, vàng) / Thợ đá: +50% đá | Thợ luyện: quặng, than +50% giá / Sức trâu: cuốc chim tốn nửa thể lực |

## Thành tựu

46 thành tựu, mở khóa có thông báo, xem trong sổ tay (K) kèm tiến độ (danh sách cuộn được): thu hoạch đầu tiên / 100 nông sản, trồng đủ 8 loại cây, cá đầu tiên / 50 cá, câu được cá tầm vàng, chặt 25 cây, đập 50 đá, nhặt 30 đồ hái lượm, kiếm 1.000 / 10.000 / 100.000G từ thùng bán, nuôi đủ 4 gà, một kỹ năng cấp 10, sống trọn một năm, trò chuyện với cả 8 dân làng, 5 tim với một người, dự một lễ hội, xuống tầng 10 / 20 / 50 / 100 của mỏ, hạ Chằn Tinh, hạ Hồ Tinh ở đáy mỏ, hạ 25 con vật trong mỏ, trùng tu đình làng; và các thành tựu năm 2 (xem Cốt truyện tám mùa và Bình bầu).

Mỗi kỹ năng còn có thành tựu ở cấp 3, 5 và 10:

| Kỹ năng | Cấp 3 | Cấp 5 | Cấp 10 |
|---|---|---|---|
| Trồng trọt | Nhà nông tập sự | Nhà nông chăm chỉ | Lão nông tri điền |
| Câu cá | Tay câu mới | Tay câu lành nghề | Ngư ông |
| Lâm nghiệp | Người đi rừng | Thợ rừng | Chúa sơn lâm |
| Khai khoáng | Thợ đá | Thợ mỏ lão luyện | Vua hầm mỏ |

## Nhà kính

Đi vào bằng cửa giữa (chuột phải/E). Bên trong có 2 luống đất (4×5 ô mỗi luống) đã cuốc sẵn.

- Luống không bao giờ hoang thành cỏ và không mọc cỏ dại.
- Mỗi sáng hệ thống phun sương tự tưới mọi ô, nên cây trong nhà kính lớn mỗi đêm mà không cần tưới.
- Gieo và thu hoạch như ngoài đồng.

## Khai thác tài nguyên

Số liệu ở `WorldDB.RESOURCES`. Mỗi nhát tốn thể lực; dùng sai công cụ thì báo cần công cụ nào. Vung vào chỗ trống không tốn thể lực. Vật cần công cụ nâng cấp: công cụ thường bật ra, không tốn thể lực, báo cần nâng cấp ở Lò Rèn.

| Vật thể | Công cụ | Số nhát | Thể lực/nhát | Rơi ra |
|---|---|---|---|---|
| Cây lớn | Rìu | 10 | 10 | 6–10 gỗ, 75% 1–2 nhựa cây, 30% 1 quả thông |
| Cây non | Rìu | 5 | 10 | 3–5 gỗ, 50% 1 nhựa cây, 15% 1 quả thông |
| Gốc cây / đống gỗ | Rìu | 3 | 10 | 2–4 gỗ |
| Cành khô (gỗ vụn) | Rìu | 1 | 10 | 1–2 gỗ |
| Gốc cây lớn (2×2 ô) | **Rìu đồng** | 10 (5 nhát rìu đồng) | 10 | 10–15 gỗ, 80% 1–3 nhựa cây |
| Đá nhỏ | Cuốc chim | 2 | 10 | 1–3 đá |
| Tảng đá lớn (2×2 ô) | Cuốc chim | 8 | 10 | 10–15 đá |
| Đá hang / mạch đồng / vỉa than | Cuốc chim | 2 / 3 / 3 (×máu đá của vùng) | 10 | 1–2 đá / quặng đồng + 1 đá / than + 1 đá |
| Đá thạch anh / mạch thạch anh tím (mỏ tầng 4+ / 8+) | Cuốc chim | 4 / 5 | 10 | 1 thạch anh (50G) + 1 đá / 1 thạch anh tím (120G) + 1–2 đá |
| Mạch sắt / vàng / tinh kim (Hang Băng / Lửa / Cổ) | Cuốc chim đồng / sắt / vàng trở lên | 4 / 6 / 8 | 10 | quặng sắt (12G) / vàng (30G) / tinh kim (60G) + 1 đá; số quặng theo vùng |
| Mạch lớn 2×1 sắt / vàng / tinh kim | như trên | 10 / 14 / 18 | 10 | 4–8 quặng + 2–4 đá |

- Cây hoặc đá bị phá xong thì ô đất bên dưới thành cỏ trống, cuốc được.
- Tảng đá ở cửa hang chặn lối vào hang; tảng đá trên đường Đông chắn một phần đường đi.
- **Liềm:** quét ô trước mặt và hai ô hai bên, cắt cỏ dại, không tốn thể lực. Mỗi bụi cỏ dại cho 1 xơ cỏ.
- Cỏ dại mọc ban đầu dày hơn dọc theo lối đi (12% ô cỏ cạnh đường).

## Chuồng gà

- Có 2 con gà. Cửa chuồng cho gà (ô cửa nhỏ bên trái) bấm để mở/đóng; mặc định mở.
- Cửa mở và trong khoảng 7:00–18:00: gà ra bãi cỏ rào đi dạo và ăn cỏ. Ngoài giờ đó hoặc khi đóng cửa: gà ở trong chuồng.
- Trong chuồng có máng ăn ở tường trái: tương tác để đổ toàn bộ xơ cỏ trong túi vào máng (tối đa 20).
- Mỗi đêm, con gà nào đã ra ăn cỏ trong ngày, hoặc được ăn 1 xơ từ máng, sẽ đẻ 1 trứng trước một ổ (4 ổ). Gà không được ăn thì không đẻ.
- Nhặt trứng bằng nút hành động khi đứng trước trứng.
- **Nâng cấp chuồng gà** ở Xưởng Mộc (sau chương 1): 8.000G + 150 gỗ, xong sau 3 ngày. Chuồng có 8 ổ và nuôi thêm được **vịt** (800G ở Trại Gà). Gà và vịt dùng chung ổ. Vịt ăn như gà và đẻ trứng vịt (bán 95G); từ năm 2, thỉnh thoảng để lại **lông vịt** (250G) thay cho trứng.

## Chuồng lớn

Số liệu ở `WorldDB` (`BARN_MAX`, `GROWN_DAYS`, `LOVE_*`), logic ở `scenes/world/barn_herd.gd`, phòng trong `barn_interior.gd`.

- Bãi đất cạnh cây đa (phía Đông, dưới đường lớn) có biển "để xây chuồng lớn": không mọc cây, không cuốc được, không đặt đồ được.
- Đặt xây ở **Xưởng Mộc** sau khi xong chương 2: 12.000G + 300 gỗ + 100 đá, xong sau 3 ngày. Sáng hôm chuồng dựng xong, những gì còn nằm trên bãi (cây, đá, ruộng từ bản lưu cũ) được dọn; đồ đã đặt ở đó gửi về qua thư.
- **Bò** 1.500G và **dê** 2.000G bán ở Trại Gà, cần có chuồng lớn, tối đa 8 con. Con mới mua còn nhỏ, sau 10 ngày mới lớn.
- Máng cỏ ở tường trái nhận tối đa 40 xơ cỏ. Mỗi đêm mỗi con ăn 1 xơ. Con đã lớn và được ăn thì sáng hôm sau để sữa trước một ô chuồng: bò mỗi ngày (**sữa bò** 125G), dê cách ngày (**sữa dê** 225G). Nhặt bằng nút hành động.
- **Thương:** vuốt ve (nút hành động vào con vật) mỗi ngày một lần +15, được ăn +10, đói −20, tối đa 1.000. Sữa đạt bạc khi thương từ 400, vàng từ 800, nên cần chăm khoảng một mùa mới có sữa vàng.

## Thác Mây và cửa Mỏ Vĩnh Hy

- Từ làng theo lối ở đầu Đông con đường phía Bắc, leo bậc đá lên đồi là tới **Thác Mây** (`assets/maps/thac_*.png`, `LayoutZone` có marker `cave`): con sông đổ thác từ vách cao xuống hồ sâu (câu được cá), suối chảy về phía Tây dưới cầu ván, bãi sỏi ven hồ. Cửa **Mỏ Vĩnh Hy** nằm trong vách đá phía Đông; mở cửa (chuột phải/E) để vào.
- Trong hang tối, ánh sáng mờ tím, ba đèn treo luôn sáng.
- Mỗi sáng hang có lại đủ 12 cục đá ở các ô trống (đá hang, mạch đồng, vỉa than). Đây là tầng 1 của mỏ (xem **Mỏ 100 tầng**).
- Đi xuống lối sáng ở cuối hang để ra ngoài, xuất hiện ngay trước cửa mỏ ở Thác Mây (`Farm.mine_from`).

## Rừng Thông (bản đồ khác)

- Đi theo đường chính về phía Tây tới mép bản đồ (sau khi đập tảng đá chắn lối): hiện hộp "Đi tới Rừng Thông?". Đồng ý thì màn hình mờ đi và chuyển sang rừng.
- Rừng 40×26 ô, có lối mòn từ phía Đông qua cầu ván bắc trên con suối chảy từ hồ xuống phía Nam, viền cây dày không chặt được, một gờ đá phủ cây ở góc Đông Bắc và mỏm đá rêu ở góc Tây Nam. Bên trong nhiều cây và đá, gốc cây để khai thác.
- Mỗi đêm, mỗi cây rừng đã bị chặt có 50% khả năng mọc lại chỗ cũ.
- **Thác nước** phía Bắc rừng (điểm nhấn): suối trên đồi cây đổ qua vách đá xuống hồ. Rẽ khỏi lối mòn theo nhánh đường lên hồ. Hồ câu được cá rô, **cá bống suối** (25G) và **cá anh vũ** (huyền thoại, 130G), hai loại sau chỉ có ở đây. Biển chỉ đường ở đầu lối mòn.
- Đi về mép Tây theo lối mòn để quay lại nông trại (cũng có xác nhận), xuất hiện ở cuối đường phía Tây.

## Làng Vĩnh Hy (thị trấn)

- Đi theo đường chính qua cầu sông Đông tới mép Đông: hiện hộp "Đi tới Làng Vĩnh Hy?". Quay về: đi lên lối ở mép Bắc của làng (cũng có xác nhận), xuất hiện ở cuối đường phía Đông trang trại.
- Làng 48×38 ô, dựng từ ảnh bố cục như trang trại, ba bậc thấp dần từ đồi cây phía Bắc. Đường từ trang trại vào làng ở mép Tây, **Tạp hóa Cô Mai** là căn đầu tiên bên đường (vừa vào làng là thấy); tiếp theo là trại gà với bãi rào thả gà, dê, bò, rồi hai thác đổ từ đồi xuống hồ nhỏ, suối chảy dưới cầu vòm, ruộng rau có rào, lò rèn và giếng làng. Suối đổ vào hồ phía Bắc quảng trường lát đá (đài phun nước, ghế gỗ, cầu ván ở hai góc trên); hồ nối sang ao Tây có cầu câu của Ông Năm và ao Đông; xưởng mộc nằm giữa ao Tây và quảng trường, quán ăn dưới ao Đông. Đường đất uốn quanh làng, bậc thang hai đầu xuống thềm dưới: trạm y tế (sạp thuốc nam bên dưới), lớp học, đình trong hào nước riêng, hai nhà dân; lối trước đình xuống vách đá cuối cùng ra Bến Ghe. Vịt trên ao. Tối đến cửa sổ các tiệm và đèn đường sáng.
- 5 cửa tiệm, mỗi tiệm có bảng hiệu lớn ghi tên (Tạp hóa, Lò rèn, Đồ mộc, Trại gà, Quán ăn) kèm hình món hàng; cửa mở bằng chuột phải/E trong giờ mở cửa và dẫn vào bên trong tiệm (mua ở hộp tiền trên quầy); ngoài giờ thì báo đã đóng cửa kèm giờ mở. Danh sách hàng ở `scripts/data/shop_db.gd`.

| Tiệm | Giờ mở | Bán |
|---|---|---|
| Tạp hóa Cô Mai | 9:00–17:00 | Hạt giống của mùa (7 loại mỗi mùa Xuân, Hạ, Thu), bánh mì, trà gừng; cây ăn quả non sau chương 4 |
| Lò rèn Ông Lực | 9:00–16:00 | Nâng cấp lần lượt từng bậc, quầy chỉ bày bậc kế tiếp của mỗi món: đồng (1000G + 5 quặng đồng) → sắt (3000G + 5 quặng sắt) → vàng (8000G + 5 quặng vàng). Rìu, cuốc chim: mỗi nhát tính 2 / 3 / 4. Cuốc và bình tưới (bình chứa gấp 2 / 3 / 4 lần nước): **giữ phím dùng công cụ để gom lực**, mỗi 0,35 giây lên một nấc tới đúng bậc của công cụ (1 / 3 / 5 / 7 ô thẳng hàng phía trước, ô ngắm kéo dài theo), thả ra thì cuốc / tưới cả hàng. Bấm nhanh = 1 ô. Công cụ đã nâng cấp mang tên theo bậc (Cuốc đồng, Rìu sắt…), ô trong túi có viên đá nhỏ màu của bậc ở góc phải trên, và dòng mô tả nói tác dụng (cuốc tới mấy ô khi giữ, bình chứa bao nhiêu nước). Thể lực: thêm nửa mức cơ bản mỗi nấc (cuốc 10 / 15 / 20 / 25). Đứng yên khi đang gom. Rèn kiếm: đồng 1600G + 5 quặng đồng, sắt 4000G + 5 quặng sắt, vàng 10000G + 5 quặng vàng (cần mang kiếm theo). Bán kiếm thép 2500G, kiếm lam 8000G (từ tầng 40), kiếm hắc thiết 18000G (từ tầng 70), mỗi loại một chiếc. Than 60G, quặng đồng 40G |
| Xưởng mộc nhà Đạt | 9:00–17:00 | Gỗ 10G, đá 10G, nhựa cây 15G; nâng cấp chuồng gà (sau chương 1), xây chuồng lớn 12.000G + 300 gỗ + 100 đá (sau chương 2). Công trình chưa tới chương vẫn hiện trên quầy, nút mua khóa và ghi chương cần xong |
| Trại gà Bà Thào | 9:00–16:00 | Gà mái 400G, vịt 800G (mỗi ổ một con, 4 ổ hoặc 8 ổ sau nâng cấp), bò 1.500G, dê 2.000G (cần chuồng lớn), xơ cỏ 5G |
| Quán Tùng | 10:00–23:00 | Trà gừng 30G (+75 thể lực), bánh mì 60G (+150), cơm cá kho 150G (+350) |

- **Ăn:** chọn đồ ăn trên hotbar rồi bấm nút hành động; hồi thể lực, không vượt quá tối đa. Đang đầy thể lực thì không ăn.
- **Nâng cấp công cụ:** mỗi nhát tính 2 (cây lớn còn 5 nhát, tảng đá 4 nhát).
- **Gà mua thêm** về ngay chuồng gà ở trang trại.
- Trang trại không có quầy hạt giống: mua hạt ở Tạp Hóa trong làng.

### Dân làng

8 người (dữ liệu `scripts/data/town_db.gd`). Mỗi người có **lịch trình theo giờ**: bước ra từ cửa nhà, đi theo đường phố/quảng trường (tìm đường A*, không xuyên đài phun nước, ghế) tới chỗ của từng khung giờ rồi tản bộ quanh đó; trong giờ mở cửa thì **đứng sau quầy trong tiệm**; tới giờ về thì đi bộ về cửa và vào nhà (không thấy nữa). Khi người chơi không ở làng, họ có mặt luôn ở đúng chỗ theo giờ.

| Người | Nhà / tiệm | Lịch trong ngày | Sinh nhật | Thích nhất | Ghét |
|---|---|---|---|---|---|
| Bà Thào (trưởng thôn) | Trại Gà | 8 quảng trường · 9 đứng quầy · 16 ghế quảng trường · 19 về | Xuân 20 | bí ngô, cá tầm vàng | xơ cỏ, đá |
| Cô Mai (tạp hóa) | Tạp Hóa | 8 trước tiệm · 9 đứng quầy · 17 quảng trường · 19 về | Hạ 6 | dâu tây, hành rừng | than, nhựa cây |
| Ông Lực (thợ rèn, đóng ghe) | Lò Rèn | 8 trước lò · 9 đứng quầy · 16 quảng trường · 18 về | Thu 9 | quặng đồng, than | cúc dại, dâu tây |
| Tùng (quán hải sản, homestay) | Quán Tùng | 9 quảng trường · 10 đứng quầy · 23 về | Đông 14 | cá lóc, cà chua | quả thông, quặng đồng |
| Đạt (sinh viên mỏ, thợ mộc) | Xưởng Mộc | 8 trước xưởng · 9 đứng quầy · 17 quảng trường · 19 về | Xuân 8 | nhựa cây, hạt dẻ | cá trê, trứng |
| Bé Na | Quán Tùng | 9 quảng trường · 12 phố Đông · 15 quảng trường · 18 ngồi ở quán · 21 về | Hạ 22 | mâm xôi, dâu tây, dưa lưới | đá, than, xơ cỏ |
| Ông Năm (ngư dân già) | Xưởng Mộc | 6 câu cá trên bến ao · 11 ghế quảng trường · 13 bến ao · 18 về | Thu 24 | cá tầm vàng, cá lóc | cúc dại, xơ cỏ |
| Cô Hạnh (cô giáo điểm trường) | Tạp Hóa | 7 trước tiệm · 8 quảng trường · 12 ghé tạp hóa · 14 phố Nam · 17 quảng trường · 20 về | Đông 5 | cúc dại, bánh trung thu | than, cá trê |

**Ao làng:** bên trái quảng trường, dưới phố Bắc, có bến gỗ chạy xuống ao. Câu cá, múc nước tưới và thả đèn hoa đăng ở ao như ở sông; mùa Đông ao đóng băng. Cá ở ao khác sông: ao có cá rô, **cá diếc** (20G), **cá trắm** (45G, hiếm), cá trê, cá lóc; không có cá chép và cá tầm vàng (chỉ ở sông).

**Sự kiện theo tim:** đạt 3, 6, 8, 9 và 10 tim với một người, lần sau bước vào làng sẽ xem một đoạn chuyện ngắn với họ (mỗi đoạn một lần, lưu trong `Progress.heart_events`). Nội dung ở `TownDB.HEART_EVENTS`; lời dẫn truyện hiện chữ nghiêng, không có tên. Cảnh 6 tim tặng quà thật vào túi (`TownDB.HEART_GIFTS`): Bà Thào nón lá, Cô Mai 5 kẹo lạc (+60 thể lực), Ông Lực 5 quặng đồng, Tùng 3 canh chua (+250), Đạt hộp gỗ khắc cá, Bé Na bức tranh, Ông Năm **lưỡi câu đồng** (để trong túi: dễ câu cá hiếm hơn), Cô Hạnh sổ tay hoa cúc.

**Tim cuối là mục tiêu năm 2:** cảnh 8 tim chỉ đến từ năm 2. Trước khi xem cảnh 8 tim với ai, tình bạn với người đó dừng ở 8 tim; xem xong thì lên tiếp tới 10 tim, có cảnh 10 tim. Cảnh 8 và 10 tim ở `TownDB.HEART_EVENTS_LATE` (`TownDB.heart_event` đọc cả hai bảng). Bản lưu cũ đã quá 8 tim giữ nguyên điểm.

**Bên trong tiệm:** cửa tiệm (E) dẫn vào phòng của tiệm khi đang mở cửa (đóng cửa thì báo giờ mở). Mỗi tiệm một phòng riêng: tạp hóa kệ lọ và gói hạt, thùng gạo, bao tải; lò rèn tường đá, lò than đỏ, giá dụng cụ, đe; xưởng mộc tường gỗ súc, bàn thợ, mùn cưa, chồng ván; trại gà rơm trên sàn, rổ trứng, kiện rơm; quán ăn sàn gạch ô cờ, đèn lồng, bảng thực đơn, nồi canh, bàn ghế. Quầy ngang giữa phòng, đồ ở góc trước bên phải chắn lối. Đứng trước nửa trái quầy, bấm E: nói chuyện / tặng quà cho chủ tiệm (nếu đang đứng quầy); trước hộp tiền bên phải: mở bảng mua bán. Ra cửa dưới cùng để về đường làng, ngay trước cửa tiệm.

- Đứng trước mặt, bấm E: **trò chuyện** (+20 điểm, mỗi ngày một lần). Lời thoại đổi theo số tim (0, 3, 6).
- Cầm vật phẩm (không phải công cụ) rồi bấm E: **tặng quà**, mỗi người một món/ngày và tối đa **2 món/tuần** (tuần là ngày 1–7, 8–14, 15–21, 22–28 của mùa); quà sinh nhật được tặng thêm, không tính vào 2 món. Rất thích +80, thích +45, bình thường +20, ghét −40. Quà đúng sinh nhật ×8.
- 250 điểm = 1 tim, tối đa 10 tim. Xem tim và sinh nhật trong sổ tay (K).

### Lễ hội (theo Tết Việt)

Ngày lễ: quảng trường treo cờ cả ngày; trong giờ hội cả làng tụ quanh đài phun nước. Nói chuyện với Bà Thào để nhận quà hội (mỗi năm một lần) và tham gia trò chơi (nếu có). Giải thưởng trò chơi mỗi năm một lần. Ngày lễ luôn nắng. Trò có giờ (nhặt cá, tìm bánh trôi, đón gió, bắt sâu) dừng đồng hồ; HUD hiện điểm và thời gian; rời làng là kết thúc.

| Ngày | Lễ hội | Giờ | Quà của Bà Thào | Trò chơi | Giải |
|---|---|---|---|---|---|
| Xuân 1 | Tết Nguyên Đán | 9–15 | 2 bánh chưng | **Lì xì**: lần đầu chào mỗi người được 50G + 25G/tim. **Bầu cua tôm cá** ở quầy trong quảng trường: đặt 100G vào 1 trong 6 ô, 3 xúc xắc, mỗi con trúng được thêm 100G | — |
| Xuân 6 | Lễ Ra Khơi | 6–12 | 2 cá khô | **Nhặt cá**: cá nhảy khỏi lưới trên quảng trường (tối đa 5 con, mỗi con 2,5 giây), 40 giây. Từ hôm nay tiệm cá bán **mồi tôm Ra Khơi** (60G): có trong túi thì cá hiếm dễ cắn hơn | ≥12: 10 mồi tôm |
| Xuân 13 | Tết Thanh Minh | 9–15 | 3 bánh trôi | **Tìm bánh trôi**: 16 cái giấu quanh làng, 50 giây, chạm vào là nhặt | ≥10: 10 hạt dâu tây |
| Xuân 15 | Rằm Tháng Giêng | 17–23 | 5 đèn hoa đăng | **Thả hoa đăng** như Vu Lan (bờ biển, suối hoặc ao làng). Nhận đèn xong, **Ông Từ Kha kể một đoạn truyền thuyết Cá Ông**: năm 1 Ông cứu ngư dân trong bão, năm 2 làng chôn cất Ông, năm 3 đoạn cuối (`TownDB.LEGEND`) | đèn thứ 5: 3 bánh trôi |
| Xuân 24 | Hội Diều Bãi Nam | 9–16 | 2 bánh trôi | **Đón gió**: những cơn gió xoáy hiện trên quảng trường, chạy vào để diều bay cao hơn, 45 giây | ≥10: 1 diều giấy (đặt trang trí được) |
| Hạ 5 | Tết Đoan Ngọ (giết sâu bọ) | 7–13 | 2 rượu nếp | **Bắt sâu**: sâu bò ra trên quảng trường (tối đa 5 con, mỗi con 3,5 giây), 40 giây | ≥12: 5 hạt dưa lưới |
| Hạ 26 | Lễ Vu Lan | 17–23 | 5 đèn hoa đăng | **Thả đèn hoa đăng**: đứng bờ sông, suối (trang trại) hoặc ao làng, quay mặt ra nước, dùng đèn trên tay (từ 17:00); đèn trôi theo dòng và sáng lung linh. Mỗi đèn +10 tình bạn với cả làng | đèn thứ 5: 3 bánh trôi |
| Thu 15 | Tết Trung Thu | 18–23 | 2 bánh trung thu | **Đố đèn**: 5 lồng đèn sáng quanh quảng trường, mỗi đèn một câu đố dân gian, chọn 1 trong 3 đáp án | đúng cả 5: 500G |
| Đông 23 | Tiễn Ông Táo | 9–15 | 5 trà gừng | **Thả cá chép** ở đài phun nước (cầm cá chép, bấm E): mỗi con +10 tình bạn với cả làng | con thứ 3: 3 cơm cá kho |

Món ăn lễ hội (không bán ở tiệm): bánh chưng +300 thể lực, bánh trôi +100, rượu nếp +125, bánh trung thu +250. Đèn hoa đăng chỉ thả được vào tối Rằm Tháng Giêng và Vu Lan.

### Đường thứ ba

Phía Nam quảng trường có thêm một con đường với các công trình của làng (`TownArea.BUILDINGS`, `scenes/world/town_services.gd`):

- **Trạm y tế** (9:00–17:00): khám 150G, hồi đầy thể lực.
- **Lớp học**: Cô Hạnh dạy và Bé Na đi học buổi sáng (8:00–12:00, chiều Cô Hạnh quay lại lớp tới 15:00).
- **Đình làng**: điểm nhấn của làng. Gõ cửa để chọn **Xem bảng tin** (thời tiết ngày mai, lễ hội sắp tới, sinh nhật dân làng trong tuần) hoặc **Sổ công đức** (xem Trùng tu đình làng).
- **Nhà Ông Năm, nhà Cô Hạnh**: tối về nhà riêng. Gõ cửa khi họ ở nhà thì họ trả lời.

## Trùng tu đình làng

Mục tiêu dài hạn: đình làng xuống cấp, cả làng góp công đức để trùng tu. Ngày 4, Bà Thào gửi thư giới thiệu. Gõ cửa đình, chọn **Sổ công đức** (`scenes/ui/bundle_panel.gd`, số liệu `scripts/data/bundle_db.gd`).

- Sổ có **5 gian**, mỗi gian vài **gói**. Bên trái chọn gian, bên phải là các gói và món cần nộp (món đã nộp sáng, chưa nộp mờ), dưới là túi đồ. Click một món trong túi để nộp vào gói đầu tiên của gian đang mở còn cần món đó. Đồ chất lượng nào cũng được, lấy chất lượng thấp trước. Đồ đã nộp không lấy lại được.
- Nhiều gói cho chọn: cần đủ một số món trong danh sách (ví dụ 4 trong 6 loại cá sông).
- Đủ gói thì nhận quà ngay. Túi đầy thì quà gửi qua thư sáng hôm sau.
- Xong cả gian thì một tiện ích chạy **từ sáng hôm sau**, sáng đó có thông báo:

| Gian | Gói | Tiện ích |
|---|---|---|
| Ruộng Vườn | Xuân, Hạ, Thu (4 nông sản mỗi mùa), Sản vật (5 trứng, 5 bột bắp) | **Mương nước từ giếng:** mỗi sáng tự tưới mọi ô đất trong vòng 7 ô quanh giếng trang trại |
| Sông Nước | Cá sông (4/6), Cá ao và thác (3/4), Biển và bãi (4/6), Cá mưa cá đêm (3/5), Cá quý (1/3) | **Ông Năm dạy mẹo câu:** thanh bắt cá dài thêm 25% |
| Rừng Núi | Lộc Xuân – Hạ, Lộc Thu – Đông (4 đồ hái lượm mỗi gói), Gỗ đá (99 gỗ, 99 đá, 10 nhựa) | **Người rừng chỉ chỗ:** mỗi sáng mọi đồ hái lượm trên trang trại nhấp nháy tới hết ngày |
| Lò Rèn | Quặng, Đá quý (3/4), Chiến lợi phẩm trong mỏ | **Ông Lực giảm giá:** nâng cấp công cụ và rèn kiếm rẻ hơn 25% (quặng giữ nguyên) |
| Quỹ Làng | Góp 2.500G, 5.000G, 10.000G | **Túi đồ 36 ô** (thêm một hàng) |

- **Lễ khánh thành:** xong cả 5 gian thì lần sau vào làng có cảnh lễ (đồng hồ dừng, dân làng lần lượt nói). Sau lễ, đình đổi sang diện mạo mới (mái ngói mới, câu đối, biển vàng, đèn lồng), mở thành tựu "Trùng tu đình làng", sáng hôm sau Bà Thào gửi thư cảm ơn kèm 5.000G và 5 bánh chưng.

## Cốt truyện tám mùa

Số liệu ở `scripts/data/progression_db.gd`, trạng thái ở `Progress` (`chapter_open`, `chapter_done`, `chapter_given`), trang **Nhiệm vụ** trong menu (`scenes/ui/quest_page.gd`).
- Mỗi việc trong chương có **phần thưởng riêng** (`reward` trong từng việc), ghi ngay dưới việc trên bảng nhiệm vụ. Xong việc là nhận ngay, mỗi việc một lần (`Progress.task_rewarded`, có lưu); túi đầy thì gửi qua thư. Xong cả chương còn có thêm quà chương.

- Tám chương, mỗi mùa một chương trong hai năm đầu. Chương N mở vào **sáng ngày 1 của mùa thứ N** (tính từ Xuân năm 1) khi chương trước đã xong, kèm thư của một người trong làng. Xong chương muộn thì chương sau mở ngay sáng hôm sau nếu mùa của nó đã tới.
- Mỗi chương có 3–6 việc. Xong hết thì nhận quà ngay (túi đầy thì gửi qua thư). Việc "góp" (gỗ, đá, quặng, mâm sản vật) nộp ở đình: gõ cửa, chọn **Góp việc làng** (chỉ hiện khi chương đang cần), món nào đủ số thì nộp, còn thiếu gì thì đình báo.
- Chỉ chương sau phải chờ mùa, việc hằng ngày không bị khóa. Trang Nhiệm vụ ghi việc của chương đang làm (có tiến độ), ngày mở của chương kế tiếp, các việc làm được bất cứ lúc nào và trạng thái cả tám chương.

| # | Mùa sớm nhất | Chương | Việc |
|---|---|---|---|
| 1 | Xuân năm 1 | Về Làng (thư Bà Thào: khoán ba năm đất nhà ông Bảy) | 15 nông sản, trò chuyện với 6 người, câu 3 loài cá, xuống tầng 5, góp đủ 1 gói ở sổ công đức, xuống tầng 10 |
| 2 | Hạ năm 1 | Biển và hang | 15 loài cá, xong 1 gian ở sổ công đức, dự Vu Lan, trồng 8 loại cây |
| 3 | Thu năm 1 | Lửa lò rèn | Hạ Thuồng Luồng Băng, một công cụ bậc sắt, cấp 5 ở 2 kỹ năng, dự Trung Thu, nuôi con bò hoặc dê đầu tiên |
| 4 | Đông năm 1 | Mùa gió | Khánh thành đình, kiếm 30.000G, dự Tiễn Ông Táo, 4 con gà, làm 10 món chế biến |
| 5 | Xuân năm 2 | Chợ phiên | 6 tim với 4 người, trồng 15 loại cây, 30 loài cá, trồng 3 cây ăn quả, bán ở chợ phiên 4 Chủ nhật |
| 6 | Hạ năm 2 | Biển cạn | Hạ Hỏa Xà, cấp 10 một kỹ năng, kiếm 100.000G, hái lứa quả đầu tiên, đặt 2 tổ ong, góp 15 cổ vật |
| 7 | Thu năm 2 | Đường lên chùa | Góp 200 gỗ, 150 đá, 20 quặng tinh kim; 8 tim với 3 người; 38 loài cá; ủ một món hảo hạng |
| 8 | Đông năm 2 | Hội làng lớn | Hạ Hồ Tinh Chín Đuôi, 10 tim với 5 người, mâm sản vật bốn mùa (súp lơ, dưa hấu, bí đỏ, hoa mai) |

Xong chương mở thêm: chương 1 nâng cấp chuồng gà và bảng đơn hàng, chương 2 chuồng lớn và gian bếp, chương 3 chum mắm / vò rượu / nồi đường, chương 4 cây ăn quả và chợ phiên, chương 5 Nhà truyền thống, chương 6 hầm nhà, chương 8 nhà ngói. Chương mở ra cũng đưa người mới tới làng: chương 1 Lan Anh, chương 7 Khuê và Ông Từ Kha (Hải tới Xuân 12); góp đủ ba việc "góp" của chương 7 thì đường lên Lăng Ông thông.

Chương 8 mở sớm nhất vào Đông 1 năm 2, nên không ai xong câu chuyện trước mùa Đông năm 2. `tests/progression_test.gd` kiểm điều này (`ProgressionDB.earliest_days`). Thành tựu mới: Tròn năm đầu (4 chương), Tám mùa ở Làng Vĩnh Hy (8 chương), Tri âm (10 tim với 5 người), Đủ mặt sông nước (đủ 63 loài cá, cả năm loài của rạn sâu), Hai năm ở Làng Vĩnh Hy (cảnh Tết năm 3), Nông hộ tiêu biểu (bốn bông lúa), Người mới, bạn mới (6 tim với cả ba người mới), Lộc chùa (dâng lễ 10 lần).

### Mở đầu, các mốc truyện bổ sung và hậu truyện

- **MQ00, căn hộ ở Hà Nội** (`scenes/world/apartment_interior.gd`, vùng `apartment`, lời thoại `StoryDB.PROLOGUE_*`, luồng `main._prologue`):
  - Chơi mới bắt đầu trong căn hộ thuê của mẹ. Thời gian không chạy, HUD làm nông ẩn.
  - Mẹ nhờ xếp đồ rồi ra ban công nghe điện thoại. Mẹ đi lại ngoài đó; đứng ở cửa kính sẽ nghe được vài câu.
  - Dọn đồ: nhặt từng món (2 chồng sách, 2 bộ quần áo, 2 chồng bát đĩa), mỗi lần một món, rồi bỏ vào đúng thùng. Thùng đủ thì tự dán băng keo.
  - Ngăn kéo tủ của mẹ chỉ mở được khi xong ba thùng. Trong đó là tấm bưu thiếp Làng Vĩnh Hy, hiện thành tranh kèm mặt sau.
  - Laptop: trước khi tìm thấy bưu thiếp thì chỉ có hộp thư công việc. Sau đó máy tìm ra thông báo "Về Làng" và có nút **Nộp đơn**.
  - Nộp đơn: điền họ tên (`GameState.player_name`, có lưu, hiện ở màn tiêu đề và khi sang thăm nhau), rồi tới màn chọn ngoại hình. Đơn gửi đi mà không nói với mẹ.
  - Cuối cùng là cảnh xe khách chạy dọc bờ biển lúc rạng sáng (`scenes/ui/bus_ride.gd`) và dừng ở ngã ba làng. Ông Bảy chưa được nhắc tới tên.
- **Lò nung** (`lo_nung`, MQ04 "Cửa mỏ"): là việc phụ của chương 1, mang 15 quặng đồng cho Ông Lực. Xong việc thì mở công thức lò (25 đá, 10 quặng đồng). Mỗi mẻ cần 5 quặng và 1 than, ra 1 thỏi đồng, sắt hoặc vàng sau một ngày. MQ16 nộp 10 thỏi sắt. Xưởng ghe cần 200 gỗ, 30 thỏi đồng, 20 thỏi sắt và 15.000G. Rạn nhân tạo vẫn nhận quặng sắt.
- **Tết năm 2 (MQ19)**: nói chuyện với người đầu tiên trong ngày Tết là xông đất (+1 tim, mỗi năm một lần). Cô Mai rủ gói bánh tét, được 3 chiếc. Bánh tét cho +1 may mắn trong 7 ngày, hiệu ứng còn sau khi ngủ.
- **MQ37, chuẩn bị Lễ Cầu Ngư** (Hạ 1–16 năm 3):
  - *Hát bả trạo*: nói chuyện với Bé Na để tập. Đây là minigame nhịp (`scripts/ba_trao.gd`, `scenes/ui/ba_trao_panel.gd`) gồm 3 lượt, mỗi lượt 8 nhịp và cần trúng 6. Bấm C khi mái chèo chạm vạch. Lượt nào đã qua thì giữ nguyên.
  - *Đèn lồng*: chế tạo đèn lồng (3 sợi cỏ + 1 gỗ được 2 chiếc, mở từ chương 9) rồi treo ở cây cột cạnh bến ghe, đủ 20 chiếc. Đèn sáng khi trời tối.
  - *Mời người đứng cạnh*: ở đình, mời 3 người từ 4 tim. Họ có mặt trong cảnh Ông Về, mỗi người nói một câu.
- **Lăng Ông** đổi sang hình đã trùng tu khi công trình `lang_ong` xong. Sau MQ38, sân lăng có giá vẽ với bức tranh Khuê vẽ cảnh Ông về.
- **Hệ quả họp Biển Vàng**:
  - A: Ông Quyền ra về.
  - B: Ông Quyền ở lại cửa mỏ trên Thác Mây (kết bạn được tới 8 tim, không có cảnh tim). Cùng ở đó có anh thợ mỏ và khách du lịch; hai người này chỉ nói chuyện, không tặng quà được.
  - C: phía Đông Bãi Nam bị rào làm công trường hút cát, vùng biển trước đó không câu được nữa. Sảnh mỏ có thang máy công nghiệp, đi sâu hơn tầng đã tới 20 tầng (vẫn chặn ở tầng tối hoặc ngập khi chưa có đèn, máy bơm).
- **Hậu truyện (năm 4)**:
  - *EP01 Làng bên*: từ Xuân 10, trưởng thôn Bãi Cạn tới đình nhờ giúp. Ba công trình mới (rạn, hàng phi lao, ghe chung) góp ở mục Công trình chung, không tính vào bảy công trình của làng. Xong cả ba thì có bữa cơm hai làng và 5.000G.
  - *EP02 Rạn sâu*: sau khi truyện kết thúc, rạn Bãi Nam lớn tiếp tới cấp 10. Từ cấp 6 trở đi, mỗi cấp thêm một loài cá biến thể của cá huyền thoại ở Bãi Nam.
  - *EP03 Mỏ di sản* (chỉ khi đã chọn B): nói chuyện với Ông Quyền để dẫn tour cùng Đạt, mỗi ngày một lần, mỗi lần kể một chuyện về ông Bảy (600G, thêm tình bạn với Đạt). Đủ 5 tour thì mỏ di sản thuộc về làng.

## Máy chế biến và hầm ủ

Số liệu ở `scripts/data/machine_db.gd`, logic ở `scenes/world/machines.gd`. Máy chế tạo ở trang Chế tạo khi đã mở (chương, mốc cổ vật hoặc công trình), đặt như đồ thường trên trang trại, trong nhà hoặc trong hầm.

| Máy | Mở khi | Cho vào | Ra | Ngày |
|---|---|---|---|---|
| Chum mắm | xong chương 3 | 3 cá | nước mắm | 7 |
| Vò rượu nếp | xong chương 3 | 2 quả / 2 bắp | rượu trái cây / rượu bắp | 5 |
| Nồi đường | xong chương 3 | 3 mía | đường thốt nốt | 2 |
| Lò sấy | mốc 10 cổ vật | 3 cá / quả / nấm | cá khô / trái sấy / nấm sấy | 1 |
| Máy phô mai | có chuồng lớn | sữa bò / sữa dê | phô mai / phô mai dê | 3 |

- Cầm đồ đúng loại và bấm C vào máy để cho vào; xong thì bấm C lấy ra. Máy đang làm không nhặt lên được.
- **Thùng ủ** (có khi xây hầm nhà) chỉ đặt trong hầm, và hầm chỉ đặt máy. Rượu, phô mai và nước mắm ủ trong thùng lên một bậc chất lượng mỗi 14 ngày, tới **hảo hạng** (bậc thứ tư, chữ đỏ, bán ×2). Chỉ đồ ủ trong hầm mới thành hảo hạng.

## Nâng cấp nhà

Đặt ở Xưởng Mộc (`ShopDB`), mỗi lần xong sau 3 ngày, `Progress.house_level()`:

1. **Gian bếp** (sau chương 2; 20.000G + 300 gỗ): bếp trong nhà, bấm vào mở trang Chế tạo. Có 4 món mới: cá kho tộ, bánh flan, chè nhãn, gỏi bưởi.
2. **Gian thờ và hầm** (sau chương 6; 60.000G + 150 gỗ lim): bàn thờ thắp hương mỗi ngày một lần, thêm may mắn tới đêm; cửa hầm xuống **Hầm nhà** để đặt thùng ủ. Gỗ lim rơi từ gốc lớn, hoặc mua ở Xưởng Mộc sau chương 4.
3. **Nhà ngói** (sau chương 8; 120.000G): nhà ngoài trang trại đổi sang mái ngói tường vôi.

Giấy khen bình bầu (xem dưới) treo trên tường trong nhà.

## Bảng đơn hàng và chợ phiên

- **Bảng đơn hàng** (cửa đình, sau chương 1; `scripts/data/order_db.gd`): mỗi tuần 3 đơn của dân làng, chọn theo tuần và mùa. Mỗi đơn cần một số món ở chất lượng tối thiểu, trả gấp đôi giá bán và 60 điểm tình bạn với người đặt.
- **Chợ phiên Chủ nhật** (quảng trường làng, 8:00–14:00, sau chương 4; `scripts/data/market_db.gd`, `scenes/world/market.gd`): sạp của bạn nhận 6 chồng hàng, cứ 30 phút bán một món với giá ×1,1 (×1,3 nếu người mua thích món đó). Sạp thương lái bán cây non, hạt trái mùa, cổ vật còn thiếu hoặc nấm linh chi.
- Từ năm 2, lễ hội có giải khác (mứt Tết…) và câu đố đèn mới.

## Người mới tới làng và Lăng Ông

Bốn người tới làng theo chương hoặc theo ngày (`TownDB.NEWCOMERS`, `Progress.arrived`; `"arrive"` = chương, `"arrive_day"` = ngày tuyệt đối). Họ chỉ có trong danh sách bạn bè từ khi tới, sống ở chỗ của mình (`scenes/npc/resident.gd`), và cảnh tim (3, 6, 8, 9, 10) phát khi bạn đứng cạnh họ. Dịch vụ ở `scenes/world/newcomer_services.gd`, số liệu `scripts/data/newcomer_db.gd`.

- **Lan Anh**, bác sĩ trạm y tế xã (từ chương 1, Xuân Năm 1): quầy thuốc giữa trạm y tế và lớp học, 8:00–18:00. Bán thuốc bổ, dầu gió (đi nhanh 8 giờ), cao sâm. Mỗi mùa nhờ một vị thuốc (Xuân 5 rau má, Hạ 4 sim rừng, Thu 2 nấm linh chi, Đông 1 sâm núi), mang tới được 1.200G, 1 cao sâm và 100 điểm tình bạn.
- **Hải**, tình nguyện viên khôi phục san hô kiêm nghiên cứu dơi (từ Xuân 12; sáng hôm đó Bà Thào gửi thư báo): ở bãi cát phía Tây cầu tàu bến ghe. Thích cá biển (tôm hùm, cá hồng). Cảnh tim: soi dơi bằng đèn đỏ, lặn xem rạn chết, làng cũ bị đánh mìn, thả khối rạn đầu tiên, mảng san hô mang tên bạn.
- **Khuê**, họa sĩ vẽ gốm kiêm vlogger (từ chương 7): lò gốm ở bến ghe. Mua đất sét 25G một cục. Đổi cổ vật mà đình đã có lấy đồ gốm trang trí (bình gốm, chậu cây, trâu đất nung).
- **Ông Từ Kha**, người giữ Lăng Ông, ở **Lăng Ông** (vùng mới, lối mòn ở cuối đường mòn phía Tây Rừng Thông). Trước khi góp xong gỗ, đá, quặng tinh kim cho chương 7, đường còn sạt lở. Lăng nằm trên bậc cao nhất của ba bậc đất; lối đá lên qua hai vách bằng bậc thang, suối lạnh phía Tây đổ hai thác, lối nhánh qua cầu ván, ruộng rau của nhà chùa ở bậc giữa. Suối lạnh có 3 loài cá riêng (cá mát, cá dầm xanh, cá chiên ban đêm), chè Shan tuyết và sâm núi mọc trên cỏ. Bàn thờ trước lăng đổi lễ lấy lộc: 50 gỗ + 50 đá → 10 gỗ lim; 3 nấm linh chi → 1 sâm núi; 10 quặng vàng → 3 cao sâm; 10 chè Shan → 3 hoa mai.

## Thị trấn Long Hải

- **Trạm xe buýt** ở cổng Tây làng (trên cỏ phía Bắc đường ra nông trại, cạnh tạp hóa Cô Mai). Mở từ chương 2 (Hạ năm 1); sáng hôm sau Bà Thào gửi thư báo. Trước đó tấm biển ghi tuyến tạm ngưng.
- Bấm X ở trạm: hỏi có lên xe không (vé 50G một chiều, chạy 7:00–19:00), đồng ý thì trả vé, mờ màn hình rồi tới Thị trấn Long Hải (`scenes/world/long_hai_area.gd`). Trạm bên thị trấn chở về làng, xuống ở đường dưới trạm. Khách ghé thăm không đi xe.
- Lỡ chuyến cuối thì kẹt ở thị trấn; quá 2:00 sáng bị ngất và về nhà như mọi nơi khác. Số liệu `scripts/data/long_hai_db.gd`, xe buýt ở `scenes/world/long_hai_services.gd`.
- **Chợ huyện** (6:00–13:00, phố chính phía Tây): bấm X chọn Mua hoặc Bán. Mua: mọi loại hạt giống và cây giống trái mùa, cây ăn quả không cần chờ Hải khảo sát, giá đắt hơn 25%. Hạt trái mùa chỉ gieo được trong nhà kính. Bán: cầm nông sản, cá hoặc đồ hái lượm, bán cả chồng đang cầm lấy tiền ngay, giá bằng 1,15 lần giá bán ở hòm thả (đã tính chất lượng và nghề). Số liệu `ShopDB.SHOPS.cho_huyen`, `LongHaiDB.sell_price`.
- **Điện máy Long Hải** (8:00–18:00, giữa phố chính): bán máy làm sẵn không cần nguyên liệu: lò sấy 1.500G, nồi nấu đường 1.800G, chum mắm 1.500G, vò rượu 1.500G, khuôn phô mai 2.500G, thùng ủ 1.200G, và đuốc 25G. Mỗi máy chỉ hiện khi công thức của nó đã mở trong menu Chế tạo (`CraftDB.known`), nên nhịp truyện không đổi. Số liệu `ShopDB.SHOPS.dien_may`.
- **Bưu điện** (8:00–17:00, phố chính phía Đông): cầm một món (trừ dụng cụ, kỷ vật), bấm X, trả tem 30G để gửi cho mẹ. Mỗi tuần (ngày 1–7, 8–14, ...) gửi được một món, và phải đợi thư hồi âm xong mới gửi tiếp. Hai ngày sau thư "Thư của Mẹ" tới hộp thư: lời hỏi thăm theo món đã gửi (dè dặt cho tới khi câu chuyện về mẹ được kể, sau đó ấm hơn) kèm quà từ Hà Nội luân phiên: 2 chè Shan tuyết, 5 kẹo lạc, 5 hạt súp lơ, 3 trà gừng, 300G. Khi mẹ đã về ở trong làng (năm 3) cô nhân viên bảo không cần gửi nữa. Số liệu `LongHaiDB.POST_*`, `MOM_*`; trạng thái `Progress.post`.
- **Dân thị trấn** (đến cùng chương 2, như xe buýt; có trong trang Bạn bè, nói chuyện và tặng quà như mọi người, 2 món mỗi tuần, sinh nhật riêng): **Chú Hùng** tài xế xe buýt (đứng ở trạm, tới 19:00), **Chị Ngọc** bán hạt giống ở chợ huyện (6:00–13:00), **Anh Phát** chủ tiệm điện máy (8:00–18:00), **Cô Thu** ở bưu điện (8:00–17:00). Chưa có cảnh tim: tình bạn dừng ở 8 tim. Họ không được chọn làm nhà tất niên năm 3, nhưng vẫn tính khi đếm bạn bè cho các công trình chung và nhận lì xì Tết như dân làng. Số liệu `TownDB.TOWNSFOLK`, dáng đi `scenes/npc/resident.gd`.

## Bình bầu nông hộ tiêu biểu và cảnh kết

- Sáng ngày cuối mùa Đông, từ năm 2, làng bình bầu (`ProgressionDB.AWARD_PARTS`, `Progress._hold_vote`). Điểm trên 100: tiền làm ra (20, đủ ở 300.000G), tay nghề (20, tổng cấp bốn kỹ năng), bà con 8 tim (15, đủ ở 6 người), bộ sưu tập cá và cổ vật (15, đủ ở 60), công trình (10, đủ ở 5), câu chuyện (20, 8 chương). Từ 45 điểm được hai bông lúa, 65 ba bông, 85 bốn bông (Nông hộ tiêu biểu); dưới 45 một bông.
- Bà Thào gửi thư báo kết quả kèm 2.000G mỗi bông lúa. Vào làng hôm đó có cảnh công bố ở đình. Giấy khen treo trong nhà, chỉ lên không xuống. Chưa đủ bốn bông thì cuối Đông năm sau bầu lại.
- Trang Nhiệm vụ cho xem điểm nếu bầu hôm nay, từng phần.
- **Sáng mùng Một Tết năm 3** (ngày 225): cả làng tới xông đất, rồi có thư cảm ơn kèm 10.000G và bánh chưng. Thành tựu Hai năm bên sông. Trang Nhiệm vụ ghi "Đã xong cốt truyện". Game vẫn chơi tiếp: mùa vụ, đơn hàng, chợ phiên, bình bầu (nếu chưa đủ bốn bông).

## Câu cá

1. Cầm cần câu, quay mặt về phía sông hoặc suối (trong vòng 6 ô). Giữ nút hành động: nhân vật cầm cần bằng hai tay và vung cần ra sau, một thanh lực bên cạnh nhấp nhô lên xuống. Thả nút để quăng (tốn 20 thể lực). Lực càng cao thì phao bay càng xa, từ 1 đến 6 ô, dừng ở ô nước xa nhất trong tầm.
   - Quăng càng xa thì cá hiếm càng dễ cắn câu: ở tầm xa nhất, tỉ lệ cá hiếm vừa gấp 1,5, cá rất hiếm gấp 2 (`FishingDB.RARE_PULL`; Săn cá hiếm, lưỡi câu đồng (quà 6 tim của Ông Năm, chỉ cần nằm trong túi), mồi tôm, thắp hương ở miếu cồn cộng thêm theo cùng cách). Cá câu được ở xa cũng thường dài và nặng hơn. Popup bắt cá hiện chiều dài và cân nặng.
2. Chờ cá cắn. Nhịp này đi theo **cấp Câu cá** (`scripts/data/fishing_db.gd`, sổ tay K ghi số liệu của cấp hiện tại):
   - **Thời gian chờ:** cấp 0 chờ 8–16 giây, cấp 10 chỉ 2,5–6 giây. Cá càng khó thì tới càng chậm (tối đa +35%). Có mồi tôm Ra Khơi trong túi thì nhanh hơn 25%, trời mưa nhanh hơn 15%.
   - **Rỉa mồi:** trước khi cắn thật, cá rỉa mồi vài lần. Phao chỉ nhấp và kêu tách, không hiện "!". Cấp 0 có 2–4 lần rỉa, cấp 10 có 0–1 lần. Giật lúc cá đang rỉa thì cá sợ bỏ đi; lần rỉa cuối luôn cách cú cắn thật ít nhất 1 giây.
   - **Cắn thật:** phao chìm, hiện "!" kèm âm thanh. Thời gian để giật câu là 0,7 giây ở cấp 0 và tăng dần tới 1,3 giây ở cấp 10. Bấm lúc chưa có gì thì thu cần.
   - **Cá khó:** cá có độ khó vượt tầm của cấp (0,35 + 0,065 mỗi cấp) chỉ cắn với tỉ lệ 1/4 so với bình thường. Người mới vẫn có thể gặp cá huyền thoại, nhưng hiếm.
   - **Cá rất hiếm** (độ hiếm 2, gồm cá huyền thoại) ở mọi cấp chỉ cắn bằng 40% trọng số của nó (`FishingDB.RARE_WEIGHT`): khoảng 1–2% số lần cắn lúc mới chơi, 3–6% ở cấp 10 khi quăng xa và có đủ đồ may mắn.
   - **Giá cá** thấp hơn nông sản tính theo công sức: cá thường 10–85G (đa số dưới 50G), cá hiếm vừa 35–110G, cá rất hiếm 80–225G, cá huyền thoại 600–1.250G. Câu cá để lên cấp, góp việc và nấu ăn; muốn giàu nhanh thì phải chăm ruộng và chế biến.
3. Mini-game: giữ nút để thanh xanh nổi lên, thả để chìm. Cá trong thanh thì tiến độ tăng, ra ngoài thì giảm (0,09–0,18 mỗi giây theo độ khó). Đạt 100% bắt được cá, về 0% cá thoát. Cá bơi lướt với tốc độ và gia tốc có giới hạn (32–88 px/s), không nhảy giật. Một trận kéo mất khoảng 4 giây với cá dễ và 6 giây với cá khó nhất.
   - **Thanh bắt dài theo cấp Câu cá:** 42 px ở cấp 0, thêm 2,4 px mỗi cấp (66 px ở cấp 10). Đầu game khó, lên cấp thì dễ dần.
   - **Kéo hoàn hảo:** cá không lần nào ra khỏi thanh. Thông báo bắt cá ghi "Kéo hoàn hảo!", cá dễ đạt chất lượng cao hơn và kinh nghiệm Câu cá nhân 2,4 lần (`Fishing.PERFECT_XP`).

**Chất lượng cá:** điểm = vị trí chiều dài con cá trong khoảng cỡ của loài (0 nhỏ nhất, 1 lớn nhất; cân nặng đi theo chiều dài) + 0,15 nếu kéo hoàn hảo + 0,01 mỗi cấp Câu cá. Từ 0,65 là **bạc**, từ 0,9 là **vàng**. Cá to (quăng xa thì cá thường to hơn) và kéo khéo thì bán được giá hơn.

**Nơi sống, mùa, thời tiết và giờ:** mỗi loài sống ở vùng nước riêng, xét theo ô nước phao rơi xuống (cá nước ngọt không có ở biển và ngược lại); nhiều loài chỉ cắn trong mùa của nó, khi trời mưa (mưa hoặc tuyết) hay nắng, hoặc ban đêm (18h–2h). Nếu lúc đó không loài nào hợp, loài nào ở vùng đó cũng có thể cắn. Vùng nước: **sông, suối** (suối, hồ và sông trên trang trại tới tận mép biển, con lạch sau bãi cát Bãi Đá), **biển ven bờ** (biển dưới bờ trang trại và trước Bến Ghe), **ao làng**, **thác Rừng Thông**, **cồn giữa sông** (có cả mọi cá sông), **biển Hòn Nghê**, **suối Lăng Ông**. Bộ sưu tập ghi nơi và lúc câu của từng loài. Tổng 46 loài (`ItemDB.FISH`).

| Cá | Vùng | Mùa · thời tiết · giờ | Hiếm | Giá |
|---|---|---|---|---|
| Cá rô | sông, ao, thác | quanh năm | thường | 30 |
| Cá chép | sông | quanh năm | thường | 45 |
| Cá trê | sông, ao | quanh năm | hiếm | 65 |
| Cá lóc | sông, ao | quanh năm | hiếm | 90 |
| Cá tầm vàng | sông | quanh năm | huyền thoại | 200 |
| Cá lăng | sông | Xuân, Thu | hiếm | 140 |
| Cá ba sa | sông | 18h–2h | thường | 75 |
| Cá linh | sông | Thu · mưa | thường | 25 |
| Cá he | sông | Hạ | thường | 55 |
| Cá mè | sông | Xuân, Đông | thường | 40 |
| Cá chạch | sông | mưa | thường | 30 |
| Lươn | sông | Hạ, Thu · mưa · 18h–2h | hiếm | 70 |
| Tôm càng xanh | sông | Hạ, Thu | hiếm | 90 |
| Cá hô | sông | Đông · mưa | huyền thoại | 450 |
| Cá diếc | ao | quanh năm | thường | 35 |
| Cá trắm | ao | quanh năm | hiếm | 80 |
| Cá rô phi | ao | quanh năm | thường | 30 |
| Cá trôi | ao | Xuân | thường | 40 |
| Cá thát lát | ao | Thu | hiếm | 85 |
| Cá chép đỏ | ao | Đông, Xuân · 6h–10h | huyền thoại | 160 |
| Cá bống suối | thác | quanh năm | thường | 40 |
| Cá anh vũ | thác | quanh năm | huyền thoại | 260 |
| Cá hồi suối | thác | Đông | hiếm | 120 |
| Cá chình | thác | Hạ, Thu · mưa · 18h–2h | hiếm | 160 |
| Cá niên | thác | Hạ · nắng | thường | 60 |
| Cá bông lau | cồn | quanh năm | hiếm | 120 |
| Cá kèo | cồn | nắng | thường | 30 |
| Cá bống tượng | cồn | 18h–2h | hiếm | 130 |
| Cá chim trắng | cồn | Hạ | thường | 65 |
| Cá tra dầu | cồn | Thu · mưa | huyền thoại | 400 |
| Cá thu | biển | quanh năm | thường | 80 |
| Mực | biển | quanh năm | hiếm | 110 |
| Cá mú | biển | quanh năm | huyền thoại | 260 |
| Cá ngừ | biển | Hạ | hiếm | 150 |
| Cá cơm | biển, biển ven bờ | quanh năm | thường | 15 |
| Cá đuối | biển | mưa | hiếm | 140 |
| Cá hồng | biển | Thu | hiếm | 110 |
| Cá chim đen | biển | Đông | thường | 90 |
| Cá nhám | biển | 18h–2h | hiếm | 120 |
| Tôm hùm | biển | Đông · 18h–2h | huyền thoại | 220 |
| Cá dìa | biển ven bờ | Xuân | thường | 45 |
| Cá đối | biển ven bờ | Hạ | thường | 40 |
| Cá bơn | biển ven bờ | Thu, Đông | hiếm | 85 |
| Cá mát | suối Lăng Ông | quanh năm | thường | 140 |
| Cá dầm xanh | suối Lăng Ông | Xuân, Hạ, Thu | hiếm | 200 |
| Cá chiên | suối Lăng Ông | 18h–2h | huyền thoại | 320 |

## Ngày và kinh tế

- Ngày bắt đầu 6:00, mỗi 13 giây thật = 10 phút (một ngày trọn tới 2:00 dài 26 phút; đi ngủ lúc 20:00 thì ba năm tới cảnh kết mất khoảng 102 giờ chơi thật). Kinh tế đi theo nhịp đó: nông sản, hạt giống và đồ chế biến rẻ hơn, công trình và nâng cấp công cụ đắt gấp đôi, nên mỗi công trình là một mục tiêu phải dành dụm (kiểm trong year1_test và year3_story_test). Giai đoạn: Sáng, Trưa, Chiều, Tối, Đêm; trời tối dần từ 17:00.
- **Lưu game:** chỉ khi ngủ (kể cả ngất), như Stardew Valley; thoát giữa ngày thì mất việc đã làm trong ngày đó. Mỗi lần ngủ game tự lưu vào `user://saves/farm.json` (`scripts/save_game.gd` qua Backend), sau khi chọn nghề nếu có: túi đồ, đồ đã bỏ vào hòm bán (chưa trả tiền), vàng, thể lực, nước trong bình, công cụ nâng cấp, số gà, ngày (mùa, năm), ô đất và cây trồng, cỏ dại, cây/đá còn đứng, máng ăn, cửa chuồng, trứng, đồ hái lượm, kỹ năng, nghề, thống kê, thành tựu. Màn hình tiêu đề cho chơi tiếp từ sáng hôm đó. Bản lưu từ bố cục bản đồ cũ giữ mọi thứ, trừ mặt đất trang trại (ruộng, cỏ, cây/đá, đồ hái, đồ rơi, đồ đặt ngoài trời) được dựng lại theo bản đồ mới. Rương (cùng đồ bên trong), máy, đồ trang trí, tổ ong và cây ăn quả (thành cây giống) đã đặt trên trang trại cũ được gửi trả qua hộp thư.
- Đi ngủ ở giường trong nhà: nhân vật nằm lên giường (đầu trên gối, chăn che người), đèn tắt dần rồi sang ngày mới; sáng ra vẫn nằm trên giường, bấm phím di chuyển hoặc chuột / C / X để ngồi dậy cạnh giường. Ngủ trước 0:00 thì hồi đầy thể lực; mỗi giờ thức quá 0:00 hồi ít đi 25% (ngủ lúc 1:00 → 75%).
- **Kiệt sức:** thể lực về 0 trở xuống thì vẫn làm việc tiếp được nhưng đi chậm (60%). Thể lực xuống tới −75 thì ngất.
- **Ngất** (làm tới −75 thể lực, hoặc thức tới 2:00): tỉnh dậy trên giường ở nhà, kèm dòng báo ai đã đưa bạn về (thường là trưởng thôn Bà Thào, có đêm là một người quen trong làng; ngất trong mỏ thì Bác Tám), với 50% thể lực, mất 10% Gold (tối đa 1000G) tiền thuốc. Đi ngủ khi đang kiệt sức cũng chỉ hồi 50%.
- Thùng bán hàng: bỏ cả chồng vật phẩm đang chọn vào thùng (thông báo giá trị trong thùng). Tiền được cộng khi ngủ (kể cả ngủ gục), báo "Thùng bán: +NG" sáng hôm sau.
- Bắt đầu với 500 Gold, 500 thể lực (thanh thể lực tối đa 500), năm công cụ cơ bản (cuốc, bình tưới, rìu, cuốc chim, liềm) và 15 hạt củ cải. Cần câu đến sau: sáng ngày 2 có thư của Ông Năm mời ra bến ghe. Ông bày sạp cá (Tiệm cá Ông Năm) cạnh cầu tàu từ 6:00 tới 12:00, lần đầu gặp ông tặng **cần trúc cũ** (thanh kéo cá chỉ còn 70%, rất khó, nhưng cá gì cũng cắn). Sạp bán **cần tập sự** 25G (thanh kéo bình thường nhưng chỉ cá nhỏ, độ khó ≤ 0,45, cắn câu), cần trúc 500G, **cần sợi thủy tinh** 1.800G từ cấp câu cá 2 và **cần tinh kim** 7.500G từ cấp 6 (thanh kéo to hơn, dễ kéo hơn) (`ItemDB.RODS`, `scenes/world/fish_shop.gd`). Buổi chiều ông mới ra làng.
- **Túi đồ** lúc đầu 12 ô. Tiệm tạp hóa Cô Mai bán **Ba lô lớn** (2.000G) nâng lên 24 ô, rồi **Ba lô da** (10.000G, cần Ba lô lớn trước) nâng lên 36 ô; hoàn thành Quỹ Làng ở đình cũng nâng lên 36 ô. Túi đầy thì dòng báo chỉ chỗ mua ba lô kế tiếp (`GameState.bag_full_text`). Muốn cất bớt đồ thì chặt cây lấy gỗ, chế **Rương gỗ** (50 gỗ) và đặt ở đâu tùy ý.
- **Túi đầy** thì không nhận thêm loại đồ mới. Đồ rơi ra lúc túi đầy (chặt cây, đập đá, thu hoạch, đánh quái, đào đất) nằm lại dưới đất, nhấp nhô chờ nhặt; còn chỗ trong túi thì đi ngang qua là tự nhặt. Đồ rơi trên trang trại được lưu, ở nơi khác thì mất khi sang ngày mới. Quà trong thư không vừa túi thì phần còn lại chờ trong hộp thư.
- **Chất lượng:** cá, nông sản và đồ hái lượm có ba mức: thường, **bạc** (ngôi sao bạc ở góc ô, bán ×1,25) và **vàng** (sao vàng, ×1,5), cộng thêm phần thưởng nghề. Cùng loại khác chất lượng thì nằm thành chồng riêng. Chế tạo, tặng quà và nộp đồ lấy hàng chất lượng thấp trước. Tooltip ghi tên kèm chất lượng và giá theo chất lượng.
- Giá bán vật liệu: gỗ 2, đá 2, xơ cỏ 1, nhựa cây 3, quả thông 8, quặng đồng 6, than 15, trứng gà 50; đồ ăn: trà gừng 10, bánh mì 20, cơm cá kho 50.

Số liệu nằm ở `scripts/data/item_db.gd`.


## Làng Vĩnh Hy: ký ức gia đình, hang dơi, cuộc gọi của mẹ
- **Ký ức gia đình** (`scripts/data/memory_db.gd`, `Progress.memories`): 7 mảnh. Kỷ vật (loại `keepsake`, không bán, không tặng) nằm dưới quà đầu tiên của rương mỏ tầng 10 (mũ thợ mỏ), 40, 80 (hai quyển sổ tay). Cầm kỷ vật bấm vào người biết nó (Ông Lực) thì nghe chuyện và nhận ký ức; người khác lắc đầu. Kỷ vật không cần ai giải thích (tấm ảnh, lá thư) thành ký ức ngay khi nhặt. Bảng nhiệm vụ (Q) có mục "Theo dõi: Ký ức gia đình n/7".
- **Hang dơi**: cửa hang trên vách đá Đông Bắc của nông trại (nông trại không có cửa mỏ). Trước Xuân 8 Bé Na bảo là "hang ma", chưa vào. Từ Xuân 8 vào được: lần đầu Bé Na đi theo; soi đèn lên trần đếm dơi (4 con lúc đầu, thêm 6 con mỗi cấp đàn dơi `bat_level`).
- **Cuộc gọi của mẹ** (`scripts/data/call_db.gd`, `Progress.calls_heard`): đổ chuông khi đi ngủ từ 20:00 vào hoặc sau ngày của nó; ngủ sớm hơn thì cuộc gọi dời sang tối sau. Tối ngày 1; Hạ 12 (hỏi hang dơi, ký ức #2); sau khi có tấm ảnh. Ngoài ra từ chương 2 có thể gửi quà cho mẹ qua bưu điện Long Hải và nhận thư hồi âm (xem mục Thị trấn Long Hải).
- **Bãi Đá Phía Bắc**: vùng biển đá ở lối Tây của làng (dựng từ ảnh bố cục `assets/maps/bai_da_*.png`), câu cá biển.
- **Công trình 1: hàng phi lao chắn cát** (`scripts/data/project_db.gd`, `scenes/world/windbreak.gd`, `Progress.projects`): Xuân 10 Ông Lực gửi thư kèm 30 hạt phi lao (gieo như hạt giống, 5 ngày thành cây phi lao con; thiếu thì Cô Mai bán thêm 20G). Tấm biển ở mép trên bãi cát nông trại ghi việc còn thiếu. Đủ 30 cây con, 2.000G và Ông Lực 2 tim thì chọn "Góp và trồng": cả làng trồng hàng phi lao (cảnh ngắn), cây hiện dọc mép bãi cát, hết gió cát, 40 ô cát dưới hàng cây thành đất trồng.
- **Năm 1 (chương 2–4, MQ08–MQ18)**: việc ghi "(phụ)" không chặn chương và còn hiện tới khi xong; việc trao tận tay (nộp quặng sắt cho Ông Lực) làm bằng cách cầm đồ nói chuyện với người đó.
  - **Công trình 2: chợ cá** (Cô Mai 3 tim, 5.000G): 3 loại rau Xuân, 3 Hạ, 3 Thu và 6 loại cá, mỗi loại một con, góp dần ở đình (Công trình chung) từ Xuân 20. Xong thì chợ phiên họp mỗi Chủ nhật.
  - **Công trình 3: điểm trường** (từ Thu 1, Cô Hạnh 3 tim): 50 gỗ, 3 bộ bàn ghế (lò rèn bán 300G), 8 loại khoáng. Xong thì tủ trưng bày ở lớp học tặng quà theo phần sưu tập.
  - **Đàn dơi**: từ Hạ 8, vào Hang dơi ở góc Đông Bắc trang trại thì gặp Hải khảo sát. Sau đó lò rèn bán hộp dơi 500G (trước đó hiện nhưng khóa, ghi rõ lý do; trang Nhiệm vụ ghi "Bước tiếp"), Cô Mai bán cây ăn trái và hom thanh long. Treo hộp trong hang, có 3 cây ăn trái thì sau 7 ngày lên cấp 1. Mỗi cấp sau cần thêm 2 cây và lên vào sáng đầu mùa. Từ cấp 1, mỗi tuần vào hang lấy phân dơi được một lần (`ColonyDB.GUANO_DAYS`; bón: cây lớn ngay một ngày, phân dơi tốt từ cấp 4 hai ngày). Thanh long ra quả từ cấp 2. Cấp 5 có khe xuống thẳng tầng 40.
  - **Mỏ**: từ tầng 41 cần Đèn đất cấp 2 trong túi (lò rèn bán 2.500G, một chiếc, khi có chợ cá; trước đó đèn vẫn hiện ở lò rèn, nút mua khóa và ghi lý do).
  - **Truyện**: Lễ Cầu Ngư (Hạ 16, cúng một con cá ở đình); gác mái dột từ Thu 12 (thang Ông Lực gửi; tấm ảnh); chuyện Ông Lực (cầm tấm ảnh, 4 tim, sau 18:00); xương Cá Ông ở Lăng Ông (từ Đông 20, ngày khô, 10:00–16:00); tất niên Đông 28 (khi đi ngủ chọn nhà ăn cùng, +1 tim).
- **Năm 2 (chương 5–8, MQ19–MQ33)**:
  - **Tết**: lì xì Bé Na (50G) và nghe mẹ gọi chúc Tết.
  - **Công trình 4: xưởng đóng ghe** (từ Xuân 10, Ông Lực 5 tim): 200 gỗ, 30 thỏi đồng, 20 thỏi sắt (nung quặng ở lò), 15.000G. Ba ngày sau, ra bến dự lễ hạ thủy và đặt tên ghe. Từ đó thuyền nhà mới chèo ra Hòn Nghê được; sau đảo có xác ghe cũ.
  - **Hai người thợ mỏ** (từ Xuân 14, nói chuyện với Đạt): chọn ủng hộ Đạt, Ông Lực, hoặc mỏ nhỏ tự quản (Đạt 4 tim). Chọn gì thì máy bơm cũng được làm: mỏ mở tới tầng 120 (tầng 101–120 là Lò Ngập).
  - **Công trình 5: rạn nhân tạo** (từ Hạ 1, Hải 4 tim, cần đã tìm xác ghe): 300 đá, 50 quặng sắt. Biển "Rạn nhân tạo" ở mép nước Bãi Nam: mỗi mùa thả 50 đá + 10 quặng sắt thì sáng đầu mùa sau rạn lên một cấp (tối đa 5); mỗi cấp làm cá quý ở Bãi Nam và biển Hòn Nghê dễ cắn hơn.
  - **Mùa không cá** (Hạ 8–18): gõ cửa quán Tùng để góp nông sản vào bếp chung (10 món rẻ nhất mỗi lần). Góp từ 30 thì cả làng thêm thân.
  - **Cá heo**: Lễ Cầu Ngư năm 2, có rạn, ra bến từ 17:00.
  - **Bão** (Thu 1–3, mưa): từ Hạ 26 vào nhà để chằng mái (5 dây thừng, Cô Mai bán từ năm 2), bấm vào ghe để kéo lên bờ. Đêm Thu 3 từ 18:00, gõ cửa các tiệm để giúp 3 nhà (mỗi nhà thêm thân). Mái không chằng thì mất nửa cây ngoài ruộng; ghe để dưới nước thì nằm xưởng 3 ngày.
  - **Công trình 6: cầu tàu** (từ Thu 5): 150 gỗ, 100 đá, sáu người từ 2 tim. Xong thì cá bán thêm 10%.
  - **Cá voi con** (Thu 6, Bãi Nam): nói chuyện với 5 người để gọi họ tới, cầm bình tưới bấm vào cá voi 8 lần. Tới sau 14:00 thì làng đã tự cứu.
  - **Mẹ về** (Trung Thu, vào làng từ 17:00, cần tấm ảnh và Ông Lực 6 tim; không đủ thì tối đó mẹ gọi). Từ hôm sau, vào hang dơi ban ngày (6:00–17:00) tìm hộp sắt: lá thư (ký ức 6).
  - **Tầng 120**: có lá thư thì rương tầng 120 cất bản vẽ mỏ gốc; theo khe đá ra **Hang Ông** (sau đó vào từ đầu Đông Bãi Nam), có huyền thoại Cá Mặt Trăng (đêm Thu, Đông).
  - **Minh oan**: đưa bản vẽ cho Bà Thào xem (ký ức 7). Ngày họp là Đông 20 (hoặc 3 ngày sau nếu muộn hơn), vào làng 9:00–13:00, Ông Lực 6 tim: cả làng thêm một tim.
- **Năm 3 (chương 9–12, MQ34–MQ41) và kết thúc**:
  - **Công trình 7: Lăng Ông** (từ Xuân 5, Ông Từ Kha 4 tim): 50 gỗ lim, 4 loại đá quý, 3 loài cá hiếm nhất (huyền thoại và cá cùng độ hiếm), 20.000G.
  - **Đề xuất Biển Vàng**: từ Xuân 15 nói chuyện với Đạt, Hải, Ông Lực để nghe ý kiến; Xuân 20 vào đình 9:00–13:00 họp và chọn: A từ chối (7 điểm), B hợp tác có điều kiện (cần Đạt 6 tim và đã chọn mỏ nhỏ tự quản năm 2; 10 điểm), C đồng ý toàn bộ (30.000G, Hải mất 2 tim; 4 điểm). Không đi họp thì làng chọn A.
  - **San hô non**: từ Xuân 28, rạn cấp 3, nói chuyện với Hải.
  - **Lễ Cầu Ngư năm 3**: từ Hạ 1 góp ở đình 5 nông sản chất lượng vàng và 1 con cá quý. Hạ 16 dâng cá: có rạn cấp 3, Lăng Ông và cá voi con đã về biển thì **Ông về**; thiếu thì "năm sau" (mỗi năm thử lại).
  - **Mẹ về lần hai** (Trung Thu năm 3, vào làng từ 17:00): Ông Lực 10 tim thì mẹ ở lại.
  - **Hội đồng làng** (Đông 20 năm 3, đình 9:00–13:00; lỡ thì Bà Thào gửi kết quả hôm sau): Điểm Làng gồm 5 điểm mỗi công trình (7), Ông về 15, 2 điểm mỗi người trong 12 người chính từ 6 tim, bình bầu nông hộ tới 9, đề xuất Biển Vàng, 1 điểm mỗi ký ức. Từ 75: **Bén rễ**; 45–74: **Đâm chồi**; dưới 45: **Gieo hạt** (họp lại mỗi Đông 20 sau).
  - **Tất niên năm 3** (đi ngủ tối Đông 28): ăn ở nhà mình nếu mẹ đã về ở, không thì ở nhà người thân nhất; cảnh kết theo mức và credits. Game vẫn tiếp tục.
  - **Hậu truyện**: câu đủ mọi loài cá rồi ra bến lúc 6:00–9:00 một sáng sau đó.
- **Bãi Nam** (lối Đông của bến ghe) và **vịnh Vĩnh Hy** (lối Đông của Bãi Đá) mở từ Hạ 1: cá sóng bãi và cá nước lợ, có huyền thoại Cá Chình Bông (Hạ, ban đêm). Sổ nhiệm vụ ghi giờ chơi thật.
- Chương 1 "Về Làng": thu hoạch, chào làng, mẻ cá đầu tiên, góp công trình chung, hang ma (đếm dơi), chữ B.T. (ký ức đầu tiên); mỗi việc có quà riêng.

## Sang thăm nhau (chơi mạng)
Cần máy chủ Nakama (`user://net.cfg`) và đăng nhập. Không có mạng thì game chơi một mình đầy đủ.

- **Mở cửa** (menu E, trang Bạn bè): game cho một mã làng; bạn bè thấy "đang mở cửa" trong danh sách, hoặc nhập mã. Chủ nhà chọn quyền khách, khóa cửa (không nhận thêm khách), mời một khách về, đóng cửa.
- **Quyền khách:**

| Mức | Khách được |
|---|---|
| Chỉ xem | Đi lại, nói chuyện, câu cá, đánh quái |
| Giúp việc (mặc định) | Thêm tưới, gieo hạt của mình vào luống trống, cắt cỏ dại, chặt cây và đập đá (bình tưới, hạt giống, liềm, rìu, cuốc chim) |
| Như nhà mình | Thêm cuốc đất, gieo, thu hoạch, đặt đồ và mở rương |

- **Của ai về nấy:** đồ khách thu (cá, quặng, nông sản khách hái, sợi cỏ) và kinh nghiệm là của khách. Làng, cây trồng, công trình, thư, tình cảm với dân làng vẫn là của chủ nhà. Khách không mở hộp thư, sổ công đức, đơn hàng, công trình, không mua công trình hay vật nuôi cho chủ, không ngủ giường chủ; dân làng chỉ chào khách, không nhận quà, không mở cảnh tim. Đồ rơi dưới đất của ai người nấy nhặt.
- **Giờ giấc:** ở nhà chủ, khách theo đồng hồ của chủ; thế giới của khách dừng. Về nhà thì giờ ở nhà cộng thêm thời gian đã ở bên chủ (quá 2:00 thì ngất ở nhà như thường).
- **Về nhà an toàn:** bấm "Về nhà"; chủ đi ngủ thì một phút sau khách tự về; mất mạng hay chủ thoát thì khách về ngay, đứng trước cửa nhà mình, không mất gì. Ngất ở làng chủ thì tỉnh ở nhà mình sáng hôm sau.
- **Trên bản đồ:** tên người chơi trên đầu (hai chữ cuối, "Vũ Bá Chiến" hiện "Bá Chiến"; tên mình chữ trắng, hiện khi online, tên người khác chữ vàng); vẫy tay, cười (trang Bạn bè). Dòng "Làng Vĩnh Hy của <tên>" ở đầu màn hình khi đang thăm.
- **Chăm cây hộ:** cây khách gieo hoặc tưới thì luống nhớ tên người giúp (có lưu). Lúc chủ thu hoạch, món chất lượng được thêm một bậc (tối đa vàng) và một phần nông sản được gửi tới hộp thư người giúp vào sáng hôm sau (máy chủ giới hạn 40 phần mỗi ngày mỗi chủ). Gieo cây mới hay thu xong thì luống quên người giúp.

## Gặp nhau ngoài trại (chơi mạng)
Đăng nhập là vào "chợ chung" (`Plaza`). Ra khỏi trại mình (làng, bến ghe, các bãi biển, tiệm, Lăng Ông…) thì những người cũng đang đứng ở cùng vùng sẽ hiện ra. Mỗi người vẫn chơi trong làng của mình, chỉ có hình người là dùng chung. Ở trang trại, trong nhà, chuồng, hầm, mỏ thì không ai thấy ai. Đang làm khách ở nhà người khác thì rời chợ; chủ nhà đang mở cửa vẫn ở chợ.

- **Gặp:** đứng trước mặt người kia bấm X: Kết bạn, Mời sang nhà chơi, Chào. Trang Bạn bè có mục "Quanh đây" làm được những việc này.
- **Kết bạn bằng lời mời:** người kia phải đồng ý (bấm X trước mặt bạn, hoặc nút Đồng ý trong mục "Lời mời kết bạn" ở trang Bạn bè). Từ chối thì lời mời biến mất. Đăng nhập qua ERP không còn tự kết bạn với cả lab; những người đã là bạn trước đây vẫn giữ nguyên.
- **Mời sang nhà:** game mở cửa (nếu chưa mở) rồi gửi mã. Người kia nhận câu hỏi "Sang chơi / Để sau".
- **Kéo lưới rùng (Bãi Nam, 2–4 người):** tấm lưới nằm ở bãi cát ướt phía Tây. Người tới đầu tiên bấm X để trải lưới và làm trưởng đội. Người khác ở Bãi Nam bấm X để vào đội. Khi đủ từ 2 người, trưởng đội bấm X lần nữa để hô kéo: mỗi người chơi một lượt bả trạo (8 nhịp). Mỗi người được `round(tổng nhịp trúng × (1 + 0,25 × (số người − 1)) / số người / 2)` con cá sóng bãi (từ 1 tới 12, chỉ loại dễ) và 80G. Mỗi người kéo một lần mỗi ngày (theo ngày trong game của mình). Trưởng đội rời Bãi Nam thì lưới được thu lại.
- **Việc làng hôm nay (đình, mục "Việc làng hôm nay"):** mỗi ngày thật có một việc (xoay vòng: Lán chợ phiên 80 gỗ, Kè đá 80 đá, Bện lưới 60 xơ cỏ, Mâm cơm 30 nông sản, Chuông đình 40 quặng đồng). Chỉ góp được khi có ít nhất một người chơi khác cũng đang ở làng. Mỗi lần góp tối đa 100 món. Việc xong khi đủ số và có từ 2 người góp; khi đó mỗi người đã góp nhận công một lần (250–350G).

## Mạng lưới Về Làng (nhiệm vụ chung)
Nhóm "Về Làng" (2–8 người) lập hoặc vào ở menu E, trang Bạn bè. Mỗi người chơi trong làng mình; phần góp dồn về máy chủ, không cần online cùng lúc. Bảng ở đình làng, mục "Mạng lưới Về Làng"; bảng Q có nhóm "Nhiệm vụ chung". Không việc nào của mạch truyện cần tới nhóm: chơi một mình offline vẫn xong mọi thứ.

- **Nhiệm vụ tuần** (theo tuần thật, xoay vòng): Lễ Cầu Ngư (300 cá), Rạn đá (500 đá), Lán chợ chung (400 gỗ), Bếp ăn ngày hội (400 nông sản). Mốc 25% / 50% / 100% cho mỗi người đã góp: 200G / 400G / 600G và một diều giấy, mỗi người nhận một lần.
- **Công trình liên làng** (lần lượt, cái sau mở khi cái trước xong; người đã góp nhận 1.000G và một tiện ích):

| Công trình | Cần | Tiện ích |
|---|---|---|
| Đài báo bão | 600 quặng đồng | Mỗi sáng biết thời tiết ngày mai |
| Trạm cứu hộ biển | 1.000 gỗ | Ngất chỉ mất nửa tiền thuốc |
| Ghe cứu hộ | 400 quặng sắt | Ngất trong mỏ chỉ rơi một chồng đồ |

- **Góp:** mỗi lần tối đa 100 món, mỗi ngày tối đa 300 món một nhiệm vụ (máy chủ chặn).
- **Quà gửi nhau:** trang Bạn bè, "Tặng món đang cầm" (cả chồng, tối đa 99; 5 lần một ngày). Quà tới hộp thư sáng hôm sau.
- **Hội Thi Câu Cá liên làng (Thu 10):** cá câu được hôm đó cộng cân nặng (khoảng 0,012 × dài³ gram) cho nhóm; bảng xếp hạng nhóm ở đình.
