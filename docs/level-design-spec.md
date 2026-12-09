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
Đất đã dọn + giếng ◄─ Nhà (giữa bậc giữa) ─► thùng bán, hộp thư
      │                      │
      │   nhà kính đổ nát ◄──┤ (Tây Bắc, cạnh hồ)
      ▼                      ▼
 cầu suối ─► lối ra Rừng   đường chính ─► bậc thang ─► Cao nguyên: chuồng gà
 (tảng đá)                   │
                             ├─► bậc thang ─► Bãi cỏ thấp: lô chuồng bò ─► Lối ra Đông: Làng
                             └─► bậc thang ─► Bãi cát, cầu tàu, thuyền
```

Mỗi bước đều **nhìn thấy được trước khi tới**: đứng ở cửa nhà thấy mảnh đất đã dọn và đường chính ngay dưới; từ đường chính thấy chuồng gà trên cao nguyên và bậc thang xuống bãi cỏ thấp. Khi thêm hoặc dời công trình, phải giữ chuỗi "thấy trước" này.

### 1.3 Nhịp mở khóa không gian

| Cấp | Rào cản | Cách vượt | Ví dụ hiện có |
|---|---|---|---|
| 0, tự do | đường đất, cầu | đi bộ | toàn bộ đường làng |
| 1, tốn thể lực | cỏ dại, cành khô, đá nhỏ, cây non | công cụ khởi đầu, 5–50 thể lực | khắp bãi cỏ |
| 2, tốn cả buổi | tảng đá lớn (8 nhát = 80 thể lực) | cuốc chim thường | tảng đá cửa hang `(67,5)`, tảng đá cổng Rừng `(72,41)` |
| 3, cần nâng cấp | gốc cây lớn (`min_power 2`) | Rìu đồng | `(45,6)` cạnh nhà, `(8,19)`, `(55,21)` |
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
- `farm_height.png`: xám đen/giữa/trắng = bậc 0/1/2. Dưới mỗi ô cao hơn có 2 hàng vách đá (`FACE_ROWS`); bậc thang cắt qua vách. Hai ô đi được khác bậc thì ngăn bằng tường mỏng.

Sau khi sửa ảnh: `--import`, rồi `tools/generate_art.gd` (vẽ lại `farm_terrain.png`: bờ nước, vách, thác, cát, đường), rồi chạy test. Đổi bố cục thì tăng `SaveGame.LAYOUT`.

Sơ đồ (mỗi ký tự khoảng 2 ô):

```
cột 0      10  13     24       33      44   50      63
    ┌ rừng ═══ thác ════════ rừng ════════╗ rừng ══════════┐ bậc 2 (hàng 0–4; Đông 0–14)
    │ ▓ vách ▓▓[HANG](10,7)●▓▓▓▓▓▓▓▓▓▓▓▓▓▓║ [CHUỒNG GÀ](50,8)→cửa Đông
    │      │  ~hồ~  NHÀ KÍNH đổ nát(24,12) ║ ┌BÃI GÀ┐      │
    │      │  │suối│           ○giếng NHÀ(33,19)  ▓▓ vách ▓▓ bậc thang
    │●(2,22) lối ra Rừng ◄═ cầu ═══ đường chính ═════════╗          bậc 1
    │ bụi  │  │suối│  ┌đất dọn┐          🌳đa   ▓ bậc thang
    │      │  │suối│  └(25,25)┘                ║ cửa Tây←[CHUỒNG BÒ](54,34)
    │ ▓▓▓▓ vách ▓ thác ▓▓▓▓▓ bậc thang ▓▓▓▓▓▓▓ ╚══ đường ══► Làng (63,36)  bậc 0
    │ ░░ bãi cát ░ cầu ░░░░░░ cầu tàu ░░ thuyền(32,41) ░░░░░░░░░░░░░░
