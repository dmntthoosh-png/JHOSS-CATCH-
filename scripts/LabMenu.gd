extends Control
## Menú principal JHOSS-CATCH LAB (Cute Sci-Fi / Laboratorio Marino).
## Raíz Control con Anchor Preset Full Rect; VBox/HBox con Size Flags Expand.
## En celular vertical las dos columnas se apilan y se adaptan sin cortes:
## se reducen mínimos/fuentes, se oculta el tanque decorativo y los paneles
## flotantes se ajustan al ancho/alto disponible. Botones táctiles >= 48 px.
## La imagen real de Jhoss se ve en fondo, escáner, avatar, tanque y paneles.

const ESCENA_JUEGO := "res://escenas/Main.tscn"
const ESCENA_RESPALDO := "res://escenas/MenuInicio.tscn"
const MEZCLA_AUDIO := 22050.0

const COLOR_TARJETA := Color(0.030, 0.20, 0.26, 0.92)
const COLOR_TARJETA_BORDE := Color(0.20, 0.95, 0.88, 0.95)
const COLOR_ROSA := Color(0.98, 0.42, 0.66, 1.0)
const COLOR_AMARILLO := Color(1.0, 0.78, 0.22, 1.0)
const COLOR_VERDE := Color(0.10, 0.78, 0.42, 1.0)
const COLOR_AZUL := Color(0.08, 0.55, 0.85, 1.0)
const COLOR_MORADO := Color(0.45, 0.32, 0.85, 1.0)

@onready var label_titulo: Label = %LabelTitulo
@onready var btn_alerta: Button = %BtnAlerta
@onready var btn_audio: Button = %BtnAudio
@onready var columnas: GridContainer = %Columnas
@onready var columna_izquierda: PanelContainer = %ColumnaIzquierda
@onready var scanner_view: Control = %ScannerView
@onready var laser_line: Line2D = %LaserLine
@onready var label_metricas: Label = %LabelMetricas
@onready var btn_escaner: Button = %BtnEscaner
@onready var barra_escaneo: ProgressBar = %BarraEscaneo
@onready var columna_derecha: PanelContainer = %ColumnaDerecha
@onready var ventana_cabina: PanelContainer = %VentanaCabina
@onready var avatar_piloto: Control = %AvatarPiloto
@onready var label_piloto: Label = %LabelPiloto
@onready var label_datos: Label = %LabelDatos
@onready var tanque_energia: TextureRect = %TanqueEnergia
@onready var vital_graph: Control = %VitalGraph
@onready var btn_vital_mas: Button = %BtnVitalMas
@onready var btn_vital_arriba: Button = %BtnVitalArriba
@onready var label_energia: Label = %LabelEnergia
@onready var barra_energia: ProgressBar = %BarraEnergia
@onready var btn_recargar: Button = %BtnRecargar
@onready var btn_jugar: Button = %BtnJugar
@onready var btn_tienda: Button = %BtnTienda
@onready var btn_ajustes: Button = %BtnAjustes
@onready var panel_tienda: Panel = %PanelTienda
@onready var panel_ajustes: Panel = %PanelAjustes
@onready var btn_ajuste_audio: Button = %BtnAjusteAudio
@onready var btn_ajuste_haptica: Button = %BtnAjusteHaptica
@onready var btn_cerrar_ajustes: Button = %BtnCerrarAjustes
@onready var panel_alerta: Panel = %PanelAlerta
@onready var label_alerta_texto: Label = %LabelAlertaTexto
@onready var btn_cerrar_alerta: Button = %BtnCerrarAlerta
@onready var audio_lab: AudioStreamPlayer = %AudioLab

var _tiempo: float = 0.0
var _escaneando: bool = false
var _progreso_escaneo: float = 0.0
var _energia: float = 72.0
var _recargando: bool = false
var _energia_mostrada: int = -1
var _playback: AudioStreamGeneratorPlayback
var _fase_audio: float = 0.0
var _frecuencia_audio: float = 880.0
var _muestras_restantes: int = 0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_preparar_audio.call_deferred()
	_aplicar_estilos()
	btn_alerta.pressed.connect(_al_pulsar_alerta)
	btn_audio.pressed.connect(_al_pulsar_audio)
	btn_escaner.pressed.connect(_al_pulsar_escaner)
	btn_vital_mas.pressed.connect(_al_pulsar_vital_mas)
	btn_vital_arriba.pressed.connect(_al_pulsar_vital_arriba)
	btn_recargar.pressed.connect(_al_pulsar_recargar)
	btn_jugar.pressed.connect(_al_pulsar_jugar)
	btn_tienda.pressed.connect(_al_pulsar_tienda)
	btn_ajustes.pressed.connect(_al_pulsar_ajustes)
	btn_ajuste_audio.pressed.connect(_al_pulsar_audio)
	btn_ajuste_haptica.pressed.connect(_al_pulsar_haptica)
	btn_cerrar_ajustes.pressed.connect(_cerrar_paneles)
	btn_cerrar_alerta.pressed.connect(_cerrar_paneles)
	if panel_tienda.has_signal("tienda_cerrada"):
		panel_tienda.connect("tienda_cerrada", _al_cerrar_tienda)
	resized.connect(_ajustar_responsive)
	_actualizar_audio()
	_actualizar_ajustes()
	_actualizar_datos()
	_actualizar_energia(true)
	_actualizar_metricas()
	_ajustar_responsive()
	btn_jugar.grab_focus()


