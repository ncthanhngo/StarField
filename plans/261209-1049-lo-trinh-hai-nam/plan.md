---
title: "Lộ trình hai năm: tám mùa, tám chương, nội dung mới để người chơi không hết việc trước cuối năm 2"
description: "Kế hoạch màn chơi theo lịch trong game. Một chuỗi 8 chương (mỗi mùa một chương) làm xương sống, cộng nội dung mới có nhịp chậm (chuồng lớn, máy chế biến, cây ăn quả, nhà truyền thống, chợ phiên, dân làng mới, nâng cấp nhà). Có bài test đo ngày sớm nhất có thể xong game."
status: completed
priority: P1
effort: 69h
branch: main
tags: [feature, gameplay, progression, balance]
blockedBy: []
blocks: []
created: 2026-12-09
---

# Lộ trình hai năm

## Kết quả mong muốn

Người chơi chỉ **hết nội dung** sau ít nhất **2 năm trong game** (224 ngày, khoảng 52 giờ chơi thật với 14 phút mỗi ngày).

"Hết nội dung" nghĩa là đã xong cả bốn việc sau:
- xong chương cuối của cốt truyện;
- đủ mọi bộ sưu tập;
- xây và nâng cấp hết công trình;
- đạt 10 tim với mọi dân làng.

Sau đó game vẫn chơi tiếp được (đơn hàng, chợ phiên, mùa vụ), nhưng không còn gì mới để mở.

Chi tiết từng mùa ở [design-lo-trinh-8-mua.md](design-lo-trinh-8-mua.md).

## Chẩn đoán: hiện nay người chơi hết nội dung khi nào

Ước tính cho người chơi bình thường, mỗi ngày làm đủ việc. Số liệu lấy từ `docs/gameplay.md` và `scripts/data/*_db.gd`.

| Trục nội dung | Hiện có | Hết vào khoảng | Vì sao nhanh |
|---|---|---|---|
| Đình làng (5 gian) | 18 gói, quỹ 17.500G | Thu năm 1 | Mọi món đều kiếm được ngay trong năm 1, quỹ tiền cũng vậy |
| Mỏ 100 tầng | 4 trùm, đồ theo rương | Đông năm 1 (plan mỏ tự đặt mốc này) | Không có gì sau tầng 100 |
| Tình bạn | 8 người, 10 tim, sự kiện ở 3/6/9 tim | Hạ năm 1 | 2.500 điểm mỗi người. Nói chuyện + quà rất thích = 100 điểm/ngày, nên chừng 25 ngày là đầy. Làm song song cả 8 người được |
| Kỹ năng | cấp 10 cần 15.000 XP | Hạ–Thu năm 1 | Một con cá cho 10–50 XP. Câu 25 con/ngày thì khoảng 20 ngày là lên cấp 10 Câu cá |
| Cá (43 loài) | theo vùng, mùa, thời tiết, giờ | Đông năm 1 | Mỗi loài có trong ít nhất một mùa của năm 1 |
| Cây trồng (20) | 3 mùa | Thu năm 1 | Mỗi mùa trồng được cả 7 loại |
| Lễ hội | 6 lễ, giải mỗi năm một lần | năm 1 | Năm 2 giống hệt năm 1 |
| Thư | 8 lá cố định, ngày 1–12 | tuần 2 | Sau đó chỉ còn thư nhắc lễ hội |

**Kết luận:** gần như mọi trục xong trong năm 1. Năm 2 không có gì mới. Trong code hiện không có chỗ nào đọc `GameTime.year()` để mở nội dung, chỉ dùng để giới hạn giải lễ hội mỗi năm một lần.

## Nguyên tắc nhịp hai năm

Dùng ba loại khóa. Mỗi khóa phải có lý do trong truyện hoặc trong mùa vụ, không khóa vô cớ.

1. **Khóa lịch (cứng):** chương cốt truyện chỉ mở vào ngày 1 của mùa tương ứng, và chương trước phải xong. Chỉ chuỗi chương dùng khóa này. Đây là thứ **bảo đảm** điều kiện hai năm: chương 8 sớm nhất là Đông năm 2, cảnh kết sớm nhất là Đông 28 năm 2.
2. **Khóa thời gian tự nhiên (mềm):** việc tốn nhiều ngày trong game.
   - Cây ăn quả cần 28 ngày để lớn và chỉ ra quả trong mùa của nó.
   - Máy chế biến làm xong sau 3–14 ngày.
   - Bò và dê cần 10 ngày mới cho sữa.
   - Quà tặng giới hạn 2 lần mỗi tuần mỗi người.
