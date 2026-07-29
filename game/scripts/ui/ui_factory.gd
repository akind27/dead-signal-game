class_name DeadSignalUI
extends RefCounted

const INK := Color("#11151b")
const PANEL := Color("#1b2228")
const PANEL_LIGHT := Color("#29333a")
const PAPER := Color("#d8cfb2")
const MUTED := Color("#8f9a91")
const AMBER := Color("#e8a84c")
const CYAN := Color("#5fd6ca")
const DANGER := Color("#c45b82")
const GREEN := Color("#94b85a")

static func make_theme() -> Theme:
	var theme := Theme.new()
	var scale := float(SettingsService.get_value("text_scale", 1.0))
	theme.default_font_size = roundi(14.0 * scale)
	var button_normal := StyleBoxFlat.new()
	button_normal.bg_color = PANEL
	button_normal.border_color = Color("#536068")
	button_normal.set_border_width_all(2)
	button_normal.corner_radius_top_left = 2
	button_normal.corner_radius_top_right = 2
	button_normal.corner_radius_bottom_left = 2
	button_normal.corner_radius_bottom_right = 2
	button_normal.content_margin_left = 10
	button_normal.content_margin_right = 10
	button_normal.content_margin_top = 8
	button_normal.content_margin_bottom = 8
	var button_hover := button_normal.duplicate()
	button_hover.bg_color = PANEL_LIGHT
	button_hover.border_color = CYAN
	var button_pressed := button_normal.duplicate()
	button_pressed.bg_color = Color("#11181c")
	button_pressed.border_color = AMBER
	var button_disabled := button_normal.duplicate()
	button_disabled.bg_color = Color("#171b1e")
	button_disabled.border_color = Color("#30383d")
	theme.set_stylebox("normal", "Button", button_normal)
	theme.set_stylebox("hover", "Button", button_hover)
	theme.set_stylebox("pressed", "Button", button_pressed)
	theme.set_stylebox("disabled", "Button", button_disabled)
	theme.set_color("font_color", "Button", PAPER)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", AMBER)
	theme.set_color("font_disabled_color", "Button", Color("#616a68"))
	theme.set_font_size("font_size", "Button", roundi(13.0 * scale))
	theme.set_color("font_color", "Label", PAPER)
	theme.set_color("font_color", "RichTextLabel", PAPER)
	theme.set_color("font_color", "CheckButton", PAPER)
	theme.set_color("font_color", "OptionButton", PAPER)
	return theme

static func background(parent: Control, texture_path: String = "", tint: Color = Color(0.05, 0.07, 0.09, 1.0)) -> void:
	var base := ColorRect.new()
	base.color = INK
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(base)
	if not texture_path.is_empty() and ResourceLoader.exists(texture_path):
		var image := TextureRect.new()
		image.texture = load(texture_path)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.modulate = Color(0.74, 0.76, 0.78, 1.0)
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(image)
	var wash := ColorRect.new()
	wash.color = tint
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(wash)

static func label(text: String, size: int = 14, color: Color = PAPER) -> Label:
	var node := Label.new()
	node.text = text
	var scale := float(SettingsService.get_value("text_scale", 1.0))
	node.add_theme_font_size_override("font_size", maxi(8, roundi(size * scale)))
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_OFF
	return node

static func wrapped_label(text: String, size: int = 14, color: Color = PAPER) -> Label:
	var node := label(text, size, color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node

static func title(text: String) -> Label:
	var node := label(text, 26, PAPER)
	node.add_theme_color_override("font_shadow_color", INK)
	node.add_theme_constant_override("shadow_offset_x", 2)
	node.add_theme_constant_override("shadow_offset_y", 2)
	return node

static func button(text: String, callback: Callable, minimum_size := Vector2(0, 42)) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size = minimum_size
	node.pressed.connect(func() -> void:
		AudioService.play_click()
		callback.call()
	)
	return node

static func panel() -> PanelContainer:
	var node := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#171d22e8")
	style.border_color = Color("#4e5b61")
	style.set_border_width_all(2)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	node.add_theme_stylebox_override("panel", style)
	return node

static func texture_icon(path: String, size := Vector2(28, 28)) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = load(path)
	icon.custom_minimum_size = size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return icon