```
`═` đường · `▓` vách đá · `●` tảng đá lớn · `○` giếng

### 2.1 Sân nhà (giữa bậc giữa): điểm xuất phát

- **Mục đích:** ngủ, lưu game, bán hàng, nhận thư. Mọi ngày bắt đầu và kết thúc ở đây.
- **Hình:** nhà gỗ nhỏ mái đỏ 104×104 px (`tools/farmhouse_art.gd`), quay mặt Nam, cửa ở marker `house` (33,19), giữa bản đồ.
- **Vào/ra:** ra khỏi nhà thì đứng trên bậc đá trước cửa (`home_spot`). Sân trước cửa (`MapBuilder.house_yard`, 9×3 ô) không có cây, đá, bụi hay cỏ dại lúc đầu. Lối cột 33 xuống đường chính hàng 22–23.
- **Tương tác chính:** hộp thư (31,20), thùng bán (36,20), giếng (28,18).
- **Chuẩn:** thùng bán phải nằm trên đường từ chỗ trồng về giường. Hiện đạt.

### 2.2 Ba công trình, đất trồng

- **Chỉ ba công trình**, mỗi cái một dáng và một hướng cửa: nhà chính (cửa Nam), chuồng gà (cửa ở đầu hồi phía Đông), chuồng bò (cửa đôi ở đầu hồi phía Tây). Chuồng gà và chuồng bò vẽ góc nhìn chéo (`tools/farm_building_art.gd`); marker của chúng là chân sprite, cửa và thân tính từ đó (`FarmStructures.COOP_*`, `BARN_*`).
- **Chuồng gà** (50,8) trên cao nguyên Đông Bắc (bậc 2), đứng trên cạnh trên của bãi rào (45,8) 9×5; cửa gà ở đầu Tây mặt trước mở thẳng xuống bãi. Người lên bằng bậc thang cột 55 rồi vào cửa hồi phía Đông.
- **Chuồng bò** (54,34) trên bãi cỏ thấp Đông Nam (bậc 0): lô đất 9×2 dưới tường cùng phần dưới mái giữ trống tới khi xây (chương 2); cửa đôi quay ra lối đi cột 45–46.
- **Nhà kính** (24,12) đổ nát lúc đầu (`greenhouse_ruin.png`), sửa ở Xưởng Mộc.
- **Không có vườn rào.** Mọi ô cỏ trống đều cuốc được; chỉ mảnh đất (25,25) 5×4 dưới đường trước nhà là đã dọn. Phần còn lại: 22% cỏ dại, 9% đá nhỏ, 8% cành khô, 1,5% khúc gỗ, 8% cây chặt được.
- **Chuẩn:** ba công trình ở ba bậc khác nhau (test kiểm); không công trình nào cùng hàng ngang với nhà.

### 2.3 Nước

- **Hình:** nước, bờ đất, thác, bọt, nước nông vẽ bằng pixel vào `assets/sprites/farm_terrain.png` (`tools/farm_terrain_art.gd`), không dùng tile vuông. Mép nước mềm (nội suy + nhiễu), bờ nhìn từ phía Nam có vách đất 5 px; bờ giáp cát thì không có vách.
- **Suối** (cột 13–15) đổ thác từ đồi xuống hồ (12,8) 4×4 rồi chảy ra biển; cầu gỗ ở đường chính và một cầu nhỏ trên bãi cát. Suối và hồ (ô nước có độ cao > 0) là `creek_cells`: đóng băng mùa Đông, có lá súng.
- **Biển** phía Nam: không đóng băng. Bãi cát nhận vỏ sò; cầu tàu (30–31, 38–41) có thuyền ra Hòn Đảo Xa.
- **Câu cá:** chỉ ô nước có 4 phía đều là nước mới tính là `fishable`.

### 2.4 Hang, cảnh vật

- **Hang** (10,7) ở vách Tây Bắc, tảng đá lớn (9,7) chắn cửa (rào cản cấp 2). Cửa hang có đèn (`glows`).
- **Cây đa** (40,28) ở nửa dưới bậc giữa. Hải đăng ở Hòn Đảo Xa (`sea_isle_area.gd`), cối xay nước ở bến đò (`ferry_area.gd`); trang trại không có cửa hàng, cối xay gió, tháp canh hay nhà hàng xóm.
- Gốc cây lớn (5,27), (58,19), (19,18), (40,13), (6,12); tảng đá trên bãi cát (22,35).

### 2.5 Lối ra

- **Làng:** mép Đông, cuối đường dưới bãi cỏ thấp (marker `exit_town` (63,36)).
- **Rừng:** mép Tây (marker `exit_forest` (0,22)), lối kẹp giữa hai dải bụi rậm, tảng đá (2,22) chắn. Trong Rừng, đường mòn vào từ mép Đông.
- **Chuẩn:** mỗi lối ra có đường tới mép, biển gỗ và gợi ý chữ. Test: lúc đầu từ nhà không đi tới được lối Rừng và cửa hang; đập đá xong thì đi được; mọi cửa công trình đều đi tới được.

### 2.6 Cây và trang trí

- Ô rừng: 60% có cây, không chặt được. Ô cỏ: 8% cây chặt được (tán không đè công trình/đường, không chạm mảnh đất đã dọn và sân trước nhà).
- Trang trí nhỏ (hoa, bụi, đá, cành) chỉ trên ô cỏ, không trên cát, đường, nước hay vách.

### 2.7 Điểm chuyển bản đồ

| Từ trang trại | Tới | Kiểu chuyển | Vị trí |
|---|---|---|---|
| Cửa nhà | Trong nhà | bấm X, mờ màn hình | `(33,19)` |
| Cửa nhà kính (sau khi sửa) | Trong nhà kính | bấm X | `(24,12)` |
| Cửa chuồng gà (hồi Đông) | Trong chuồng | bấm X | chân `(50,8)` |
| Cửa chuồng bò (hồi Tây, sau khi xây) | Trong chuồng | bấm X | chân `(54,34)` |
| Cửa hang | Mỏ tầng 1 | bấm X | `(10,7)` |
| Mép Tây | Rừng Thông | đi vào vùng | hàng 22–23 |
| Mép Đông | Xóm Trăng Non | đi vào vùng | hàng 36–37 |
| (Làng) lối Nam | Bến Đò → đò → Cồn | đi bộ, trả vàng | `ferry_area.gd` |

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
- Đất trồng → nguồn nước ≤ 8 ô. Hiện: giếng ~7 ô (đạt), suối ~10 ô.
- Đất trồng → thùng bán ≤ 30 ô. Hiện ~10 ô, đạt.
- Nhà → lối ra Làng ≤ 60 ô (~12 s, kịp ra tiệm trước giờ đóng). Hiện ~45 ô (đạt).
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