3. **Khóa tích lũy (mềm):** tiền và vật liệu cho công trình lớn (5.000–60.000G). Mức giá đặt sao cho tiền làm ra ở năm 1 chỉ đủ một phần.

Luật kèm theo:
- Mọi lúc phải có **ít nhất 3 mục tiêu đang mở** để người chơi chọn, không có ngày "chờ cho hết mùa".
- Khóa lịch chỉ chặn **nội dung mới**, không chặn việc chơi hằng ngày.
- Mỗi mùa mở ra **một thứ mới nhìn thấy được trên bản đồ** (công trình, người, cửa hàng, vùng đất), theo luật "thấy trước" ở `docs/level-design-spec.md`.

## Quyết định đã chốt (người dùng chọn theo khuyến nghị ngày 2026-12-09)

| # | Câu hỏi | Đã chốt |
|---|---|---|
| 1 | Độ dài mục tiêu | Tối thiểu 2 năm. Người chơi bình thường xong vào Xuân năm 3, khi có cảnh Tết thứ ba |
| 2 | Khóa lịch có được dùng không | Có, nhưng chỉ cho 8 chương cốt truyện |
| 3 | Kết duyên với dân làng | Không làm. Thay bằng sự kiện 10 tim và danh hiệu "tri kỷ" |
| 4 | Đồ hảo hạng (bậc trên vàng, chỉ có khi ủ trong hầm) | Có, chỉ áp dụng cho đồ chế biến |
| 5 | Có giới hạn tặng quà 2 lần/tuần không | Có. Đây là thay đổi cân bằng lớn nhất cho trục tình bạn |
| 6 | Bản lưu cũ đang ở năm 1 | Đọc được. Chương đầu nhận ngay những việc đã làm (đình xong, mỏ đã xuống) |

## Ràng buộc

- Godot 4.7, GDScript, theo mẫu sẵn có: dữ liệu ở `scripts/data/*_db.gd`, trạng thái ở `Progress`/`GameState`, art vẽ bằng code trong `tools/`.
- Bản lưu cũ phải mở được: khóa mới đọc bằng `.get(key, mặc định)`.
- Sau mỗi phase: `$GODOT --headless --path . --quit-after 300` không lỗi, và test gameplay in `RESULT: PASS`.
- Nội dung là sáng tác riêng theo bối cảnh làng quê Việt. Không lấy tên, nhân vật, cốt truyện hay hình ảnh của Stardew Valley. Chỉ dùng chung thể loại và kiểu cơ chế.

## Ngoài phạm vi

- Kết duyên, có con, nhiều người chơi.
- Mỏ vô hạn sau tầng 100.
- Bản đồ trang trại thứ hai.

## Các phase

| # | Phase | Ước lượng | Phụ thuộc | Trạng thái |
|---|---|---|---|---|
| 1 | Hệ chương cốt truyện: `ProgressionDB` (chương, điều kiện, khóa mùa), trang Nhiệm vụ trong sổ tay, thư đầu mùa, **test đo ngày sớm nhất** | 6h | — | completed |
| 2 | Cân bằng lại nội dung có sẵn theo lộ trình: quà 2 lần/tuần, sự kiện 8 và 10 tim, thành tựu năm 2 | 4h | 1 | completed |
| 3 | Chuồng lớn (bò, dê), nâng cấp chuồng gà, vịt | 8h | 1 | completed |
| 4 | Máy chế biến (chum mắm, vò rượu nếp, nồi đường, lò sấy), hầm ủ và đồ hảo hạng | 8h | 3 | completed |
| 5 | Cây ăn quả (6 loại) và tổ ong | 6h | 1 | completed |
| 6 | Nhà truyền thống: 40 cổ vật, nguồn rơi, quà mỗi mốc 10 món | 7h | 1 | completed |
| 7 | Chợ phiên Chủ nhật và bảng đơn hàng ở đình | 6h | 1, 4 | completed |
| 8 | Ba dân làng mới ở năm 2 và chương 5–8 | 10h | 1, 2 | completed |
| 9 | Nâng cấp nhà (bếp nấu ăn, gian thờ, hầm) | 6h | 4 | completed |
| 10 | Bình bầu nông hộ tiêu biểu cuối năm 2, cảnh Tết năm 3, chơi tiếp sau khi kết | 4h | 1–9 | completed |
| 11 | Test, cân bằng kinh tế, cập nhật `docs/gameplay.md` | 4h | 1–10 | completed |

