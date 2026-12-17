extends Control
## Signos vitales ECG en tiempo real para LabMenu.
## Los botones + y ▲ de LabMenu llaman a aumentar_amplitud() y aumentar_ritmo().

var amplitud: float = 1.0
var ritmo: float = 1.0
var _tiempo: float = 0.0

const COLOR_FONDO := Color(0.012, 0.10, 0.13, 0.92)
const COLOR_REJILLA := Color(0.15, 0.95, 0.85, 0.16)
const COLOR_LINEA := Color(0.35, 1.0, 0.72, 1.0)
const COLOR_BRILLO := Color(0.35, 1.0, 0.72, 0.28)
const COLOR_CORAZON := Color(1.0, 0.42, 0.66, 1.0)


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	_tiempo += delta * ritmo
	# La amplitud extra decae sola hasta el pulso normal.
	amplitud = move_toward(amplitud, 1.0, delta * 0.22)
	queue_redraw()


func aumentar_amplitud() -> void:
	amplitud = clampf(amplitud + 0.45, 0.45, 2.2)
	queue_redraw()


func aumentar_ritmo() -> void:
	ritmo = clampf(ritmo + 0.35, 0.6, 2.4)
	queue_redraw()


func _onda_ecg(fase: float) -> float:
	# Un latido por ciclo: meseta, pico R, caída S y onda T suave.
	var f := fposmod(fase, 1.0)
	if f < 0.12:
		return sin(f / 0.12 * PI) * 0.10
	if f < 0.20:
		return lerpf(0.0, -0.14, (f - 0.12) / 0.08)
	if f < 0.27:
		return lerpf(-0.14, 1.0, (f - 0.20) / 0.07)
	if f < 0.34:
		return lerpf(1.0, -0.30, (f - 0.27) / 0.07)
	if f < 0.44:
		return lerpf(-0.30, 0.0, (f - 0.34) / 0.10)
	if f < 0.68:
		return sin((f - 0.44) / 0.24 * PI) * 0.22
	return 0.0


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, COLOR_FONDO)
	# Rejilla de monitor.
	var paso := 22.0
	var x := paso
	while x < size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), COLOR_REJILLA, 1.0)
		x += paso
	var y := paso
	while y < size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), COLOR_REJILLA, 1.0)
		y += paso
	if size.x < 8.0 or size.y < 8.0:
		return
	var centro_y := size.y * 0.56
	var escala_y := size.y * 0.36 * amplitud
	var puntos := PackedVector2Array()
	var muestras := maxi(24, int(size.x / 4.0))
	for i in range(muestras + 1):
		var px := size.x * float(i) / float(muestras)
		var fase := px / maxf(size.x, 1.0) * 2.4 - _tiempo * 0.85
		var py := centro_y - _onda_ecg(fase) * escala_y
		puntos.append(Vector2(px, clampf(py, 3.0, size.y - 3.0)))
	draw_polyline(puntos, COLOR_BRILLO, 7.0, true)
	draw_polyline(puntos, COLOR_LINEA, 3.0, true)
	# Punto luminoso al final del trazo, como monitor real.
	var ultimo := puntos[puntos.size() - 1]
	draw_circle(ultimo, 7.0, Color(COLOR_CORAZON, 0.35))
	draw_circle(ultimo, 4.0, COLOR_CORAZON)
