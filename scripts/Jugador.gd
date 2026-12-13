extends Area2D

@export var velocidad_suavizado: float = 20.0
@export var velocidad_gatillos: float = 520.0

var objetivo: Vector2 = Vector2.ZERO
var arrastrando: bool = false
var dir_gatillos: Vector2 = Vector2.ZERO

func _ready() -> void:
	objetivo = position
	_crear_gatillos_tactiles()

func _input(event: InputEvent) -> void:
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
	if pos.y > pantalla.y - 190.0 and (pos.x < 230.0 or pos.x > pantalla.x - 230.0):
		return true
	return false

func _process(delta: float) -> void:
	var pantalla := get_viewport_rect().size
	var input_teclado := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var movimiento_botones := (dir_gatillos + input_teclado).normalized()
	if movimiento_botones != Vector2.ZERO:
		arrastrando = false
		objetivo += movimiento_botones * velocidad_gatillos * delta
	objetivo.x = clamp(objetivo.x, 45.0, pantalla.x - 45.0)
	objetivo.y = clamp(objetivo.y, 100.0, pantalla.y - 50.0)
	position = position.lerp(objetivo, clamp(velocidad_suavizado * delta, 0.0, 1.0))

func _crear_gatillos_tactiles() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 10
	add_child(capa)
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(raiz)
	_agregar_boton(raiz, "◄", Vector2(24, -95), Vector2(84, 74), Vector2(-1, 0), true)
	_agregar_boton(raiz, "►", Vector2(120, -95), Vector2(84, 74), Vector2(1, 0), true)
	_agregar_boton(raiz, "▲", Vector2(-108, -180), Vector2(84, 74), Vector2(0, -1), false)
	_agregar_boton(raiz, "▼", Vector2(-108, -95), Vector2(84, 74), Vector2(0, 1), false)

func _agregar_boton(padre: Control, texto: String, offset: Vector2, tamano: Vector2, direccion: Vector2, izquierda: bool) -> void:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = tamano
	btn.size = tamano
	btn.focus_mode = Control.FOCUS_NONE
	if izquierda:
		btn.anchor_left = 0.0
		btn.anchor_right = 0.0
	else:
		btn.anchor_left = 1.0
		btn.anchor_right = 1.0
	btn.anchor_top = 1.0
	btn.anchor_bottom = 1.0
	btn.offset_left = offset.x
	btn.offset_top = offset.y
	btn.offset_right = offset.x + tamano.x
	btn.offset_bottom = offset.y + tamano.y
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.0, 0.45, 0.85, 0.88)
	estilo.border_color = Color(0.75, 0.82, 0.9, 1.0)
	estilo.set_border_width_all(4)
	estilo.set_corner_radius_all(22)
	estilo.shadow_color = Color(0.0, 0.75, 1.0, 0.55)
	estilo.shadow_size = 8
	estilo.shadow_offset = Vector2(0, 2)
	var estilo_presionado := estilo.duplicate() as StyleBoxFlat
	estilo_presionado.bg_color = Color(0.1, 0.75, 1.0, 0.95)
	estilo_presionado.border_color = Color(0.95, 0.98, 1.0, 1.0)
	btn.add_theme_stylebox_override("normal", estilo)
	btn.add_theme_stylebox_override("hover", estilo)
	btn.add_theme_stylebox_override("pressed", estilo_presionado)
	btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_font_size_override("font_size", 30)
	btn.button_down.connect(func(): dir_gatillos += direccion)
	btn.button_up.connect(func(): dir_gatillos -= direccion)
	padre.add_child(btn)
