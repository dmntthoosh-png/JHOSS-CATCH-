extends Area2D

@export var velocidad_suavizado: float = 22.0
var objetivo_x: float = 0.0
var presionando: bool = false

func _ready() -> void:
	objetivo_x = position.x

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		presionando = event.pressed
		if presionando:
			objetivo_x = event.position.x
	elif event is InputEventScreenDrag:
		objetivo_x = event.position.x
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			presionando = event.pressed
			if presionando:
				objetivo_x = event.position.x
	elif event is InputEventMouseMotion and presionando:
		objetivo_x = event.position.x

func _process(delta: float) -> void:
	var ancho_pantalla := get_viewport_rect().size.x
	objetivo_x = clamp(objetivo_x, 48.0, ancho_pantalla - 48.0)
	position.x = lerp(position.x, objetivo_x, clamp(velocidad_suavizado * delta, 0.0, 1.0))
