# Stardew (Godot 4.7, GDScript, renderer Compatibility)

## Lệnh
- Godot: `GODOT=/Applications/Godot.app/Contents/MacOS/Godot`
- Lần đầu trên máy mới: `tools/import_limezu_assets.sh "/Users/soi/dev/01-Evselab-Portal/sources/pixel game"` rồi `--import` (asset LimeZu không nằm trong git)
- Kiểm tra sau mỗi lần sửa: `$GODOT --headless --path . --quit-after 300`, đọc lỗi trong output
- Test gameplay: `$GODOT --headless --path . --script res://tests/gameplay_test.gd` (in `RESULT: PASS`); cốt truyện, nhịp hai năm, quà/tuần, tim cuối: `--script res://tests/progression_test.gd`; nhà truyền thống, cây ăn quả, tổ ong, chuồng lớn, vịt: `--script res://tests/year2_content_test.gd`
- Import lại tài nguyên (sau khi thêm/đổi ảnh hoặc class_name): `$GODOT --headless --path . --import`
- Sinh lại art (cây trồng, icon, công trình, nội thất; phần công trình ở `tools/world_art.gd`, icon từ số 88 trở đi và cây trồng mới vẽ theo bảng tham số ở `tools/item_art_extra.gd`): `$GODOT --headless --path . --script res://tools/generate_art.gd`
- Mở editor: `$GODOT --path . -e`
- Chụp màn hình vài điểm trên trang trại (cần cửa sổ, không headless): `$GODOT --path . --script res://tools/capture_shots.gd -- <thư mục>`

