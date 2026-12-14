"""Builds the adventurer's action poses as 48x64 strips.

The chop is not taken from a sheet: generated bodies never match the pack's chibi (head
size, face, clothes), so drawn_chop() draws two arms raised and brought down on the pack's
own idle frame (the tool itself is drawn by the game, in those hands).

Each sheet in SHEETS is a grid of poses: either blurry and larger than the pack (shrunk by
SCALE_X/Y) or drawn on a coarse pixel grid ("block" px per pack pixel, sampled at each block's
centre, so it stays crisp). Every pose has its colours snapped to the pack's palette, its
silhouette edge outlined black, and its feet put where the pack's feet stand. A later sheet's
strip replaces an earlier one's. Left is the right strip mirrored, so both sides match.

    python3 tools/adventurer_actions.py actions=<file.png> chop=<file.png>

Writes "assets/The Female Adventurer - Free/Actions/<action>_<Down|Up|Right_Down|Left_Down>.png".
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

PACK = os.path.join(os.path.dirname(__file__), "..", "assets", "The Female Adventurer - Free")
FRAME = (48, 64)
FEET_Y = 42  # the pack's lowest row of the feet
FEET_X = 24  # the pack's feet centre
## Pack standing pose (12 x 23 px) over the blurry sheet's (21 x 43 px): its body is slimmer.
SCALE_X = 12 / 21
SCALE_Y = 23 / 43
## name -> grid, block (0: blurry, shrink by SCALE_X/Y) and (folder, action, facing) -> (row, columns).
SHEETS = {
	# 8 x 12: crouch / arms up then thrown / arms forward, four rows each (down, up, right, left).
	"actions": {"grid": (8, 12), "block": 0, "strips": {
		("Actions", "plant", "Down"): (0, [0, 1, 2, 3, 4, 6, 7]),
		("Actions", "plant", "Up"): (1, range(8)),
		("Actions", "plant", "Right_Down"): (2, range(8)),
		("Actions", "pour", "Down"): (8, [0, 1, 2]),
		("Actions", "pour", "Up"): (9, range(6)),
		("Actions", "pour", "Right_Down"): (10, range(6)),
	}},
	# 6 x 2 on an 8 px grid: an overhead chop facing down, then facing right ending in a crouch.
	# The pack's adventurer only takes the crouch (its chop is drawn on its own sprite).
	"chop": {"grid": (6, 2), "block": 8, "strips": {
		("Actions", "plant", "Right_Down"): (1, [3, 4, 4, 4, 5]),
	}},
}


def palette() -> np.ndarray:
	cols = Image.open(os.path.join(PACK, "Walk", "walk.png")).convert("RGBA").getcolors(10000)
	return np.array([c[1][:3] for c in cols if c[1][3] > 0], dtype=float)


def poses(sheet: np.ndarray, grid: tuple) -> dict:
	"""(row, col) -> the bounding box of the pose in that grid cell."""
	mask = sheet[..., 3] > 128
	lab, _ = ndimage.label(ndimage.binary_dilation(mask, iterations=3))
	h, w = mask.shape
	out = {}
	for i, sl in enumerate(ndimage.find_objects(lab)):
		ys, xs = sl
		if (lab[sl] == i + 1).sum() < 30:
			continue
		key = (int((ys.start + ys.stop) / 2 // (h / grid[1])), int((xs.start + xs.stop) / 2 // (w / grid[0])))
		box = out.get(key, (xs.start, ys.start, xs.stop, ys.stop))
		out[key] = (min(box[0], xs.start), min(box[1], ys.start), max(box[2], xs.stop), max(box[3], ys.stop))
	return out


def shrink(sheet: np.ndarray, box: tuple, block: int) -> np.ndarray:
	"""The pose in `box` at pack size, RGBA floats (colour premultiplied out)."""
	x0, y0, x1, y1 = box
	if block:
		x0, y0 = x0 // block * block, y0 // block * block
		small = sheet[y0 + block // 2:y1 + block:block, x0 + block // 2:x1 + block:block].astype(float)
		return small
	crop = sheet[y0 - 2:y1 + 2, x0 - 2:x1 + 2].astype(float) / 255.0
	crop[..., :3] *= crop[..., 3:4]  # premultiply so the edge halo does not bleed in
	size = (max(1, round(crop.shape[1] * SCALE_X)), max(1, round(crop.shape[0] * SCALE_Y)))
	small = np.array(Image.fromarray((crop * 255).astype(np.uint8)).resize(size, Image.BOX), dtype=float)
	alpha = small[..., 3:4] / 255.0
	small[..., :3] = small[..., :3] / np.maximum(alpha, 1e-3)
	return small


def snap(small: np.ndarray, pal: np.ndarray, threshold: float) -> np.ndarray:
	solid = small[..., 3] > threshold * 255
	d = (((small[:, :, None, :3] - pal[None, None]) * [0.3, 0.59, 0.11]) ** 2).sum(-1)
	out = np.zeros(small.shape, dtype=np.uint8)
	out[..., :3] = pal[d.argmin(-1)]
	# The sheets dress her in brown; the pack's shorts are grey: brown goes to the palette's
	# greys of the same lightness (the nearest colour by eye would be the hair's maroon).
	rgb = small[..., :3]
	r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
	brown = (r > g) & (g > b) & (r - b > 30) & (r < 200) & ((g - b) > 0.25 * (r - b))
	greys = pal[np.abs(pal.max(1) - pal.min(1)) < 12]
	lum = lambda c: c @ np.array([0.3, 0.59, 0.11])
	pick = np.abs(lum(rgb)[..., None] * 0.8 - lum(greys)[None, None]).argmin(-1)
	out[brown, :3] = greys[pick][brown]
	out[..., 3] = np.where(solid, 255, 0)
	# Black outline: every solid pixel touching an empty one, like the pack.
	edge = solid & ~ndimage.binary_erosion(solid, structure=[[0, 1, 0], [1, 1, 1], [0, 1, 0]], border_value=0)
	out[edge, :3] = 0
	return out


def place(pose: np.ndarray) -> np.ndarray:
	frame = np.zeros((FRAME[1], FRAME[0], 4), dtype=np.uint8)
	ys, xs = np.nonzero(pose[..., 3])
	bottom = ys.max()
	feet = xs[ys >= bottom - 2]
	dx = FEET_X - round((feet.min() + feet.max() + 1) / 2)
	dy = FEET_Y - bottom
	for y, x in zip(ys, xs):
		fx, fy = x + dx, y + dy
		if 0 <= fx < FRAME[0] and 0 <= fy < FRAME[1]:
			frame[fy, fx] = pose[y, x]
	return frame


def save(frames: list, name: str, folder: str = "Actions") -> None:
	os.makedirs(os.path.join(PACK, folder), exist_ok=True)
	Image.fromarray(np.concatenate(frames, axis=1)).save(os.path.join(PACK, folder, name + ".png"))


SKIN = (229, 149, 159, 255)
SKIN_SHADE = (193, 106, 125, 255)
SLEEVE = (174, 174, 174, 255)
SLEEVE_SHADE = (115, 115, 115, 255)
SHIRT = (59, 128, 77, 255)
BLACK = (0, 0, 0, 255)
## Per facing, on the pack's 48x64 idle frame: the row the upper body bends at, the hand pixels
## painted over with shirt once the arms are raised, and the short arms (shoulder first) raised
## beside the head and on the way down. The tool is held up behind the head from there.
CHOP_ARMS = {
	"Down": {"waist": 37, "hands": [(22, 34), (23, 34), (22, 35), (23, 35), (27, 34), (28, 34), (27, 35), (28, 35)],
		"up": [[(20, 33), (19, 31), (19, 28)], [(29, 33), (30, 31), (30, 28)]],
		"mid": [[(21, 33), (22, 31)], [(28, 33), (27, 31)]]},
	"Up": {"waist": 39, "hands": [],
		"up": [[(19, 33), (18, 31), (18, 28)], [(28, 33), (29, 31), (29, 28)]],
		"mid": [[(19, 33), (19, 31)], [(28, 33), (28, 31)]]},
	"Right_Down": {"waist": 38, "hands": [(x, y) for y in (32, 33, 34) for x in (27, 28, 29)],
		"up": [[(24, 31), (23, 29), (22, 27)]],
		"mid": [[(25, 32), (27, 31), (29, 31)]]},
}


def _line(p: tuple, q: tuple) -> list:
	n = max(abs(q[0] - p[0]), abs(q[1] - p[1]), 1)
	return [(round(p[0] + (q[0] - p[0]) * i / n), round(p[1] + (q[1] - p[1]) * i / n)) for i in range(n + 1)]


def _arm(a: np.ndarray, pts: list) -> None:
	"""A 1 px arm along pts (shoulder first) like the pack's stubby ones: a grey sleeve pixel,
	then skin, outlined black where it stands against air."""
	path = []
	for p, q in zip(pts, pts[1:]):
		path += [c for c in _line(p, q) if c not in path]
	cells = {c: (SLEEVE if i == 0 else SKIN_SHADE if i < len(path) - 1 else SKIN) for i, c in enumerate(path)}
	for x, y in cells:
		for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
			c = (x + dx, y + dy)
			if c not in cells and a[c[1], c[0], 3] == 0:
				a[c[1], c[0]] = BLACK
	for (x, y), col in cells.items():
		a[y, x] = col


def _bend(a: np.ndarray, dy: int, waist: int) -> np.ndarray:
	"""The rows above `waist` moved by dy: -1 stretches up, +1 squashes down."""
	out = a.copy()
	top = a[:waist].copy()
	out[:waist] = 0
	if dy < 0:
		out[:waist + dy] = top[-dy:]
		out[waist + dy:waist] = top[-1]
	else:
		out[dy:waist] = top[:waist - dy]
	return out


def drawn_chop() -> None:
	"""chop_<facing>: raised, raised and stretched, coming down, the bite (squashed) twice, rest."""
	for facing, spec in CHOP_ARMS.items():
		base = np.array(Image.open(os.path.join(PACK, "Idle", "Idle_%s.png" % facing)).convert("RGBA"))[:, :FRAME[0]]
		bare = base.copy()
		for x, y in spec["hands"]:
			if bare[y, x, 3] and tuple(bare[y, x, :3]) != (0, 0, 0):
				bare[y, x] = SHIRT

		def with_arms(a: np.ndarray, arms: list) -> np.ndarray:
			a = a.copy()
			for pts in arms:
				_arm(a, pts)
			return a

		bite = _bend(base, 1, spec["waist"])
		frames = [with_arms(bare, spec["up"]), with_arms(_bend(bare, -1, spec["waist"]), spec["up"]),
			with_arms(bare, spec["mid"]), bite, bite, base]
		save(frames, "chop_" + facing)
		if facing == "Right_Down":
			save([fr[:, ::-1] for fr in frames], "chop_Left_Down")


def main() -> None:
	drawn_chop()
	pal = palette()
	for arg in sys.argv[1:]:
		name, path = arg.split("=", 1)
		spec = SHEETS[name]
		sheet = np.array(Image.open(path).convert("RGBA"))
		boxes = poses(sheet, spec["grid"])
		threshold = 0.5 if spec["block"] else 0.4
		for (folder, action, facing), (row, cols) in spec["strips"].items():
			frames = [place(snap(shrink(sheet, boxes[(row, c)], spec["block"]), pal, threshold)) for c in cols]
			save(frames, "%s_%s" % (action, facing), folder)
			if facing == "Right_Down":
				save([fr[:, ::-1] for fr in frames], "%s_Left_Down" % action, folder)
	print("wrote", sorted(f for f in os.listdir(os.path.join(PACK, "Actions")) if f.endswith(".png")))


if __name__ == "__main__":
	main()
