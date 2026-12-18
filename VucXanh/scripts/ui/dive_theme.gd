class_name DiveTheme
extends RefCounted

const INK := Color("#102C3A")
const SHELL := Color("#F5F1E7")
const MIST := Color("#B2D0CB")
const SEA := Color("#79C7B8")
const CORAL := Color("#F0AA8D")
const UI_FONT := "res://assets/fonts/UiFont-Regular.ttf"


static func panel(fill: Color, edge: Color, padding: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	return style


static func button(text: String, primary: bool = false) -> Button:
	var control := Button.new()
	control.text = text
	control.add_theme_font_override("font", load(UI_FONT))
	control.custom_minimum_size.y = 38
	control.add_theme_font_size_override("font_size", 15)
	var fill := Color("#12675F") if primary else Color("#10364A")
	control.add_theme_stylebox_override("normal", panel(fill, SEA if primary else Color("#487584"), 8))
	control.add_theme_stylebox_override("hover", panel(fill.lightened(0.16), SEA, 8))
	control.add_theme_stylebox_override("pressed", panel(fill.darkened(0.19), CORAL, 8))
	control.add_theme_stylebox_override("disabled", panel(Color("#18323D"), Color("#2D4A53"), 8))
	var focus := panel(Color.TRANSPARENT, CORAL, 8)
	focus.set_border_width_all(2)
	focus.border_width_left = 5
	control.add_theme_stylebox_override("focus", focus)
	control.add_theme_color_override("font_color", SHELL)
	control.add_theme_color_override("font_disabled_color", MIST)
	return control


static func label(text: String, size: int = 15, color: Color = SHELL) -> Label:
	var control := Label.new()
	control.text = text
	control.add_theme_font_override("font", load(UI_FONT))
	control.add_theme_font_size_override("font_size", size)
	control.add_theme_color_override("font_color", color)
	return control


static func icon(id: String) -> Texture2D:
	var illustrated := "res://assets/art/%s.webp" % id
	if ResourceLoader.exists(illustrated):
		return load(illustrated) as Texture2D
	var custom := "res://assets/sprites/%s.svg" % id
	if ResourceLoader.exists(custom):
		return load(custom) as Texture2D
	var sprite := "res://assets/sprites/%s.png" % id
	return load(sprite) as Texture2D if ResourceLoader.exists(sprite) else null
