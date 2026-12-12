extends Area2D

signal objeto_atrapado(es_positivo: bool)

@onready var visual_orbe: Polygon2D = $VisualOrbe
@onready var halo_exterior: Polygon2D = $HaloExterior

var es_positivo: bool = true
var velocidad_caida: float = 340.0
var patron_movimiento: int = 0
var ancho_limite: float = 1280.0
var tiempo_vida: float = 0.0
var x_inicial: float = 0.0

func _ready() -> void:
	area_entered.connect(_al_colisionar_con_jugador)

func configurar(positivo: bool, velocidad: float, patron: int, ancho_pantalla: float) -> void:
	es_positivo = positivo
	velocidad_caida = velocidad
	patron_movimiento = patron
	ancho_limite = ancho_pantalla
	x_inicial = position.x
	if es_positivo:
		visual_orbe.color = Color(0.10, 1.0, 0.45, 1.0)
		halo_exterior.color = Color(0.10, 1.0, 0.45, 0.25)
	else:
		visual_orbe.color = Color(1.0, 0.15, 0.25, 1.0)
		halo_exterior.color = Color(1.0, 0.15, 0.25, 0.28)

func _process(delta: float) -> void:
	tiempo_vida += delta
	position.y += velocidad_caida * delta
	if patron_movimiento == 1:
		position.x = clampf(x_inicial + sin(tiempo_vida * 5.2) * 110.0, 45.0, ancho_limite - 45.0)
	rotation += delta * (3.5 if patron_movimiento == 2 else 1.8)
	if position.y > get_viewport_rect().size.y + 80.0:
		queue_free()

func _al_colisionar_con_jugador(area: Area2D) -> void:
	if area.name == "Jugador":
		objeto_atrapado.emit(es_positivo)
		queue_free()
