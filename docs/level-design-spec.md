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
Vườn rào + giếng (Tây Bắc) ◄─ Nhà (giữa, Bắc sông) ─► thùng bán, hộp thư
      │                         │
      └── đường làng hàng 16 ───┼──► cầu suối Đông ─► Bãi Đông: nhà kính, hang
                                ▼
                    Cầu chính (cột 37–38) ─► Bờ Nam: cửa hàng, cây đa, chuồng gà
                                                  ├─► Lối ra Nam: Làng (cột 25–26)
                                                  └─► Lối ra Đông: Rừng (hàng 41)
```

Mỗi bước đều **nhìn thấy được trước khi tới**: đứng ở cửa nhà thấy được hàng rào vườn và cầu chính ngay dưới lối đi; đứng trên cầu thấy cửa hàng và cây đa. Khi thêm hoặc dời công trình, phải giữ chuỗi "thấy trước" này.

### 1.3 Nhịp mở khóa không gian

| Cấp | Rào cản | Cách vượt | Ví dụ hiện có |
|---|---|---|---|
| 0, tự do | đường đất, cầu | đi bộ | toàn bộ đường làng |
| 1, tốn thể lực | cỏ dại, cành khô, đá nhỏ, cây non | công cụ khởi đầu, 5–50 thể lực | vườn rào, bãi cỏ |
| 2, tốn cả buổi | tảng đá lớn (8 nhát = 80 thể lực) | cuốc chim thường | tảng đá cửa hang `(67,5)`, tảng đá cổng Rừng `(72,41)` |
| 3, cần nâng cấp | gốc cây lớn (`min_power 2`) | Rìu đồng | `(45,6)` cạnh nhà, `(8,19)`, `(55,21)` |
| 4, cần tiền/vé | đò, thang máy mỏ | vàng, tiến độ | Bến Đò → Cồn |

Luật:
- Ngày 1 phải vào được **mọi vùng có chức năng cốt lõi** (vườn, nước, cửa hàng, thùng bán, giường) mà không cần vượt rào cản cấp 2 trở lên.
- Rào cản cấp 2 chỉ chặn **nội dung phụ** (hang, rừng) và làm "mục tiêu buổi chiều" của ngày 1–2.
- Rào cản cấp 3 chỉ chặn **đất thưởng** (một góc vườn, một lối tắt), không bao giờ chặn lối duy nhất.
- Không có ô nào bị kẹt: từ mọi ô đi được phải về tới giường. Không được đặt vật cản khiến người chơi phải chặt/đập mới ra được (thường xảy ra khi rải cây ngẫu nhiên cạnh hàng rào hoặc mép nước).

---

## 2. Bản đồ trang trại theo vùng

### 2.0 Sửa bố cục bằng ảnh

Bố cục nằm trong hai ảnh PNG 96×56, mỗi pixel một ô (`scripts/data/farm_layout.gd`):

- `farm_kind.png`: màu = loại ô. Cỏ `#50a050`, rừng (chặn, không chặt) `#1e5a28`, nước `#3070d0`, cát `#e8d088`, đường `#c08040`, bậc thang `#909090`, cầu `#8a5a2a`, vườn `#a07850`, vườn đã dọn `#c8a070`, bãi gà `#b0d070`. Pixel màu đánh dấu (danh sách `FarmLayout.MARKERS`) là vị trí công trình; ô đó lấy loại của các ô xung quanh.
- `farm_height.png`: xám đen/giữa/trắng = bậc 0/1/2. Dưới mỗi ô cao hơn có 2 hàng vách đá (`FACE_ROWS`); bậc thang cắt qua vách. Hai ô đi được khác bậc thì ngăn bằng tường mỏng.

Sau khi sửa ảnh: `--import`, rồi `tools/generate_art.gd` (vẽ lại `farm_terrain.png`: bờ nước, vách, thác, cát, đường), rồi chạy test. Đổi bố cục thì tăng `SaveGame.LAYOUT`.

