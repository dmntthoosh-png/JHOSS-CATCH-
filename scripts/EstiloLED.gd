class_name EstiloLED
extends RefCounted

# Botones del Laboratorio Marino: metal azul verdoso, interior azul marino
# y borde de burbujas/LED cian, como la imagen LabMenu de Jhoss.

const COLOR_VERDE := Color(0.20, 0.95, 0.62)
const COLOR_AZUL := Color(0.08, 0.62, 0.92)
const COLOR_AMARILLO := Color(1.0, 0.82, 0.30)
const COLOR_ROJO := Color(0.98, 0.36, 0.55)
const COLOR_MORADO := Color(0.55, 0.42, 0.95)
const COLOR_CIAN := Color(0.20, 0.95, 0.88)


static func crear_textura_rectangular(ancho: int = 360, alto: int = 110, color_led: Color = COLOR_VERDE) -> ImageTexture:
	var imagen := Image.create(ancho, alto, false, Image.FORMAT_RGBA8)
	var tamano := Vector2(float(ancho), float(alto))
	var centro := tamano * 0.5
	var mitad := centro - Vector2(4.0, 4.0)
	for y in alto:
		for x in ancho:
			var punto := Vector2(float(x), float(y))
			var distancia := _sdf_caja_redondeada(punto - centro, mitad, 26.0)
			imagen.set_pixel(x, y, _pintar_led(punto, tamano, distancia, color_led))
	return ImageTexture.create_from_image(imagen)


static func crear_textura_circular(diametro: int = 160, color_led: Color = COLOR_AZUL) -> ImageTexture:
	var imagen := Image.create(diametro, diametro, false, Image.FORMAT_RGBA8)
	var tamano := Vector2(float(diametro), float(diametro))
	var centro := tamano * 0.5
	var radio := float(diametro) * 0.5 - 4.0
	for y in diametro:
		for x in diametro:
			var punto := Vector2(float(x), float(y))
			var distancia := punto.distance_to(centro) - radio
			imagen.set_pixel(x, y, _pintar_led(punto, tamano, distancia, color_led))
	return ImageTexture.create_from_image(imagen)


static func aplicar_boton_rectangular(boton: Button, color_led: Color = COLOR_VERDE) -> void:
	var normal := crear_textura_rectangular(360, 110, color_led)
	var hover := crear_textura_rectangular(360, 110, color_led.lightened(0.25))
	var presionado := crear_textura_rectangular(360, 110, color_led.darkened(0.25))
	boton.add_theme_stylebox_override("normal", _estilo_con_textura(normal))
	boton.add_theme_stylebox_override("hover", _estilo_con_textura(hover))
	boton.add_theme_stylebox_override("pressed", _estilo_con_textura(presionado))
	boton.add_theme_stylebox_override("focus", _estilo_con_textura(hover))
	boton.add_theme_stylebox_override("disabled", _estilo_con_textura(crear_textura_rectangular(360, 110, Color(0.45, 0.60, 0.65))))
	boton.add_theme_color_override("font_color", Color.WHITE)
	boton.add_theme_color_override("font_hover_color", Color.WHITE)
	boton.add_theme_color_override("font_pressed_color", Color.WHITE)
	boton.add_theme_color_override("font_disabled_color", Color(0.80, 0.90, 0.92))
	boton.add_theme_color_override("font_shadow_color", Color(0.0, 0.15, 0.22, 0.95))
	boton.add_theme_constant_override("shadow_offset_x", 2)
	boton.add_theme_constant_override("shadow_offset_y", 3)
	boton.custom_minimum_size.y = maxf(boton.custom_minimum_size.y, 52.0)
	boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not boton.pressed.is_connected(_animar_pulso.bind(boton)):
		boton.pressed.connect(_animar_pulso.bind(boton))


