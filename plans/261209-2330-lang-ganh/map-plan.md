# Làng Gành: plan bản đồ

Phong cách giữ đúng trang trại hiện tại (`docs/art-bible.md`, `docs/level-design-spec.md`):
- Mỗi vùng vẽ bằng hai ảnh bố cục, mỗi pixel một ô: `kind` (loại ô, marker công trình) và `height` (độ cao 0–3).
- Mặt đất vẽ bằng code: bờ đất cam có gờ đậm nhạt, đá xám chìm dưới nước, vách đá tròn to trên và nhỏ dưới, thác nước ở chỗ nước đổ qua bậc.
- Cây và trang trí LimeZu rải theo seed cố định. Đường đất rộng 2 ô là xương sống. Viền `#3a3a50`, bóng phải-dưới.
- Màu chỉ lấy từ `tools/art_palette.gd`.

Bốn luật bố cục của `level-design-spec.md` vẫn áp dụng cho mọi vùng: đường đất là xương sống, nước chia vùng, mỗi màn hình có một điểm neo, vật cản là câu hỏi.

## 1. Công cụ cần mở rộng (phase 2)
| Việc | Hiện có | Cần đổi |
|---|---|---|
| Đọc bố cục | `scripts/data/farm_layout.gd` (chỉ trang trại) | `ZoneLayout`: đường dẫn ảnh theo vùng, bảng loại ô dùng chung, marker theo vùng. `FarmLayout` thành một trường hợp |
| Vẽ mặt đất | `tools/farm_terrain_art.gd` (cỏ, sông, bờ, vách, cát) | Tham số hóa theo vùng; thêm loại ô mới (bảng dưới); xuất `<vùng>_terrain.png` |
| Dựng vùng | Mỗi vùng tự viết tay (`ferry_area.gd`, `town_area.gd`…) | Vùng ngoài trời dựng từ bố cục như trang trại; script vùng chỉ còn logic riêng (NPC, cửa, sự kiện) |
| Trạng thái nhìn thấy được | Nhà kính đổ nát/sửa (`refresh_greenhouse`) | Lớp "biến thể theo cờ": một marker có nhiều sprite theo cờ truyện (cầu tàu cũ/gãy/mới, hàng phi lao, rạn cấp 0–5, Lăng Ông cũ/mới) |

**Loại ô mới**, kèm dải màu mới trong `art_palette.gd`:

| Loại | Màu trong ảnh bố cục (đề xuất) | Vẽ thế nào | Đi được | Cuốc được |
|---|---|---|---|---|
| Đất cát đỏ | `c86a3a` | Cỏ thưa trên nền cát đỏ, lốm đốm. Cát bay vào ruộng khi chưa có phi lao | có | có |
| Cát khô (đụn) | `e8d088` (đã có) | Như bãi biển hiện tại, thêm gợn gió | có | không |
| Cát ướt | `c8b070` | Sẫm hơn cát khô, vệt nước rút, có ốc | có | không |
| Đá gành | `6a6a78` | Khối đá lớn xám nâu nhiều tầng, mặt trên phẳng có rêu; dùng lại kiểu vách đá tròn | không (trừ bậc) | không |
| Vũng đá | `5aa0a8` | Nước nông trong hõm đá, đáy thấy sỏi, sao biển | không | không (câu được) |
| Biển | `2a6a9a` | Nước sâu có sóng; đường bọt trắng chạy dọc bờ cát (shader `water_shimmer`) | không | không |
| Rạn | `3a8a7a` | Đá chìm dưới biển; san hô hiện dần theo cấp rạn | không | không |
| Gỗ cầu tàu | `8a5a2a` (cầu, đã có) | Ván gỗ trên cột | có | không |

## 2. Danh sách vùng
Kích thước tính bằng ô 16 px. Một màn hình là 40×22 ô ở cỡ cửa sổ chuẩn.

