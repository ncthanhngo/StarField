# Stardew (Godot 4.7, GDScript, renderer Compatibility)

## Lệnh
- Godot: `GODOT=/Applications/Godot.app/Contents/MacOS/Godot`
- Lần đầu trên máy mới: `tools/import_limezu_assets.sh "/Users/soi/dev/01-Evselab-Portal/sources/pixel game"` rồi `--import` (asset LimeZu không nằm trong git)
- Kiểm tra sau mỗi lần sửa: `$GODOT --headless --path . --quit-after 300`, đọc lỗi trong output
- Test gameplay: `$GODOT --headless --path . --script res://tests/gameplay_test.gd` (in `RESULT: PASS`)
- Import lại tài nguyên (sau khi thêm/đổi ảnh hoặc class_name): `$GODOT --headless --path . --import`
- Sinh lại art (ô đất, cây trồng, icon): `$GODOT --headless --path . --script res://tools/generate_art.gd`
- Mở editor: `$GODOT --path . -e`

## Cấu trúc
- `scenes/main.tscn`: nối Farm với HUD, xử lý đi ngủ / sang ngày mới
- `scenes/world/map_builder.gd`: dựng tileset, sông uốn lượn + cầu, đường/ruộng autotile, nhà, hòm bán, cửa hàng, hàng rào, cây và trang trí, bóng đổ, lớp chi tiết cỏ (seed cố định); `decor_catalog.gd` liệt kê sprite trang trí
- `scenes/world/farm.gd`: gọi MapBuilder; giữ trạng thái ô đất/cây/cỏ dại (cuốc trên mọi ô cỏ trống trong `map.tillable`; đất bỏ không 3 ngày thành cỏ; cỏ dại lan mỗi đêm); `soil_renderer.gd` vẽ đất thành vùng mép ngoằn ngoèo; `house_interior.gd` dựng trong nhà (đặt ngoài bản đồ, ở x=1600; cửa nhà mở bằng chuột phải, `main.gd` làm hiệu ứng mờ khi ra vào); điều phối nút hành động; kích hoạt hiệu ứng (`tile_cursor.gd`: ô mục tiêu)
- `scenes/fx/`: lớp trình bày, không chứa luật chơi: `fx.gd` (hạt, gợn sóng, chữ bay, rung màn hình), `day_cycle.gd` (ánh sáng ngày/đêm, quầng sáng), `water_fx.gd` (mặt sông, bóng cá, lá súng), `ambient_life.gd` (bướm, đom đóm), `sway.gdshader` (cây đung đưa), `fx_textures.gd` (bóng đổ, quầng sáng)
- `scenes/player/`: nhân vật (sheet LimeZu 16×32: hàng idle/walk, 6 frame mỗi hướng phải-lên-trái-xuống), ô mục tiêu trước mặt, vùng tương tác; `tool_swing.gd` vẽ động tác vung công cụ
- `scenes/fishing/`: quăng câu, chờ cắn, mini-game kéo cá
- `scenes/ui/`: HUD, hotbar + tooltip, túi đồ, cửa hàng, popup bắt cá (dựng bằng code); `ui_skin.gd` sinh theme gỗ/giấy da; `hud_widgets.gd` (đồng hồ, thanh thể lực, popup)
- `scripts/autoload/`: `Backend` (lưu trữ/mạng), `GameTime` (giờ, ngày), `GameState` (Gold, thể lực, túi đồ), `Sfx` (phát âm thanh, âm nền); công thức tổng hợp âm ở `scripts/audio/sound_bank.gd`
- `scripts/data/item_db.gd`: số liệu vật phẩm, cây trồng, cá, cửa hàng
- `docs/gameplay.md`: luật chơi; `docs/credits.md`: nguồn asset

## Quy ước
- GDScript có type hint; tab để thụt lề
- Pixel art: tile 16×16, nhân vật 16×32; viewport 640×360, scale nguyên, filter Nearest
- Scene và script đặt cùng thư mục theo tính năng (scenes/player/…)
- Input dùng action trong Project Settings: `move_*`, `interact`, `use_tool`, `inventory`, `hotbar_1..9`, `hotbar_next/prev`; không đọc phím trực tiếp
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
