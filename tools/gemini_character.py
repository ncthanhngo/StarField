"""Builds a whole-sheet player character from one generated sheet (stand, walk, run).

The sheet holds 3 rows on a loose grid: standing (front, side facing right, back), then
walking, then running, 4 frames per facing (front, side, back). Each pose is shrunk to the
adventurer's size (HEIGHT px tall in a 48x64 frame, feet where hers stand), its colours
reduced to one palette taken from the sheet itself, and its silhouette outlined with that
palette's darkest colour. Left is the side strip mirrored.

    python3 tools/gemini_character.py <sheet.png> <out folder under assets/>

Writes <folder>/<idle|walk|run>_<Down|Up|Right_Down|Left_Down>.png, the layout
scenes/player/sheet_characters.gd reads (outside git, like the adventurer pack).
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

FRAME = (48, 64)
FEET_Y = 42
FEET_X = 24
HEIGHT = 24  # px from hair to soles (the adventurer stands 23)
WIDEN = 1.25  # generated bodies are slimmer than the adventurer's chibi (12 px wide)
COLOURS = 28
ROWS = {"idle": 0, "walk": 1, "run": 2}
FACINGS = ["Down", "Right_Down", "Up"]  # left to right within a row


def poses(sheet: np.ndarray) -> dict:
	"""row -> its poses' boxes, left to right."""
	mask = sheet[..., 3] > 128
	lab, _ = ndimage.label(ndimage.binary_dilation(mask, iterations=2))
	boxes = []
	for i, sl in enumerate(ndimage.find_objects(lab)):
		if (lab[sl] == i + 1).sum() < 300:
			continue
		ys, xs = np.nonzero(mask[sl] & (lab[sl] == i + 1))
		boxes.append((sl[1].start + xs.min(), sl[0].start + ys.min(), sl[1].start + xs.max() + 1, sl[0].start + ys.max() + 1))
	h = sheet.shape[0]
	rows: dict = {}
	for b in boxes:
		rows.setdefault(int(b[1] // (h / 3)), []).append(b)
	return {r: sorted(bs) for r, bs in rows.items()}


def shrink(sheet: np.ndarray, box: tuple, scale: float) -> np.ndarray:
	"""The pose at `scale` (WIDEN times wider), RGBA floats with colour un-premultiplied."""
	x0, y0, x1, y1 = box
	crop = sheet[y0:y1, x0:x1].astype(float) / 255.0
	crop[..., :3] *= crop[..., 3:4]
	size = (max(1, round(crop.shape[1] * scale * WIDEN)), max(1, round(crop.shape[0] * scale)))
	small = np.array(Image.fromarray((crop * 255).astype(np.uint8)).resize(size, Image.BOX), dtype=float)
	alpha = small[..., 3:4] / 255.0
	small[..., :3] = small[..., :3] / np.maximum(alpha, 1e-3)
	return small


def palette(smalls: list) -> np.ndarray:
	"""COLOURS colours for every opaque pixel of every pose (median cut)."""
	px = np.concatenate([s[s[..., 3] > 100][:, :3] for s in smalls]).clip(0, 255).astype(np.uint8)
	img = Image.fromarray(px.reshape(1, -1, 3)).quantize(COLOURS, method=Image.Quantize.MEDIANCUT)
	return np.array(img.getpalette()[:COLOURS * 3], dtype=float).reshape(-1, 3)


def snap(small: np.ndarray, pal: np.ndarray) -> np.ndarray:
	solid = small[..., 3] > 0.35 * 255
	d = (((small[:, :, None, :3] - pal[None, None]) * [0.3, 0.59, 0.11]) ** 2).sum(-1)
	out = np.zeros(small.shape, dtype=np.uint8)
	out[..., :3] = pal[d.argmin(-1)]
	out[..., 3] = np.where(solid, 255, 0)
	edge = solid & ~ndimage.binary_erosion(solid, structure=[[0, 1, 0], [1, 1, 1], [0, 1, 0]], border_value=0)
	out[edge, :3] = pal[(pal @ [0.3, 0.59, 0.11]).argmin()]
	return out


def place(pose: np.ndarray, feet_x: int) -> np.ndarray:
	"""The pose in a 48x64 frame, soles on FEET_Y, `feet_x` (pose column) on FEET_X."""
	frame = np.zeros((FRAME[1], FRAME[0], 4), dtype=np.uint8)
	ys, xs = np.nonzero(pose[..., 3])
	dx, dy = FEET_X - feet_x, FEET_Y - ys.max()
	for y, x in zip(ys, xs):
		if 0 <= x + dx < FRAME[0] and 0 <= y + dy < FRAME[1]:
			frame[y + dy, x + dx] = pose[y, x]
	return frame


def main() -> None:
	sheet = np.array(Image.open(sys.argv[1]).convert("RGBA"))
	out = os.path.join(os.path.dirname(__file__), "..", "assets", sys.argv[2])
	os.makedirs(out, exist_ok=True)
	rows = poses(sheet)
	stand = rows[ROWS["idle"]][0]
	scale = HEIGHT / (stand[3] - stand[1])
	smalls = {r: [shrink(sheet, b, scale) for b in bs] for r, bs in rows.items()}
	pal = palette([s for ss in smalls.values() for s in ss])
	for kind, row in ROWS.items():
		poses_in_row = [snap(s, pal) for s in smalls[row]]
		per = 1 if kind == "idle" else 4
		for f, facing in enumerate(FACINGS):
			group = poses_in_row[f * per:(f + 1) * per]
			# One horizontal anchor per facing (the group's middle), so the walk does not jitter.
			centre = round(np.mean([(np.nonzero(p[..., 3])[1].min() + np.nonzero(p[..., 3])[1].max()) / 2 for p in group]))
			frames = [place(p, centre if per > 1 else round((np.nonzero(p[..., 3])[1].min() + np.nonzero(p[..., 3])[1].max()) / 2)) for p in group]
			strips = {facing: frames}
			if facing == "Right_Down":
				strips["Left_Down"] = [fr[:, ::-1] for fr in frames]
			for name, fr in strips.items():
				Image.fromarray(np.concatenate(fr, axis=1)).save(os.path.join(out, "%s_%s.png" % (kind, name)))
	print("wrote", sorted(f for f in os.listdir(out) if f.endswith(".png")))


if __name__ == "__main__":
	main()