| Vùng | Cỡ | Mở | Kết nối | Thay thế/tái dùng |
|---|---|---|---|---|
| **Nông trại trên đồi** | 64×48 | Ngày 1 | Tây: đường xuống làng; Bắc: hang dơi, cửa mỏ; Đông Nam: dốc xuống bãi Nam (mở sau MQ08) | Trang trại 64×44 hiện tại: vẽ lại ảnh bố cục |
| **Làng & bến ghe** | 64×44 | Ngày 1 | Đông: lên đồi; Bắc: bãi đá phía Bắc; Nam: Bãi Nam; bến: ghe ra Hòn Nghê | `town_area.gd` (dựng lại theo bố cục), `ferry_area.gd` (bến), chợ phiên |
| **Bãi đá phía Bắc & cửa lạch** | 48×32 | Xuân Năm 1 (bãi đá), Hạ Năm 1 (cửa lạch) | Nam: về làng | `forest_area.gd` (hồ, thác) làm mẫu |
| **Bãi Nam** | 72×28 | Hạ Năm 1 | Tây: làng; Bắc: dốc lên nông trại | `sea_isle_area.gd`, bãi cát trang trại |
| **Hòn Nghê** | 48×40 | Năm 2, có ghe riêng | Bến đảo: ghe về làng | `islet_area.gd` |
| **Hang dơi** (trong nhà) | 32×24 | Xuân 8 Năm 1 | Cửa ở vách đá Bắc nông trại; ngách sâu nối mỏ tầng 40 (đàn dơi cấp 5) | `cave_interior.gd` |
| **Mỏ Gành** | 120 tầng, sinh tự động | Xuân 5 Năm 1 | Cửa cạnh hang dơi; thang máy mỗi 5 tầng | `mine_floor.gd`, `mine_generator.gd`, `mine_db.gd` (100 → 120 tầng, 3 khu) |
| **Hang Ông** | 40×24 | Đông Năm 2 | Từ tầng 120 | mới |
| Trong nhà | theo cửa | — | — | Nhà ông Bảy (có gác), lò rèn + xưởng ghe, quán Tùng (homestay), trạm y tế, tạp hóa, điểm trường, đình, Lăng Ông |

## 3. Bố cục từng vùng

### 3.1 Nông trại trên đồi (64×48)
```
 y0  ███████ gành đá (h3) █████████ [hang dơi]══[cửa mỏ] ██████
     ▓▓ rừng phi lao già (không chặt) ▓▓   bậc đá lên hang
 y8  ░░░ đồi cỏ (h2) ░░░░░░░░░ mộ ông Bảy (Năm 2+) ░░░░░░░░░░░
     ═══ đường ═══╗           ┌──────────┐
 y16 lối xuống ◄══╣  giếng    │ nhà ông  │  hộp thư · hòm bán
     làng (Tây)   ║           │ Bảy (ngói)│
                  ╚═══════════╧══ sân ═══╧══════════════╗
 y24  đất cát đỏ (h2): cây, đá, cành, cỏ dại phủ khắp   ║ chuồng (sau)
      mảnh đất đã dọn (garden_cleared)                  ║
 y32 ─ ─ ─ marker hàng phi lao (trống tới công trình 1) ─ ─ ─ ─ ─
 y36  đất phía biển (+40 ô, gió cát làm héo cây non tới khi có phi lao)
 y40  đụn cát (h1) ░░ cỏ biển ░░            ╲ dốc xuống Bãi Nam (Hạ 1)
 y44  ~~~~~~~~ biển, nhìn xuống bãi (h0) ~~~~~~~~~~~~~~~~~~~~~~~~~
```
- **Điểm neo:** nhà ngói ông Bảy ở giữa; gành đá cùng miệng hang phía Bắc; biển phía Nam luôn ở rìa màn hình khi xuống thấp.
- **Nhìn thấy trước:** đứng ở cửa nhà thấy miệng hang và cửa mỏ trên gành, thấy biển phía Nam. Vùng phía biển trống trải, cát bay (hạt cát trong `weather_fx`) nhắc người chơi về công trình 1.
- **Cấp rào cản (level-design-spec 1.3):**
  - Ngày 1 vào được đất, giếng, nhà, hòm bán, đường xuống làng.
  - Đá lở chặn cửa mỏ tới Xuân 5 (Ông Lực dọn).
  - Tảng đá chặn dốc xuống Bãi Nam tới Hạ 1.
- **Thay đổi nhìn thấy được:**
  - hàng phi lao non lớn dần qua các mùa;
  - đàn dơi bay ra lúc hoàng hôn (cấp 3+);
  - hộp dơi treo trên cây;
  - ảnh và mũ thợ mỏ trong nhà;
  - mộ ông Bảy sáng hương sau buổi minh oan.
- **Thăm nhau:** khách đến bằng đường xuống làng phía Tây; cạnh cổng có trụ "Nông trại của <tên>" để biết đang ở đất của ai.

