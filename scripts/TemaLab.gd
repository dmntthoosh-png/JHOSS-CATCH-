class_name TemaLab
extends RefCounted
## Tema compartido Cute Sci-Fi / Laboratorio Marino de todo JHOSS CATCH.
## La imagen real de Jhoss vive en assets/labmenu_referencia.jpg (1536x2048)
## y se reutiliza por regiones con AtlasTexture en menú, gameplay y tienda.

const RUTA_IMAGEN := "res://assets/labmenu_referencia.jpg"
const CIAN := Color(0.20, 0.95, 0.88, 1.0)
const CIAN_SUAVE := Color(0.65, 0.98, 1.0, 1.0)
const AZUL_MARINO := Color(0.015, 0.09, 0.17, 1.0)
const AZUL_PANEL := Color(0.030, 0.20, 0.26, 0.94)
const ROSA := Color(0.98, 0.42, 0.66, 1.0)
const AMARILLO := Color(1.0, 0.82, 0.30, 1.0)
const VERDE_MENTA := Color(0.35, 1.0, 0.72, 1.0)

# Regiones medidas sobre la imagen 1536x2048 de Jhoss.
const REGION_ESCANER := Rect2(80, 350, 700, 1400)
const REGION_AVATAR := Rect2(870, 460, 560, 520)
const REGION_TANQUE := Rect2(1190, 1010, 260, 500)
const REGION_CONTROLES := Rect2(860, 1520, 580, 430)
const REGION_LOGO := Rect2(60, 70, 860, 250)


static func imagen() -> Texture2D:
	return load(RUTA_IMAGEN) as Texture2D


static func recorte(region: Rect2) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = imagen()
	atlas.region = region
	return atlas


static func textura_recorte(region: Rect2, alto_minimo: float = 110.0) -> TextureRect:
	var textura := TextureRect.new()
	textura.texture = recorte(region)
	textura.custom_minimum_size = Vector2(0, alto_minimo)
	textura.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textura.size_flags_vertical = Control.SIZE_EXPAND_FILL
	textura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	textura.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	textura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textura.clip_contents = true
	return textura


static func estilo(fondo: Color, borde: Color, radio: int = 20, ancho_borde: int = 3) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = fondo
	caja.border_color = borde
	caja.set_border_width_all(ancho_borde)
	caja.set_corner_radius_all(radio)
	caja.content_margin_left = 16.0
	caja.content_margin_right = 16.0
	caja.content_margin_top = 12.0
	caja.content_margin_bottom = 12.0
	caja.shadow_color = Color(0.0, 0.05, 0.08, 0.45)
	caja.shadow_size = 8
	caja.shadow_offset = Vector2(0.0, 4.0)
	return caja


static func aplicar_panel(panel: Control, borde: Color = CIAN) -> void:
	panel.add_theme_stylebox_override("panel", estilo(AZUL_PANEL, borde, 24, 3))


static func aplicar_boton(boton: Button, fondo: Color, tamano_fuente: int = 22) -> void:
	boton.custom_minimum_size.y = maxf(boton.custom_minimum_size.y, 52.0)
	boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boton.add_theme_stylebox_override("normal", estilo(fondo, CIAN_SUAVE, 18, 2))
	boton.add_theme_stylebox_override("hover", estilo(fondo.lightened(0.18), Color.WHITE, 18, 3))
	boton.add_theme_stylebox_override("pressed", estilo(fondo.darkened(0.22), AMARILLO, 18, 3))
	boton.add_theme_stylebox_override("focus", estilo(Color(1.0, 0.85, 0.25, 0.14), AMARILLO, 18, 3))
	boton.add_theme_stylebox_override("disabled", estilo(Color(0.08, 0.14, 0.18, 0.85), Color(0.45, 0.60, 0.65, 0.8), 18, 2))
	boton.add_theme_color_override("font_color", Color.WHITE)
	boton.add_theme_color_override("font_hover_color", Color.WHITE)
	boton.add_theme_color_override("font_pressed_color", Color.WHITE)
	boton.add_theme_color_override("font_disabled_color", Color(0.75, 0.85, 0.88, 1.0))
	boton.add_theme_font_size_override("font_size", tamano_fuente)


static func aplicar_etiqueta_hud(etiqueta: Label, color: Color = CIAN_SUAVE) -> void:
	etiqueta.add_theme_stylebox_override("normal", estilo(Color(0.012, 0.13, 0.20, 0.82), Color(CIAN, 0.75), 16, 2))
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_color_override("font_shadow_color", Color(0, 0.25, 0.35, 0.9))
	etiqueta.add_theme_constant_override("shadow_offset_x", 2)
	etiqueta.add_theme_constant_override("shadow_offset_y", 2)
