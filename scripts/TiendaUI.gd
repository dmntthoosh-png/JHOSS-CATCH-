extends Panel

signal tienda_cerrada

@onready var label_saldo: Label = $VBoxTienda/LabelSaldo
@onready var btn_skin_verde: Button = $VBoxTienda/BtnSkinVerde
@onready var btn_skin_cian: Button = $VBoxTienda/BtnSkinCian
@onready var btn_skin_carbon: Button = $VBoxTienda/BtnSkinCarbon
@onready var btn_mejora_turbo: Button = $VBoxTienda/BtnMejoraTurbo
@onready var btn_cerrar: Button = $VBoxTienda/BtnCerrarTienda

func _ready() -> void:
	btn_skin_verde.pressed.connect(func(): _gestionar_skin("verde"))
	btn_skin_cian.pressed.connect(func(): _gestionar_skin("cian"))
	btn_skin_carbon.pressed.connect(func(): _gestionar_skin("carbon"))
	btn_mejora_turbo.pressed.connect(_comprar_mejora_turbo)
	btn_cerrar.pressed.connect(_cerrar_tienda)
	refrescar_catalogo()

func refrescar_catalogo() -> void:
	label_saldo.text = "MONEDAS DISPONIBLES: %d" % SaveManager.monedas_totales
	_actualizar_boton_skin(btn_skin_verde, "verde")
	_actualizar_boton_skin(btn_skin_cian, "cian")
	_actualizar_boton_skin(btn_skin_carbon, "carbon")
	if SaveManager.nivel_turbo >= 5:
		btn_mejora_turbo.text = "TURBO TÁCTIL: NIVEL MÁXIMO (5/5)"
		btn_mejora_turbo.disabled = true
	else:
		var costo_turbo: int = SaveManager.nivel_turbo * 100
		btn_mejora_turbo.text = "MEJORAR TURBO TÁCTIL (NV. %d/5) - %d MONEDAS" % [SaveManager.nivel_turbo, costo_turbo]
		btn_mejora_turbo.disabled = SaveManager.monedas_totales < costo_turbo

func _actualizar_boton_skin(boton: Button, id_skin: String) -> void:
	var datos: Dictionary = SaveManager.CATALOGO_SKINS[id_skin]
	if SaveManager.skin_equipada == id_skin:
		boton.text = "%s  [✔ EQUIPADO]" % datos["nombre"]
	elif id_skin in SaveManager.skins_desbloqueadas:
		boton.text = "%s  [EQUIPAR]" % datos["nombre"]
	else:
		boton.text = "%s  —  %d MONEDAS" % [datos["nombre"], datos["precio"]]

func _gestionar_skin(id_skin: String) -> void:
	if id_skin in SaveManager.skins_desbloqueadas:
		SaveManager.skin_equipada = id_skin
		SaveManager.guardar_datos()
		AudioManager.tocar_atrapar()
	else:
		var precio: int = SaveManager.CATALOGO_SKINS[id_skin]["precio"]
		if SaveManager.monedas_totales >= precio:
			SaveManager.monedas_totales -= precio
			SaveManager.skins_desbloqueadas.append(id_skin)
			SaveManager.skin_equipada = id_skin
			SaveManager.guardar_datos()
			AudioManager.tocar_compra()
		else:
			AudioManager.tocar_impacto_negativo()
	refrescar_catalogo()

func _comprar_mejora_turbo() -> void:
	if SaveManager.nivel_turbo >= 5:
		return
	var costo: int = SaveManager.nivel_turbo * 100
	if SaveManager.monedas_totales >= costo:
		SaveManager.monedas_totales -= costo
		SaveManager.nivel_turbo += 1
		SaveManager.guardar_datos()
		AudioManager.tocar_compra()
		refrescar_catalogo()

func _cerrar_tienda() -> void:
	AudioManager.tocar_atrapar()
	visible = false
	tienda_cerrada.emit()
