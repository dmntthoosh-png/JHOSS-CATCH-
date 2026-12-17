extends Control
## Personaje y avatar dibujados proceduralmente para LabMenu.
## No depende de imágenes nuevas: reutiliza el color de skin guardado
## y la portada existente se muestra aparte en la cabina.
## modo_avatar = false: visor escáner X-RAY con plataforma.
## modo_avatar = true: busto del Piloto Comandante en la ventana de cabina.

@export var modo_avatar: bool = false

var _tiempo: float = 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	_tiempo += delta
	queue_redraw()


func _color_traje() -> Color:
	match SaveManager.skin_equipada:
		"cian":
			return Color(0.10, 0.85, 0.95)
		"carbon":
			return Color(0.16, 0.18, 0.24)
		_:
			return Color(0.12, 0.85, 0.45)


func _semilla(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)


func _burbujas(cantidad: int) -> void:
	for i in range(cantidad):
		var s := _semilla(i + 3)
		var s2 := _semilla(i + 41)
		var radio := lerpf(3.0, 11.0, s2)
		var x := fposmod(s + sin(_tiempo * 0.7 + float(i)) * 0.008, 1.0) * size.x
		var y := size.y * (1.05 - fposmod(s2 + _tiempo * lerpf(0.025, 0.07, s), 1.1))
		var centro := Vector2(x, y)
		draw_arc(centro, radio, 0.0, TAU, 24, Color(0.65, 0.98, 1.0, 0.55), 1.6, true)
		draw_circle(centro + Vector2(-radio * 0.35, -radio * 0.35), radio * 0.22, Color(1, 1, 1, 0.65))