### 3.2 Làng & bến ghe (64×44)
```
            (Bắc) ► bãi đá phía Bắc
 ┌─gành đá (h2)─ Lăng Ông trên mỏm đá ─────────┐   (Đông) ► lên đồi nông trại
 │ đình ── bảng tin ── điểm trường              │
 │ tạp hóa Cô Mai · trạm y tế · quán Tùng/homestay
 │ lò rèn + xưởng ghe Ông Lực      chợ cá sáng  │
 │ ngã ba bến xe (cảnh mở đầu)                  │
 └── bãi neo ghe, lưới phơi ═ cầu tàu ═══╗ ~~~~ │
        ~~~~~~~~~ biển ~~~~~~~~~~~~~~~~~~╚═ ghe ra Hòn Nghê
            (Nam) ► Bãi Nam
```
- Đường chính chạy từ ngã ba bến xe lên đồi. Mọi cửa tiệm nằm trên đường chính hoặc ngay cạnh.
- Cầu tàu có 3 biến thể theo cờ: cũ, gãy (sau bão Thu Năm 2), mới (công trình 6).
- Lăng Ông có 2 biến thể (cũ, trùng tu). Chợ cá có 2 biến thể (bỏ trống, họp sáng).
- Sạp cá Ông Năm hiện tại chuyển thành **chợ cá sáng**. Người bán cần là một ngư dân già ở bến (NPC phụ). Ông Lực tặng cần tre ngày 2 theo MQ02.

### 3.3 Bãi đá phía Bắc & cửa lạch (48×32)
- Phía Tây là vũng đá (câu cá, nhặt ốc, rong); phía Đông là cửa lạch, nước ngọt gặp nước mặn (cá khác).
- Bậc đá nối các mỏm. Thủy triều chỉ là trình bày: vũng đá lộ ra hay ngập theo giờ, không đổi ô đi được, để giữ test đơn giản.
- Lễ Ông Táo thả cá chép ở cửa lạch.

### 3.4 Bãi Nam (72×28)
- Bãi cát dài bị xói, ngoài xa là rạn chết (loại ô "rạn"). Chỗ dựng rạn nhân tạo có marker.
- Rạn có 6 biến thể (cấp 0–5): đá trơ, rồi san hô non, rồi cá rạn (bóng cá trong `water_fx`).
- Nơi tổ chức Hội Diều và cảnh cứu cá voi con. Lựa chọn C ở Năm 3 (đồng ý hút cát) làm bãi hẹp lại: dùng biến thể bố cục, không vẽ tay.

### 3.5 Hòn Nghê (48×40)
- Bến đảo, rừng nhỏ (gỗ lim chỉ có ở đây), bãi đá ngầm có xác ghe cũ (MQ23, MQ24).
- Câu cá biển sâu từ mỏm đá.

### 3.6 Hang dơi, Mỏ Gành, Hang Ông
- **Hang dơi:** một phòng, đàn dơi treo trần (sprite theo cấp 0–5); phân dơi rơi mỗi sáng. Ngách trong có hộp sắt (MQ31). Ngách sâu mở ở cấp 5.
- **Mỏ Gành**, ba khu:

  | Khu | Tầng | Màu art | Ánh sáng |
  |---|---|---|---|
  | Đá Ong | 1–40 | đỏ cam | vàng ấm |
  | Thạch Anh | 41–80 | tím xanh | phát sáng |
  | Dưới Biển | 81–120 | xanh lục | nước rỉ, vỏ sò hóa thạch; từ tầng 81 nghe tiếng cá voi |

  Vật cản theo truyện: lò tối (đèn đất cấp 2), lò ngập (máy bơm), hốc bí mật tầng 120 (chỉ hiện sau MQ31). Dùng lại hệ thống tầng nghỉ, rương, thang máy của `mine.gd`.
- **Hang Ông:** hang biển, ánh sáng từ khe đá trên trần, nước có sóng; vùng câu Cá Mặt Trăng.

## 4. Quy trình làm mỗi vùng
1. Vẽ `assets/maps/<vùng>_kind.png` và `<vùng>_height.png` (một pixel một ô, màu đúng bảng).
2. `--import` → `generate_art.gd` (sinh `<vùng>_terrain.png`) → test.
3. Chụp màn hình bằng `tools/capture_shots.gd` (thêm điểm chụp cho vùng mới); so với art bible: grade nóng lạnh, bóng phải-dưới, gờ có đậm nhạt.
4. Test tự động cho mỗi vùng:
   - Đi được từ mọi lối vào tới mọi cửa và lối ra (`_reachable` như test trang trại hiện tại).
   - Ô trước cửa và lối ra trống, như vừa sửa cho trang trại.
   - Không có ô đi được nào bị kẹt.
5. Bố cục đổi thì tăng phiên bản bố cục trong save (như `SaveGame.LAYOUT`).

## 5. Ưu tiên cho bản thử Xuân Năm 1
Cần: nông trại trên đồi, làng & bến, bãi đá phía Bắc (chưa cần cửa lạch), hang dơi cấp 0, mỏ tầng 1–20, nhà ông Bảy, lò rèn, quán Tùng, tạp hóa, trạm y tế, Lăng Ông (cũ).
Chưa cần: Bãi Nam, Hòn Nghê, Hang Ông, các biến thể sau Năm 1.
