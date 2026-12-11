# Level Design Spec: Nông Trại Bến Sông

Chuẩn bố cục, luồng di chuyển và nhịp chơi. Tọa độ tính bằng ô 16 px, lấy từ ảnh bố cục `assets/maps/farm_kind.png` / `farm_height.png` (`FarmLayout`); cây và trang trí rải theo seed `20261205`. Đi cùng `docs/art-bible.md` (hình ảnh) và `docs/gameplay.md` (luật chơi).

Hằng số thiết kế:
- Bản đồ trang trại 96×56 ô. Một màn hình là 40×22 ô, nên trang trại rộng khoảng **2,4×2,5 màn hình**.
- Người chơi đi 80 px/s = **5 ô/giây** (60% khi kiệt sức).
- Một ngày từ 6:00 đến 2:00 = 120 nhịp × 7 s, khoảng **14 phút thật**. 10 phút trong game = 7 s thật, tức đi được khoảng 35 ô.
- Thể lực 500. Cuốc, tưới, rìu, cuốc chim mỗi nhát 10; cỏ dại 5; liềm miễn phí.

---

## 1. Triết lý thiết kế

### 1.1 Bốn luật cốt lõi

1. **Đường đất là xương sống.** Mọi đích quan trọng (cửa, cổng, cầu, lối ra) nằm trên hoặc ngay cạnh đường đất rộng 2 ô. Người chơi bám theo đường đất thì không bao giờ lạc.
2. **Nước chia vùng, cầu nối vùng.** Sông và suối là đường viền tự nhiên giữa các vùng chức năng. Mỗi cây cầu là một "cửa" giữa hai vùng, có đèn ở đầu cầu làm mốc ban đêm.
3. **Mỗi màn hình có một điểm neo.** Ở bất kỳ vị trí camera nào, khung 40×22 ô phải chứa ít nhất một cột mốc nhận ra ngay (nhà, cây đa, nhà kính, vách đá + hang, chuồng gà đỏ, cầu có đèn). Đứng giữa một bãi cỏ trống mà không thấy cột mốc nào là lỗi bố cục.
4. **Vật cản là câu hỏi, không phải bức tường.** Vật cản chặn đường đi phải cho người chơi biết cần gì để vượt (gợi ý công cụ trong `prompt_text`), và luôn có đường vòng tới các chức năng cốt lõi của ngày.

### 1.2 Dẫn mắt người chơi (thứ tự khám phá)

```
            nhà kính đổ nát (bờ trên, bên trái)
                      ▲
Lối ra Rừng ◄─ tảng đá ─ cầu ─ đảo trống ─ cầu ─ Nhà + giếng, thùng bán, hộp thư ─ cầu ─► bậc Đông ─► Lối ra Làng
       ▲                                         │                                  │  ├─► bậc thang lên: hang (tảng đá)
 lối lên: lô chuồng bò (góc Tây Bắc)             ▼ cầu                              │  └─► bậc thang xuống: chuồng gà
                                           Đảo ruộng: đất đã dọn
                                                 ▼ bậc thang
                                        Bãi cát, cầu tàu, thuyền
```

Mỗi bước đều **nhìn thấy được trước khi tới**: đứng ở cửa nhà thấy đường chính, hồ và cầu xuống đảo ruộng, nhà kính phía trên bên trái; từ cầu sông Đông thấy cây đa, bậc thang lên hang và bậc thang xuống chuồng gà. Khi thêm hoặc dời công trình, phải giữ chuỗi "thấy trước" này.

### 1.3 Nhịp mở khóa không gian

