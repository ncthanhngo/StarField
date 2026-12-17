# Art Bible: Nông Trại Bến Sông

Chuẩn hình ảnh cho mọi asset: LimeZu (`assets/limezu/`), art sinh bằng code (`tools/*_art.gd`, `generate_art.gd`) và hiệu ứng runtime (`scenes/fx/`).
Số liệu màu đều **đo từ file thật** (12/2026), không ước lượng. Mục "Lệch hiện tại" chỉ chỗ code đang sai chuẩn, có đường dẫn để sửa.

**Nguyên tắc gốc:** LimeZu chiếm phần lớn diện tích màn hình (đất, nước, nhà, cây, hàng rào, nhân vật), nên **LimeZu là chuẩn về hình khối, viền và bóng**. Art tự vẽ phải hòa vào LimeZu.

**Hướng cảm xúc (chốt 12/2026):** khung cảnh **ấm áp, có tương phản nóng-lạnh, nổi khối**, theo tinh thần các game nông trại pixel cổ điển (chỉ lấy cảm hứng phong cách, không sao chép asset). Thực hiện bằng 3 lớp:
1. Dải màu tự vẽ lệch sắc độ: sáng ngả vàng kem, tối ngả tím lạnh (mục 2.2).
2. Bước tô khối tự động `shade_volume` (mục 2.4).
3. Color grade toàn cảnh (mục 3.4): áp lên cả LimeZu, nên toàn bộ màn hình chung một không khí.

---

## 1. Lưới, kích thước và tỷ lệ

### 1.1 Hằng số khóa cứng (không đổi)

| Hạng mục | Giá trị | Nguồn |
|---|---|---|
| Tile | 16×16 px | `MapBuilder.TILE` |
| Viewport | 640×360 (40×22,5 ô), scale nguyên, filter Nearest, snap 2D bật | `project.godot` |
| Nhân vật (người chơi, dân làng) | khung 16×32, chân chiếm 1 ô | `player.gd FRAME_SIZE` |
| Icon vật phẩm | 16×16, lưới 8 cột | `items.png` 128×160 |
| Cây trồng mỗi giai đoạn | 16×32, gốc ở đáy ô | `crops.png` 64×128 |

Mọi kích thước sprite phải là **bội số của 8 px**, nên dùng bội số của 16. Không scale sprite trong scene (`scale` ≠ 1 chỉ dùng cho hiệu ứng tween tạm thời). Ngoại lệ đã có là lớp chi tiết cỏ `scale = 2`, cần xem lại (mục 7).

### 1.2 Thang tỷ lệ theo ô (chiều rộng × chiều cao sprite, đơn vị ô 16 px)

Lấy nhân vật làm thước đo: **1 người = 1×2 ô**. Mọi thứ khác so với người.

| Nhóm | Chuẩn sprite | Footprint va chạm | Ghi chú |
|---|---|---|---|
| Cỏ dại, cành khô, đá nhỏ, hoa, búi cỏ | 1×1 | 1×1 (hoặc không) | thấp hơn đầu gối người (≤ 12 px cao) |
| Gốc cây nhỏ, khúc gỗ, bụi | 1×1 | 1×1 | ≤ 16 px cao |
| Tảng đá lớn, gốc cây lớn | 2×2 (32×32) | 2×2 | ngang vai người; vật cản cần công cụ nâng cấp |
| Cây non (`small_tree`) | 2×2 → 2×3 (32×32–32×48) | 1 ô gốc | cao 1–1,5 lần người |
| Cây lớn (`tree`) | 3×3 → 4×5 (48×48–64×80) | 1 ô gốc | cao 2–2,5 lần người |
| Cây cột mốc (đa, cổ thụ) | ≥ 7×7 | 2×2 gốc | **mỗi bản đồ tối đa 1** |
| Cửa | rộng 1 ô, cao 2 ô | không | luôn có lối đi rộng 2 ô dẫn tới |
| Cầu, đường | rộng 2 ô | không | đã là quy ước của `_path_rect` |
| Chuồng gà | 6×5 (96×80) | 6×3 | công trình phụ cỡ nhỏ |
| Nhà kính | 7×8 (112×124) | 6×3 | công trình phụ cỡ vừa, phải nhỏ hơn nhà chính |
| Nhà chính | 18×16 (288×256) | theo `HOUSE_SOLIDS` | công trình lớn nhất trang trại |
| Vách đá | cao 5 ô, lặp ngang | cả dải | `CLIFF_RECT` |

