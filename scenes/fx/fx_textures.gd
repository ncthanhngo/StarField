class_name FxTextures
extends RefCounted
## Small textures generated once at runtime: soft drop shadow, radial glow, 1px white.

## Same colour as the shadows baked into the LimeZu buildings (docs/art-bible.md, 3.2).
const SHADOW := Color("3a3a50")

static var _shadow: Texture2D
static var _glow: Texture2D
static var _pixel: Texture2D


## Soft oval used under characters and props (32x12, darkest in the middle).
static func shadow() -> Texture2D:
	if _shadow == null:
		var img := Image.create_empty(32, 12, false, Image.FORMAT_RGBA8)
		for y in 12:
			for x in 32:
				var dx := (x + 0.5 - 16.0) / 16.0
				var dy := (y + 0.5 - 6.0) / 6.0
				var d := dx * dx + dy * dy
				if d < 1.0:
					# Quantised falloff keeps the pixel-art look.
					var a := 0.38 if d < 0.45 else (0.26 if d < 0.75 else 0.14)
					img.set_pixel(x, y, Color(SHADOW, a))
		_shadow = ImageTexture.create_from_image(img)
	return _shadow


## Radial glow (64x64, white, alpha fades to the edge); tint it with modulate.
static func glow() -> Texture2D:
	if _glow == null:
		var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var d := Vector2(x + 0.5 - 32.0, y + 0.5 - 32.0).length() / 32.0
				var a := clampf(1.0 - d, 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a * a))
		_glow = ImageTexture.create_from_image(img)
	return _glow


static func pixel() -> Texture2D:
	if _pixel == null:
		var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		img.set_pixel(0, 0, Color.WHITE)
		_pixel = ImageTexture.create_from_image(img)
	return _pixel


## Adds a drop shadow under `parent` (feet at the parent's origin). Width in pixels.
static func add_shadow(parent: Node2D, width: float, offset := Vector2.ZERO) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = shadow()
	s.scale = Vector2(width / 32.0, maxf(width / 32.0 * 0.8, 0.5))
	s.position = offset + Vector2(0, -1)
	s.show_behind_parent = true # under the parent when the parent itself is a sprite
	parent.add_child(s)
	parent.move_child(s, 0) # and before the parent's other sprites
	return s