| Cấp | Rào cản | Cách vượt | Ví dụ hiện có |
|---|---|---|---|
| 0, tự do | đường đất, cầu | đi bộ | toàn bộ đường làng |
| 1, tốn thể lực | cỏ dại, cành khô, đá nhỏ, cây non | công cụ khởi đầu, 5–50 thể lực | khắp bãi cỏ |
| 2, tốn cả buổi | tảng đá lớn (8 nhát = 80 thể lực) | cuốc chim thường | tảng đá cửa hang `(50,7)`, tảng đá cổng Rừng `(2,20)` |
| 3, cần nâng cấp | gốc cây lớn (`min_power 2`) | Rìu đồng | `(18,23)` trên đảo trống, `(5,24)`, `(58,10)` |
| 4, cần tiền/vé | đò, thang máy mỏ | vàng, tiến độ | Bến Đò → Cồn |

Luật:
- Ngày 1 phải vào được **mọi vùng có chức năng cốt lõi** (đất trồng, nước, cửa hàng trong làng, thùng bán, giường) mà không cần vượt rào cản cấp 2 trở lên.
- Rào cản cấp 2 chỉ chặn **nội dung phụ** (hang, rừng) và làm "mục tiêu buổi chiều" của ngày 1–2.
- Rào cản cấp 3 chỉ chặn **đất thưởng** (một góc đất, một lối tắt), không bao giờ chặn lối duy nhất.
- Không có ô nào bị kẹt: từ mọi ô đi được phải về tới giường. Không được đặt vật cản khiến người chơi phải chặt/đập mới ra được (thường xảy ra khi rải cây ngẫu nhiên cạnh hàng rào hoặc mép nước).

---

## 2. Bản đồ trang trại theo vùng

### 2.0 Sửa bố cục bằng ảnh

Bố cục nằm trong hai ảnh PNG 64×44, mỗi pixel một ô (`scripts/data/farm_layout.gd`):

- `farm_kind.png`: màu = loại ô. Cỏ `#50a050`, rừng (chặn, không chặt) `#1e5a28`, nước `#3070d0`, cát `#e8d088`, đường `#c08040`, bậc thang `#909090`, cầu `#8a5a2a`, đất đã dọn `#c8a070`, bãi gà `#b0d070`. Pixel màu đánh dấu (danh sách `FarmLayout.MARKERS`) là vị trí công trình; ô đó lấy loại của các ô xung quanh.
- `farm_height.png`: đen / xám đậm / xám nhạt / trắng = bậc 0/1/2/3 (`FarmLayout.MAX_HEIGHT`). Dưới mỗi ô cao hơn có 2 hàng vách đá mỗi bậc (`FACE_ROWS`); dưới nước thì thành thác; bậc thang cắt qua vách. Hai ô đi được khác bậc thì ngăn bằng tường mỏng. Đường vách trong ảnh bố cục chạy liền một hàng (gờ đất nối dài, ảnh vách vẽ mép mềm và bo hai đầu); sông và kênh vẽ theo đường cong mượt (spline) nên uốn khúc, không đi theo hình chữ nhật.
- Đường đất (mọi vùng dựng từ ảnh): rộng 2 ô và uốn lượn. Đổi hàng hoặc cột sau vài ô, bẻ góc bằng bậc chéo thay vì góc vuông, có nhánh ngắn rẽ lên từng cửa nhà. Chỉ đi thẳng ở cầu (cầu luôn vuông góc với dòng nước), ở bậc thang, và ở khe hẹp giữa hai nhà. Vách giữa hai bậc có thể gợn theo bậc 1 ô để đường bám theo.

Sau khi sửa ảnh: `--import`, rồi `tools/generate_art.gd` (vẽ lại `farm_terrain.png`: bờ nước, vách, thác, cát, đường), rồi chạy test. Đổi bố cục thì tăng `SaveGame.LAYOUT`.

Sơ đồ (mỗi ký tự khoảng 2 ô), dựng theo ảnh mẫu của chủ dự án (sông rộng, các đảo nối bằng cầu):