**Thứ bậc bắt buộc:** nhà chính > nhà kính > chuồng gà > giếng/hòm/hộp thư. Mắt người chơi đọc kích thước để hiểu tầm quan trọng.

**Lệch hiện tại**
- ~~Nhà kính 80×96 và chuồng gà 80×72 nhỏ hơn cánh trái nhà chính.~~ Đã sửa: nhà kính 112×96, chuồng gà 96×80.
- Cây trong `DecorCatalog.TREES` có cỡ từ 32×32 đến 80×96 (tree_157). Cây 80×96 chỉ được đặt ở bìa rừng (`edge ≤ 4`), không làm cây chặt được trong trang trại.

### 1.3 Gốc tọa độ (pivot)

**Một luật duy nhất: gốc node = điểm chạm đất ở giữa chân.**

```gdscript
sprite.centered = false
sprite.offset = Vector2(-w * 0.5, -h)   # đáy-giữa sprite trùng gốc node
```

`MapBuilder.add_prop` và `_ground_decal` đã làm đúng như vậy. Mọi prop mới phải đi qua `add_prop`, không tự đặt `centered = true`.

| Loại | Gốc nằm ở | Va chạm |
|---|---|---|
| Nhân vật | giữa hai bàn chân (y = đáy khung − 1) | hộp ~10×6 ở chân |
| Cây | giữa gốc thân (`foot = cell*16 + (8±3, 14)`) | dải thân rộng `trunk_w`, cao 8 px; **tán không bao giờ va chạm** |
| Đá, gốc cây | đáy-giữa | toàn ô |
| Công trình | đáy-giữa của **cửa** (quy ước `WorldDB`: ô có góc trên-trái là đáy-giữa cửa) | phần tường, cao tối đa 1/2 sprite; mái không va chạm |
| Decal mặt đất (hoa, cỏ, lau) | đáy-giữa | không |

### 1.4 Thứ tự vẽ (Y-sort và z_index)

Các thực thể đứng trên mặt đất nằm chung một node `y_sort_enabled` (`farm.tscn`) và **sắp theo y của gốc**. Đặt sai gốc thì sẽ chồng lớp sai.

Bảng z_index (chỉ được dùng các giá trị này):

| z / layer | Nội dung | Nguồn |
|---|---|---|
| TileMap | cỏ → đường → nước → cầu | `MapBuilder.build` |
| 0, y-sort | đất cuốc, decal, cây trồng, prop, cây, nhà, người, gà | `farm.tscn` |
| 3 | ô mục tiêu (tile cursor) | `tile_cursor.gd` |
| 4 | hạt hiệu ứng | `fx.gd` |
| 6 | bướm, đom đóm | `ambient_life.gd` |
| 20 | câu cá (dây, phao) | `fishing.tscn` |
| 30 | chữ bay, icon bay | `fx.gd` |
| CanvasLayer 2 | quầng sáng (không bị tint ngày/đêm) | `day_cycle.gd` |
| CanvasLayer HUD | UI | `hud.gd` |

Luật:
- **Cấm `z_index` âm** cho con của nhân vật/vật thể (luật trong CLAUDE.md). Muốn vẽ dưới cha thì dùng `show_behind_parent` hoặc `move_child(…, 0)` như `FxTextures.add_shadow`.
- Công trình có hiên hoặc bậc mà người đứng lên được phải **tách thành sprite riêng** với điểm sort riêng (mẫu: `HOUSE_WING_SORT_Y` của nhà chính). Áp dụng tương tự cho cầu tàu bến đò và hiên đình làng.
- Tán cây cao hơn 3 ô: khi người chơi đứng sau tán, giảm alpha tán xuống 0,5. Hiện chưa có; làm khi thêm cây lớn gần đường.

---

## 2. Bảng màu và chất liệu

### 2.1 Viền (outline): lỗi đồng nhất lớn nhất

| Nguồn | Màu viền | Đo từ |
|---|---|---|
| LimeZu (nhà, cây, rào, nhân vật, đá) | **`#3a3a50`** (xám tím lạnh), phụ `#46465e` | house, tree_1, fence, farmer |
| Art tự sinh | `#211914` (nâu đen ấm) | greenhouse, coop, boulder, crops |
| UI | `#2a1a0e` | `UiSkin.OUTLINE` |

