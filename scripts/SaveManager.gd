extends Node

const RUTA_GUARDADO: String = "user://jhoss_save.cfg"

var monedas_totales: int = 0
var record_maximo: int = 0
var skin_equipada: String = "verde"
var skins_desbloqueadas: Array[String] = ["verde"]
var nivel_turbo: int = 1
var audio_silenciado: bool = false
var haptica_activada: bool = true

# IDs de skin sin cambios para no romper partidas; nombres del Laboratorio Marino.
const CATALOGO_SKINS: Dictionary = {
	"verde": {"nombre": "Traje Verde Laboratorio", "precio": 0, "color": Color(0.15, 1.0, 0.45, 1.0)},
	"cian": {"nombre": "Traje Cian Marino", "precio": 150, "color": Color(0.0, 0.90, 1.0, 1.0)},
	"carbon": {"nombre": "Traje Carbón Violeta", "precio": 350, "color": Color(0.78, 0.30, 1.0, 1.0)}
}

func _ready() -> void:
	cargar_datos()

func guardar_datos() -> void:
	var config := ConfigFile.new()
	config.set_value("progreso", "monedas_totales", monedas_totales)
	config.set_value("progreso", "record_maximo", record_maximo)
	config.set_value("personalizacion", "skin_equipada", skin_equipada)
	config.set_value("personalizacion", "skins_desbloqueadas", skins_desbloqueadas)
	config.set_value("mejoras", "nivel_turbo", nivel_turbo)
	config.set_value("ajustes", "audio_silenciado", audio_silenciado)
	config.set_value("ajustes", "haptica_activada", haptica_activada)
	config.save(RUTA_GUARDADO)

func cargar_datos() -> void:
	var config := ConfigFile.new()
	if config.load(RUTA_GUARDADO) != OK:
		guardar_datos()
		return
	monedas_totales = config.get_value("progreso", "monedas_totales", 0)
	record_maximo = config.get_value("progreso", "record_maximo", 0)
	skin_equipada = config.get_value("personalizacion", "skin_equipada", "verde")
	var guardadas = config.get_value("personalizacion", "skins_desbloqueadas", ["verde"])
	skins_desbloqueadas.clear()
	for s in guardadas:
		skins_desbloqueadas.append(str(s))
	nivel_turbo = clampi(config.get_value("mejoras", "nivel_turbo", 1), 1, 5)
	audio_silenciado = config.get_value("ajustes", "audio_silenciado", false)
	# Guardados anteriores no traen esta clave: háptica activada por defecto.
	haptica_activada = config.get_value("ajustes", "haptica_activada", true)

func agregar_monedas(cantidad: int) -> void:
	monedas_totales += maxi(0, cantidad)
	guardar_datos()

func registrar_record(puntaje: int) -> void:
	if puntaje > record_maximo:
		record_maximo = puntaje
		guardar_datos()

func actualizar_record(puntaje: int) -> void:
	registrar_record(puntaje)

func obtener_color_skin_activa() -> Color:
	if CATALOGO_SKINS.has(skin_equipada):
		return CATALOGO_SKINS[skin_equipada]["color"]
	return CATALOGO_SKINS["verde"]["color"]

func obtener_multiplicador_velocidad() -> float:
	return 1.0 + float(nivel_turbo - 1) * 0.12