```
cột 0      7   12   23   31   35  41  46 51   58     63
    ┌ rừng ═════════════════════════════ thác ═ rừng (bậc 3) ┐ bậc 2 (hàng 0–4)
    │[CHUỒNG BÒ]  ~  NHÀ KÍNH(23,13)       ~~ [HANG](51,7)●   │ bậc 2: cao nguyên Đông Bắc
    │ ←cửa Tây    ~ ~~~~~~~~~~ ~  NHÀ(31,19)○ ~  ▓ vách ▓ bậc thang
    │             ~ đảo trống  ~             ~   🌳đa(58,18)  │ bậc 1
    │●(2,20) Rừng ◄═ cầu ═ cầu ═ đường chính ═ cầu ══════════► Làng (63,20)
    │ bụi         ~ ~~~~~~~~~~ ~~~ hồ ~ cầu ~~~ ~ ▓ vách ▓ bậc thang
    │ đồng cỏ     ~            ĐẢO RUỘNG    ~  [CHUỒNG GÀ](55,31)→ │ bậc 0
    │ ▓▓ vách ▓▓ thác ▓▓▓▓▓▓▓ bậc thang ▓▓ thác  ┌BÃI GÀ┐           │
    │ ░ vũng ░ cầu ░░░░░░░ cầu tàu ░░░░░░ cầu ░░░░ bãi cát ░░░░░░░│
    │ ~~~~~~~~~~~~~~~~~~~~ biển ~ thuyền(33,41) ~~~~~~~~~~~~~~~~~~ │
```
`═` đường · `▓` vách đá · `~` sông/biển · `●` tảng đá lớn · `○` giếng

### 2.1 Sân nhà (bán đảo nhà, bậc 1): điểm xuất phát

- **Mục đích:** ngủ, lưu game, bán hàng, nhận thư. Mọi ngày bắt đầu và kết thúc ở đây.
- **Hình:** nhà gỗ nhỏ mái đỏ 104×104 px (`tools/farmhouse_art.gd`), quay mặt Nam, cửa ở marker `house` (31,19), giữa vườn cây nối liền bờ nhà kính.
- **Vào/ra:** ra khỏi nhà thì đứng trên bậc đá trước cửa (`home_spot`). Sân trước cửa (`MapBuilder.house_yard`, 9×3 ô) không có cây, đá, bụi hay cỏ dại lúc đầu. Đường chính hàng 20–21 chạy ngay trước sân; cầu gỗ dài cột 31–32 bắc qua hồ xuống đảo ruộng.
- **Tương tác chính:** hộp thư (28,19), thùng bán (34,19), giếng (35,16).
- **Chuẩn:** thùng bán phải nằm trên đường từ chỗ trồng về giường. Hiện đạt.

### 2.2 Ba công trình, đất trồng

- **Chỉ ba công trình**, mỗi cái một dáng, một góc và một hướng cửa: nhà chính (giữa, cửa Nam), chuồng bò (góc Tây Bắc, cửa đôi ở đầu hồi phía Tây), chuồng gà (góc Đông Nam, bậc thấp nhất, cửa ở đầu hồi phía Đông). Chuồng gà và chuồng bò vẽ góc nhìn chéo (`tools/farm_building_art.gd`); marker của chúng là chân sprite, cửa và thân tính từ đó (`FarmStructures.COOP_*`, `BARN_*`).
- **Chuồng bò** (7,12) dưới chân vách Tây Bắc: lô đất dưới tường cùng phần dưới mái giữ trống tới khi xây (chương 2); lối đi hàng 12 vòng sang cửa hồi phía Tây, cột 10 xuống đường chính.
- **Chuồng gà** (55,31) trên bãi cỏ thấp Đông Nam, đứng trên cạnh trên của bãi rào (48,31) 13×6; cửa gà ở đầu Tây mặt trước mở thẳng xuống bãi. Người xuống bậc thang cột 45–46 rồi theo lối hàng 26, cột 59 tới cửa hồi phía Đông.
- **Nhà kính** (23,13) đổ nát lúc đầu (`greenhouse_ruin.png`), sửa ở Xưởng Mộc.
- **Không có vườn rào.** Mọi ô cỏ trống đều cuốc được (cả trên các đảo); chỉ mảnh đất (27,27) 4×5 trên đảo ruộng là đã dọn. Phần còn lại: 28% cỏ dại, 9% đá nhỏ, 10% cành khô, 1,5% khúc gỗ, 8% cây chặt được.
- **Chuẩn:** hang, nhà và chuồng gà ở ba bậc khác nhau (test kiểm); ba công trình ở ba góc khác nhau của bản đồ.

