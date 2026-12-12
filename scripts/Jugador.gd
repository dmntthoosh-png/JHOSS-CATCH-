extends Area2D

const LONGITUD_ESTELA: int = 18

@onready var estela: Line2D = $EstelaLine2D
@onready var particulas: CPUParticles2D = $ParticulasMotor
@onready var sprite_dron: Sprite2D = $SpriteDron

var objetivo_x: float = 640.0
var arrastrando: bool = false

func _ready() -> void:
	objetivo_x = position.x
	estela.top_level = true
	estela.clear_points()
	aplicar_apariencia_skin()

func aplicar_apariencia_skin() -> void:
	var color_activo: Color = SaveManager.obtener_color_skin_activa()
	sprite_dron.modulate = color_activo
	estela.default_color = color_activo
	particulas.color = color_activo

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		arrastrando = event.pressed
		if event.pressed:
			objetivo_x = event.position.x
	elif event is InputEventScreenDrag:
		objetivo_x = event.position.x
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		arrastrando = event.pressed
		if event.pressed:
			objetivo_x = event.position.x
	elif event is InputEventMouseMotion and arrastrando:
		objetivo_x = event.position.x

func _process(delta: float) -> void:
	var ancho_pantalla: float = get_viewport_rect().size.x
	objetivo_x = clampf(objetivo_x, 45.0, ancho_pantalla - 45.0)
	var factor_respuesta: float = 20.0 * SaveManager.obtener_multiplicador_velocidad()
	position.x = lerpf(position.x, objetivo_x, clampf(factor_respuesta * delta, 0.0, 1.0))
	rotation = clampf((objetivo_x - position.x) * 0.0022, -0.35, 0.35)
	estela.add_point(global_position)
	if estela.get_point_count() > LONGITUD_ESTELA:
		estela.remove_point(0)