## Cấu trúc
- `scenes/main.tscn`: nối Farm với HUD, xử lý đi ngủ / sang ngày mới
- `scenes/world/map_builder.gd`: dựng trang trại theo ảnh bố cục `assets/maps/farm_kind.png` + `farm_height.png` (`scripts/data/farm_layout.gd`: màu → loại ô, marker công trình, độ cao, vách); `farm_terrain.gd` ô nước/đường/cát/đảo, ảnh mặt đất `farm_terrain.png` (`tools/farm_terrain_art.gd`), cầu, va chạm; nhà ở giữa (`tools/farmhouse_art.gd`), hòm bán, cửa hàng, đèn, rào vườn, cây và trang trí, lớp chi tiết cỏ (seed cố định); `farm_landmarks.gd` hộp thư, giếng, cây đa; `farm_structures.gd` hang, nhà kính, chuồng gà + bãi rào, lối ra, tảng đá, gốc lớn, cảnh trang trí (`tools/landmark_art.gd`; chức năng hải đăng/cối xay nước/thuyền ở `farm_scenery.gd`, thuyền ra `sea_isle_area.gd`); `decor_catalog.gd` liệt kê sprite trang trí. Sửa ảnh bố cục → `--import` → generate_art → test; tăng `SaveGame.LAYOUT`
- `scripts/data/world_db.gd`: số liệu tài nguyên (máu, công cụ, rơi đồ) và vị trí công trình/vùng
- Vùng (`zone.gd` lớp gốc, đặt ngoài bản đồ theo `WorldDB.ZONE_ORIGINS`): `house_interior.gd`, `greenhouse_interior.gd`, `coop_interior.gd`, `cave_interior.gd` (tầng 1 của mỏ, sảnh), `mine_floor.gd` (zone "mine": tầng 2–100 dựng lại từ `scripts/mine_generator.gd`, hang sinh theo `hash([ngày, tầng])`), `forest_area.gd` (thác + hồ câu, vào từ mép Đông), `ferry_area.gd` (bến đò, nam của làng; đò sang `islet_area.gd` cồn giữa sông), `town_area.gd` (làng + 5 cửa tiệm + đường 3: trạm y tế, lớp học, đình, nhà dân; `town_services.gd` xử lý khi gõ cửa); `farm.gd` chuyển vùng (`go_to`), `main.gd` làm xác nhận + mờ màn hình
- Mỏ 100 tầng: số liệu `scripts/data/mine_db.gd` (vùng, quái, trùm, rương tầng nghỉ, độ khó); `scenes/world/mine.gd` điều khiển (thang, thang dây, thang máy `scenes/ui/mine_lift_panel.gd`, rương + mạch nước, nham thạch, băng, nhẫn); `mine_monsters.gd` quái + đạn (AI walk/fly/hop/charge/shoot); `mine_bosses.gd` 4 trùm, mọi đòn có vùng báo trước ≥ 0,6 giây; Bác Tám ở sảnh (`scenes/npc/mine_elder.gd`) tặng kiếm rỉ và giao nhiệm vụ diệt trùm `MineDB.QUESTS`, mỗi trùm rơi kiếm tốt hơn; trang bị/buff/tim đá ở `GameState` (`hurt_by` trừ phòng thủ, tối thiểu 1), vũ khí theo `ItemDB.WEAPON_KINDS` (`FarmTools.crits` tắt chí mạng cho test), trang Trang bị `scenes/ui/equipment_page.gd`; art `tools/mine_art.gd` + icon `tools/mine_item_art.gd` (icon 158+); chụp màn hình mỏ: `$GODOT --path . --script res://tools/capture_mine.gd -- <thư mục>`
- `resource_field.gd` + `resource_node.gd`: cây/gốc/đá/tảng đá chặt-đập, rơi đồ, mọc lại; `livestock.gd`: gà, máng ăn, cửa chuồng, trứng
- `scenes/world/farm.gd`: gọi MapBuilder; giữ trạng thái ô đất/cây/cỏ dại (cuốc trên mọi ô cỏ trống trong `map.tillable`; đất bỏ không 3 ngày thành cỏ; cỏ dại lan mỗi đêm); `soil_renderer.gd` vẽ đất thành vùng mép ngoằn ngoèo; điều phối nút hành động và gợi ý (`prompt_text`); `farm_tools.gd`: tác dụng của vật phẩm đang cầm (cuốc, tưới, rìu, cuốc chim, liềm, cần câu, hạt, đồ ăn); kích hoạt hiệu ứng (`tile_cursor.gd`: ô mục tiêu)
- `scenes/fx/`: lớp trình bày, không chứa luật chơi: `fx.gd` (hạt, gợn sóng, chữ bay, rung màn hình), `day_cycle.gd` (ánh sáng ngày/đêm, quầng sáng, lớp grade `color_grade.gdshader`), `water_fx.gd` (mặt sông, bóng cá, lá súng), `ambient_life.gd` (bướm, đom đóm), `sway.gdshader` (cây đung đưa), `water_shimmer.gdshader` (sóng + bọt trên nước vẽ), `fx_textures.gd` (bóng đổ, quầng sáng)
- `scenes/player/`: nhân vật (sheet LimeZu 16×32: hàng idle/walk, 6 frame mỗi hướng phải-lên-trái-xuống), ô mục tiêu trước mặt, vùng tương tác; `tool_swing.gd` vẽ động tác vung công cụ
- `scenes/fishing/`: quăng câu, chờ cắn, mini-game kéo cá
- `scenes/ui/`: HUD, hotbar + tooltip, túi đồ, cửa hàng, popup bắt cá (dựng bằng code); `ui_skin.gd` sinh theme gỗ/giấy da; `hud_widgets.gd` (đồng hồ, thanh thể lực, popup)
- `scripts/save_game.gd`: lưu/tải mỗi đêm (GameState, ngày, ô đất, cỏ, tài nguyên, chuồng gà, đồ hái lượm, Progress); test tắt `Backend.enabled` và `main.show_title`
- Mùa: `GameTime.season()` (28 ngày/mùa), `ItemDB.CROPS[*].seasons`, `ShopDB.stock_for`; `forage.gd` đồ hái lượm theo mùa
- Thời tiết: `GameTime.weather_for(day)` (tất định, không lưu), mưa tưới ở `Farm.apply_weather`; tuyết mùa Đông = global shader `snow_cover` (`snow.gdshaderinc`), băng suối `Farm.is_frozen`; `weather_fx.gd` hạt mưa/tuyết
- Dân làng/lễ hội: dữ liệu `scripts/data/town_db.gd` (lịch trình, lễ hội Việt, câu đố); `scenes/npc/villager.gd` (sheet nông dân đổi màu, đi theo đường), `social.gd` (nói chuyện, tặng quà, lì xì, quà hội), `farm_neighbour.gd` (Chị Mai ở nhà gỗ trên trang trại, `TownDB.NEIGHBOUR`), `festival_games.gd` (bầu cua, tìm bánh trôi, bắt sâu, đố đèn, đèn hoa đăng, thả cá chép); `scenes/world/shop_interior.gd` phòng trong 5 tiệm (zone `shop_<id>`, chủ tiệm đứng quầy); `town_area.refresh` + `path` (AStarGrid2D đường phố), ao làng (ô nước gộp vào `map.river`/`fishable`); sự kiện theo tim `TownDB.HEART_EVENTS`, phát ở `main.play_heart_event`; tình bạn/giải lưu trong `Progress`
- Chế tạo/đặt đồ: `scripts/data/craft_db.gd`, `scenes/world/placeables.gd` (rương, đuốc, rào, lối đá, đồ kỷ niệm); thư: `scripts/data/mail_db.gd` + `Progress.mailbox`; sổ công đức trùng tu đình: dữ liệu `scripts/data/bundle_db.gd`, trạng thái + nộp đồ + quà + mở khóa ở `Progress` (`donate`, `room_unlocked`: tiện ích chạy từ sáng hôm sau), UI `scenes/ui/bundle_panel.gd`, lễ khánh thành `main.play_inauguration`; túi đồ có thể 36 ô (`GameState.bag_size`/`fit_bag`), dùng `GameState.slots.size()` thay vì `INVENTORY_SIZE`; menu E: `scenes/ui/game_menu.gd` (các trang `*_page.gd`, `chest_panel.gd`)
- Nội dung mở theo chương: nhà truyền thống (`scripts/data/heritage_db.gd`, 40 cổ vật loại `artifact` trong ItemDB, ô đất xáo `scenes/world/dig_spots.gd`, góp ở `TownServices.give_artifacts`, `Progress.heritage`); cây ăn quả + tổ ong (`orchard_db.gd`, `scenes/world/orchard.gd`); chuồng lớn (marker `barn` là ô cửa, bãi 8×5 ô giữ trống tới khi xây, `scenes/world/barn_herd.gd` hiện chuồng + bò/dê, `barn_interior.gd`), nâng cấp chuồng gà + vịt trong `livestock.gd`/`coop_interior.gd`; công trình và vật nuôi mua ở `Progress.buildings`/`Progress.animals` (dịch vụ `building`/`animal` trong ShopDB); icon từ 205 ở `tools/year2_item_art.gd`, art công trình/con vật ở `tools/year2_world_art.gd`
- Cốt truyện tám mùa: dữ liệu `scripts/data/progression_db.gd` (chương mở theo mùa, việc theo `Progress.stat_value` hoặc "give" nộp ở đình), trạng thái ở `Progress` (`_open_chapters` mỗi sáng trong `deliver_mail`, `_check_chapter` sau mỗi lần kiểm thành tựu), thư `chapter:N` ở `MailDB.letter`, trang `scenes/ui/quest_page.gd`; nội dung mới mở theo năm thì gắn vào chương, đừng khóa theo `GameTime.year()` rải rác
- Kỹ năng/nghề/thành tựu: dữ liệu `scripts/data/skill_db.gd`, trạng thái + hiệu ứng ở autoload `Progress`; UI `journal_panel.gd` (phím K), `choice_panel.gd` (màn tiêu đề, chọn nghề)
- `scripts/autoload/`: `Progress` (XP, nghề, thống kê, thành tựu), `Backend` (lưu trữ/mạng), `GameTime` (giờ, ngày), `GameState` (Gold, thể lực, túi đồ), `Sfx` (phát âm thanh, âm nền); công thức tổng hợp âm ở `scripts/audio/sound_bank.gd`
- `scripts/data/item_db.gd`: số liệu vật phẩm, cây trồng, cá (vùng/mùa/thời tiết/giờ: `roll_fish`, `fish_active`), đồ hái lượm theo vùng (`FORAGE`), đồ ăn; chất lượng: ô túi đồ là `{"id", "count", "q"}` (q 0 thường / 1 bạc / 2 vàng, thiếu = 0), giá luôn qua `ItemDB.sell_price(id, q)`, `GameState.add_item(id, n, q)`, `count_of`/`remove_item` với q = -1 là mọi chất lượng; `shop_db.gd`: các cửa hàng (giờ mở, hàng bán, dịch vụ: gà, nâng cấp công cụ); `scenes/ui/shop_panel.gd` hiển thị bất kỳ cửa hàng nào
- `docs/gameplay.md`: luật chơi; `docs/credits.md`: nguồn asset

