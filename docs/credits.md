# Nguồn asset

| File | Nguồn | Giấy phép |
|---|---|---|
| `assets/limezu/*` (cỏ, đất, đường, nước động, cầu, nhà gỗ Country House, cửa hàng, cây, bụi, hoa, đá, hàng rào, thùng cá, bướm, nhân vật nữ Premade Character 10, nội thất Generic Home 1) | "Modern Exteriors" và "Modern Interiors" của LimeZu, https://limezu.itch.io | Bản quyền LimeZu: được dùng và chỉnh sửa trong game (kể cả thương mại), **không được phân phối lại hay bán lại asset**, bắt buộc ghi công limezu.itch.io |
| `assets/sprites/objects.png` (đồng xu, bong bóng "!") | "Zelda-like tilesets and sprites" của ArMM1998, https://opengameart.org/content/zelda-like-tilesets-and-sprites | CC0 |
| `assets/sprites/crops.png`, `items.png`, `shipping_bin.png`, `chimney.png`, `lamp_post.png`, `lily_pads.png`, `weeds.png` | Sinh bằng `tools/generate_art.gd` | Của dự án |
| `assets/sprites/greenhouse.png`, `coop.png`, `cliff.png`, `cave_mouth.png`, `boulder.png`, `cave_rocks.png`, `signpost.png`, `chicken.png`, `greenhouse_inside.png`, `coop_inside.png`, `cave_inside.png`, `town_shops.png`, `fountain.png`, `bench.png`, `cobble.png`, `twig.png`, `large_stump.png` | Sinh bằng `tools/world_art.gd` (chạy qua `tools/generate_art.gd`) | Của dự án |
| Bóng đổ, quầng sáng, theme UI gỗ | Sinh lúc chạy trong `scenes/fx/fx_textures.gd`, `scenes/ui/ui_skin.gd` | Của dự án |
| Âm thanh | Tổng hợp bằng code trong `scripts/audio/sound_bank.gd` | Của dự án |

## Asset LimeZu không nằm trong git

Vì giấy phép cấm phân phối lại, thư mục `assets/limezu/` bị `.gitignore` bỏ qua. Mỗi máy cần chép lại từ bộ asset đã mua:

```sh
tools/import_limezu_assets.sh "/đường/dẫn/tới/pixel game"
$GODOT --headless --path . --import
```

Thư mục nguồn phải chứa `modernexteriors-win/` và `moderninteriors-win/`. Danh sách file được chép nằm trong script.