Sơ đồ (mỗi ký tự khoảng 3 ô):

```
cột 0         17     31  40  49  51  61     74   84 95
    ┌ rừng ═══ thác ═══════ tháp(51,6) ═ thác ═══════ ┐ bậc 2 (hàng 0–9)
    │ ▓▓ vách ▓▓▓▓▓▓▓▓▓▓ bậc thang ▓▓▓▓▓▓▓▓▓  ▓[HANG](84,12)●
    │ nhà hàng xóm  │suối│ NHÀ KÍNH  NHÀ   CHUỒNG GÀ  ~hồ~ cối xay nước
    │ ═══ đường ══ cầu ═══════════════════════╗        ║    bậc 1
    │●(4,26) lối ra Rừng ◄  ○giếng ┌VƯỜN┐ ▣ ┌BÃI GÀ┐ CỬA HÀNG(72,30)
    │                      └cổng┘ ═══ đường chính hàng 31–32 ═══► Làng
    │ ▓▓▓▓ vách ▓▓▓▓▓ bậc thang ▓▓▓▓▓▓▓▓▓ bậc thang ▓ 🌳đa  cối xay gió
    │ ═══ đường ven biển hàng 37–38 ═════════  cầu tàu ░░ bãi cát ░░░  bậc 0
    │ hải đăng (5,45)  ~~~ vịnh ~~~ ĐẢO ĐÁ (44,48) ~~ thuyền ░░░░░●(88,47)
```
`═` đường · `▓` vách đá · `●` tảng đá lớn · `▣` thùng bán · `○` giếng

### 2.1 Sân nhà (giữa bậc giữa): điểm xuất phát

- **Mục đích:** ngủ, lưu game, bán hàng, nhận thư. Mọi ngày bắt đầu và kết thúc ở đây.
- **Hình:** nhà gỗ nhỏ mái đỏ 104×104 px (`tools/farmhouse_art.gd`), cửa ở marker `house` (49,20), giữa bản đồ.
- **Vào/ra:** ra khỏi nhà thì đứng trên bậc đá trước cửa (`home_spot`). Lối cột 48–49 xuống đường chính hàng 31.
- **Tương tác chính:** hộp thư (50,22) cạnh lối, thùng bán (52,24).
- **Chuẩn:** thùng bán phải nằm trên đường từ vườn về giường. Hiện đạt.

### 2.2 Vườn rào, nhà kính, chuồng gà

- **Vườn:** ô vườn (32,23) 15×7, hàng rào chạy ngoài 1 ô; cổng ở chỗ đường cắt qua rào (cột 39–40, cạnh dưới). Phần đã dọn (34,26) 12×4 nằm **ngay sau cổng**; phần còn lại: 55% cỏ dại, 9% đá nhỏ, 9% cành khô. Giếng (29,26) bên trái vườn.
- **Nhà kính** cửa (40,20), trên đường trước nhà.
- **Chuồng gà** cửa (61,23), đứng trên cạnh trên của bãi rào (55,23) 12×7; cổng bãi ở cột 66.
- **Chuẩn:** ô đã dọn chạm cổng; giếng cách mép ô trồng ≤ 6 ô; đá/cành rải đều.

### 2.3 Nước

- **Hình:** nước, bờ đất, thác, bọt, nước nông vẽ bằng pixel vào `assets/sprites/farm_terrain.png` (`tools/farm_terrain_art.gd`), không dùng tile vuông. Mép nước mềm (nội suy + nhiễu), bờ nhìn từ phía Nam có vách đất 5 px; bờ giáp cát thì không có vách.
- **Suối Tây** (cột 17–21) từ thác bậc trên xuống biển, cầu gỗ ở đường trước nhà. **Suối Đông** đổ vào hồ cối xay nước. Suối và hồ (ô nước có độ cao > 0) là `creek_cells`: đóng băng mùa Đông, có lá súng.
- **Biển** phía Nam: không đóng băng. Đảo đá (44,48) bậc 1 nối bằng cầu (43–44, 39–43) + bậc thang; đảo là bến câu (`islands`: không cuốc, có vỏ sò). Bãi cát cũng nhận vỏ sò.
- **Câu cá:** chỉ ô nước có 4 phía đều là nước mới tính là `fishable`.

