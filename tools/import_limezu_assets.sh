#!/usr/bin/env bash
# Copies the LimeZu "Modern Interiors" + "Modern Exteriors" files this game uses into assets/limezu/.
# The pack is licensed (limezu.itch.io): it may be used in the game but NOT redistributed,
# so assets/limezu/ is git-ignored. Run once per checkout:
#   tools/import_limezu_assets.sh "/path/to/pixel game"
set -euo pipefail

SRC="${1:?usage: $0 <folder containing modernexteriors-win and moderninteriors-win>}"
DEST="$(cd "$(dirname "$0")/.." && pwd)/assets/limezu"
EXT="$SRC/modernexteriors-win/Modern_Exteriors_16x16"
SORT="$EXT/ME_Theme_Sorter_16x16"
CHAR="$SRC/moderninteriors-win/2_Characters/Character_Generator/0_Premade_Characters/16x16"

mkdir -p "$DEST"
copy() { cp "$1" "$DEST/$2"; echo "  $2"; }

copy "$SORT/1_Terrains_and_Fences_16x16.png" terrain.png
copy "$SORT/11_Camping_16x16.png" camping.png
copy "$EXT/Animated_16x16/Animated_Terrains_16x16/Water_Tileset_16x16.png" water.png
copy "$SORT/9_Shopping_Center_and_Markets_Singles_16x16/ME_Singles_Shopping_Center_and_Markets_16x16_Market_Small_1.png" shop.png
copy "$SORT/17_Garden_Singles_16x16/ME_Singles_Garden_16x16_Big_Wood_Cart_Empty.png" shipping_cart.png
copy "$SORT/11_Camping_Singles_16x16/ME_Singles_Camping_16x16_Tree_1.png" tree_1.png
copy "$SORT/11_Camping_Singles_16x16/ME_Singles_Camping_16x16_Tree_7.png" tree_2.png
copy "$SORT/11_Camping_Singles_16x16/ME_Singles_Camping_16x16_Fish_Crate_1.png" fish_crate.png
copy "$CHAR/Premade_Character_04.png" farmer.png
echo "LimeZu assets copied to $DEST"