### 2.3 Nước

- **Hình:** nước, bờ đất, thác, bọt, nước nông vẽ bằng pixel vào `assets/sprites/farm_terrain.png` (`tools/farm_terrain_art.gd`), không dùng tile vuông. Mép nước mềm (nội suy + nhiễu), bờ nhìn từ phía Nam có vách đất 5 px; bờ giáp cát thì không có vách.
- **Sông Tây** (rộng 3 ô, quanh cột 12–14) chảy ra từ chân vách, đổ thác xuống bãi cát rồi ra biển. **Sông Đông** (rộng 3 ô) đổ thác từ rừng ở cột 46–48, chảy chéo về Tây Nam tới cột 40–42, đổ thác lần nữa xuống bãi cát. Các nhánh: dưới bờ nhà kính (hàng 15–16), phía Đông đảo trống (cột 24–25), dưới đảo trống (hàng 27–28), hồ dưới nhà (hàng 22–25). Ô nước có độ cao > 0 là `creek_cells`: đóng băng mùa Đông, có lá súng.
- **Đảo:** phần đất bị nước cắt rời (không tính cầu) và không chạm mép bản đồ, nếu nhỏ hơn `FarmTerrain.ISLET_MAX` ô, là mỏm đá câu cá (`islands`: không cuốc, có vỏ sò). Các đảo lớn (đảo trống, đảo ruộng) là đất trồng bình thường.
- **Biển** phía Nam: không đóng băng. Bãi cát nhận vỏ sò; hai vũng nước trên bãi phía Tây; cầu tàu (31–32, 37–41) có thuyền ra Hòn Đảo Xa.
- **Câu cá:** chỉ ô nước có 4 phía đều là nước mới tính là `fishable`.

### 2.4 Hang, cảnh vật

- **Hang** (51,7) ở vách rừng trên cao nguyên Đông Bắc (bậc 2), tảng đá lớn (50,7) chắn cửa (rào cản cấp 2); lên bằng bậc thang cột 55–56. Cửa hang có đèn (`glows`).
- **Cây đa** (58,18) ở bậc giữa phía Đông, cạnh đường chính. Hải đăng ở Hòn Đảo Xa (`sea_isle_area.gd`), cối xay nước ở bến đò (`ferry_area.gd`); trang trại không có cửa hàng, cối xay gió, tháp canh hay nhà hàng xóm.
- Gốc cây lớn (5,24), (18,23), (58,10), (36,10), (45,32); tảng đá trên bãi cát (21,33).

### 2.5 Lối ra

- **Làng:** mép Đông, cuối đường chính (marker `exit_town` (63,20)).
- **Rừng:** mép Tây (marker `exit_forest` (0,20)), lối kẹp giữa hai dải bụi rậm, tảng đá (2,20) chắn. Trong Rừng, đường mòn vào từ mép Đông.
- **Chuẩn:** mỗi lối ra có đường tới mép, biển gỗ và gợi ý chữ. Test: lúc đầu từ nhà không đi tới được lối Rừng và cửa hang; đập đá xong thì đi được; mọi cửa công trình đều đi tới được.

### 2.6 Cây và trang trí

- Ô rừng: 60% có cây, không chặt được. Ô cỏ: 8% cây chặt được (tán không đè công trình/đường, không chạm mảnh đất đã dọn và sân trước nhà).
- Trang trí nhỏ (hoa, bụi, đá, cành) chỉ trên ô cỏ, không trên cát, đường, nước hay vách.