func _process(delta: float) -> void:
	_tiempo += delta
	_llenar_audio()
	_mover_laser()
	btn_alerta.modulate.a = 0.82 + 0.18 * sin(_tiempo * 4.0)
	if _escaneando:
		_progreso_escaneo = minf(100.0, _progreso_escaneo + delta * 30.0)
		barra_escaneo.value = _progreso_escaneo
		_actualizar_metricas()
		if _progreso_escaneo >= 100.0:
			_escaneando = false
			btn_escaner.text = "🖐️ ESCÁNEO COMPLETO · TOCA PARA REPETIR"
			_beep(1318.0, 0.22)
			_vibrar(70)
	if _recargando:
		_energia = minf(100.0, _energia + delta * 24.0)
		if _energia >= 100.0:
			_recargando = false
			btn_recargar.text = "↻ RECARGAR"
			_beep(1568.0, 0.20)
			_vibrar(55)
	else:
		_energia = maxf(24.0, _energia - delta * 0.10)
	_actualizar_energia(false)


func _mover_laser() -> void:
	if scanner_view.size.y < 24.0 or scanner_view.size.x < 24.0:
		return
	var velocidad := 2.6 if _escaneando else 1.15
	var recorrido := 0.5 + 0.5 * sin(_tiempo * velocidad)
	laser_line.position = Vector2(8.0, lerpf(14.0, scanner_view.size.y - 14.0, recorrido))
	laser_line.points = PackedVector2Array([Vector2.ZERO, Vector2(maxf(scanner_view.size.x - 16.0, 10.0), 0.0)])
	laser_line.default_color = Color(1.0, 0.30, 0.55, 0.95 if _escaneando else 0.62)


func _ajustar_panel(panel: Panel, ancho_max: float, alto_max: float) -> void:
	var ancho := minf(maxf(size.x - 24.0, 280.0), ancho_max)
	var alto := minf(maxf(size.y - 32.0, 360.0), alto_max)
	panel.offset_left = -ancho * 0.5
	panel.offset_right = ancho * 0.5
	panel.offset_top = -alto * 0.5
	panel.offset_bottom = alto * 0.5


func _ajustar_responsive() -> void:
	# Requisito de Jhoss: raíz Full Rect y contenedores VBox/HBox con Expand.
	# Horizontal: dos columnas. Vertical/estrecho: una columna apilada,
	# mínimos y fuentes menores, sin scroll y sin cortes.
	var vertical := size.y > size.x
	var estrecho := size.x < 820.0 or vertical
	columnas.columns = 1 if estrecho else 2
	label_titulo.add_theme_font_size_override("font_size", 24 if estrecho else 36)
	btn_jugar.add_theme_font_size_override("font_size", 23 if estrecho else 29)
	btn_escaner.add_theme_font_size_override("font_size", 19 if estrecho else 22)
	btn_tienda.add_theme_font_size_override("font_size", 18 if estrecho else 21)
	btn_ajustes.add_theme_font_size_override("font_size", 18 if estrecho else 21)
	label_piloto.add_theme_font_size_override("font_size", 20 if estrecho else 25)
	label_datos.add_theme_font_size_override("font_size", 17 if estrecho else 20)
	label_metricas.add_theme_font_size_override("font_size", 16 if estrecho else 19)
	btn_alerta.custom_minimum_size = Vector2(118, 50) if estrecho else Vector2(150, 54)
	btn_audio.custom_minimum_size = Vector2(128, 50) if estrecho else Vector2(170, 54)
	btn_recargar.custom_minimum_size = Vector2(126, 48) if estrecho else Vector2(150, 48)
	avatar_piloto.custom_minimum_size = Vector2(112, 112) if estrecho else Vector2(168, 168)
	tanque_energia.visible = not estrecho
	ventana_cabina.custom_minimum_size.y = 124.0 if estrecho else 168.0
	vital_graph.custom_minimum_size.y = 68.0 if estrecho else 88.0
	scanner_view.custom_minimum_size.y = 176.0 if estrecho else 250.0
	if size.y < 620.0 and not vertical:
		scanner_view.custom_minimum_size.y = 190.0
	_ajustar_panel(panel_tienda, 680.0, 620.0)
	_ajustar_panel(panel_ajustes, 660.0, 560.0)
	_ajustar_panel(panel_alerta, 660.0, 560.0)