func _elipse(centro: Vector2, radio_x: float, radio_y: float, color: Color) -> void:
	draw_set_transform(centro, 0.0, Vector2(1.0, radio_y / maxf(radio_x, 1.0)))
	draw_circle(Vector2.ZERO, radio_x, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _personaje(centro_x: float, base_y: float, altura: float, alfa: float) -> void:
	var traje := _color_traje()
	var flotacion := sin(_tiempo * 1.8) * altura * 0.012
	var cadera := Vector2(centro_x, base_y - altura * 0.46 + flotacion)
	var pecho := Vector2(centro_x, base_y - altura * 0.72 + flotacion)
	var cabeza := Vector2(centro_x, base_y - altura * 0.90 + flotacion)
	var ancho := altura * 0.16
	# Mochila / tanque de oxígeno.
	draw_rect(Rect2(centro_x - ancho * 1.25, pecho.y - altura * 0.10, ancho * 0.55, altura * 0.34), Color(0.95, 0.62, 0.20, alfa))
	draw_rect(Rect2(centro_x + ancho * 0.70, pecho.y - altura * 0.10, ancho * 0.55, altura * 0.34), Color(0.95, 0.62, 0.20, alfa))
	# Piernas y botas.
	var balanceo := sin(_tiempo * 1.8) * altura * 0.015
	draw_line(cadera + Vector2(-ancho * 0.45, 0), Vector2(centro_x - ancho * 0.62, base_y - altura * 0.05 + balanceo), Color(traje, alfa), altura * 0.075, true)
	draw_line(cadera + Vector2(ancho * 0.45, 0), Vector2(centro_x + ancho * 0.62, base_y - altura * 0.05 - balanceo), Color(traje, alfa), altura * 0.075, true)
	draw_circle(Vector2(centro_x - ancho * 0.62, base_y - altura * 0.04 + balanceo), altura * 0.045, Color(0.98, 0.45, 0.62, alfa))
	draw_circle(Vector2(centro_x + ancho * 0.62, base_y - altura * 0.04 - balanceo), altura * 0.045, Color(0.98, 0.45, 0.62, alfa))
	# Torso translúcido del traje.
	var torso := PackedVector2Array([
		pecho + Vector2(-ancho, -altura * 0.06),
		pecho + Vector2(ancho, -altura * 0.06),
		cadera + Vector2(ancho * 0.78, altura * 0.05),
		cadera + Vector2(-ancho * 0.78, altura * 0.05),
	])
	draw_colored_polygon(torso, Color(traje, alfa * 0.82))
	# Brazos saludando / nadando.
	var brazo := sin(_tiempo * 2.2) * altura * 0.03
	draw_line(pecho + Vector2(-ancho * 0.9, 0), Vector2(centro_x - ancho * 1.75, pecho.y + altura * 0.16 + brazo), Color(traje, alfa), altura * 0.065, true)
	draw_line(pecho + Vector2(ancho * 0.9, 0), Vector2(centro_x + ancho * 1.75, pecho.y - altura * 0.10 - brazo), Color(traje, alfa), altura * 0.065, true)
	draw_circle(Vector2(centro_x - ancho * 1.75, pecho.y + altura * 0.16 + brazo), altura * 0.04, Color(1.0, 0.80, 0.62, alfa))
	draw_circle(Vector2(centro_x + ancho * 1.75, pecho.y - altura * 0.10 - brazo), altura * 0.04, Color(1.0, 0.80, 0.62, alfa))
	# Huesos / circuitos X-RAY visibles tras el traje translúcido.
	if not modo_avatar:
		var hueso := Color(0.85, 1.0, 1.0, 0.75)
		draw_line(pecho, cadera, hueso, 3.0, true)
		for i in range(3):
			var yy := lerpf(pecho.y + altura * 0.03, cadera.y - altura * 0.04, float(i) / 2.0)
			draw_arc(Vector2(centro_x, yy), ancho * 0.62, 0.15 * PI, 0.85 * PI, 20, hueso, 2.4, true)
		draw_circle(pecho + Vector2(ancho * 0.32, altura * 0.07), altura * 0.035, Color(1.0, 0.42, 0.66, 0.9))
	# Insignia del pecho.
	draw_circle(pecho + Vector2(0, altura * 0.055), altura * 0.045, Color(1.0, 0.85, 0.25, alfa))
	draw_circle(pecho + Vector2(0, altura * 0.055), altura * 0.026, Color(0.05, 0.45, 0.55, alfa))
	# Cabeza, pelo y cara.
	var radio_cabeza := altura * 0.115
	draw_circle(cabeza, radio_cabeza, Color(1.0, 0.80, 0.62, minf(alfa + 0.25, 1.0)))
	draw_arc(cabeza + Vector2(0, -radio_cabeza * 0.18), radio_cabeza * 0.96, PI * 1.02, PI * 1.98, 24, Color(0.16, 0.10, 0.08, 1.0), radio_cabeza * 0.42, true)
	var ojo_y := cabeza.y - radio_cabeza * 0.05
	draw_circle(cabeza + Vector2(-radio_cabeza * 0.36, ojo_y - cabeza.y), radio_cabeza * 0.11, Color(0.05, 0.08, 0.12, 1.0))
	draw_circle(cabeza + Vector2(radio_cabeza * 0.36, ojo_y - cabeza.y), radio_cabeza * 0.11, Color(0.05, 0.08, 0.12, 1.0))
	draw_arc(cabeza + Vector2(0, radio_cabeza * 0.22), radio_cabeza * 0.42, PI * 0.15, PI * 0.85, 20, Color(0.45, 0.16, 0.14, 1.0), 3.0, true)
	draw_circle(cabeza + Vector2(-radio_cabeza * 0.62, radio_cabeza * 0.28), radio_cabeza * 0.20, Color(1.0, 0.55, 0.62, 0.45))
	draw_circle(cabeza + Vector2(radio_cabeza * 0.62, radio_cabeza * 0.28), radio_cabeza * 0.20, Color(1.0, 0.55, 0.62, 0.45))
	# Casco burbuja de buzo / piloto y antena.
	draw_arc(cabeza, radio_cabeza * 1.42, 0.0, TAU, 40, Color(0.65, 0.98, 1.0, 0.75), 3.0, true)
	draw_arc(cabeza, radio_cabeza * 1.42, PI * 1.12, PI * 1.52, 16, Color(1, 1, 1, 0.85), 5.0, true)
	var antena_base := cabeza + Vector2(radio_cabeza * 0.85, -radio_cabeza * 1.15)
	var antena_punta := antena_base + Vector2(radio_cabeza * 0.45, -radio_cabeza * 0.75)
	draw_line(antena_base, antena_punta, Color(0.65, 0.98, 1.0, 0.9), 3.0, true)
	var parpadeo := 0.45 + 0.55 * (0.5 + 0.5 * sin(_tiempo * 5.0))
	draw_circle(antena_punta, radio_cabeza * 0.20, Color(1.0, 0.42, 0.66, parpadeo))


func _draw() -> void:
	if size.x < 16.0 or size.y < 16.0:
		return
	if modo_avatar:
		# Ventana de cabina: espacio marino, estrellas y marco redondo.
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.09, 0.17, 1.0))
		for i in range(28):
			var p := Vector2(_semilla(i + 80) * size.x, _semilla(i + 130) * size.y)
			var brillo := 0.35 + 0.65 * (0.5 + 0.5 * sin(_tiempo * 2.0 + float(i)))
			draw_circle(p, 1.8, Color(0.85, 1.0, 1.0, brillo))
		_burbujas(10)
		_personaje(size.x * 0.5, size.y * 1.08, size.y * 1.02, 0.96)
		draw_arc(size * 0.5, minf(size.x, size.y) * 0.49, 0.0, TAU, 48, Color(0.20, 0.95, 0.88, 0.9), 5.0, true)
		draw_arc(size * 0.5, minf(size.x, size.y) * 0.44, 0.0, TAU, 48, Color(1.0, 0.62, 0.78, 0.55), 2.0, true)
	else:
		# Tanque escáner: fondo, rejilla, plataforma y personaje translúcido.
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.13, 0.18, 0.96))
		var paso := 34.0
		var gx := paso
		while gx < size.x:
			draw_line(Vector2(gx, 0), Vector2(gx, size.y), Color(0.15, 0.95, 0.85, 0.10), 1.0)
			gx += paso
		var gy := paso
		while gy < size.y:
			draw_line(Vector2(0, gy), Vector2(size.x, gy), Color(0.15, 0.95, 0.85, 0.10), 1.0)
			gy += paso
		_burbujas(20)
		var centro_x := size.x * 0.5
		var base_y := size.y * 0.92
		# Plataforma con anillos de energía.
		_elipse(Vector2(centro_x, base_y), size.x * 0.34, size.y * 0.055, Color(0.05, 0.35, 0.45, 1.0))
		_elipse(Vector2(centro_x, base_y - 4.0), size.x * 0.29, size.y * 0.045, Color(0.12, 0.75, 0.82, 0.95))
		var pulso := 0.5 + 0.5 * sin(_tiempo * 3.0)
		_elipse(Vector2(centro_x, base_y - 7.0), size.x * lerpf(0.16, 0.27, pulso), size.y * 0.034, Color(0.35, 1.0, 0.90, lerpf(0.55, 0.12, pulso)))
		for i in range(7):
			var lx := centro_x + lerpf(-size.x * 0.27, size.x * 0.27, float(i) / 6.0)
			draw_circle(Vector2(lx, base_y - 2.0), 3.2, Color(1.0, 0.85, 0.25, 0.55 + 0.45 * sin(_tiempo * 4.0 + float(i))))
		_personaje(centro_x, base_y - size.y * 0.035, size.y * 0.84, 0.58)
		# Esquinas del visor.
		var esquina := 26.0
		var color_esquina := Color(0.20, 0.95, 0.88, 0.95)
		draw_line(Vector2(6, 6 + esquina), Vector2(6, 6), color_esquina, 4.0, true)
		draw_line(Vector2(6, 6), Vector2(6 + esquina, 6), color_esquina, 4.0, true)
		draw_line(Vector2(size.x - 6 - esquina, 6), Vector2(size.x - 6, 6), color_esquina, 4.0, true)
		draw_line(Vector2(size.x - 6, 6), Vector2(size.x - 6, 6 + esquina), color_esquina, 4.0, true)
		draw_line(Vector2(6, size.y - 6 - esquina), Vector2(6, size.y - 6), color_esquina, 4.0, true)
		draw_line(Vector2(6, size.y - 6), Vector2(6 + esquina, size.y - 6), color_esquina, 4.0, true)
		draw_line(Vector2(size.x - 6 - esquina, size.y - 6), Vector2(size.x - 6, size.y - 6), color_esquina, 4.0, true)
		draw_line(Vector2(size.x - 6, size.y - 6 - esquina), Vector2(size.x - 6, size.y - 6), color_esquina, 4.0, true)
