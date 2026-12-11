"""Cuts the adventurer's action poses out of generated sheets into 48x64 strips.

Each sheet in SHEETS is a grid of poses: either blurry and larger than the pack (shrunk by
SCALE_X/Y) or drawn on a coarse pixel grid ("block" px per pack pixel, sampled at each block's
centre, so it stays crisp). Every pose has its colours snapped to the pack's palette, its
silhouette edge outlined black, and its feet put where the pack's feet stand. A later sheet's
strip replaces an earlier one's. Left is the right strip mirrored, so both sides match.

    python3 tools/adventurer_actions.py <sheet name>=<file.png> [...]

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
## name -> grid, block (0: blurry, shrink by SCALE_X/Y) and (action, facing) -> (row, columns).
SHEETS = {
	# 8 x 12: crouch / arms up then thrown / arms forward, four rows each (down, up, right, left).
	"actions": {"grid": (8, 12), "block": 0, "strips": {
		("plant", "Down"): (0, [0, 1, 2, 3, 4, 6, 7]), ("plant", "Up"): (1, range(8)),
		("plant", "Right_Down"): (2, range(8)),
		("chop", "Down"): (4, range(6)), ("chop", "Up"): (5, range(6)), ("chop", "Right_Down"): (6, range(6)),
		("pour", "Down"): (8, [0, 1, 2]), ("pour", "Up"): (9, range(6)), ("pour", "Right_Down"): (10, range(6)),
	}},
	# 6 x 2 on an 8 px grid: the overhead chop facing down, then facing right ending in a crouch.
	"chop": {"grid": (6, 2), "block": 8, "strips": {
		("chop", "Down"): (0, range(6)), ("chop", "Right_Down"): (1, range(6)),
		("plant", "Right_Down"): (1, [3, 4, 4, 4, 5]),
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


def save(frames: list, name: str) -> None:
	Image.fromarray(np.concatenate(frames, axis=1)).save(os.path.join(PACK, "Actions", name + ".png"))


def main() -> None:
	os.makedirs(os.path.join(PACK, "Actions"), exist_ok=True)
	pal = palette()
	for arg in sys.argv[1:]:
		name, path = arg.split("=", 1)
		spec = SHEETS[name]
		sheet = np.array(Image.open(path).convert("RGBA"))
		boxes = poses(sheet, spec["grid"])
		threshold = 0.5 if spec["block"] else 0.4
		for (action, facing), (row, cols) in spec["strips"].items():
			frames = [place(snap(shrink(sheet, boxes[(row, c)], spec["block"]), pal, threshold)) for c in cols]
			save(frames, "%s_%s" % (action, facing))
			if facing == "Right_Down":
				save([fr[:, ::-1] for fr in frames], "%s_Left_Down" % action)
	print("wrote", sorted(os.listdir(os.path.join(PACK, "Actions"))))


if __name__ == "__main__":
	main()
