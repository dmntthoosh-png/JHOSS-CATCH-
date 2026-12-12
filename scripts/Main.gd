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
var modo_vertical: bool = false
var jefe_activo: bool = false
var vida_jefe_maxima: int = 100
var vida_jefe_actual: int = 100

func _ready() -> void:
	get_tree().paused = false
	panel_pausa.visible = false
	barra_jefe.visible = false
	timer_spawn.timeout.connect(_generar_objeto)
	boton_orientacion.pressed.connect(_alternar_orientacion_pantalla)
	boton_pausa.pressed.connect(_abrir_pausa)
	btn_reanudar.pressed.connect(_reanudar_partida)
	btn_reiniciar.pressed.connect(_reiniciar_partida)
	btn_menu_principal.pressed.connect(_volver_menu_principal)
	_actualizar_hud()

func _generar_objeto() -> void:
	var nuevo_objeto := ESCENA_OBJETO.instantiate()
	var ancho_pantalla: float = get_viewport_rect().size.x
	nuevo_objeto.position = Vector2(randf_range(55.0, ancho_pantalla - 55.0), -40.0)
	var velocidad_actual: float = velocidad_base_caida + (nivel - 1) * 45.0
	var es_positivo: bool = randf() <= 0.75
	var patron: int = 0
	if nivel >= 2 and randf() < 0.45:
		patron = 1
	if nivel >= 4 and randf() < 0.30:
		patron = 2
		velocidad_actual *= 1.35
	nuevo_objeto.configurar(es_positivo, velocidad_actual, patron, ancho_pantalla)
	nuevo_objeto.objeto_atrapado.connect(_al_atrapar_objeto)
	contenedor_objetos.add_child(nuevo_objeto)

func _al_atrapar_objeto(es_positivo: bool) -> void:
	if es_positivo:
		AudioManager.tocar_atrapar()
		puntos += 10
		SaveManager.agregar_monedas(5)
		SaveManager.actualizar_record(puntos)
		if jefe_activo:
			_danar_jefe(20)
		else:
			_verificar_subida_nivel()
	else:
		AudioManager.tocar_impacto_negativo()
		puntos = max(0, puntos - 15)
	_actualizar_hud()

func _verificar_subida_nivel() -> void:
	var nivel_calculado: int = 1 + int(puntos / 100)
	if nivel_calculado > nivel:
		nivel = nivel_calculado
		AudioManager.tocar_subir_nivel()
		timer_spawn.wait_time = max(0.32, 0.85 - (nivel - 1) * 0.06)
		if nivel % 3 == 0:
			_iniciar_combate_jefe()

func _iniciar_combate_jefe() -> void:
	jefe_activo = true
	vida_jefe_maxima = 100 + (nivel * 20)
	vida_jefe_actual = vida_jefe_maxima
	barra_jefe.max_value = vida_jefe_maxima
	barra_jefe.value = vida_jefe_actual
	barra_jefe.visible = true

func _danar_jefe(cantidad_dano: int) -> void:
	vida_jefe_actual = max(0, vida_jefe_actual - cantidad_dano)
	barra_jefe.value = vida_jefe_actual
	if vida_jefe_actual == 0:
		jefe_activo = false
		barra_jefe.visible = false
		AudioManager.tocar_jefe_derrotado()
		puntos += 150
		SaveManager.agregar_monedas(50)
		SaveManager.actualizar_record(puntos)

func _actualizar_hud() -> void:
	label_puntos.text = "PUNTOS: %d  |  MONEDAS: %d" % [puntos, SaveManager.monedas_totales]
	label_nivel.text = "NIVEL: %d %s" % [nivel, "(¡JEFE ACTIVO!)" if jefe_activo else ""]

func _alternar_orientacion_pantalla() -> void:
	modo_vertical = not modo_vertical
	var ventana := get_window()
	if modo_vertical:
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
		ventana.content_scale_size = Vector2i(720, 1280)
		boton_orientacion.text = "🖥️ 2 MANOS"
	else:
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
		ventana.content_scale_size = Vector2i(1280, 720)
		boton_orientacion.text = "📱 1 MANO"
	await get_tree().process_frame
	var tam_vista: Vector2 = get_viewport_rect().size
	jugador.position = Vector2(tam_vista.x * 0.5, tam_vista.y - 110.0)

func _abrir_pausa() -> void:
	panel_pausa.visible = true
	get_tree().paused = true

func _reanudar_partida() -> void:
	panel_pausa.visible = false
	get_tree().paused = false

func _reiniciar_partida() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _volver_menu_principal() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/MenuInicio.tscn")
