class_name VisualStyle
extends RefCounted

const INK := Color("#49372f")
const CREAM := Color("#fff8eb")
const MUTED := Color("#927b68")
const GREEN := Color("#5f9b72")
const GREEN_DARK := Color("#477d5a")
const GOLD := Color("#e9b85d")
const WOOD := Color("#b87945")

static func panel(bg: Color = CREAM, border: Color = Color("#ead8bd"), radius: int = 22) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.border_color = border
	s.set_border_width_all(2)
	s.shadow_color = Color(0.25, 0.15, 0.08, 0.13)
	s.shadow_size = 7
	s.shadow_offset = Vector2(0, 4)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

static func button_style(bg: Color, radius: int = 18, pressed: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg.darkened(0.10) if pressed else bg
	s.set_corner_radius_all(radius)
	s.border_color = bg.darkened(0.22)
	s.set_border_width_all(2)
	s.shadow_color = Color(0.18, 0.12, 0.08, 0.22)
	s.shadow_size = 5 if not pressed else 1
	s.shadow_offset = Vector2(0, 4 if not pressed else 1)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 12
	return s

static func style_button(button: Button, primary: bool = false) -> void:
	var bg := GREEN if primary else Color("#fff1d9")
	button.add_theme_stylebox_override("normal", button_style(bg))
	button.add_theme_stylebox_override("hover", button_style(bg.lightened(0.08)))
	button.add_theme_stylebox_override("pressed", button_style(bg, 18, true))
	button.add_theme_stylebox_override("focus", button_style(bg))
	button.add_theme_color_override("font_color", Color.WHITE if primary else INK)
	button.add_theme_color_override("font_hover_color", Color.WHITE if primary else INK)
	button.add_theme_color_override("font_pressed_color", Color.WHITE if primary else INK)
	button.add_theme_font_size_override("font_size", 23 if primary else 18)