func _preparar_audio() -> void:
	var generador := AudioStreamGenerator.new()
	generador.mix_rate = MEZCLA_AUDIO
	generador.buffer_length = 0.35
	audio_lab.stream = generador
	audio_lab.volume_db = -15.0


func _beep(frecuencia: float, duracion: float) -> void:
	if SaveManager.audio_silenciado:
		return
	_frecuencia_audio = frecuencia
	_muestras_restantes = int(MEZCLA_AUDIO * duracion)
	if not audio_lab.playing:
		audio_lab.play()
	_playback = audio_lab.get_stream_playback() as AudioStreamGeneratorPlayback


func _llenar_audio() -> void:
	if _muestras_restantes <= 0 or _playback == null:
		return
	var a_enviar := mini(mini(_playback.get_frames_available(), _muestras_restantes), 2048)
	for i in range(a_enviar):
		_fase_audio = fposmod(_fase_audio + _frecuencia_audio / MEZCLA_AUDIO, 1.0)
		var muestra := sin(TAU * _fase_audio) * 0.32
		_playback.push_frame(Vector2(muestra, muestra))
		_muestras_restantes -= 1


func _vibrar(milisegundos: int) -> void:
	if SaveManager.haptica_activada and OS.get_name() == "Android":
		Input.vibrate_handheld(milisegundos)


func _nombre_skin() -> String:
	var datos: Dictionary = SaveManager.CATALOGO_SKINS.get(SaveManager.skin_equipada, {})
	return String(datos.get("nombre", SaveManager.skin_equipada.capitalize()))


func _actualizar_audio() -> void:
	btn_audio.text = "🔇 AUDIO OFF" if SaveManager.audio_silenciado else "🔊 AUDIO ON"
	_actualizar_ajustes()


func _actualizar_ajustes() -> void:
	btn_ajuste_audio.text = "🔊 AUDIO: %s · tocar para cambiar" % ("OFF" if SaveManager.audio_silenciado else "ON")
	btn_ajuste_haptica.text = "📳 HÁPTICA ANDROID: %s · tocar para cambiar" % ("ON" if SaveManager.haptica_activada else "OFF")


func _actualizar_datos() -> void:
	label_datos.text = "🏆 Récord: %d\n🪙 Monedas: %d\n🎨 Skin: %s\n🚀 Turbo nivel %d" % [SaveManager.record_maximo, SaveManager.monedas_totales, _nombre_skin(), SaveManager.nivel_turbo]


func _actualizar_metricas() -> void:
	if _escaneando:
		label_metricas.text = "X-RAY: escaneando %s… %d%% · pulso estable · burbujas OK" % [_nombre_skin(), int(_progreso_escaneo)]
	elif _progreso_escaneo >= 100.0:
		label_metricas.text = "X-RAY: ✅ Piloto listo · récord %d · monedas %d · energía %d%%" % [SaveManager.record_maximo, SaveManager.monedas_totales, int(_energia)]
	else:
		label_metricas.text = "X-RAY: sujeto Jhoss detectado · traje %s · toca INICIAR ESCÁNEO TÁCTIL" % _nombre_skin()


func _actualizar_energia(forzar: bool) -> void:
	var entero := int(round(_energia))
	if not forzar and entero == _energia_mostrada:
		return
	_energia_mostrada = entero
	barra_energia.value = _energia
	label_energia.text = "🔋 TANQUE DE ENERGÍA · %d%%" % entero


func _cerrar_paneles() -> void:
	panel_tienda.visible = false
	panel_ajustes.visible = false
	panel_alerta.visible = false


func _al_pulsar_jugar() -> void:
	_beep(1046.0, 0.16)
	_vibrar(45)
	var error := get_tree().change_scene_to_file(ESCENA_JUEGO)
	if error != OK:
		push_error("LabMenu: no se pudo abrir %s (error %d). Respaldo: %s" % [ESCENA_JUEGO, error, ESCENA_RESPALDO])


func _al_pulsar_tienda() -> void:
	_beep(880.0, 0.10)
	_vibrar(30)
	_cerrar_paneles()
	_ajustar_responsive()
	panel_tienda.visible = true
	if panel_tienda.has_method("refrescar_catalogo"):
		panel_tienda.call("refrescar_catalogo")


func _al_cerrar_tienda() -> void:
	_actualizar_datos()
	_actualizar_metricas()
	_beep(740.0, 0.09)


func _al_pulsar_ajustes() -> void:
	_beep(784.0, 0.10)
	_vibrar(30)
	_cerrar_paneles()
	_actualizar_ajustes()
	_ajustar_responsive()
	panel_ajustes.visible = true


