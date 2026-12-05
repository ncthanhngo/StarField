# Nguồn asset

| File | Nguồn | Giấy phép |
|---|---|---|
| `assets/limezu/*` (cỏ, đất, đường, nước động, cầu, nhà gỗ, cửa hàng, xe gỗ, cây, thùng cá, nhân vật) | "Modern Exteriors" và "Modern Interiors" của LimeZu, https://limezu.itch.io | Bản quyền LimeZu: được dùng và chỉnh sửa trong game (kể cả thương mại), **không được phân phối lại hay bán lại asset**, bắt buộc ghi công limezu.itch.io |
| `assets/sprites/objects.png` (đồng xu, bong bóng "!") | "Zelda-like tilesets and sprites" của ArMM1998, https://opengameart.org/content/zelda-like-tilesets-and-sprites | CC0 |
| `assets/tilesets/farm_tiles.png`, `assets/sprites/crops.png`, `assets/sprites/items.png` | Sinh bằng `tools/generate_art.gd` | Của dự án |
| Âm thanh | Tạo bằng code trong `scripts/autoload/sfx.gd` | Của dự án |

## Asset LimeZu không nằm trong git

Vì giấy phép cấm phân phối lại, thư mục `assets/limezu/` bị `.gitignore` bỏ qua. Mỗi máy cần chép lại từ bộ asset đã mua:

```sh
tools/import_limezu_assets.sh "/đường/dẫn/tới/pixel game"
$GODOT --headless --path . --import
```

Thư mục nguồn phải chứa `modernexteriors-win/` và `moderninteriors-win/`. Danh sách file được chép nằm trong script.