**Chuẩn:** sprite trong thế giới dùng viền `#3a3a50`. Mảng tối bên trong dùng `#46465e`. Cấm đen thuần và nâu đen `#211914` trong art thế giới. UI giữ `#2a1a0e` vì chữ trên giấy da cần độ tương phản cao.

Đã sửa: `OUTLINE` trong `tools/world_art.gd` và `tools/generate_art.gd` đã là `#3a3a50`, và art đã được sinh lại.

**Sel-out:** viền mặt dưới và mặt khuất sáng (phải, dưới) dùng `#3a3a50`. Viền mặt hướng sáng (trên, trái) được thay bằng tông tối nhất của chính vật liệu đó (ví dụ gỗ thì dùng `#7e6151`). Áp dụng cho sprite ≥ 32 px. Sprite 16 px dùng viền kín một màu.

### 2.2 Bảng màu theo nhóm (hex chuẩn)

Mỗi vật liệu có một dải 3–5 bậc, từ tối đến sáng. Asset mới **chỉ được lấy màu từ các dải này**. Muốn thêm màu thì phải thêm vào bảng trước.

| Nhóm | Dải màu (tối → sáng) | Nguồn chuẩn |
|---|---|---|
| Cỏ nền | `#2d7256` `#37854e` `#479757` | terrain.png ô cỏ (1,7) |
| Tán cây | `#1a5249` `#17704b` `#268b49` `#21983d` `#2da233` | tree_1 |
| Lá cây trồng (được tươi hơn 1 bậc) | `#2f7a2a` `#3f8f2f` `#5cb83a` | crops.png |
| Đường đất | `#a85f46` `#c78c59` `#ca8854` | terrain.png ô đường |
| Đất đã cuốc (khô) | `#4a2e1c` `#5e3b1f` `#8a5a33` `#a8703f` `#b8844f` | `soil_renderer.gd` |
| Đất đã tưới | `#26160c` `#341f12` `#553521` `#6c452a` `#7a5236` | `soil_renderer.gd` |
| Nước trang trại (vẽ pixel) | sâu `#2f8798`, nền `#3ca3b2`, nông `#5cbcc4`, bọt `#bfe8e6` | `tools/farm_terrain_art.gd` |
| Vách đất bờ nước (5 px, sáng → ướt) | `#c08a55` `#a8703f` `#8a5a34` `#6e4526` `#4a3040`, mép cỏ `#8cc96a` | `tools/farm_terrain_art.gd` |
| Vách đất các bậc trang trại, bậc thang cắt vào vách (chân tối → đỉnh nắng) | `#2e1c06` `#5a4214` `#7f6420` `#a8862c` `#d0a83c` (`CLIFF`, nâu vàng ô liu) | `tools/art_palette.gd`, `tools/farm_terrain_art.gd` |
| Cát bãi biển, đường đất vẽ pixel | cát `#c8a868` `#d8b870` `#e8cf8a` `#f4e0a8`; đất `#9a6038` `#b87a48` `#ca8854` `#dca068` | `tools/farm_terrain_art.gd` |
| Phong cách "tươi" (`LUSH_*`, hiện chỉ vùng Thác Mây, danh sách `LUSH_ZONES`): nước xanh trời + viền bọt trắng, vách nâu đỏ, đường đất nâu ấm, cỏ vẽ thẳng vào ảnh mặt đất kèm khóm hoa, cây tán tròn/thông | nước `#4a98d0`→`#f4fcfe`; vách `#2e1c1e`→`#a8866a`; đất `#7a5440`→`#bd8c68`; cỏ `#44702f`→`#9cc95c`; lá `#163a22`→`#9cbc5a`; vỏ cây `#3a2a22`→`#937e52` | `tools/art_palette.gd`, `tools/farm_terrain_art.gd`, `tools/lush_tree_art.gd`, `scenes/world/layout_zone.gd`, `scenes/fx/water_shimmer.gdshader` (dải `LUSH`) |
| Mái đá đen (cối xay nước ở bến đò) | `#2e3048` `#44506e` `#5a6a8a` `#7a8aa8` | `tools/art_palette.gd` |
| Mái nhà đỏ | `#5e2430` `#9a3634` `#c44a3a` `#e0704c`, viền kem `#f0e0c0` | `tools/art_palette.gd` |
| Nước ao/bến ở vùng khác | `#3ca3b2` (nền), bọt/ánh `#d8f4f2` | water.png |
| Gỗ tự vẽ (rào, cầu, hòm, khung) | `#5e3434` (tối, đỏ tím) `#b0683c` (giữa, cam) `#e0a060` (sáng, vàng) | `tools/art_palette.gd` |
| Gỗ LimeZu (tham chiếu) | `#945345` `#a85f46` `#b5754d` `#c78c59` `#daa463` `#e0b870` | fence + cầu camping.png |
| Đá ngoài trời tự vẽ | `#5e5468` (tối, tím lạnh) `#a08c80` (giữa, nâu xám ấm) `#d4c0a0` (sáng, kem) `#f0e4c8` (điểm bóng) | `tools/art_palette.gd`, khớp đá LimeZu rock_2 |
| Đá hang (biome riêng) | `#4f4c58` `#6e6a78` `#8e8a98` | `_cave_rocks` |
| Mái ngói nhà | `#3a3a50` `#565972` `#6c6e85` `#7d7f99` `#8b8bab` | house.png |
| Tường gỗ nhà | `#7e6151` `#9c786b` `#b18a74` | house.png |
| Kính nhà kính (bóng → trời phản chiếu) | `#4f8ea6` `#7cc0d8` `#a6dcec` `#d4f0f6` (`GLASS`), khung `#eeeae0`, cửa đôi dải mái đỏ | `tools/world_art.gd` `_greenhouse` |
| Điểm nhấn công trình phụ (mái chuồng gà) | `#893124` `#a53c2c` `#b95647` | coop.png |
| Da người | `#ffb893`, bóng `#ba8d5e` | farmer.png |
| Đèn/cửa sổ ban đêm | `#ffc761` (lõi) `#ffb359` (quầng) | `DayCycle.add_window` |

