# Stardew (Godot 4.7, GDScript, renderer Compatibility)

## Lệnh
- Godot: `GODOT=/Applications/Godot.app/Contents/MacOS/Godot`
- Kiểm tra sau mỗi lần sửa: `$GODOT --headless --path . --quit-after 300`, đọc lỗi trong output
- Import lại tài nguyên (sau khi thêm/đổi ảnh): `$GODOT --headless --path . --import`
- Mở editor: `$GODOT --path . -e`

## Cấu trúc
- `scenes/main.tscn`: scene chính, gồm `world/farm` và `ui/hud`
- `scenes/player/`: nhân vật (CharacterBody2D, Camera2D con)
- `scenes/world/`: bản đồ; `farm.gd` tự sinh map tạm khi TileMapLayer `Ground` trống
- `scenes/ui/`: HUD và giao diện
- `scripts/autoload/`: `Backend` (lưu trữ/mạng), `GameTime` (đồng hồ, ngày)
- `resources/`: TileSet và các resource dùng chung
- `assets/`: sprite, tileset, audio, font đã xuất (ảnh hiện tại là placeholder)

## Quy ước
- GDScript có type hint; tab để thụt lề
- Pixel art: tile 16×16, nhân vật 16×32; viewport 640×360, scale nguyên, filter Nearest
- Scene và script đặt cùng thư mục theo tính năng (scenes/player/…)
- Input dùng action trong Project Settings: `move_*`, `interact`, `use_tool`, `inventory`; không đọc phím trực tiếp
- Lưu file chỉ dùng user://; không dùng Thread; giữ khả năng xuất bản Web
- Mọi truy cập lưu trữ/mạng đi qua autoload Backend

## Cẩn thận
- Sửa .tscn: giữ nguyên uid và ext_resource id; ưu tiên tạo node bằng code nếu phức tạp
- Không sửa thư mục .godot/ và art_src/