## Quy ước
- GDScript có type hint; tab để thụt lề
- Pixel art: tile 16×16, nhân vật 16×32; viewport 640×360, scale nguyên, stretch aspect `expand` (toàn màn hình thấy rộng hơn, không phải phóng to: UI phải neo theo cạnh, không giả định 640×360; `Farm._mask_outside` che đen ngoài vùng hiện tại), filter Nearest; F11 / Alt+Enter bật toàn màn hình (`main.gd`, lưu ở Backend slot `settings`)
- Chuẩn hình ảnh và bố cục: `docs/art-bible.md`, `docs/level-design-spec.md` (viền `#3a3a50`, bóng phải-dưới; màu art tự vẽ chỉ lấy từ `tools/art_palette.gd`; grade nóng-lạnh `scenes/fx/color_grade.gdshader`)
- Chữ: font Tiny5 đặt trong Project Settings; cỡ chữ chỉ dùng `UiSkin.FONT` (8) hoặc `UiSkin.FONT_BIG` (16), không viết số
- Scene và script đặt cùng thư mục theo tính năng (scenes/player/…)
- Input dùng action trong Project Settings: `move_*`, `interact`, `use_tool`, `inventory`, `journal`, `hotbar_1..9`, `hotbar_next/prev`; không đọc phím trực tiếp
- Chặn input khi có menu/câu cá qua `GameState.ui_open` / `GameState.fishing`
- Lưu file chỉ dùng user://; không dùng Thread; giữ khả năng xuất bản Web
- Mọi truy cập lưu trữ/mạng đi qua autoload Backend
- Asset LimeZu chỉ để trong `assets/limezu/` (git-ignored), thêm file mới qua `tools/import_limezu_assets.sh`; không commit, không copy ra thư mục khác
- Asset bên ngoài khác chỉ dùng loại CC0 hoặc tương đương; mọi nguồn ghi vào `docs/credits.md`

## Cẩn thận
- Hiệu ứng chỉ là trình bày: trạng thái game (đất, cây, túi đồ, câu cá) phải đổi ngay lập tức, không chờ tween/timer (test dựa vào điều này)
- Không dùng `z_index` âm cho node con của nhân vật/vật thể (sẽ chìm dưới lớp đất); đổi thứ tự con hoặc `show_behind_parent`
- Control neo (anchor) trong HUD: đặt vị trí khi `resized` hoặc dùng offset, vì `position` lúc chạy là toạ độ tuyệt đối
- Sửa .tscn: giữ nguyên uid và ext_resource id; ưu tiên tạo node bằng code nếu phức tạp
- Script chạy bằng `--script` không được tham chiếu tĩnh class_name của game (biên dịch trước autoload): dùng biến không kiểu
- Không sửa thư mục .godot/ và art_src/