Luật dùng màu:
1. **Môi trường dịu, vật tương tác nổi.** Cỏ, đá, gỗ nền dùng dải LimeZu (độ bão hòa vừa). Cây trồng chín, cá, quặng, vật phẩm rơi được tươi hơn 1 bậc để người chơi tìm thấy ngay.
2. **Một vật liệu, một dải.** Đá ngoài trời không được lúc nâu ấm lúc xám lạnh.
3. Tối thiểu 3 bậc màu trên mỗi mảng lớn hơn 8×8 px (nền, bóng, sáng). Mảng phẳng một màu lớn hơn 8×8 là lỗi, trừ kính và nước.
4. Không dùng gradient mượt trong sprite; chuyển bậc bằng dither 2×2 hoặc dải cứng (xem `_rock_fill`, `_planks`).

**Lệch hiện tại** (đo được)
Đã sửa (12/2026):
- Mọi hằng `WOOD*`, `STONE*`, `LEAF*`, `OUTLINE` của 5 file `tools/*_art.gd` / `generate_art.gd` giờ trỏ về `tools/art_palette.gd`. Muốn đổi màu thì sửa đúng một chỗ, rồi chạy lại `generate_art.gd`.
- Tảng đá, giếng, móng nhà kính và chuồng gà dùng dải đá ấm. Vách đá trang trại dùng dải nâu đất `CLIFF` (không dùng đá xám): hàng đá tảng to dẹt ở trên, đá cuội nhỏ dần ở các hàng dưới (`CLIFF_ROWS`, bờ nước `BANK_ROWS`), đỉnh đá tảng có vệt nắng vàng, mỗi viên sáng ở góc trên trái, tối phía dưới, khe tối giữa các viên, vài viên dưới có rêu, tối dần về chân; dưới chân vách rải sỏi vụn; mép trên và mép dưới vách lấy mẫu mềm như mép nước nên vách cong, bậc thành sườn chéo, hai đầu bo tròn; cỏ trên đỉnh vách dùng dải cỏ nền. Bờ nước dùng cùng dải nâu: mặt đất dưới cỏ nhìn qua nước (`BANK` 10 px, đá cuội như vách), một vạch mặt nước nhạt, rồi chân gờ chìm dưới nước (`SUNK` 8 px, khối đá xám nhạt dần vào màu nước), và gờ đất quanh cỏ giáp nước ở hai bên và phía trên (`RIM`, rộng 4–6 px lượn theo noise, mặt trên của đá cuội nhìn từ trên xuống), nên mọi bờ đảo và vách đọc thành một gờ đất liền.
- Nhà kính vẽ góc chéo: đầu hồi kính cao quay Nam với cửa đôi đỏ, tường và mái phía Đông chạy lùi về sau, kính phản chiếu trời có vệt loá, cây trong kính, chậu hoa hai bên cửa; bản đổ nát dùng chung hình rồi vỡ kính, khung mục, dây leo, ván đóng cửa.
- Hạt `fx.gd`: `WOOD_CHIPS`/`STONE_CHIPS` theo dải mới; nước bắn màu ngọc như sông; bỏ màu đất `#e0b27a`.
- Còn lại: hạt đá trong hang vẫn dùng dải đá ấm (nên dùng dải đá hang); các màu rời `Color("…")` bên trong từng hàm vẽ (mái chuồng gà, cây trồng, nội thất) chưa gom về palette.

