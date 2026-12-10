extends RefCounted
## Shared colour ramps of the generated art (docs/art-bible.md, 2.2). No class_name: the
## tools run with --script, so they preload this file instead.
## Ramps are hue-shifted: shadows lean to a cool purple, lights to a warm cream, so the
## scene reads warm in the light and cool in the shade.

const OUTLINE := Color("3a3a50") # the LimeZu outline
const SHADOW := Color("3a3a5064") # baked drop shadow: #3a3a50 at 39%
const RIM_LIGHT := Color("fff0c8") # edges facing the sun (top, left)
const COOL_SHADE := Color("3a3a50") # edges facing away (bottom, right)

const WOOD_DARK := Color("5e3434")
const WOOD := Color("b0683c")
const WOOD_HI := Color("e0a060")

## Stone in the open (farm, town); the mine keeps its own cooler rock colours.
const STONE_DARK := Color("5e5468")
const STONE := Color("a08c80")
const STONE_HI := Color("d4c0a0")
const STONE_GLINT := Color("f0e4c8")
## Greenhouse glass, deep (shaded side) to the sky it mirrors.
const GLASS: Array[Color] = [Color("4f8ea6"), Color("7cc0d8"), Color("a6dcec"), Color("d4f0f6")]
## Earth cliffs and banks of the farm (rounded boulders) and their cut stairs, dark gaps to
## sunlit tops: olive-golden brown.
const CLIFF: Array[Color] = [Color("2e1c06"), Color("5a4214"), Color("7f6420"), Color("a8862c"), Color("d0a83c")]

## Ground grass of the LimeZu terrain (dark to light) and the leaves of crops and plants,
## one step brighter so they stand out.
const GRASS: Array[Color] = [Color("2d7256"), Color("37854e"), Color("479757"), Color("6cb15a")]
const LEAF := Color("5cb83a")
const LEAF_DARK := Color("2f7a2a")
## Leaves and bark of the LimeZu trees (dark to light), for drawn trees that stand among them.
const TREE_LEAF: Array[Color] = [Color("1a5249"), Color("17704b"), Color("268b49"), Color("21983d"), Color("2da233"), Color("49a92f")]
const TREE_BARK: Array[Color] = [Color("573c2c"), Color("6b4b30"), Color("7b5b3a"), Color("887044")]

## Farmhouse: red shingle roof (dark to light), cream trim, night-blue window glass.
const ROOF: Array[Color] = [Color("5e2430"), Color("9a3634"), Color("c44a3a"), Color("e0704c")]
const ROOF_SLATE: Array[Color] = [Color("2e3048"), Color("44506e"), Color("5a6a8a"), Color("7a8aa8")] # the water mill at the ferry
const TRIM := Color("f0e0c0")
const ROOM_VOID := Color("1b1420") # around indoor rooms (Zone backdrop)
const PRODUCE: Array[Color] = [Color("e07830"), Color("e04a3a"), Color("ffd84a"), Color("8cc96a")] # pumpkin, tomato, corn, cabbage
const GLASS_DARK := Color("2a3a58")

## Ground art of the farm (tools/farm_terrain_art.gd), dark to light.
const WATER: Array[Color] = [Color("2a7890"), Color("2f8798"), Color("3ca3b2"), Color("5cbcc4"), Color("bfe8e6")]
const EARTH: Array[Color] = [Color("4a3040"), Color("6e4526"), Color("8a5a34"), Color("a8703f"), Color("c08a55")]
## Làng Gành coast: red sandy soil, the open sea (deep to shallow), the headland's grey rock.
const RED_SOIL: Array[Color] = [Color("8a4028"), Color("a85434"), Color("c06a40"), Color("d4885a")]
const SEA: Array[Color] = [Color("1c4a72"), Color("235c86"), Color("2a6e98"), Color("3c88aa")]
const HEADLAND: Array[Color] = [Color("3e3e50"), Color("5a5a6c"), Color("767686"), Color("9a98a4")]
const SAND: Array[Color] = [Color("c8a868"), Color("d8b870"), Color("e8cf8a"), Color("f4e0a8")]
const DIRT: Array[Color] = [Color("9a6038"), Color("b87a48"), Color("ca8854"), Color("dca068")]
const GRASS_LIP := Color("8cc96a")