Thứ tự gợi ý: 1 → 2 → (3, 5, 6 song song) → 4 → (7, 9) → 8 → 10 → 11. Phase 1 và 2 tự nó đã đẩy game ra khỏi năm 1, nên làm trước và kiểm bằng test đo nhịp.

## Đã làm (phase 1–2, 2026-12-09)

- `scripts/data/progression_db.gd`: 8 chương. Việc của chương chỉ dùng nội dung đang có, nên game chơi được trọn từ đầu tới cuối ngay bây giờ. Mỗi phase sau **thêm việc của mình vào chương tương ứng** (ví dụ phase 5 thêm "trồng 3 cây ăn quả" vào chương 5) và gắn tiện ích mở khóa khi xong chương.
- `Progress`: mở chương mỗi sáng, kiểm hoàn thành sau mỗi lần kiểm thành tựu, nộp đồ ở đình, lưu/tải. Bản lưu cũ mở được: chương 1 mở ngay, việc đã làm được tính.
- Trang **Nhiệm vụ** trong menu E (`scenes/ui/quest_page.gd`), thư `chapter:N`, lựa chọn **Góp việc làng** ở cửa đình.
- Quà: 2 món/tuần mỗi người, quà sinh nhật tặng thêm. Tình bạn dừng ở 8 tim cho tới cảnh 8 tim, mà cảnh này chỉ có từ năm 2. Có 18 cảnh mới (8 và 10 tim cho 9 người).
- Bốn thành tựu năm 2.
- `tests/progression_test.gd` có 41 kiểm tra, PASS. `tests/gameplay_test.gd` vẫn PASS.

## Đã làm (phase 3, 5, 6, 2026-12-09)

- **Phase 6, nhà truyền thống:** 40 cổ vật có chuyện riêng. Nguồn: ô đất xáo (trang trại, rừng, bãi cát; đào bằng cuốc), rương mỏ, câu cá. Góp ở cửa đình sau chương 5, quà ở mốc 10/20/30/40. Có trang Cổ vật trong Bộ sưu tập. Chương 6 thêm việc "góp 15 cổ vật". Lệch so với thiết kế: chưa có gian phụ riêng trên bản đồ (góp qua cửa đình), quà mốc 10 là tổ ong thay cho công thức máy vì phase 4 chưa làm.
- **Phase 5, cây ăn quả và tổ ong:** 6 cây non ở Tạp Hóa sau chương 4. Cây lớn sau 28 ngày, 1 quả/ngày trong mùa (tối đa 3), mỗi năm tuổi lên một bậc chất lượng. Tổ ong chế tạo được từ đầu, 4 ngày ra mật, thêm mật nhờ cây ăn quả gần. Chương 5 thêm "trồng 3 cây", chương 6 thêm "hái quả đầu tiên" và "đặt 2 tổ ong".
- **Phase 3, chuồng lớn:** bãi đất có biển cạnh cây đa (marker `barn` mới trong `farm_kind.png`, không đổi `SaveGame.LAYOUT` vì ô marker vẫn là cỏ). Xây ở Xưởng Mộc sau chương 2, 3 ngày. Bò, dê ở Trại Gà, tối đa 8 con. Sữa theo độ thương. Nâng cấp chuồng gà (8 ổ) sau chương 1, vịt đẻ trứng vịt, từ năm 2 có lông vịt. Chương 3 thêm "nuôi con bò hoặc dê đầu tiên". Lệch so với thiết kế: bò, dê ở trong chuồng, không ra bãi cỏ.
- Test: `tests/year2_content_test.gd` (85 kiểm tra).

Ngày mở sớm nhất của 8 chương (`ProgressionDB.earliest_days`): 1, 29, 57, 85, 113, 141, 169, 197. Chương 8 mở sớm nhất Đông 1 năm 2. Điểm kết ở phase 10 là Đông 28 năm 2 (ngày 224).

## Đã làm (phase 4, 7, 8, 9, 10, 11, 2026-12-09)

