extends Control

@onready var label_record: Label = $ContenedorCentral/LabelRecord
@onready var btn_jugar: Button = $ContenedorCentral/BtnJugar
@onready var btn_tienda: Button = $ContenedorCentral/BtnTienda
@onready var btn_silenciar: Button = $ContenedorCentral/BtnSilenciar
@onready var panel_tienda: Panel = $PanelTienda

func _ready() -> void:
	get_tree().paused = false
	_actualizar_hud_menu()
	_actualizar_texto_audio()
	btn_jugar.pressed.connect(_al_presionar_jugar)
	btn_tienda.pressed.connect(_al_presionar_tienda)
	btn_silenciar.pressed.connect(_al_presionar_silenciar)
	if panel_tienda.has_signal("tienda_cerrada"):
		panel_tienda.tienda_cerrada.connect(_actualizar_hud_menu)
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