### 2.7 Điểm chuyển bản đồ

| Từ trang trại | Tới | Kiểu chuyển | Vị trí |
|---|---|---|---|
| Cửa nhà | Trong nhà | bấm X, mờ màn hình | `(31,19)` |
| Cửa nhà kính (sau khi sửa) | Trong nhà kính | bấm X | `(23,13)` |
| Cửa chuồng gà (hồi Đông) | Trong chuồng | bấm X | chân `(55,31)` |
| Cửa chuồng bò (hồi Tây, sau khi xây) | Trong chuồng | bấm X | chân `(7,12)` |
| Cửa hang | Mỏ tầng 1 | bấm X | `(51,7)` |
| Mép Tây | Rừng Thông | đi vào vùng | hàng 20–21 |
| Mép Đông | Làng Vĩnh Hy | đi vào vùng | hàng 20–21 |
| (Làng) lối Nam | Bến Đò → đò → Cồn | đi bộ, trả vàng | `ferry_area.gd` |
| (Làng) trạm xe buýt cổng Tây | Thị trấn Long Hải | bấm X, trả vàng, mờ màn hình | town `(4,9)`, xuống xe `(4,10)` |

Luật chuyển vùng:
- **Cửa công trình** = bấm X (`needs_interact`). **Lối ra bản đồ** = đi vào vùng. Không trộn hai kiểu.
- Điểm xuất hiện lại (`return_spot`) phải cách vùng kích hoạt ≥ 1 ô để không bị chuyển ngược lại ngay.
- Hướng ra khớp với hướng vào: đi ra mép Tây của trang trại thì xuất hiện ở mép Đông của Rừng.
- Mỗi vùng phụ có đúng **một** chủ đề thị giác và một cột mốc: Rừng có thác + hồ; Làng có đình; Bến Đò có cầu tàu + đò; Cồn có miếu; Mỏ có thang/thang máy.

---

## 3. Phân bổ tài nguyên và nhịp chơi ngày đầu

### 3.1 Hành trang khởi đầu

500 vàng, 15 hạt củ cải (3 ngày), năm công cụ cơ bản (cuốc, bình tưới, rìu, cuốc chim, liềm), túi 12 ô, 500 thể lực. Cần câu đến theo thư ngày 5.

### 3.2 Ngân sách thể lực ngày 1

| Việc | Số lần | Thể lực |
|---|---|---|
| Cuốc 15 ô | 15 | 150 |
| Tưới 15 ô | 15 | 150 |
| **Còn lại cho dọn dẹp** | | **200**, khoảng 20 nhát rìu/cuốc chim, hoặc 40 lần cắt cỏ dại bằng cuốc (liềm miễn phí) |

Kết luận thiết kế:
- 20 ô đã dọn sẵn đủ cho phần lớn 15 hạt: người chơi trồng được ngay, rồi tự chọn chỗ dọn thêm khi mua hạt.
- 200 thể lực còn lại đủ cho **một** trong ba mục tiêu: đập tảng đá cửa hang (80), chặt 1–2 cây lớn (100/cây), hoặc dọn ~10 đá nhỏ + ~10 cành khô (khoảng 30 nhát). **Chuẩn:** vật liệu dọn quanh nhà ngày 1 (đá, gỗ) phải đủ cho ít nhất một công thức chế tạo rẻ nhất (`craft_db.gd`), để buổi chiều có thứ để làm. Kiểm tra lại khi đổi công thức.

### 3.3 Vòng lặp một ngày (mục tiêu)

