class_name UiSkin
extends RefCounted
## Cozy wooden UI look, generated in code: wood-framed parchment panels, wooden buttons
## and the shared palette. Textures are built once and reused.

const INK := Color("3b2614") # dark brown text on parchment
const CREAM := Color("fff2d6") # light text over the world
const OUTLINE := Color("2a1a0e")
const WOOD := Color("a8682f")
const WOOD_LIGHT := Color("d08a45")
const WOOD_DARK := Color("6b3d1a")
const PAPER := Color("f6e3b4")
const PAPER_DARK := Color("e2c48f")
const GOLD := Color("ffd24a")
## Tiny5 (assets/fonts, set in Project Settings) sits on an 8 px grid: it is crisp only at
## 8 and 16. Every text uses one of these two sizes (docs/art-bible.md, 5.2).
const FONT := 8
const FONT_BIG := 16

static var _theme: Theme


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font_size = FONT
	t.set_stylebox("panel", "PanelContainer", panel())
	t.set_stylebox("panel", "Panel", panel())
	t.set_stylebox("normal", "Button", button(WOOD))
	t.set_stylebox("hover", "Button", button(WOOD_LIGHT))
	t.set_stylebox("pressed", "Button", button(WOOD_DARK))
	t.set_stylebox("disabled", "Button", button(Color("8a7a66")))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_outline_color", "Button", OUTLINE)
	t.set_constant("outline_size", "Button", 3)
	t.set_font_size("font_size", "Button", FONT)
	t.set_color("font_color", "Label", INK)
	_theme = t
	return t


## Wood frame (dark rim, lit top edge, plank grain) around a parchment centre.
static func panel(paper := PAPER) -> StyleBoxTexture:
	var img := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for y in 24:
		for x in 24:
			var edge := mini(mini(x, y), mini(23 - x, 23 - y))
			var c: Color
			match edge:
				0:
					c = OUTLINE
				1:
					c = WOOD_LIGHT if y <= 1 or x <= 1 else WOOD
				2, 3:
					c = WOOD if (x + y * 3) % 7 != 0 else WOOD_DARK
				4:
					c = WOOD_DARK
				_:
					c = paper if rng.randf() > 0.08 else paper.darkened(0.05)
					if edge == 5 and (y == 5 or x == 5):
						c = paper.darkened(0.12) # inset shadow under the frame
			img.set_pixel(x, y, c)
	# Rounded outer corners.
	for p in [Vector2i(0, 0), Vector2i(23, 0), Vector2i(0, 23), Vector2i(23, 23)]:
		img.set_pixelv(p, Color(0, 0, 0, 0))
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(img)
	s.set_texture_margin_all(8)
	s.set_content_margin_all(8)
	return s


static func button(base: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = base
	b.border_color = OUTLINE
	b.set_border_width_all(1)
	b.border_width_bottom = 2
	b.set_corner_radius_all(2)
	b.set_content_margin_all(3)
	b.content_margin_left = 6
	b.content_margin_right = 6
	return b


## Draws a wood-framed slot into any CanvasItem (hotbar, inventory, catch popup).
static func draw_slot(ci: CanvasItem, r: Rect2, selected: bool, hovered: bool) -> void:
	ci.draw_rect(r, OUTLINE)
	ci.draw_rect(r.grow(-1), GOLD if selected else (WOOD_LIGHT if hovered else WOOD))
	var inner := r.grow(-2)
	ci.draw_rect(inner, PAPER_DARK if not selected else PAPER)
	ci.draw_rect(Rect2(inner.position, Vector2(inner.size.x, 1)), PAPER_DARK.darkened(0.15))
	ci.draw_rect(Rect2(inner.position, Vector2(1, inner.size.y)), PAPER_DARK.darkened(0.15))
