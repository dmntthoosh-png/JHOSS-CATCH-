extends Control

## Menú de inicio con la portada animada de Jhoss y los botones LED
## encima de la imagen: JUGAR, TIENDA, REANUDAR JUEGO y ¡JUEGA YA!

const PORTADA_TEX: Texture2D = preload("res://assets/portada_inicio.png") # dependencia real: entra en APK/Web; si faltara, la compilación fallaría

@onready var label_record: Label = $ContenedorCentral/LabelRecord
@onready var btn_jugar: Button = $ContenedorCentral/BtnJugar
@onready var btn_tienda: Button = $ContenedorCentral/BtnTienda
@onready var btn_silenciar: Button = $ContenedorCentral/BtnSilenciar
@onready var panel_tienda: Panel = $PanelTienda

var btn_reanudar: Button
var btn_juega_ya: Button
var portada: TextureRect


func _ready() -> void:
	get_tree().paused = false
	_crear_portada_animada()
	_configurar_botones_sobre_portada()
	_actualizar_hud_menu()
	_actualizar_texto_audio()
	# Conexiones reales existentes, sin duplicarlas.
	if not btn_jugar.pressed.is_connected(_al_presionar_jugar):
		btn_jugar.pressed.connect(_al_presionar_jugar)
	if not btn_tienda.pressed.is_connected(_al_presionar_tienda):
		btn_tienda.pressed.connect(_al_presionar_tienda)
	if not btn_silenciar.pressed.is_connected(_al_presionar_silenciar):
		btn_silenciar.pressed.connect(_al_presionar_silenciar)
	# REANUDAR JUEGO y ¡JUEGA YA! inician la partida igual que JUGAR.
	if not btn_reanudar.pressed.is_connected(_al_presionar_jugar):
		btn_reanudar.pressed.connect(_al_presionar_jugar)
	if not btn_juega_ya.pressed.is_connected(_al_presionar_jugar):
		btn_juega_ya.pressed.connect(_al_presionar_jugar)
	if panel_tienda.has_signal("tienda_cerrada"):
		if not panel_tienda.tienda_cerrada.is_connected(_actualizar_hud_menu):
			panel_tienda.tienda_cerrada.connect(_actualizar_hud_menu)
	# Estilo LED de los botones del menú, como antes: JUGAR verde,
	# TIENDA azul y el resto amarillo. Los de la tienda se conservan.
	for nodo in find_children("*", "Button", true, false):
		var boton := nodo as Button
		var ancestro: Node = boton.get_parent()
		var en_tienda := false
		while ancestro != null:
			if ancestro.name == "PanelTienda":
				en_tienda = true
				break
			ancestro = ancestro.get_parent()
		if en_tienda:
			continue
		var texto := boton.text.to_upper()
		var color := EstiloLED.COLOR_AMARILLO
		if "JUGAR" in texto:
			color = EstiloLED.COLOR_VERDE
		elif "TIENDA" in texto:
			color = EstiloLED.COLOR_AZUL
		EstiloLED.aplicar_estilo_rectangular(boton, color)
		EstiloLED.conectar_animacion_toque(boton)
	# ¡JUEGA YA! queda azul en reposo y verde al pasar o presionar.
	EstiloLED.aplicar_estilo_rectangular(btn_juega_ya, EstiloLED.COLOR_AZUL)
	_aplicar_hover_verde(btn_juega_ya)
	EstiloLED.conectar_animacion_toque(btn_juega_ya)
	_animar_entrada_botones()


