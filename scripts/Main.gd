extends Node2D

const ESCENA_OBJETO: PackedScene = preload("res://escenas/Objeto.tscn")

@onready var jugador: Area2D = $Jugador
@onready var contenedor_objetos: Node2D = $ContenedorObjetos
@onready var timer_spawn: Timer = $TimerSpawn
@onready var label_puntos: Label = $HUD/LabelPuntos
@onready var label_nivel: Label = $HUD/LabelNivel
@onready var barra_jefe: ProgressBar = $HUD/BarraJefe
@onready var boton_orientacion: Button = $HUD/BotonOrientacion
@onready var boton_pausa: Button = $HUD/BotonPausa
@onready var panel_pausa: Panel = $HUD/PanelPausa
@onready var btn_reanudar: Button = $HUD/PanelPausa/VBoxPausa/BtnReanudar
@onready var btn_reiniciar: Button = $HUD/PanelPausa/VBoxPausa/BtnReiniciar
@onready var btn_menu_principal: Button = $HUD/PanelPausa/VBoxPausa/BtnMenuPrincipal

var puntos: int = 0
var nivel: int = 1
var velocidad_base_caida: float = 340.0
var dos_manos: bool = true
var jefe_activo: bool = false
var vida_jefe_maxima: int = 100
var vida_jefe_actual: int = 100

func _ready() -> void:
	get_tree().paused = false
	panel_pausa.visible = false
	barra_jefe.visible = false
	timer_spawn.timeout.connect(_generar_objeto)
	boton_orientacion.pressed.connect(_alternar_modo_manos)
	boton_pausa.pressed.connect(_abrir_pausa)
	btn_reanudar.pressed.connect(_reanudar_partida)
	btn_reiniciar.pressed.connect(_reiniciar_partida)
	btn_menu_principal.pressed.connect(_volver_menu_principal)
	_aplicar_modo_manos()
	_actualizar_pantalla_por_orientacion()
	_actualizar_hud()
	for nodo in find_children("*", "Button", true, false):
		var boton := nodo as Button
		if boton.name.begins_with("Gatillo"):
			continue
		var texto := boton.text.to_upper()
		var color := EstiloLED.COLOR_VERDE
		var tamano := Vector2(220, 60)
		if "PAUSA" in texto:
			color = EstiloLED.COLOR_ROJO
			tamano = Vector2(145, 52)
		elif "REANUDAR" in texto:
			color = EstiloLED.COLOR_AMARILLO
			tamano = Vector2(210, 66)
			boton.add_theme_font_size_override("font_size", 17)
			boton.text = "REANUDAR\nJUEGO"
		elif "MANO" in texto or "MODO" in texto:
			color = EstiloLED.COLOR_AMARILLO
			tamano = Vector2(155, 52)
		EstiloLED.aplicar_estilo_rectangular(boton, color)
		EstiloLED.conectar_animacion_toque(boton)
		boton.custom_minimum_size = tamano
		boton.size = tamano
		boton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func _generar_objeto() -> void:
	var objeto: Area2D = ESCENA_OBJETO.instantiate()
	var pantalla := get_viewport_rect().size
	objeto.position = Vector2(randf_range(50.0, pantalla.x - 50.0), -60.0)
	objeto.velocidad_caida = velocidad_base_caida + float(nivel - 1) * 45.0
	if objeto.has_signal("atrapado"):
		objeto.atrapado.connect(_al_atrapar_objeto)
	if objeto.has_signal("perdido"):
		objeto.perdido.connect(_al_perder_objeto)
	contenedor_objetos.add_child(objeto)

func _al_atrapar_objeto(es_danino: bool) -> void:
	if es_danino:
		AudioManager.tocar_dano()
		puntos = maxi(puntos - 15, 0)
		SaveManager.registrar_record(puntos)
		_actualizar_hud()
		return
	AudioManager.tocar_atrapar()
	puntos += 10
	SaveManager.agregar_monedas(25)
	_actualizar_hud()
	if jefe_activo:
		vida_jefe_actual = maxi(vida_jefe_actual - 10, 0)
		barra_jefe.value = vida_jefe_actual
		if vida_jefe_actual <= 0:
			_derrotar_jefe()
	else:
		var nuevo_nivel := int(puntos / 100) + 1
		if nuevo_nivel > nivel:
			nivel = nuevo_nivel
			AudioManager.tocar_subir_nivel()
			timer_spawn.wait_time = maxf(0.45, 1.15 - float(nivel) * 0.08)
			if nivel % 5 == 0:
				_activar_jefe()
	SaveManager.registrar_record(puntos)
	_actualizar_hud()

func _al_perder_objeto(es_danino: bool) -> void:
	if es_danino:
		return
	AudioManager.tocar_dano()
	puntos = maxi(puntos - 5, 0)
	_actualizar_hud()

func _activar_jefe() -> void:
	jefe_activo = true
	vida_jefe_maxima = 100 + nivel * 20
	vida_jefe_actual = vida_jefe_maxima
	barra_jefe.max_value = vida_jefe_maxima
	barra_jefe.value = vida_jefe_actual
	barra_jefe.visible = true
	label_nivel.text = "¡JEFE NIVEL %d!  |  MONEDAS: %d" % [nivel, SaveManager.monedas_totales]