static func aplicar_boton_circular(boton: Button, color_led: Color = COLOR_AZUL) -> void:
	var normal := crear_textura_circular(160, color_led)
	var hover := crear_textura_circular(160, color_led.lightened(0.25))
	var presionado := crear_textura_circular(160, color_led.darkened(0.25))
	boton.add_theme_stylebox_override("normal", _estilo_con_textura(normal))
	boton.add_theme_stylebox_override("hover", _estilo_con_textura(hover))
	boton.add_theme_stylebox_override("pressed", _estilo_con_textura(presionado))
	boton.add_theme_stylebox_override("focus", _estilo_con_textura(hover))
	boton.add_theme_color_override("font_color", Color.WHITE)
	boton.add_theme_color_override("font_hover_color", Color.WHITE)
	boton.add_theme_color_override("font_pressed_color", Color.WHITE)
	boton.add_theme_color_override("font_shadow_color", Color(0.0, 0.15, 0.22, 0.95))
	boton.add_theme_constant_override("shadow_offset_x", 2)
	boton.add_theme_constant_override("shadow_offset_y", 3)
	if not boton.pressed.is_connected(_animar_pulso.bind(boton)):
		boton.pressed.connect(_animar_pulso.bind(boton))


static func _estilo_con_textura(textura: Texture2D) -> StyleBoxTexture:
	var estilo := StyleBoxTexture.new()
	estilo.texture = textura
	estilo.texture_margin_left = 28.0
	estilo.texture_margin_top = 24.0
	estilo.texture_margin_right = 28.0
	estilo.texture_margin_bottom = 24.0
	estilo.content_margin_left = 24.0
	estilo.content_margin_top = 14.0
	estilo.content_margin_right = 24.0
	estilo.content_margin_bottom = 14.0
	return estilo


static func _animar_pulso(boton: Button) -> void:
	if not is_instance_valid(boton) or not boton.is_inside_tree():
		return
	boton.pivot_offset = boton.size * 0.5
	var tween := boton.create_tween()
	tween.tween_property(boton, "scale", Vector2(0.94, 0.94), 0.07)
	tween.tween_property(boton, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func _pintar_led(punto: Vector2, tamano: Vector2, distancia: float, color_led: Color) -> Color:
	if distancia > 0.0:
		return Color(0, 0, 0, 0)
	var t := clampf(punto.y / maxf(tamano.y, 1.0), 0.0, 1.0)
	# Metal del laboratorio: turquesa arriba, azul marino abajo.
	var base := Color(0.10, 0.55, 0.62).lerp(Color(0.015, 0.16, 0.28), t)
	if distancia > -7.0:
		return base.lightened(0.45)
	if distancia > -13.0:
		return base.darkened(0.35)
	var interior := Color(0.012, 0.13, 0.24).lerp(Color(0.02, 0.28, 0.38), 1.0 - t)
	var brillo_superior := smoothstep(0.45, 0.0, t) * 0.16
	interior = interior.lightened(brillo_superior)
	# Burbujas/LED en el borde interior.
	var cerca_borde := distancia > -24.0
	if cerca_borde:
		var paso := 18.0
		var celda := Vector2(fposmod(punto.x, paso), fposmod(punto.y, paso))
		if celda.distance_to(Vector2(paso, paso) * 0.5) < 3.4:
			return color_led.lightened(0.35)
	# Burbujitas suaves dentro del botón.
	var burbuja := Vector2(fposmod(punto.x + punto.y * 0.35, 46.0), fposmod(punto.y, 34.0))
	if burbuja.distance_to(Vector2(23.0, 17.0)) < 2.2:
		interior = interior.lerp(Color(0.65, 0.98, 1.0), 0.35)
	return interior


static func _sdf_caja_redondeada(p: Vector2, mitad: Vector2, radio: float) -> float:
	var q := Vector2(absf(p.x), absf(p.y)) - (mitad - Vector2(radio, radio))
	var exterior := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
	var interior := minf(maxf(q.x, q.y), 0.0)
	return exterior + interior - radio

# Alias con los nombres originales usados por Main, MenuInicio y TiendaUI.
static func aplicar_estilo_rectangular(boton: Button, color_led: Color = COLOR_VERDE) -> void:
	aplicar_boton_rectangular(boton, color_led)


static func aplicar_estilo_circular(boton: Button, color_led: Color = COLOR_AZUL) -> void:
	aplicar_boton_circular(boton, color_led)


static func conectar_animacion_toque(boton: Button) -> void:
	if not boton.pressed.is_connected(_animar_pulso.bind(boton)):
		boton.pressed.connect(_animar_pulso.bind(boton))
