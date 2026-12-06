extends RefCounted
## The outlines of the two islands (IsletArea, SeaIsleArea), shared with the art tool that
## paints their sand (tools/isle_sand_art.gd). Local cell -> WATER, GRASS or SAND.
## No game dependencies, so tools can load it.

enum { WATER, GRASS, SAND }

const ISLET_SIZE := Vector2i(40, 24)
const ISLET_CENTER := Vector2(20, 13)
const ISLET_RADII := Vector2(13, 7.5)
const SEA_ISLE_SIZE := Vector2i(36, 22)
const SEA_ISLE_CENTER := Vector2(18, 12)
const SEA_ISLE_RADII := Vector2(11, 6.5)


const ISLET_SAND := 0.72 # sand beyond this fraction of the radius
const SEA_ISLE_SAND := 0.7


## Cồn Giữa Sông: an oval, sand round the outer 28%.
static func islet(local: Vector2i) -> int:
	return _kind(islet_d(Vector2(local) + Vector2(0.5, 0.5)), ISLET_SAND)


## Hòn Đảo Xa: a lumpy oval (the radius wobbles with the angle), sand round the outer 30%.
static func sea_isle(local: Vector2i) -> int:
	return _kind(sea_isle_d(Vector2(local) + Vector2(0.5, 0.5)), SEA_ISLE_SAND)


## How far out a point (local cells, fractional) is: 0 at the middle, 1 on the shore.
static func islet_d(p: Vector2) -> float:
	return ((p - ISLET_CENTER) / ISLET_RADII).length()


static func sea_isle_d(p: Vector2) -> float:
	var v := p - SEA_ISLE_CENTER
	var wobble := 1.0 + 0.12 * sin(v.angle() * 3.0 + 1.0) + 0.06 * sin(v.angle() * 7.0)
	return (v / SEA_ISLE_RADII).length() / wobble


static func _kind(d: float, sand: float) -> int:
	return WATER if d > 1.0 else (SAND if d > sand else GRASS)
