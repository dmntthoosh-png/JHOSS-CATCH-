class_name EstiloLED
extends RefCounted

# Estilo metálico brillante con borde de puntos LED, como los botones
# JUGAR verde, TIENDA azul, MODO amarillo, PAUSA rojo, VOLVER morado
# y los gatillos circulares azules.

const COLOR_VERDE := Color(0.15, 1.0, 0.35)
const COLOR_AZUL := Color(0.1, 0.55, 1.0)
const COLOR_AMARILLO := Color(1.0, 0.85, 0.1)
const COLOR_ROJO := Color(1.0, 0.2, 0.2)
const COLOR_MORADO := Color(0.65, 0.3, 1.0)
const COLOR_CIAN := Color(0.1, 0.9, 1.0)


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


static func _sdf_caja_redondeada(punto: Vector2, mitad: Vector2, radio: float) -> float:
	var q := Vector2(absf(punto.x), absf(punto.y)) - (mitad - Vector2(radio, radio))
	var exterior := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
	var interior := minf(maxf(q.x, q.y), 0.0)
	return exterior + interior - radio


static func _pintar_led(punto: Vector2, tamano: Vector2, distancia: float, color_led: Color) -> Color:
	if distancia > 1.0:
		return Color(0.0, 0.0, 0.0, 0.0)
	var alfa := clampf(0.5 - distancia, 0.0, 1.0)
	var t := clampf(punto.y / maxf(tamano.y, 1.0), 0.0, 1.0)
	# Metal pulido: claro arriba, oscuro abajo, con banda de brillo.
	var base := Color(0.5, 0.55, 0.62).lerp(Color(0.07, 0.08, 0.11), t)
	var brillo := exp(-pow((t - 0.26) * 5.0, 2.0)) * 0.38
	base = Color(minf(base.r + brillo, 1.0), minf(base.g + brillo, 1.0), minf(base.b + brillo, 1.0))
	# Panel interior oscuro donde va el texto.
	if distancia < -16.0:
		base = base.lerp(Color(0.03, 0.04, 0.07), 0.78)
	elif distancia < -12.0:
		base = base.lerp(color_led.darkened(0.35), 0.55)
	# Puntos LED repartidos por la franja del borde.
	var paso := 18.0
	var centro_punto := Vector2(roundf((punto.x - 9.0) / paso) * paso + 9.0, roundf((punto.y - 9.0) / paso) * paso + 9.0)
	var distancia_punto := punto.distance_to(centro_punto)
	if distancia > -16.0 and distancia_punto < 5.0:
		var fuerza := clampf(1.0 - distancia_punto / 5.0, 0.0, 1.0)
		base = base.lerp(color_led.lightened(0.35), 0.35 + fuerza * 0.65)
	# Filo luminoso exterior.
	if distancia > -3.0:
		base = base.lerp(color_led, 0.9)
	return Color(base.r, base.g, base.b, alfa)


static func aplicar_estilo_rectangular(boton: Button, color_led: Color) -> void:
	aplicar_animacion_tactil(boton)
	if boton == null:
		return
	var textura := crear_textura_rectangular(360, 110, color_led)
	_aplicar_textura_a_boton(boton, textura)


static func aplicar_estilo_circular(boton: Button, color_led: Color) -> void:
	if boton == null:
		return
	var textura := crear_textura_circular(160, color_led)
	_aplicar_textura_a_boton(boton, textura)


static func _aplicar_textura_a_boton(boton: Button, textura: Texture2D) -> void:
	for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
		var estilo := StyleBoxTexture.new()
		estilo.texture = textura
		estilo.content_margin_left = 18.0
		estilo.content_margin_right = 18.0
		estilo.content_margin_top = 10.0
		estilo.content_margin_bottom = 10.0
		if estado == "pressed":
			estilo.modulate_color = Color(0.72, 0.72, 0.78)
		elif estado == "hover":
			estilo.modulate_color = Color(1.12, 1.12, 1.12)
		elif estado == "disabled":
			estilo.modulate_color = Color(0.55, 0.55, 0.6, 0.85)
		boton.add_theme_stylebox_override(estado, estilo)
	boton.add_theme_color_override("font_color", Color.WHITE)
	boton.add_theme_color_override("font_hover_color", Color.WHITE)
	boton.add_theme_color_override("font_pressed_color", Color.WHITE)
	boton.add_theme_color_override("font_focus_color", Color.WHITE)
	boton.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	boton.add_theme_constant_override("shadow_offset_x", 2)
	boton.add_theme_constant_override("shadow_offset_y", 2)



# Animación táctil breve para botones de menú/HUD (no gatillos circulares).
static func aplicar_animacion_tactil(boton: Button) -> void:
	if boton == null or boton.has_meta("animacion_tactil"):
		return
	boton.set_meta("animacion_tactil", true)
	boton.button_down.connect(func() -> void: _animar_boton_tactil(boton, true))
	boton.button_up.connect(func() -> void: _animar_boton_tactil(boton, false))
	boton.mouse_exited.connect(func() -> void: _animar_boton_tactil(boton, false))


static func _animar_boton_tactil(boton: Button, presionado: bool) -> void:
	if not is_instance_valid(boton):
		return
	boton.pivot_offset = boton.size * 0.5
	var tween := boton.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_parallel(true)
	var duracion := 0.08 if presionado else 0.55
	tween.tween_property(boton, "scale", Vector2(0.92, 0.92) if presionado else Vector2.ONE, duracion).set_trans(Tween.TRANS_ELASTIC if not presionado else Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(boton, "modulate", Color(1.35, 1.35, 1.35) if presionado else Color.WHITE, duracion)


# Conecta el rebote elástico con destello al tocar el botón.
# Si el estilo LED ya conectó la animación, no la duplica: solo
# centra el pivote y lo mantiene centrado cuando cambia el tamaño.
static func conectar_animacion_toque(btn: Button) -> void:
	if btn == null:
		return
	btn.pivot_offset = btn.size * 0.5
	if not btn.has_meta("animacion_toque_pivot"):
		btn.set_meta("animacion_toque_pivot", true)
		btn.resized.connect(func() -> void:
			if is_instance_valid(btn):
				btn.pivot_offset = btn.size * 0.5
		)
	aplicar_animacion_tactil(btn)
