extends Panel

signal tienda_cerrada

# Tienda de 6 skins. SaveManager no tiene datos/guardar en este repo:
# se usan sus nombres reales monedas_totales, skins_desbloqueadas,
# skin_equipada y guardar_datos().
const SKINS: Array[Dictionary] = [
	{"id": "verde_neon", "nombre": "VERDE NEÓN · FLECHA", "precio": 0, "color": Color(0.15, 1.0, 0.35)},
	{"id": "cian_caza", "nombre": "CIAN CAZA · CAZA", "precio": 50, "color": Color(0.1, 0.9, 1.0)},
	{"id": "dorado_solar", "nombre": "DORADO SOLAR · ESTRELLA", "precio": 100, "color": Color(1.0, 0.8, 0.1)},
	{"id": "purpura_plasma", "nombre": "PÚRPURA PLASMA · ROMBO", "precio": 200, "color": Color(0.7, 0.3, 1.0)},
	{"id": "carmesi_titan", "nombre": "CARMESÍ TITÁN · ACORAZADO", "precio": 350, "color": Color(1.0, 0.15, 0.25)},
	{"id": "blanco_espectro", "nombre": "BLANCO ESPECTRO · CORONA", "precio": 500, "color": Color(0.95, 0.97, 1.0)},
]
const EQUIVALENCIAS: Dictionary = {
	"verde": "verde_neon",
	"cian": "cian_caza",
	"carbon": "carmesi_titan",
}

var etiqueta_saldo: Label
var botones_skin: Dictionary = {}


func _ready() -> void:
	_construir_interfaz()
	refrescar_catalogo()


func _construir_interfaz() -> void:
	var vbox := get_node_or_null("VBoxTienda") as VBoxContainer
	if vbox == null:
		vbox = VBoxContainer.new()
		vbox.name = "VBoxTienda"
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.offset_left = 24.0
		vbox.offset_top = 24.0
		vbox.offset_right = -24.0
		vbox.offset_bottom = -24.0
		add_child(vbox)
	for hijo in vbox.get_children():
		vbox.remove_child(hijo)
		hijo.queue_free()
	vbox.add_theme_constant_override("separation", 12)
	var titulo := Label.new()
	titulo.text = "TIENDA DE SKINS"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	vbox.add_child(titulo)
	etiqueta_saldo = Label.new()
	etiqueta_saldo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_saldo.add_theme_font_size_override("font_size", 28)
	vbox.add_child(etiqueta_saldo)
	for skin in SKINS:
		var boton := Button.new()
		boton.custom_minimum_size = Vector2(0.0, 64.0)
		boton.focus_mode = Control.FOCUS_NONE
		boton.add_theme_font_size_override("font_size", 24)
		boton.pressed.connect(_al_pulsar_skin.bind(String(skin["id"])))
		EstiloLED.aplicar_estilo_rectangular(boton, Color(skin["color"]))
		vbox.add_child(boton)
		botones_skin[String(skin["id"])] = boton
	var boton_volver := Button.new()
	boton_volver.name = "BtnVolver"
	boton_volver.text = "VOLVER"
	boton_volver.custom_minimum_size = Vector2(0.0, 72.0)
	boton_volver.focus_mode = Control.FOCUS_NONE
	boton_volver.add_theme_font_size_override("font_size", 30)
	boton_volver.pressed.connect(_al_volver)
	EstiloLED.aplicar_estilo_rectangular(boton_volver, EstiloLED.COLOR_MORADO)
	vbox.add_child(boton_volver)


func refrescar_catalogo() -> void:
	_normalizar_skins()
	if etiqueta_saldo != null:
		etiqueta_saldo.text = "MONEDAS: %d" % SaveManager.monedas_totales
	for skin in SKINS:
		var id_skin := String(skin["id"])
		var boton := botones_skin.get(id_skin) as Button
		if boton == null:
			continue
		var precio := int(skin["precio"])
		if SaveManager.skin_equipada == id_skin:
			boton.text = "%s · EQUIPADA" % String(skin["nombre"])
			boton.disabled = true
		elif id_skin in SaveManager.skins_desbloqueadas:
			boton.text = "%s · EQUIPAR" % String(skin["nombre"])
			boton.disabled = false
		else:
			boton.text = "%s · %d MONEDAS" % [String(skin["nombre"]), precio]
			boton.disabled = SaveManager.monedas_totales < precio


