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
INT_ANIM="$SRC/moderninteriors-win/3_Animated_objects/16x16/spritesheets"
CHAR="$SRC/moderninteriors-win/2_Characters/Character_Generator/0_Premade_Characters/16x16"

mkdir -p "$DEST"
copy() { cp "$1" "$DEST/$2"; echo "  $2"; }

copy "$SORT/1_Terrains_and_Fences_16x16.png" terrain.png
copy "$SORT/11_Camping_16x16.png" camping.png
copy "$EXT/Animated_16x16/Animated_Terrains_16x16/Water_Tileset_16x16.png" water.png
copy "$SORT/9_Shopping_Center_and_Markets_Singles_16x16/ME_Singles_Shopping_Center_and_Markets_16x16_Market_Small_1.png" shop.png
copy "$SORT/17_Garden_Singles_16x16/ME_Singles_Garden_16x16_Big_Wood_Cart_Empty.png" shipping_cart.png
copy "$SORT/11_Camping_Singles_16x16/ME_Singles_Camping_16x16_Fish_Crate_1.png" fish_crate.png
copy "$CHAR/Premade_Character_10.png" farmer.png
copy "$EXT/Animated_16x16/Animated_Terrains_16x16/Water_Tileset_Outer_Corners_16x16.png" water_corners.png
copy "$SORT/24_Additional_Houses_Singles_16x16/24_Additional_Houses_Country_House_No_Banisters_16x16.png" house.png
mkdir -p "$DEST/fx"
copy "$INT_ANIM/animated_butterfly.png" fx/butterfly_1.png
for n in 2 3 4 5 6; do copy "$INT_ANIM/animated_butterfly_$n.png" "fx/butterfly_$n.png"; done

# Decorations (names keep the pack's numbering; scenes/world/decor_catalog.gd lists them).
CAMP="$SORT/11_Camping_Singles_16x16/ME_Singles_Camping_16x16"
GARDEN="$SORT/17_Garden_Singles_16x16/ME_Singles_Garden_16x16"
TERR="$SORT/1_Terrains_and_Fences_Singles_16x16/ME_Singles_Terrains_and_Fences_16x16"
FENCE="$SORT/24_Additional_Houses_Singles_16x16/24_Additional_Houses_Fence_5"
mkdir -p "$DEST/trees" "$DEST/decor" "$DEST/fence"
for n in 1 4 7 13 16 49 52 97 99 145 147 157 170 171 207 213 231 254 258; do
	copy "${CAMP}_Tree_$n.png" "trees/tree_$n.png"
done
for n in 1 3 18 19 20 22 23; do copy "${GARDEN}_Bush_$n.png" "decor/bush_$n.png"; done
for f in Pink Red White Yellow Light_Blue; do copy "${GARDEN}_Big_${f}_Flower.png" "decor/flower_$(echo "$f" | tr '[:upper:]' '[:lower:]').png"; done
copy "${GARDEN}_Big_Sunflower.png" decor/flower_sunflower.png
for n in 1 2 5 6 7; do copy "${GARDEN}_Big_Sprout_$n.png" "decor/tuft_$n.png"; done
for n in 1 2 3 4; do copy "${CAMP}_Sprout_$n.png" "decor/sprout_$n.png"; done
for n in 8 9 10 11 12 13; do copy "${TERR}_Props_Grass_$n.png" "decor/grass_patch_$n.png"; done
for n in 2 3 5 6 7 8; do copy "${CAMP}_Rock_$n.png" "decor/rock_$n.png"; done
for n in 1 2 3 5; do copy "${CAMP}_Mushrooms_$n.png" "decor/mushrooms_$n.png"; done
copy "${CAMP}_Stump_1.png" decor/stump.png
copy "${CAMP}_Cut_Wood_2.png" decor/log_pile.png
copy "${CAMP}_Moss_2.png" decor/moss.png
for part in Top_Left Top_Middle Top_Right Middle_Left Middle_Right Bottom_Left Bottom_Middle Bottom_Right; do
	copy "${FENCE}_${part}_16x16.png" "fence/$(echo "$part" | tr '[:upper:]' '[:lower:]').png"
done
# Character Generator layers for the player (scripts/data/look_db.gd picks from them; drawn in
# order body, eyes, outfit, hair, accessory). Only the outfits and accessories that suit a
# village are copied.
GEN="$SRC/moderninteriors-win/2_Characters/Character_Generator"
mkdir -p "$DEST/character"
for n in 1 2 3 4 5 7; do copy "$GEN/Bodies/16x16/Body_0$n.png" "character/body_$n.png"; done
for n in 1 2 3 4 5 6 7; do copy "$GEN/Eyes/16x16/Eyes_0$n.png" "character/eyes_$n.png"; done
for f in "$GEN"/Hairstyles/16x16/Hairstyle_*.png; do
	b="$(basename "$f" .png)"; copy "$f" "character/hair_$(echo "${b#Hairstyle_}" | sed -E 's/^0?([0-9]+)_0?([0-9]+)$/\1_\2/').png"
done
for n in 01 02 03 04 10 11 12 13 14 17 18 21 23 24 29 33; do
	for f in "$GEN"/Outfits/16x16/Outfit_${n}_*.png; do
		b="$(basename "$f" .png)"; copy "$f" "character/outfit_$(echo "${b#Outfit_}" | sed -E 's/^0?([0-9]+)_0?([0-9]+)$/\1_\2/').png"
	done
done
for a in 03_Backpack 04_Snapback 08_Detective_Hat 11_Beanie 12_Mustache 13_Beard 15_Glasses; do
	for f in "$GEN"/Accessories/16x16/Accessory_${a}_*.png; do
		b="$(basename "$f" .png)"; v="${b##*_}"; copy "$f" "character/acc_$(echo "${a#*_}" | tr '[:upper:]' '[:lower:]')_$((10#$v)).png"
	done
done
echo "LimeZu assets copied to $DEST"