## Pone la portada a pantalla completa, encima del fondo opaco de la
## escena y detrás de los botones, con un acercamiento lento y un velo suave.
func _crear_portada_animada() -> void:
	var textura: Texture2D = PORTADA_TEX
	if textura == null:
		return
	portada = TextureRect.new()
	portada.name = "PortadaInicio"; portada.visible = true; portada.modulate = Color.WHITE # visible y opaca desde el primer frame, sin depender de ningún tween
	portada.texture = textura
	portada.set_anchors_preset(Control.PRESET_FULL_RECT); portada.offset_left = 0.0; portada.offset_top = 0.0; portada.offset_right = 0.0; portada.offset_bottom = 0.0 # pantalla completa exacta
	portada.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portada.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portada)
	move_child(portada, (get_node_or_null("FondoRejilla").get_index() + 1) if get_node_or_null("FondoRejilla") != null else 0) # ENCIMA del fondo opaco: en el índice 0 quedaba detrás de FondoRejilla y no se veía
	portada.pivot_offset = portada.size * 0.5
	portada.resized.connect(func() -> void:
		if is_instance_valid(portada):
			portada.pivot_offset = portada.size * 0.5
	)
	var velo := ColorRect.new()
	velo.name = "VeloPortada"
	velo.color = Color(0.0, 0.0, 0.0, 0.12)
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(velo)
	move_child(velo, portada.get_index() + 1) # velo encima de la portada y debajo de los botones
	var acercamiento := create_tween().set_loops()
	acercamiento.tween_property(portada, "scale", Vector2(1.05, 1.05), 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	acercamiento.tween_property(portada, "scale", Vector2.ONE, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var respiro := create_tween().set_loops()
	respiro.tween_property(velo, "color:a", 0.07, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	respiro.tween_property(velo, "color:a", 0.16, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Saca los botones existentes del contenedor central y los ubica
## sobre la portada, junto con REANUDAR JUEGO y ¡JUEGA YA!
func _configurar_botones_sobre_portada() -> void:
	var contenedor := $ContenedorCentral as Control
	for boton in [btn_jugar, btn_tienda, btn_silenciar]:
		if boton.get_parent() != self:
			boton.reparent(self)
	if label_record.get_parent() != self:
		label_record.reparent(self)
	# El icono y el título del contenedor quedan ocultos: la portada
	# ya trae el arte del juego.
	contenedor.visible = false
	btn_reanudar = Button.new()
	btn_reanudar.name = "BtnReanudarJuego"
	add_child(btn_reanudar)
	btn_juega_ya = Button.new()
	btn_juega_ya.name = "BtnJuegaYa"
	add_child(btn_juega_ya)
	_preparar_boton(btn_jugar, "JUGAR", 26, Vector2(36, 36), Vector2(230, 66), Vector2(0.0, 0.0))
	_preparar_boton(btn_tienda, "TIENDA", 26, Vector2(-266, 36), Vector2(230, 66), Vector2(1.0, 0.0))
	_preparar_boton(btn_reanudar, "REANUDAR\nJUEGO", 22, Vector2(36, -42), Vector2(240, 84), Vector2(0.0, 0.5))
	_preparar_boton(btn_juega_ya, "¡JUEGA YA!", 32, Vector2(-170, -112), Vector2(340, 76), Vector2(0.5, 1.0))
	_preparar_boton(btn_silenciar, btn_silenciar.text, 18, Vector2(-286, -92), Vector2(250, 56), Vector2(1.0, 1.0))
	# Récord y monedas abajo a la izquierda, legibles sobre la portada.
	label_record.anchor_left = 0.0
	label_record.anchor_top = 1.0
	label_record.anchor_right = 0.0
	label_record.anchor_bottom = 1.0
	label_record.offset_left = 28.0
	label_record.offset_top = -58.0
	label_record.offset_right = 460.0
	label_record.offset_bottom = -22.0
	label_record.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label_record.add_theme_font_size_override("font_size", 20)
	label_record.add_theme_color_override("font_color", Color.WHITE)
	label_record.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	label_record.add_theme_constant_override("outline_size", 6)
	# La tienda siempre queda encima de los botones del menú.
	move_child(panel_tienda, -1)


func _preparar_boton(boton: Button, texto: String, fuente: int, posicion: Vector2, tamano: Vector2, ancla: Vector2) -> void:
	boton.text = texto
	boton.anchor_left = ancla.x
	boton.anchor_top = ancla.y
	boton.anchor_right = ancla.x
	boton.anchor_bottom = ancla.y
	boton.offset_left = posicion.x
	boton.offset_top = posicion.y
	boton.offset_right = posicion.x + tamano.x
	boton.offset_bottom = posicion.y + tamano.y
	boton.custom_minimum_size = tamano
	boton.focus_mode = Control.FOCUS_NONE
	boton.add_theme_font_size_override("font_size", fuente)


## Borde verde al pasar el dedo o presionar ¡JUEGA YA!
func _aplicar_hover_verde(boton: Button) -> void:
	var estilo_verde := StyleBoxTexture.new()
	estilo_verde.texture = EstiloLED.crear_textura_rectangular(360, 110, EstiloLED.COLOR_VERDE)
	estilo_verde.texture_margin_left = 28.0
	estilo_verde.texture_margin_right = 28.0
	estilo_verde.texture_margin_top = 20.0
	estilo_verde.texture_margin_bottom = 20.0
	estilo_verde.modulate_color = Color(1.12, 1.12, 1.12, 1.0)
	boton.add_theme_stylebox_override("hover", estilo_verde)
	boton.add_theme_stylebox_override("pressed", estilo_verde)
	boton.add_theme_stylebox_override("focus", estilo_verde)


## Entrada elástica escalonada y pulso suave de brillo en cada botón.
## El pulso usa self_modulate para no pelear con el destello al tocar.
func _animar_entrada_botones() -> void:
	var botones: Array[Button] = [btn_jugar, btn_tienda, btn_reanudar, btn_juega_ya, btn_silenciar]
	for i in botones.size():
		var boton := botones[i]
		boton.pivot_offset = boton.size * 0.5
		boton.scale = Vector2(0.55, 0.55)
		boton.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var entrada := create_tween().set_parallel(true)
		entrada.tween_property(boton, "scale", Vector2.ONE, 0.65).set_delay(0.12 * i).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		entrada.tween_property(boton, "modulate", Color.WHITE, 0.35).set_delay(0.12 * i)
		var pulso := create_tween().set_loops()
		pulso.tween_interval(0.9 + 0.15 * i)
		pulso.tween_property(boton, "self_modulate", Color(1.18, 1.18, 1.18, 1.0), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		pulso.tween_property(boton, "self_modulate", Color.WHITE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# ¡JUEGA YA! además se balancea un poco para llamar la atención.
	btn_juega_ya.rotation = deg_to_rad(-1.5)
	var balanceo := create_tween().set_loops()
	balanceo.tween_property(btn_juega_ya, "rotation", deg_to_rad(1.5), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	balanceo.tween_property(btn_juega_ya, "rotation", deg_to_rad(-1.5), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _actualizar_hud_menu() -> void:
	label_record.text = "RÉCORD: %d  |  MONEDAS: %d" % [SaveManager.record_maximo, SaveManager.monedas_totales]


func _actualizar_texto_audio() -> void:
	btn_silenciar.text = "🔇 AUDIO: SILENCIADO" if SaveManager.audio_silenciado else "🔊 AUDIO: ACTIVADO"


func _al_presionar_jugar() -> void:
	AudioManager.tocar_atrapar()
	get_tree().change_scene_to_file("res://escenas/Main.tscn")


func _al_presionar_tienda() -> void:
	AudioManager.tocar_atrapar()
	panel_tienda.visible = true
	if panel_tienda.has_method("refrescar_catalogo"):
		panel_tienda.refrescar_catalogo()


func _al_presionar_silenciar() -> void:
	AudioManager.alternar_silencio()
	_actualizar_texto_audio()

func _enter_tree() -> void:
	call_deferred("_aplicar_tema_lab")


func _aplicar_tema_lab() -> void:
	# Respaldo también con tema Laboratorio Marino e imagen real de Jhoss.
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if get_node_or_null("ImagenFondoLab") == null:
		var imagen := TextureRect.new()
		imagen.name = "ImagenFondoLab"
		imagen.texture = TemaLab.imagen()
		imagen.modulate = Color(1, 1, 1, 0.28)
		imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		imagen.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(imagen)
		move_child(imagen, 0)
	var contenedor := get_node_or_null("ContenedorCentral") as Control
	if contenedor != null:
		contenedor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		contenedor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for nodo in find_children("*", "Button", true, false):
		var boton := nodo as Button
		boton.custom_minimum_size.y = maxf(boton.custom_minimum_size.y, 52.0)
		boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for nodo in find_children("*", "Label", true, false):
		(nodo as Label).add_theme_color_override("font_color", TemaLab.CIAN_SUAVE)
		(nodo as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if label_record != null:
		TemaLab.aplicar_etiqueta_hud(label_record, TemaLab.AMARILLO)