### 2.4 Hang, cửa hàng, cảnh vật

- **Hang** (84,12) ở vách Đông Bắc, tảng đá lớn (83,12) chắn cửa (rào cản cấp 2). Cửa hang có đèn (`glows`).
- **Cửa hàng hạt giống** (72,30) trên đường chính, phía Đông.
- **Cây đa** (74,37), cối xay gió (91,37), cối xay nước (85,22), tháp canh (51,6), nhà hàng xóm (11,18), hải đăng (5,45), thuyền (62,46): chỉ để trang trí (`FarmStructures.SCENERY`, `tools/landmark_art.gd`).
- Gốc cây lớn (31,15), (13,24), (58,33); tảng đá trên đất tốt (35,33), (88,47).

### 2.5 Lối ra

- **Làng:** mép Đông, cuối đường chính (marker `exit_town` (95,30)).
- **Rừng:** mép Tây (marker `exit_forest` (0,26)), lối kẹp giữa hai dải bụi rậm, tảng đá (4,26) chắn. Trong Rừng, đường mòn vào từ mép Đông.
- **Chuẩn:** mỗi lối ra có đường tới mép, biển gỗ và gợi ý chữ. Test: lúc đầu từ nhà không đi tới được lối Rừng và cửa hang; đập đá xong thì đi được.

### 2.6 Cây và trang trí

- Ô rừng: 60% có cây, không chặt được. Ô cỏ: 5% cây chặt được (tán không đè công trình/đường).
- Trang trí nhỏ (hoa, bụi, đá, cành) chỉ trên ô cỏ, không trên cát, đường, nước hay vách.

### 2.7 Điểm chuyển bản đồ

| Từ trang trại | Tới | Kiểu chuyển | Vị trí |
|---|---|---|---|
| Cửa nhà | Trong nhà | bấm X, mờ màn hình | `(49,20)` |
| Cửa nhà kính | Trong nhà kính | bấm X | `(40,20)` |
| Cửa chuồng | Trong chuồng | bấm X | `(61,23)` |
| Cửa hang | Mỏ tầng 1 | bấm X | `(84,12)` |
| Mép Tây | Rừng Thông | đi vào vùng | hàng 26–27 |
| Mép Đông | Làng Bến Sông | đi vào vùng | hàng 30–31 |
| (Làng) lối Nam | Bến Đò → đò → Cồn | đi bộ, trả vàng | `ferry_area.gd` |

Luật chuyển vùng:
- **Cửa công trình** = bấm X (`needs_interact`). **Lối ra bản đồ** = đi vào vùng. Không trộn hai kiểu.
- Điểm xuất hiện lại (`return_spot`) phải cách vùng kích hoạt ≥ 1 ô để không bị chuyển ngược lại ngay.
- Hướng ra khớp với hướng vào: đi ra mép Tây của trang trại thì xuất hiện ở mép Đông của Rừng.
- Mỗi vùng phụ có đúng **một** chủ đề thị giác và một cột mốc: Rừng có thác + hồ; Làng có đình; Bến Đò có cầu tàu + đò; Cồn có miếu; Mỏ có thang/thang máy.

---

## 3. Phân bổ tài nguyên và nhịp chơi ngày đầu

### 3.1 Hành trang khởi đầu

500 vàng, 10 hạt củ cải (3 ngày), 5 hạt khoai tây (4 ngày), bộ công cụ cơ bản, 500 thể lực.

### 3.2 Ngân sách thể lực ngày 1

