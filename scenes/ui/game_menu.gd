class_name GameMenu
extends PanelContainer
## The game menu (E): tabs along the top, one page shown below. Pages are Controls with
## an `open()` that rebuilds them from the game state.

const TABS := [["bag", "Túi đồ"], ["gear", "Trang bị"], ["craft", "Chế tạo"], ["skills", "Kỹ năng"], ["social", "Dân làng"],
	["collection", "Bộ sưu tập"], ["quests", "Nhiệm vụ"], ["friends", "Bạn bè"]]
## One size for every tab, so switching tabs never resizes the menu (fits the widest page and
## the 640x360 screen above the hotbar; taller pages scroll).
const SIZE := Vector2(552, 290)

## A page asks to close the menu (going on a visit).
signal close_requested

var pages: Dictionary = {} # tab id -> Control
var current := ""
var _buttons: Dictionary = {}


func _ready() -> void:
	custom_minimum_size = SIZE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 2)
	box.add_child(bar)
	pages = {"bag": InventoryPanel.new(), "gear": EquipmentPage.new(), "craft": CraftingPage.new(), "skills": JournalPanel.new(),
		"social": SocialPage.new(), "collection": CollectionPage.new(),
		"quests": QuestPage.new(), "friends": FriendsPage.new()}
	pages.friends.menu = self
	for t: Array in TABS:
		var b := Button.new()
		b.text = t[1]
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(show_tab.bind(t[0]))
		bar.add_child(b)
		_buttons[t[0]] = b
		var page: Control = pages[t[0]]
		page.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		page.hide()
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL # keeps the hint at the bottom
		box.add_child(page)
	var hint := Label.new()
	hint.text = "E / Esc để đóng · click tên trang để đổi"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(hint)


func open(tab := "bag") -> void:
	show_tab(tab)
	show()


func show_tab(tab: String) -> void:
	current = tab
	for id: String in pages:
		pages[id].visible = id == tab
		_buttons[id].button_pressed = id == tab
	pages[tab].open()
	reset_size()
	Sfx.play("select")

