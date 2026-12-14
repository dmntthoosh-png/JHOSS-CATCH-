extends Area2D

# Movimiento libre en 4 direcciones, skin equipada con su forma y
# 4 gatillos circulares LED azules (< > ^ v).
const SKINS: Dictionary = {
	"verde_neon": {"color": Color(0.15, 1.0, 0.35), "forma": "flecha"},
	"cian_caza": {"color": Color(0.1, 0.9, 1.0), "forma": "caza"},
	"dorado_solar": {"color": Color(1.0, 0.8, 0.1), "forma": "estrella"},
	"purpura_plasma": {"color": Color(0.7, 0.3, 1.0), "forma": "rombo"},
	"carmesi_titan": {"color": Color(1.0, 0.15, 0.25), "forma": "acorazado"},
	"blanco_espectro": {"color": Color(0.95, 0.97, 1.0), "forma": "corona"},
}
const EQUIVALENCIAS: Dictionary = {
	"verde": "verde_neon",
	"cian": "cian_caza",
	"carbon": "carmesi_titan",
}

@export var velocidad_suavizado: float = 20.0
@export var velocidad_gatillos: float = 520.0

var objetivo: Vector2 = Vector2.ZERO
var arrastrando: bool = false
var dir_gatillos: Vector2 = Vector2.ZERO
var puede_moverse: bool = true
var modo_mano: bool = true
var capa_gatillos: CanvasLayer
var skin_actual: String = "verde_neon"
var color_skin: Color = Color(0.15, 1.0, 0.35)
var forma_skin: String = "flecha"


func _ready() -> void:
	objetivo = position
	_aplicar_skin_equipada()
	_crear_gatillos_tactiles()


func _aplicar_skin_equipada() -> void:
	skin_actual = String(EQUIVALENCIAS.get(SaveManager.skin_equipada, SaveManager.skin_equipada))
	if not SKINS.has(skin_actual):
		skin_actual = "verde_neon"
	var datos_skin: Dictionary = SKINS[skin_actual]
	color_skin = Color(datos_skin["color"])
	forma_skin = String(datos_skin["forma"])
	var sprite := get_node_or_null("SpriteDron") as CanvasItem
	if sprite != null:
		sprite.visible = false
	var estela := get_node_or_null("Estela") as Line2D
	if estela != null:
		estela.default_color = Color(color_skin.r, color_skin.g, color_skin.b, 0.55)
	var particulas := get_node_or_null("Particulas") as CPUParticles2D
	if particulas != null:
		particulas.color = color_skin
	queue_redraw()


func _draw() -> void:
	var puntos := _puntos_forma()
	draw_colored_polygon(puntos, color_skin.darkened(0.3))
	var contorno := PackedVector2Array(puntos)
	contorno.append(puntos[0])
	draw_polyline(contorno, color_skin, 4.0, true)
	draw_circle(Vector2.ZERO, 11.0, Color.WHITE)
	draw_circle(Vector2.ZERO, 6.0, color_skin)


func _puntos_forma() -> PackedVector2Array:
	match forma_skin:
		"caza":
			return PackedVector2Array([Vector2(0, -46), Vector2(12, -8), Vector2(40, 26), Vector2(16, 20), Vector2(8, 38), Vector2(-8, 38), Vector2(-16, 20), Vector2(-40, 26), Vector2(-12, -8)])
		"estrella":
			var puntos := PackedVector2Array()
			for i in 10:
				var radio := 44.0 if i % 2 == 0 else 19.0
				var angulo := -PI * 0.5 + float(i) * PI / 5.0
				puntos.append(Vector2(cos(angulo), sin(angulo)) * radio)
			return puntos
		"rombo":
			return PackedVector2Array([Vector2(0, -46), Vector2(30, 0), Vector2(0, 46), Vector2(-30, 0)])
		"acorazado":
			return PackedVector2Array([Vector2(0, -42), Vector2(34, -24), Vector2(38, 12), Vector2(18, 40), Vector2(-18, 40), Vector2(-38, 12), Vector2(-34, -24)])
		"corona":
			return PackedVector2Array([Vector2(-40, 30), Vector2(-40, -26), Vector2(-18, 2), Vector2(0, -42), Vector2(18, 2), Vector2(40, -26), Vector2(40, 30)])
		_:
			return PackedVector2Array([Vector2(0, -46), Vector2(34, 34), Vector2(0, 16), Vector2(-34, 34)])