### 2.3 Độ tương phản đọc nhanh

- Vật cản (đá, gốc, cỏ dại) phải tách khỏi nền cỏ bằng **độ sáng**, không chỉ bằng sắc độ. Kiểm tra bằng ảnh chụp chuyển xám: vật phải chênh tối thiểu 2 bậc so với cỏ nền.
- Cỏ dại `weeds.png` phải tối hơn hoặc vàng hơn cỏ nền, không cùng màu (nếu không người chơi không thấy để dọn).
- Đất đã cuốc, đã tưới và chưa cuốc phải phân biệt được trên ảnh xám (đất tưới tối hơn đất khô ~35% độ sáng; đã đạt).

### 2.4 Nổi khối (`world_art.shade_volume`)

Chạy trên sprite đã tô màu phẳng, **trước** `outline()`:
- Mép hướng nắng (trên, trái) sâu 1 px được phủ `RIM_LIGHT #fff0c8` α 0,45.
- Mép khuất (dưới, phải) sâu 2 px được phủ `COOL_SHADE #3a3a50` α 0,38.

Đang dùng cho: tảng đá, gốc cây lớn, biển gỗ, giếng, chuồng gà, đá hang, gà. Không dùng cho kính (nhà kính) hoặc nét mảnh 1–2 px (cành khô, icon), vì sẽ biến cả nét thành sáng hoặc tối. Sprite tự vẽ mới có thân đặc ≥ 8×8 thì phải gọi hàm này.

---

## 3. Ánh sáng, bóng đổ, khí quyển

### 3.1 Hướng sáng

**Nắng chiếu từ trên-trái.** Mặt sáng là trên và trái, mặt tối là phải và dưới. LimeZu đã vẽ theo hướng này: nhà chính có bóng đổ nướng sẵn sang **phải và dưới**, màu `#3a3a50` alpha 0,39 (đo trên house.png và shop.png). Mọi asset tự vẽ phải theo đúng hướng này.

### 3.2 Bóng đổ

| Đối tượng | Kiểu bóng | Kích thước | Màu |
|---|---|---|---|
| Người, gà, dân làng | oval dưới chân (`FxTextures.shadow`) | rộng ≈ 0,75 thân | `#3a3a50` α 0,39 |
| Đá, gốc, bụi | oval | `body.w × 1,5` (mặc định `add_prop`) | như trên |
| Cây | oval lệch phải +2 px | `tex_w × 0,62` | như trên |
| Công trình | **nướng sẵn trong sprite**: dải bóng 4–16 px ở cạnh phải và cạnh đáy | theo hình | `#3a3a50` α 0,39 |
| Cây trồng | không có bóng (đất cuốc đã đủ tối) | | |
| Vật bay, hạt | không có bóng; hạt có "độ cao giả" thì vẽ chấm bóng 1 px | | |

Luật: một vật chỉ có **một** bóng. Sprite đã có bóng nướng sẵn thì truyền `shadow_width = 0.0` cho `add_prop`.

**Lệch hiện tại**
- ~~Bóng runtime đen xanh lá; nhà kính và chuồng gà dùng bóng oval.~~ Đã sửa: `FxTextures.SHADOW = #3a3a50`; hai công trình có bóng nướng sẵn qua `world_art.bake_shadow()`, `shadow_width = 0`. Các công trình tự vẽ khác (giếng, đình, quán nước…) vẫn dùng bóng oval, sau này gọi `bake_shadow` cho chúng.

### 3.3 Chu kỳ ngày đêm (`DayCycle.KEYS`, đã có)