func _al_pulsar_alerta() -> void:
	_beep(523.0, 0.18)
	_vibrar(65)
	_cerrar_paneles()
	label_alerta_texto.text = "Laboratorio marino estable.\n\n🏆 Récord guardado: %d\n🪙 Monedas guardadas: %d\n🔋 Energía del tanque: %d%%\n🔊 Audio: %s · 📳 Háptica: %s\n\nSi la energía baja, pulsa ↻ RECARGAR. DESPEGAR / JUGAR nunca se bloquea por la alerta." % [SaveManager.record_maximo, SaveManager.monedas_totales, int(_energia), "OFF" if SaveManager.audio_silenciado else "ON", "ON" if SaveManager.haptica_activada else "OFF"]
	_ajustar_responsive()
	panel_alerta.visible = true


func _al_pulsar_audio() -> void:
	AudioManager.alternar_silencio()
	_actualizar_audio()
	_vibrar(30)
	if not SaveManager.audio_silenciado:
		_beep(880.0, 0.12)


func _al_pulsar_haptica() -> void:
	SaveManager.haptica_activada = not SaveManager.haptica_activada
	SaveManager.guardar_datos()
	_actualizar_ajustes()
	_beep(698.0, 0.10)
	_vibrar(60)


func _al_pulsar_escaner() -> void:
	_progreso_escaneo = 0.0
	barra_escaneo.value = 0.0
	_escaneando = true
	btn_escaner.text = "🖐️ ESCANEANDO… MANTÉN LA CALMA, PILOTO"
	_beep(1174.0, 0.14)
	_vibrar(50)
	_actualizar_metricas()


func _al_pulsar_vital_mas() -> void:
	vital_graph.call("aumentar_amplitud")
	_beep(988.0, 0.09)
	_vibrar(25)


func _al_pulsar_vital_arriba() -> void:
	vital_graph.call("aumentar_ritmo")
	_beep(1108.0, 0.09)
	_vibrar(25)


func _al_pulsar_recargar() -> void:
	if _energia >= 100.0:
		_beep(1568.0, 0.12)
		return
	_recargando = true
	btn_recargar.text = "⚡ CARGANDO…"
	_beep(659.0, 0.12)
	_vibrar(40)


func _aplicar_estilos() -> void:
	TemaLab.aplicar_panel(columna_izquierda, TemaLab.CIAN)
	TemaLab.aplicar_panel(columna_derecha, Color(1.0, 0.62, 0.78, 0.95))
	TemaLab.aplicar_panel(ventana_cabina, TemaLab.CIAN)
	for panel in [panel_tienda, panel_ajustes, panel_alerta]:
		TemaLab.aplicar_panel(panel, TemaLab.AMARILLO)
	TemaLab.aplicar_boton(btn_alerta, Color(0.85, 0.22, 0.30), 20)
	TemaLab.aplicar_boton(btn_audio, COLOR_AZUL, 20)
	TemaLab.aplicar_boton(btn_escaner, COLOR_ROSA, 22)
	TemaLab.aplicar_boton(btn_vital_mas, Color(0.85, 0.22, 0.42), 26)
	TemaLab.aplicar_boton(btn_vital_arriba, COLOR_MORADO, 22)
	TemaLab.aplicar_boton(btn_recargar, Color(0.85, 0.55, 0.08), 19)
	TemaLab.aplicar_boton(btn_jugar, COLOR_VERDE, 29)
	TemaLab.aplicar_boton(btn_tienda, COLOR_AZUL, 21)
	TemaLab.aplicar_boton(btn_ajustes, COLOR_MORADO, 21)
	TemaLab.aplicar_boton(btn_ajuste_audio, COLOR_AZUL, 21)
	TemaLab.aplicar_boton(btn_ajuste_haptica, COLOR_MORADO, 21)
	TemaLab.aplicar_boton(btn_cerrar_ajustes, COLOR_VERDE, 22)
	TemaLab.aplicar_boton(btn_cerrar_alerta, COLOR_VERDE, 22)
	barra_escaneo.add_theme_stylebox_override("background", TemaLab.estilo(Color(0.02, 0.10, 0.14, 1.0), COLOR_TARJETA_BORDE, 12, 2))
	barra_escaneo.add_theme_stylebox_override("fill", TemaLab.estilo(COLOR_ROSA, COLOR_ROSA, 12, 0))
	barra_energia.add_theme_stylebox_override("background", TemaLab.estilo(Color(0.02, 0.10, 0.14, 1.0), COLOR_AMARILLO, 12, 2))
	barra_energia.add_theme_stylebox_override("fill", TemaLab.estilo(Color(0.35, 0.95, 0.45, 1.0), Color(0.35, 0.95, 0.45, 1.0), 12, 0))