- **Phase 4, máy chế biến:** chum mắm, vò rượu, nồi đường (sau chương 3), lò sấy (mốc 10 cổ vật), máy phô mai (có chuồng lớn), thùng ủ (có hầm). Chỉ đồ ủ trong hầm lên hảo hạng (×2). Chương 4 thêm "làm 10 món chế biến", chương 7 thêm "ủ một món hảo hạng".
- **Phase 9, nâng cấp nhà:** bếp (sau chương 2, 4 món mới), gian thờ + hầm (sau chương 6, cần gỗ lim từ gốc lớn), nhà ngói (sau chương 8).
- **Phase 7:** bảng đơn hàng ở đình (3 đơn/tuần, sau chương 1), chợ phiên Chủ nhật (sau chương 4, chương 5 thêm "bán 4 phiên"), giải lễ hội và câu đố khác từ năm 2.
- **Phase 8:** Thầy Lục (chương 5, sạp thuốc + vị thuốc mỗi mùa), Chị Thoa (chương 7, lò gốm ở bến đò: mua đất sét, đổi cổ vật trùng lấy đồ gốm), Sư Tịnh ở vùng mới Chùa Núi (đường thông khi góp đủ ba việc của chương 7; 3 cá suối, chè Shan, sâm núi, bàn thờ đổi lễ). Mỗi người có cảnh 3/6/8/9/10 tim. Tổng 46 loài cá.
- **Phase 10:** bình bầu sáng cuối Đông từ năm 2 (6 phần điểm, 1–4 bông lúa, bầu lại tới khi đủ 4), cảnh Tết năm 3 (ngày 225) với thư cảm ơn, trang Nhiệm vụ ghi đã xong và điểm bình bầu. Thêm 4 thành tựu (tổng 46).
- **Phase 11:** giữ nguyên giá: máy lời từ +25% (đường thốt nốt) tới ×2,4 (phô mai), ủ thêm tối đa ×2; mốc 300.000G cho điểm "tiền làm ra" ứng với trung bình khoảng 1.300G/ngày trong hai năm. `docs/gameplay.md` và `CLAUDE.md` cập nhật. Ba bộ test PASS.
- Lệch so với thiết kế: Thầy Lục đứng ở sạp ngoài trời, không có nhà riêng; chùa là một vùng ngoài trời, không có phòng bên trong.

## Cách đo nhịp (phase 1)

Đã làm trong `tests/progression_test.gd`. Bài test đọc `ProgressionDB` (mỗi mốc có `min_season`, `requires` và số ngày tối thiểu nếu là việc tốn ngày như cây ăn quả hay máy ủ), rồi tính **đường găng**: ngày sớm nhất có thể đạt từng mốc nếu chơi tối ưu.

Test đạt khi:
- ngày sớm nhất có thể xong mốc cuối ≥ 224 (Đông 28 năm 2);
- không mùa nào có ít hơn 3 mục tiêu đang mở;
- không có mốc nào tự chặn chính nó (phụ thuộc vòng).

Sau đó chơi thử thật hai lượt nhanh (chuyển ngày bằng lệnh debug) để soát cảm giác.

## Tiêu chí hoàn thành

1. `pacing_test` in `RESULT: PASS`. Mốc "Bình bầu" sớm nhất là Đông 28 năm 2.
2. Bảng chẩn đoán làm lại sau khi xong: không trục nào hết trước Xuân năm 2. Ít nhất 4 trục kéo dài tới Thu năm 2 trở đi.
3. Mỗi mùa trong 8 mùa mở ra ít nhất một thứ mới nhìn thấy được trên bản đồ, và có thư báo vào sáng ngày 1.
4. Sổ tay (K) có trang Nhiệm vụ: chương hiện tại, các việc còn lại, mục tiêu phụ đang mở.
5. Bản lưu năm 1 cũ tải lên không lỗi và được ghi nhận đúng các mốc đã đạt.
6. Sau cảnh kết vẫn chơi tiếp được. Đơn hàng và chợ phiên vẫn chạy.

## Rủi ro chính

- **Khóa lịch gây khó chịu** nếu người chơi xong việc sớm rồi phải chờ. Cách giảm: mỗi mùa luôn có mục tiêu phụ không khóa lịch (đơn hàng, bộ sưu tập, công trình), và test kiểm điều này.
- **Thời lượng 52 giờ** khá dài cho game nội bộ. Nếu muốn ngắn hơn, hạ số phút mỗi ngày thay vì cắt số mùa.
- **Art:** khoảng 60 icon mới, 4 công trình, 3 nhân vật, 6 cây ăn quả. Vẽ theo bảng tham số như các plan trước.
- **Kinh tế:** thêm máy chế biến làm tiền tăng nhanh ở năm 2. Phải cân lại giá công trình ở phase 11.