| Giờ | Tint toàn cảnh | Ý đồ |
|---|---|---|
| 6:00 | `(0.80, 0.85, 1.0)` | sáng sớm lạnh, trong |
| 7:30–15:30 | trắng | màu thật của asset; **mọi kiểm tra màu làm ở khung giờ này** |
| 17:18 | `(1.0, 0.86, 0.62)` | nắng vàng |
| 18:36 | `(0.96, 0.66, 0.56)` | hoàng hôn cam hồng |
| 19:48 | `(0.52, 0.52, 0.8)` | chạng vạng xanh |
| 21:00–2:00 | `(0.38, 0.40, 0.70)` → `(0.32, 0.34, 0.62)` | đêm, vẫn đọc được hình |

Mùa và thời tiết nhân thêm (`SEASON_TINTS`, `WEATHER_TINTS`). Hang: `DARK_TINT`.

Luật đèn:
- Đèn bật khi `night > 0,15–0,25` (khoảng 18:30), nằm trên CanvasLayer riêng nên không bị tint.
- Mỗi công trình có người ở phải có ≥ 1 cửa sổ sáng (`window_rects`). Mỗi đầu cầu, cửa hang, cổng có 1 nguồn sáng (`glows`).
- Màu đèn chỉ có 2 loại: **ấm** `#ffb359` (nhà, đèn đường, đuốc) và **lạnh** (quầng con vật trong mỏ, `MONSTERS.glow`). Không thêm màu thứ ba cho đèn thường.
- Đêm phải tối đủ để đèn có ý nghĩa, nhưng đường đi vẫn đọc được. Kiểm tra lúc 23:00: phân biệt được đường, cỏ, nước trên ảnh chụp.

### 3.4 Color grade toàn cảnh (`scenes/fx/color_grade.gdshader`)

Một ColorRect toàn màn hình đọc lại màn hình, nằm ở CanvasLayer 4 (trên thế giới, quầng sáng và mưa/tuyết; dưới mini-game câu cá ở layer 5 và HUD ở layer 10). `DayCycle._add_grade()` tạo lớp này.

| Tham số | Giá trị | Tác dụng |
|---|---|---|
| `warm` | `(1.0, 0.86, 0.62)` | màu đẩy vào vùng sáng |
| `cool` | `(0.45, 0.48, 0.78)` | màu đẩy vào vùng tối |
| `strength` | 0,32 | mức tách tông; giữ ≤ 0,4 để cỏ LimeZu không ngả vàng úa |
| `saturation` | 1,12 | tăng nhẹ độ tươi |
| `contrast` | 1,06 | tăng nhẹ tương phản cho rõ khối |

Grade nhân **sau** tint ngày/đêm, nên trưa ấm, chiều cam đậm, đêm xanh tím. Kiểm tra bằng `tools/capture_shots.gd` (chụp lúc 12:00, 17:30, 21:00). Khi chỉnh, chỉ đổi tham số shader và kiểm lại cả 3 giờ đó.

---

## 4. Animation và game juice

### 4.1 Nhịp chuẩn

| Chuyển động | Frame | FPS / thời lượng | Nguồn |
|---|---|---|---|
| Đi 4 hướng | 6 | 10 fps | `player.gd` |
| Đứng thở | 6 | 6 fps | `player.gd` |
| Dân làng đi | 6 | 10 fps, tốc độ 34 px/s | `villager.gd` |
| Nước ao/bến ở vùng khác (sông trang trại là ảnh tĩnh, lấp lánh nhờ `water_fx.gd`) | 8 | 0,18 s/frame | `_animated_water_tile` |
| Cây, bụi đung đưa | shader | biên độ 1,4 (cây lớn) / 0,9 (cây nhỏ) | `sway.gdshader` |
| Gà | 2 | nhấp nhô | `chicken.png` |

Luật: chuyển động lặp **dùng frame** (sprite sheet). Phản hồi một lần (vung, nảy, rung) **dùng tween**. Tween không được giữ trạng thái game: trạng thái đổi ngay, tween chỉ trình bày (CLAUDE.md).

### 4.2 Công cụ (`tool_swing.gd`): một nhịp 3 pha

Pha **nhấc** (0,08 s, thân co 0,92×1,08), pha **đánh** (0,08 s, thân bẹt 1,12×0,9, nghiêng 1,5 px về hướng nhìn), pha **hồi** (0,14 s). Khoảnh khắc trúng đích là đầu pha hồi: hạt, âm thanh và rung phải phát **cùng frame** đó.