func _derrotar_jefe() -> void:
	jefe_activo = false
	barra_jefe.visible = false
	puntos += 100
	SaveManager.agregar_monedas(50)
	AudioManager.tocar_jefe_derrotado()
	_actualizar_hud()

func _actualizar_hud() -> void:
	label_puntos.text = "PUNTOS: %d" % puntos
	if jefe_activo:
		label_nivel.text = "¡JEFE NIVEL %d!  |  MONEDAS: %d" % [nivel, SaveManager.monedas_totales]
	else:
		label_nivel.text = "NIVEL: %d  |  MONEDAS: %d" % [nivel, SaveManager.monedas_totales]

func _alternar_modo_manos() -> void:
	AudioManager.tocar_atrapar()
	dos_manos = not dos_manos
	_aplicar_modo_manos()


func _aplicar_modo_manos() -> void:
	# 2 MANOS: gatillos visibles. 1 MANO: gatillos ocultos y arrastre directo.
	if jugador.has_method("establecer_modo_mano"):
		jugador.establecer_modo_mano(dos_manos)
	boton_orientacion.text = "✋ 2 MANOS" if dos_manos else "📱 1 MANO"

func _actualizar_pantalla_por_orientacion() -> void:
	var pantalla := get_viewport_rect().size
	if pantalla.y > pantalla.x:
		jugador.position.x = clampf(jugador.position.x, 60.0, pantalla.x - 60.0)
	else:
		jugador.position.y = clampf(jugador.position.y, 110.0, pantalla.y - 80.0)

func _abrir_pausa() -> void:
	AudioManager.tocar_atrapar()
	get_tree().paused = true
	panel_pausa.visible = true

func _reanudar_partida() -> void:
	AudioManager.tocar_atrapar()
	panel_pausa.visible = false
	get_tree().paused = false

func _reiniciar_partida() -> void:
	AudioManager.tocar_atrapar()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _volver_menu_principal() -> void:
	AudioManager.tocar_atrapar()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/LabMenu.tscn")

func _enter_tree() -> void:
	call_deferred("_aplicar_tema_lab")


func _aplicar_tema_lab() -> void:
	# Fondo: shader cuadrícula/burbujas + imagen real de Jhoss tenue.
	var fondo := get_node_or_null("Fondo") as ColorRect
	if fondo != null:
		var material := ShaderMaterial.new()
		material.shader = load("res://shaders/bg_grid_bubbles.gdshader") as Shader
		fondo.material = material
		fondo.color = Color(0.012, 0.13, 0.18, 1.0)
	if get_node_or_null("ImagenFondoLab") == null:
		var imagen := TextureRect.new()
		imagen.name = "ImagenFondoLab"
		imagen.texture = TemaLab.imagen()
		imagen.modulate = Color(1, 1, 1, 0.16)
		imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		imagen.set_anchors_preset(Control.PRESET_FULL_RECT)
		imagen.offset_left = -1280.0
		imagen.offset_top = -720.0
		imagen.offset_right = 1280.0
		imagen.offset_bottom = 720.0
		add_child(imagen)
		move_child(imagen, 1)
	# HUD del laboratorio: paneles redondeados cian/azul marino.
	TemaLab.aplicar_etiqueta_hud(label_puntos, TemaLab.CIAN_SUAVE)
	TemaLab.aplicar_etiqueta_hud(label_nivel, TemaLab.AMARILLO)
	barra_jefe.add_theme_stylebox_override("background", TemaLab.estilo(Color(0.02, 0.10, 0.14, 0.9), TemaLab.ROSA, 12, 2))
	barra_jefe.add_theme_stylebox_override("fill", TemaLab.estilo(TemaLab.ROSA, TemaLab.ROSA, 12, 0))
	boton_pausa.text = "⏸️"
	boton_pausa.custom_minimum_size = Vector2(64, 56)
	boton_orientacion.custom_minimum_size.y = maxf(boton_orientacion.custom_minimum_size.y, 52.0)
	# Pausa / fin de partida: panel marino con recorte del avatar de la imagen.
	panel_pausa.add_theme_stylebox_override("panel", TemaLab.estilo(Color(0.012, 0.10, 0.18, 0.90), TemaLab.AMARILLO, 24, 3))
	var vbox := get_node_or_null("HUD/PanelPausa/VBoxPausa") as VBoxContainer
	if vbox != null:
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if vbox.get_node_or_null("ImagenPausaLab") == null:
			var imagen_pausa := TemaLab.textura_recorte(TemaLab.REGION_AVATAR, 120.0)
			imagen_pausa.name = "ImagenPausaLab"
			vbox.add_child(imagen_pausa)
			vbox.move_child(imagen_pausa, 0)
		for hijo in vbox.get_children():
			if hijo is Label:
				(hijo as Label).text = "⏸️ PAUSA DEL LABORATORIO"
				(hijo as Label).add_theme_color_override("font_color", TemaLab.CIAN_SUAVE)
			if hijo is Button:
				(hijo as Button).custom_minimum_size.y = maxf((hijo as Button).custom_minimum_size.y, 54.0)
				(hijo as Button).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_reanudar.text = "▶️ REANUDAR MISIÓN"
	btn_reiniciar.text = "↻ REINICIAR MISIÓN"
	btn_menu_principal.text = "🧪 VOLVER AL LAB"