| Giờ game | Thời gian thật | Hoạt động | Vùng |
|---|---|---|---|
| 6:00–7:30 | ~1 phút | ra hiên, đọc thư, đi tới chỗ trồng (khoảng 8 ô ≈ 2 s) | Sân nhà → đất trồng |
| 7:30–10:00 | ~2 phút | cuốc, gieo, tưới; múc nước ở giếng | Đất trồng |
| 10:00–13:00 | ~2 phút | chặt cây, dọn cỏ/đá/cành để lấy vật liệu và mở thêm đất | Bậc giữa |
| 13:00–17:00 | ~3 phút | ra làng mua hạt; cây đa; hoặc đập tảng đá cửa hang | Làng / Tây Bắc |
| 17:00–20:00 | ~2 phút | câu cá ở suối, hồ hoặc cầu tàu (nắng vàng, đẹp nhất) | Suối / Biển |
| 20:00–24:00 | ~3 phút | bỏ đồ vào thùng bán, về ngủ | Sân nhà |

Luật khoảng cách (đo bằng số ô đi bộ theo đường):
- Giường → đất trồng ≤ 45 ô (~9 s). Hiện khoảng 8 ô tới mảnh đã dọn.
- Đất trồng → nguồn nước ≤ 8 ô. Hiện: hồ dưới nhà ~2 ô (đạt), giếng ~12 ô.
- Đất trồng → thùng bán ≤ 30 ô. Hiện ~10 ô, đạt.
- Nhà → lối ra Làng ≤ 60 ô (~12 s, kịp ra tiệm trước giờ đóng). Hiện ~33 ô theo đường chính (đạt).
- Mọi vị trí → giường ≤ 120 ô (~24 s, khoảng 30 phút game), để người chơi quyết định về ngủ lúc 1:00 vẫn kịp.

### 3.4 Mật độ tài nguyên theo vùng (hiện có, dùng làm chuẩn)

| Vùng | Cỏ dại | Đá nhỏ | Cành khô | Gốc/khúc gỗ | Cây chặt được | Mọc lại |
|---|---|---|---|---|---|---|
| Bãi cỏ trang trại (ngoài mảnh đã dọn và sân trước nhà) | 22% | 9% | 8% | 1,5% | 8% | cỏ lan; đất bỏ không 3 ngày thành cỏ |
| Ven đường | 12% | | | | | |
| Rừng | | | | | nhiều | 50% mỗi cây đã chặt, mỗi đêm |
| Mỏ tầng N | | 12 + N hòn | | | | làm mới khi vào lại |

Luật:
- **Tài nguyên trang trại không mọc lại**, chỉ có cỏ dại lan. Vật liệu dài hạn đến từ Rừng và Mỏ. Đây là lý do để người chơi rời trang trại.
- Không rải tài nguyên lên: đường đất, ô cửa và ô trước cửa, ô bờ cạnh cầu, ô đầu cầu, 3×3 quanh giếng/thùng bán/hộp thư.
- Phần thưởng tăng theo khoảng cách từ nhà: gần nhà là đá/gỗ vụn, Bãi Đông có tảng đá + hang, xa hơn (Rừng/Mỏ) có quặng và cây lớn mọc lại.

---

## 4. Checklist rà soát đồng nhất

Chạy khi sửa bố cục hoặc thêm vùng. Mỗi mục gồm **cách kiểm** và **cách sửa**.

### A. Luồng và khả năng đi lại
- [ ] **Không kẹt:** từ mọi ô đi được (sau khi rải tài nguyên) đều tìm được đường về `home_spot` mà không phải phá gì. *Kiểm:* BFS trên lưới va chạm trong `tests/gameplay_test.gd` (chưa có, nên thêm). *Sửa:* thêm ô cấm rải vào `_blocked`.
- [ ] Chức năng cốt lõi (đất trồng, nước, thùng bán, lối ra Làng, giường) đi tới được ngày 1 mà không cần phá rào cấp ≥ 2. *Kiểm:* BFS như trên, coi tảng đá và gốc lớn là tường.
- [ ] Mọi cửa và lối ra nằm trên đường 2 ô, có ô trống phía trước. *Sửa:* vẽ đường tới cửa trong `farm_kind.png`.
- [ ] Rào cản cấp 2–3 chặn đúng thứ cần chặn: thử đi vòng; nếu vòng được thì chặn hai bên hoặc dời đi.
- [ ] `return_spot` cách vùng kích hoạt ≥ 1 ô; hướng ra khớp hướng vào.