| Việc | Số lần | Thể lực |
|---|---|---|
| Cuốc 15 ô | 15 | 150 |
| Tưới 15 ô | 15 | 150 |
| **Còn lại cho dọn dẹp** | | **200**, khoảng 20 nhát rìu/cuốc chim, hoặc 40 lần cắt cỏ dại bằng cuốc (liềm miễn phí) |

Kết luận thiết kế:
- 60 ô đã dọn sẵn là thừa cho 15 hạt. Đúng ý đồ: người chơi trồng được ngay, phần ô trống còn lại để trồng thêm khi mua hạt.
- 200 thể lực còn lại đủ cho **một** trong ba mục tiêu: đập tảng đá cửa hang (80), chặt 1–2 cây lớn (100/cây), hoặc dọn ~10 đá nhỏ + ~10 cành khô (khoảng 30 nhát). **Chuẩn:** vật liệu dọn trong vườn ngày 1 (đá, gỗ) phải đủ cho ít nhất một công thức chế tạo rẻ nhất (`craft_db.gd`), để buổi chiều có thứ để làm. Kiểm tra lại khi đổi công thức.

### 3.3 Vòng lặp một ngày (mục tiêu)

| Giờ game | Thời gian thật | Hoạt động | Vùng |
|---|---|---|---|
| 6:00–7:30 | ~1 phút | ra hiên, đọc thư, đi tới vườn (khoảng 28 ô ≈ 6 s) | Sân nhà → Vườn |
| 7:30–10:00 | ~2 phút | cuốc, gieo, tưới; múc nước ở giếng | Vườn |
| 10:00–13:00 | ~2 phút | dọn cỏ/đá/cành trong vườn để lấy vật liệu | Vườn |
| 13:00–17:00 | ~3 phút | qua cầu: cửa hàng, cây đa; hoặc đập tảng đá cửa hang | Bờ Nam / Bãi Đông |
| 17:00–20:00 | ~2 phút | câu cá ở sông gần cầu hoặc suối Đông (nắng vàng, đẹp nhất) | Sông |
| 20:00–24:00 | ~3 phút | bỏ đồ vào thùng bán, về ngủ | Sân nhà |

Luật khoảng cách (đo bằng số ô đi bộ theo đường):
- Giường → vườn ≤ 45 ô (~9 s). Hiện khoảng 28 ô.
- Vườn → nguồn nước ≤ 8 ô. Hiện: giếng ~3 ô (đạt), sông ~11 ô.
- Vườn → thùng bán ≤ 30 ô. Hiện ~26 ô (cổng `(15,13)` → thùng cột 40), đạt.
- Nhà → cửa hàng ≤ 60 ô (~12 s, về được trước khi tiệm đóng). Hiện ~35 ô (đạt, nhờ nhà ở giữa và cầu ngay dưới lối nhà).
- Mọi vị trí → giường ≤ 120 ô (~24 s, khoảng 30 phút game), để người chơi quyết định về ngủ lúc 1:00 vẫn kịp.

### 3.4 Mật độ tài nguyên theo vùng (hiện có, dùng làm chuẩn)

| Vùng | Cỏ dại | Đá nhỏ | Cành khô | Gốc/khúc gỗ | Cây chặt được | Mọc lại |
|---|---|---|---|---|---|---|
| Vườn (ngoài phần đã dọn) | 55% | 9% | 9% | – | – | cỏ lan mỗi đêm |
| Bãi cỏ trang trại | 12% | 4% | 3% | 1% | ~10% mật độ cây | cỏ lan; đất bỏ không 3 ngày thành cỏ |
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
- [ ] Chức năng cốt lõi (vườn, nước, thùng bán, cửa hàng, giường) đi tới được ngày 1 mà không cần phá rào cấp ≥ 2. *Kiểm:* BFS như trên, coi tảng đá và gốc lớn là tường.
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