func _normalizar_skins() -> void:
	for id_anterior in EQUIVALENCIAS.keys():
		var id_nuevo := String(EQUIVALENCIAS[id_anterior])
		if String(id_anterior) in SaveManager.skins_desbloqueadas and not (id_nuevo in SaveManager.skins_desbloqueadas):
			SaveManager.skins_desbloqueadas.append(id_nuevo)
		if SaveManager.skin_equipada == String(id_anterior):
			SaveManager.skin_equipada = id_nuevo
	if not ("verde_neon" in SaveManager.skins_desbloqueadas):
		SaveManager.skins_desbloqueadas.append("verde_neon")
	var equipada_valida := false
	for skin in SKINS:
		if SaveManager.skin_equipada == String(skin["id"]):
			equipada_valida = true
	if not equipada_valida:
		SaveManager.skin_equipada = "verde_neon"


func _al_pulsar_skin(id_skin: String) -> void:
	_normalizar_skins()
	for skin in SKINS:
		if String(skin["id"]) != id_skin:
			continue
		var precio := int(skin["precio"])
		if not (id_skin in SaveManager.skins_desbloqueadas):
			if SaveManager.monedas_totales < precio:
				return
			SaveManager.monedas_totales -= precio
			SaveManager.skins_desbloqueadas.append(id_skin)
		SaveManager.skin_equipada = id_skin
		SaveManager.guardar_datos()
		refrescar_catalogo()
		return


func _al_volver() -> void:
	hide()
	tienda_cerrada.emit()

func _enter_tree() -> void:
	call_deferred("_aplicar_tema_lab")


func _aplicar_tema_lab() -> void:
	# Tienda del Laboratorio Marino con recorte de controles de la imagen.
	TemaLab.aplicar_panel(self, TemaLab.AMARILLO)
	var vbox := get_node_or_null("VBoxTienda") as VBoxContainer
	if vbox != null:
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if vbox.get_node_or_null("ImagenTiendaLab") == null:
			var imagen := TemaLab.textura_recorte(TemaLab.REGION_CONTROLES, 92.0)
			imagen.name = "ImagenTiendaLab"
			vbox.add_child(imagen)
			vbox.move_child(imagen, 0)
		for hijo in vbox.get_children():
			if hijo is Label:
				(hijo as Label).add_theme_color_override("font_color", TemaLab.CIAN_SUAVE)
				(hijo as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if hijo is Button:
				(hijo as Button).custom_minimum_size.y = maxf((hijo as Button).custom_minimum_size.y, 52.0)
				(hijo as Button).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if etiqueta_saldo != null:
		TemaLab.aplicar_etiqueta_hud(etiqueta_saldo, TemaLab.AMARILLO)
	for nodo in find_children("*", "VBoxContainer", true, false):
		if (nodo as VBoxContainer).get_child_count() > 2:
			vbox = nodo as VBoxContainer
			break

	if vbox != null and vbox.get_node_or_null("ImagenTiendaLab") == null:
		var vbox_vacio := get_node_or_null("VBoxTienda") as VBoxContainer
		var imagen_lab := vbox_vacio.get_node_or_null("ImagenTiendaLab") as TextureRect if vbox_vacio != null else null
		if imagen_lab != null:
			imagen_lab.reparent(vbox)
			vbox.move_child(imagen_lab, 0)
		for hijo in vbox.get_children():
			if hijo is Label:
				(hijo as Label).add_theme_color_override("font_color", TemaLab.CIAN_SUAVE)
				(hijo as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if hijo is Button:
				(hijo as Button).custom_minimum_size.y = maxf((hijo as Button).custom_minimum_size.y, 52.0)
				(hijo as Button).size_flags_horizontal = Control.SIZE_EXPAND_FILL