func _input(event: InputEvent) -> void:
	if not puede_moverse or modo_mano:
		return
	if event is InputEventScreenTouch:
		if not _es_toque_en_boton(event.position):
			arrastrando = event.pressed
			if arrastrando:
				objetivo = event.position
	elif event is InputEventScreenDrag and arrastrando:
		objetivo = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not _es_toque_en_boton(event.position):
			arrastrando = event.pressed
			if arrastrando:
				objetivo = event.position
	elif event is InputEventMouseMotion and arrastrando:
		objetivo = event.position


func _es_toque_en_boton(pos: Vector2) -> bool:
	var pantalla := get_viewport_rect().size
	if pos.y < 90.0:
		return true
	if modo_mano and pos.y > pantalla.y - 190.0 and (pos.x < 230.0 or pos.x > pantalla.x - 230.0):
		return true
	return false


func _process(delta: float) -> void:
	if not puede_moverse:
		return
	var pantalla := get_viewport_rect().size
	var teclado := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if teclado != Vector2.ZERO:
		objetivo += teclado * velocidad_gatillos * delta
	var direccion := Vector2(clampf(dir_gatillos.x, -1.0, 1.0), clampf(dir_gatillos.y, -1.0, 1.0))
	if direccion != Vector2.ZERO:
		objetivo += direccion.normalized() * velocidad_gatillos * delta
	objetivo.x = clampf(objetivo.x, 40.0, pantalla.x - 40.0)
	objetivo.y = clampf(objetivo.y, 90.0, pantalla.y - 60.0)
	position = position.lerp(objetivo, clampf(delta * velocidad_suavizado, 0.0, 1.0))


func _crear_gatillos_tactiles() -> void:
	capa_gatillos = CanvasLayer.new()
	var capa := capa_gatillos
	capa.name = "CapaGatillos"
	capa.layer = 5
	add_child(capa)
	var pantalla := get_viewport_rect().size
	var datos: Array[Dictionary] = [
		{"nombre": "GatilloIzquierda", "texto": "<", "direccion": Vector2.LEFT, "posicion": Vector2(20.0, pantalla.y - 118.0)},
		{"nombre": "GatilloDerecha", "texto": ">", "direccion": Vector2.RIGHT, "posicion": Vector2(122.0, pantalla.y - 118.0)},
		{"nombre": "GatilloArriba", "texto": "^", "direccion": Vector2.UP, "posicion": Vector2(pantalla.x - 214.0, pantalla.y - 118.0)},
		{"nombre": "GatilloAbajo", "texto": "v", "direccion": Vector2.DOWN, "posicion": Vector2(pantalla.x - 112.0, pantalla.y - 118.0)},
	]
	var textura := EstiloLED.crear_textura_circular(160, EstiloLED.COLOR_AZUL)
	for dato in datos:
		var boton := Button.new()
		boton.name = String(dato["nombre"])
		boton.text = String(dato["texto"])
		boton.position = dato["posicion"]
		boton.size = Vector2(92.0, 92.0)
		boton.custom_minimum_size = Vector2(92.0, 92.0)
		boton.focus_mode = Control.FOCUS_NONE
		boton.add_theme_font_size_override("font_size", 40)
		for estado in ["normal", "hover", "pressed", "focus"]:
			var estilo := StyleBoxTexture.new()
			estilo.texture = textura
			if estado == "pressed":
				estilo.modulate_color = Color(0.72, 0.78, 0.9)
			boton.add_theme_stylebox_override(estado, estilo)
		boton.add_theme_color_override("font_color", Color.WHITE)
		boton.add_theme_color_override("font_hover_color", Color.WHITE)
		boton.add_theme_color_override("font_pressed_color", Color.WHITE)
		var direccion: Vector2 = dato["direccion"]
		boton.button_down.connect(_al_presionar_gatillo.bind(direccion))
		boton.button_up.connect(_al_soltar_gatillo.bind(direccion))
		EstiloLED.conectar_animacion_toque(boton)
		capa.add_child(boton)


func _al_presionar_gatillo(direccion: Vector2) -> void:
	dir_gatillos += direccion


func _al_soltar_gatillo(direccion: Vector2) -> void:
	dir_gatillos -= direccion


func establecer_modo_mano(activo: bool) -> void:
	# activo = 2 MANOS con gatillos; inactivo = 1 MANO arrastrando.
	modo_mano = activo
	dir_gatillos = Vector2.ZERO
	if capa_gatillos != null:
		capa_gatillos.visible = activo
	if activo:
		arrastrando = false
	else:
		objetivo = position


func inicializar(posicion_inicial: Vector2) -> void:
	position = posicion_inicial
	objetivo = posicion_inicial
	arrastrando = false
	dir_gatillos = Vector2.ZERO
	puede_moverse = true
	_aplicar_skin_equipada()