| Công cụ | Tổng thời lượng | Phản hồi khi trúng |
|---|---|---|
| Cuốc | 0,28 s | đất văng (`dirt`), ô đất nảy |
| Bình tưới | 0,54 s | giọt nước rơi, lấp lánh (`water_drops`, `sparkle`) |
| Rìu | 0,24 s | vụn gỗ + lá, cây rung; đổ: rung màn hình 2 px |
| Cuốc chim | 0,24 s | mảnh đá + tia lửa; vỡ: rung màn hình |
| Liềm | 0,2 s | cỏ bay (`grass_cut`) |
| Cần câu | 0,18 s quăng | phao gợn sóng |

### 4.3 Thang phản hồi (dùng đúng mức, không thổi phồng)

| Mức | Khi nào | Hiệu ứng |
|---|---|---|
| 1, nhỏ | mỗi nhát bình thường | 4–8 hạt, không rung |
| 2, vừa | vật bị phá / thu hoạch | 10–14 hạt + icon bay về người + chữ "+N" |
| 3, lớn | cây đổ, tảng đá vỡ, cá cắn | rung màn hình 2 px / 0,2 s + nhiều hạt |
| 4, hiếm | cá hiếm, thành tựu, lên cấp | popup + nhạc hiệu |

Hạt luôn là ô vuông 1–2 px, màu lấy từ **dải màu của vật liệu nguồn** (mục 2.2), có độ cao giả, nảy rồi tắt trong 0,3–0,8 s.

### 4.4 Cây trồng lớn lên

Mỗi cây có 4 giai đoạn, mỗi giai đoạn 16×32, gốc cố định ở đáy ô. Cao dần theo giai đoạn: hạt ≤ 6 px, mầm ≤ 10 px, đang lớn ≤ 18 px, chín ≤ 28 px và có **quả màu nổi** (đỏ, cam, tím, vàng) để nhìn là biết đã chín. Đổi giai đoạn chạy `bounce` một lần.

---

## 5. UI, HUD và icon

### 5.1 Chất liệu (`UiSkin`, đã có)

Khung gỗ `#6b3d1a/#a8682f/#d08a45`, ruột giấy da `#f6e3b4`, viền `#2a1a0e`, chữ trên giấy `#3b2614`, chữ trên thế giới `#fff2d6` có viền 3 px. Ô chọn: viền vàng `#ffd24a`. Mọi bảng mới dùng `UiSkin.panel()`/`draw_slot()`, không tự vẽ StyleBox.

### 5.2 Chữ: lỗi lớn thứ hai

Dự án **chưa có font pixel**, đang dùng font mặc định của Godot (vector, khử răng cưa) ở cỡ 7–11 px trong viewport 640×360. Khi phóng to bằng số nguyên, chữ sẽ nhòe và lệch phong cách pixel.

- **Đã áp dụng:** font chữ thường **Be Vietnam Pro Medium** (OFL, thiết kế cho dấu tiếng Việt), file `assets/fonts/be_vietnam_pro_medium.ttf`, đặt cho toàn game ở `project.godot` (`gui/theme/custom_font`) cho dễ đọc. Stretch mode `canvas_items` để chữ vẽ ở độ phân giải cửa sổ; pixel art vẫn phóng nguyên lần, filter Nearest. (Trước đây dùng font pixel Tiny5.)
- **Chỉ 2 cỡ chữ.** Giữ 2 cỡ (8 và 16, đơn vị 640×360) từ thời font pixel cho bố cục UI nhất quán. Muốn phân cấp thì dùng màu, viền hoặc chữ đậm thay cho cỡ chữ:

| Hằng | Cỡ | Dùng cho |
|---|---|---|
| `UiSkin.FONT` | 8 | mọi chữ: gợi ý, nội dung, nút, tooltip, tên NPC, chữ bay |
| `UiSkin.FONT_BIG` | 16 | giờ và vàng trên HUD, tiêu đề màn hình |

Đã thay các cỡ 7–11 rải rác trong code UI, `fx.gd` và `fishing_minigame.gd` bằng hai hằng này. Bảng đồng hồ HUD giờ nới sang trái khi chữ dài hơn (`grow_horizontal`).

### 5.3 Icon và trạng thái

