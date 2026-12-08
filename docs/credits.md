# Nguồn asset

| File | Nguồn | Giấy phép |
|---|---|---|
| `assets/limezu/*` (cỏ, đất, đường, nước động, cầu, nhà gỗ Country House, cửa hàng, cây, bụi, hoa, đá, hàng rào, thùng cá, bướm, nhân vật nữ Premade Character 10, nội thất Generic Home 1) | "Modern Exteriors" và "Modern Interiors" của LimeZu, https://limezu.itch.io | Bản quyền LimeZu: được dùng và chỉnh sửa trong game (kể cả thương mại), **không được phân phối lại hay bán lại asset**, bắt buộc ghi công limezu.itch.io |
| `assets/sprites/objects.png` (đồng xu, bong bóng "!") | "Zelda-like tilesets and sprites" của ArMM1998, https://opengameart.org/content/zelda-like-tilesets-and-sprites | CC0 |
| `assets/sprites/crops.png`, `items.png`, `shipping_bin.png`, `chimney.png`, `lamp_post.png`, `lily_pads.png`, `weeds.png` | Sinh bằng `tools/generate_art.gd` | Của dự án |
| `assets/sprites/greenhouse.png`, `coop.png`, `cliff.png`, `cave_mouth.png`, `boulder.png`, `cave_rocks.png`, `signpost.png`, `chicken.png`, `greenhouse_inside.png`, `coop_inside.png`, `cave_inside.png`, `town_shops.png`, `fountain.png`, `bench.png`, `cobble.png`, `twig.png`, `large_stump.png`, `farmhouse.png`, `cabin.png` (`tools/farmhouse_art.gd`), `farm_terrain.png` (`tools/farm_terrain_art.gd`), `lighthouse.png`, `windmill.png`, `watermill.png`, `watchtower.png`, `boat.png` (`tools/landmark_art.gd`), `seed_shop.png` (`tools/shop_art.gd`), `islet_sand.png`, `sea_isle_sand.png` (`tools/isle_sand_art.gd`); bố cục `assets/maps/farm_kind.png`, `farm_height.png` | Sinh bằng `tools/world_art.gd` (chạy qua `tools/generate_art.gd`) | Của dự án |
| `assets/sprites/player_girl.png` (nhân vật chính, khung 16×32 bố cục LimeZu) | Thu từ ảnh mẫu nhân vật do người dùng tạo bằng AI; script `build_player_sheet.py` để ngoài repo | Của dự án |
| Bóng đổ, quầng sáng, theme UI gỗ | Sinh lúc chạy trong `scenes/fx/fx_textures.gd`, `scenes/ui/ui_skin.gd` | Của dự án |
| `assets/fonts/tiny5.ttf` (font chữ toàn game) | Tiny5 của Stefan Schmidt, https://github.com/Gissio/font_tiny5 (bản Google Fonts) | SIL Open Font License 1.1, bản giấy phép ở `assets/fonts/tiny5-ofl.txt` |
| `assets/audio/kenney_impact-sounds/*` (bước chân trên cỏ, đất, gỗ, đá, tuyết; tiếng cuốc, chặt cây, đập đá, đánh con vật; dùng trong `scripts/autoload/sfx.gd` `FILES`) | "Impact Sounds" của Kenney, https://kenney.nl/assets/impact-sounds | CC0, bản giấy phép ở `assets/audio/kenney_impact-sounds/License.txt` |
| Âm thanh còn lại (nhạc nền, âm nền, tiếng giao diện, câu cá...) | Tổng hợp bằng code trong `scripts/audio/sound_bank.gd` | Của dự án |

## Asset LimeZu không nằm trong git

Vì giấy phép cấm phân phối lại, thư mục `assets/limezu/` bị `.gitignore` bỏ qua. Mỗi máy cần chép lại từ bộ asset đã mua:

```sh
tools/import_limezu_assets.sh "/đường/dẫn/tới/pixel game"
$GODOT --headless --path . --import
```

Thư mục nguồn phải chứa `modernexteriors-win/` và `moderninteriors-win/`. Danh sách file được chép nằm trong script.