### B. Đọc bản đồ
- [ ] Mỗi khung 40×22 ô có ≥ 1 cột mốc. *Kiểm:* dịch camera theo bước 20×11 ô, chụp màn hình từng khung.
- [ ] Từ mỗi đích nhìn thấy đích tiếp theo trong chuỗi 1.2.
- [ ] Mỗi cầu có đèn ở đầu cầu; mỗi lối ra có biển gỗ và gợi ý chữ.
- [ ] Vùng phụ có đúng một chủ đề và một cột mốc.

### C. Tài nguyên và nhịp chơi
- [ ] Không có tài nguyên trên đường đất, ô trước cửa, đầu cầu, ô bờ cạnh cầu.
- [ ] Mật độ mỗi vùng khớp bảng 3.4; khi đổi hằng (`GARDEN_*`, `MEADOW_WEEDS`) thì cập nhật bảng.
- [ ] Ngân sách thể lực ngày 1 (bảng 3.2) vẫn còn ≥ 150 cho dọn dẹp sau khi trồng hết hạt khởi đầu.
- [ ] Khoảng cách 3.3 đạt chuẩn (đo bằng số ô trên đường).
- [ ] Ô bờ câu cá trống đủ (2 trên mỗi 8 ô bờ gần cầu).

### D. Khớp với Art Bible
- [ ] Kích thước công trình đúng thứ bậc (nhà > nhà kính > chuồng gà); footprint va chạm khớp sprite.
- [ ] Không có cây 80×96 ở trong trang trại; cây cột mốc ≤ 1 mỗi bản đồ.
- [ ] Đá trên trang trại dùng dải đá ấm (`tools/art_palette.gd`), đá trong hang dùng dải hang.
- [ ] Đêm: mỗi công trình có cửa sổ/đèn, mỗi cầu và lối ra có nguồn sáng.

### Các lệch đã phát hiện khi viết tài liệu này

| # | Lệch | Vị trí | Hướng sửa |
|---|---|---|---|
| ✅ L1 | Cồn giữa sông chỉ dày 1–2 hàng đất | `FarmTerrain._find_islands` | đã chuyển thành bến câu + vỏ sò |
| ✅ L2 | Tảng đá đường Rừng không chặn được gì | marker `boulder` cạnh `exit_forest` | đã thành cổng: tảng đá + bụi rậm, có test |
| ✅ L3 | Gốc cây lớn sát đầu cầu suối Đông | marker `stump` | bố cục mới đã dời |
| L4 | Lau sậy 45% ô bờ có thể chiếm chỗ đứng câu gần cầu | `MapBuilder._scatter_small_decor` | bỏ lau trong bán kính 6 ô quanh cầu, hoặc giảm tỉ lệ còn 30% |
| ✅ L5 | Nhà kính/chuồng gà nhỏ hơn cánh nhà chính | `tools/world_art.gd` | đã phóng to, cửa giữ nguyên ô |
| L6 | Chưa có test BFS "không kẹt" toàn bản đồ (mới có kiểm tra đường tới từng cửa) | `tests/gameplay_test.gd` | thêm test (A1) |

---

## Quyết định đã chốt (12/2026)

1. Rừng bị khóa sau tảng đá cổng (cấp 2, chỉ cần cuốc chim thường).
2. Cồn giữa sông là bến câu, không phải đất trồng.
3. Nhà kính và chuồng gà được phóng to; ô cửa (`GREENHOUSE_DOOR`, `COOP_DOOR`) giữ nguyên nên bản lưu cũ không bị ảnh hưởng.