- Icon 16×16: viền kín `#3a3a50`, chủ thể chiếm 12–14 px, hướng sáng trên-trái, nền trong suốt. Mỗi icon phải nhận ra được qua **hình bóng** (silhouette) khi tô đen.
- Icon cùng họ (quặng, cá, hạt giống) dùng chung một khuôn hình và khác nhau ở màu. Riêng hạt giống phải có túi giấy để khác với nông sản.
- Ô mục tiêu (`tile_cursor.gd`): trắng = trung tính, xanh `(0.55, 1, 0.55)` = làm được, đỏ `(1, 0.45, 0.4)` = không làm được. Không dùng xanh/đỏ cho việc khác trên HUD.
- Số lượng trên ô: góc dưới-phải, chữ cỡ S, viền tối.
- HUD neo theo góc (đồng hồ và vàng ở trên-phải, thể lực/máu ở dưới-phải, hotbar ở dưới-giữa). Không đặt gì che vùng 1/3 giữa màn hình, nơi nhân vật đứng.

---

## 6. Quy trình làm asset

1. Asset LimeZu: thêm qua `tools/import_limezu_assets.sh` → liệt kê trong `DecorCatalog` → kiểm cỡ theo mục 1.2.
2. Asset tự vẽ: viết hàm trong `tools/*_art.gd` → **chỉ lấy màu từ hằng palette** (không viết `Color("…")` rời trong hàm vẽ) → chạy `generate_art.gd` → `--import`.
3. Chụp màn hình lúc 12:00, đặt asset mới cạnh nhân vật và một asset LimeZu cùng loại, rồi so theo checklist mục 7.

Bảng màu nằm ở `tools/art_palette.gd` (hằng thuần, không có class_name vì script `--script` không tham chiếu được class_name). Mọi file art `preload` file này. Không khai báo lại hằng màu trong file art.

---

## 7. Checklist rà soát hình ảnh

Mỗi asset mới hoặc mỗi lần rà soát một khu vực đều chạy hết danh sách:

- [ ] Kích thước là bội số của 16 và đúng hàng trong bảng 1.2 so với nhân vật 1×2 ô
- [ ] Gốc node ở đáy-giữa; đứng sau/trước vật đúng thứ tự khi đi vòng quanh
- [ ] Va chạm chỉ ở chân/tường, tán và mái không chặn
- [ ] Viền `#3a3a50`, không có `#211914` hay đen thuần
- [ ] Mọi màu nằm trong dải mục 2.2; cùng vật liệu thì cùng dải với LimeZu
- [ ] Mảng lớn hơn 8×8 có ≥ 3 bậc màu
- [ ] Bóng hướng phải-dưới, màu `#3a3a50` α ~0,39, chỉ một bóng
- [ ] Ảnh xám: vật tương tác tách khỏi nền ≥ 2 bậc sáng
- [ ] Ban đêm (23:00) vẫn đọc được; công trình có cửa sổ/đèn sáng
- [ ] Hạt hiệu ứng lấy màu từ dải vật liệu nguồn
- [ ] Chữ dùng font Be Vietnam Pro, cỡ `UiSkin.FONT` hoặc `FONT_BIG`
- [ ] Không scale sprite (trừ tween tạm); không `z_index` ngoài bảng 1.4

### Danh sách sửa theo ưu tiên (từ đo đạc trên)

| # | Việc | File | Công sức |
|---|---|---|---|
| ✅ P1 | Đổi `OUTLINE` art tự sinh sang `#3a3a50` | `tools/world_art.gd`, `tools/generate_art.gd` | xong |
| ✅ P1 | Font Be Vietnam Pro (trước là Tiny5) + 2 cỡ chữ | `project.godot`, `scenes/ui/ui_skin.gd`, code UI | xong |
| ✅ P1 | Màu bóng `FxTextures.shadow` → `#3a3a50` | `scenes/fx/fx_textures.gd` | xong |
| ✅ P2 | Đá/gỗ tự vẽ → dải ấm lệch sắc độ; cỏ vách đá → cỏ nền; tô khối; color grade | `tools/art_palette.gd`, `world_art.gd`, `color_grade.gdshader` | xong |
| ✅ P2 | Palette hạt `fx.gd` (nước, đá, gỗ) khớp vật liệu | `scenes/fx/fx.gd` | xong |
| ✅ P2 | Phóng nhà kính lên 7×6 (112×96), chuồng gà lên 6×5 (96×80), có bóng nướng sẵn (`bake_shadow`) | `tools/world_art.gd`, `farm_structures.gd` | xong, cửa giữ nguyên ô |
| ✅ P3 | Gom palette vào `tools/art_palette.gd` | tools | xong |
| P3 | Cây 80×96 chỉ đặt ở bìa rừng | `map_builder.gd _scatter_trees` | nhỏ |
