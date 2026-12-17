extends Area2D

# Movimiento libre en 4 direcciones, skin equipada con su forma y
# 4 gatillos circulares LED cian del Laboratorio Marino (< > ^ v).
# modo_mano = true: 2 MANOS con gatillos. false: 1 MANO arrastrando.
const SKINS: Dictionary = {
    "verde_neon": {"color": Color(0.15, 1.0, 0.35), "forma": "flecha"},
    "cian_caza": {"color": Color(0.1, 0.9, 1.0), "forma": "caza"},
    "dorado_solar": {"color": Color(1.0, 0.8, 0.1), "forma": "estrella"},
    "purpura_plasma": {"color": Color(0.7, 0.3, 1.0), "forma": "rombo"},
    "carmesi_titan": {"color": Color(1.0, 0.15, 0.25), "forma": "acorazado"},
    "blanco_espectro": {"color": Color(0.95, 0.97, 1.0), "forma": "corona"},
}
const EQUIVALENCIAS: Dictionary = {
    "verde": "verde_neon",
    "cian": "cian_caza",
    "carbon": "carmesi_titan",
}

@export var velocidad_suavizado: float = 20.0
@export var velocidad_gatillos: float = 520.0

var objetivo: Vector2 = Vector2.ZERO
var arrastrando: bool = false
var dir_gatillos: Vector2 = Vector2.ZERO
var puede_moverse: bool = true
var modo_mano: bool = true
var capa_gatillos: CanvasLayer
var skin_actual: String = "verde_neon"
var color_skin: Color = Color(0.15, 1.0, 0.35)
var forma_skin: String = "flecha"
var _tiempo_burbuja: float = 0.0


func _ready() -> void:
    objetivo = position
    _aplicar_skin_equipada()
    _crear_gatillos()
    queue_redraw()


func _aplicar_skin_equipada() -> void:
    var guardada: String = SaveManager.skin_equipada
    skin_actual = EQUIVALENCIAS.get(guardada, guardada)
    if not SKINS.has(skin_actual):
        skin_actual = "verde_neon"
    color_skin = SKINS[skin_actual]["color"]
    forma_skin = SKINS[skin_actual]["forma"]
    var sprite := get_node_or_null("SpriteDron") as CanvasItem
    if sprite != null:
        sprite.visible = false
    var estela := get_node_or_null("Estela") as Line2D
    if estela != null:
        estela.default_color = Color(color_skin.r, color_skin.g, color_skin.b, 0.55)
    var particulas := get_node_or_null("Particulas") as CPUParticles2D
    if particulas != null:
        particulas.color = color_skin
    queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
    if not puede_moverse or modo_mano:
        return
    if event is InputEventScreenTouch:
        if event.position.y < 90.0:
            return
        arrastrando = event.pressed
        if event.pressed:
            objetivo = get_global_mouse_position()
    elif event is InputEventScreenDrag and arrastrando:
        objetivo = get_global_mouse_position()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.position.y < 90.0:
            return
        arrastrando = event.pressed
        if event.pressed:
            objetivo = get_global_mouse_position()
    elif event is InputEventMouseMotion and arrastrando:
        objetivo = get_global_mouse_position()


func _process(delta: float) -> void:
    _tiempo_burbuja += delta
    queue_redraw()
    if not puede_moverse:
        return
    var rect := get_viewport_rect()
    var teclado := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if modo_mano:
        var direccion := Vector2(clampf(dir_gatillos.x, -1.0, 1.0), clampf(dir_gatillos.y, -1.0, 1.0)) + teclado
        if direccion != Vector2.ZERO:
            position += direccion.normalized() * velocidad_gatillos * delta
    elif teclado != Vector2.ZERO:
        objetivo += teclado * velocidad_gatillos * delta
        position = position.lerp(objetivo, clampf(velocidad_suavizado * delta, 0.0, 1.0))
    elif arrastrando:
        position = position.lerp(objetivo, clampf(velocidad_suavizado * delta, 0.0, 1.0))
    position.x = clampf(position.x, rect.position.x + 45.0, rect.position.x + rect.size.x - 45.0)
    position.y = clampf(position.y, rect.position.y + 90.0, rect.position.y + rect.size.y - 45.0)
    if not arrastrando:
        objetivo = position


func _draw() -> void:
    # Casco burbuja del laboratorio alrededor del piloto.
    var pulso := 0.5 + 0.5 * sin(_tiempo_burbuja * 3.0)
    draw_arc(Vector2.ZERO, 44.0 + pulso * 3.0, 0.0, TAU, 48, Color(0.65, 0.98, 1.0, 0.55), 3.0, true)
    draw_arc(Vector2.ZERO, 44.0 + pulso * 3.0, PI * 1.12, PI * 1.52, 16, Color(1, 1, 1, 0.85), 5.0, true)
    for i in range(5):
        var angulo := _tiempo_burbuja * 1.4 + float(i) * TAU / 5.0
        var centro_burbuja := Vector2(cos(angulo), sin(angulo)) * 52.0
        draw_arc(centro_burbuja, 4.5, 0.0, TAU, 16, Color(0.65, 0.98, 1.0, 0.75), 1.6, true)
    draw_circle(Vector2.ZERO, 34.0, color_skin.darkened(0.55))
    draw_circle(Vector2.ZERO, 29.0, color_skin)
    match forma_skin:
        "caza":
            draw_colored_polygon(PackedVector2Array([Vector2(0, -26), Vector2(20, 18), Vector2(0, 8), Vector2(-20, 18)]), Color.WHITE)
        "estrella":
            var puntos := PackedVector2Array()
            for i in range(10):
                var angulo := -PI / 2.0 + float(i) * PI / 5.0
                var radio := 26.0 if i % 2 == 0 else 12.0
                puntos.append(Vector2(cos(angulo), sin(angulo)) * radio)
            draw_colored_polygon(puntos, Color.WHITE)
        "rombo":
            draw_colored_polygon(PackedVector2Array([Vector2(0, -27), Vector2(20, 0), Vector2(0, 27), Vector2(-20, 0)]), Color.WHITE)
        "acorazado":
            draw_rect(Rect2(-22, -18, 44, 36), Color.WHITE)
            draw_rect(Rect2(-14, -26, 28, 12), Color.WHITE)
        "corona":
            draw_colored_polygon(PackedVector2Array([Vector2(-24, 18), Vector2(-24, -12), Vector2(-10, 4), Vector2(0, -24), Vector2(10, 4), Vector2(24, -12), Vector2(24, 18)]), Color.WHITE)
        _:
            draw_colored_polygon(PackedVector2Array([Vector2(0, -28), Vector2(18, 16), Vector2(0, 6), Vector2(-18, 16)]), Color.WHITE)
    draw_circle(Vector2.ZERO, 11.0, Color.WHITE)
    draw_circle(Vector2.ZERO, 6.0, Color(0.05, 0.45, 0.55))


func establecer_modo_mano(activo: bool) -> void:
    # activo = 2 MANOS con gatillos; inactivo = 1 MANO arrastrando.
    modo_mano = activo
    dir_gatillos = Vector2.ZERO
    arrastrando = false
    objetivo = position
    if capa_gatillos != null:
        capa_gatillos.visible = activo


func alternar_modo_mano() -> bool:
    establecer_modo_mano(not modo_mano)
    return modo_mano


func inicializar(posicion_inicial: Vector2) -> void:
    position = posicion_inicial
    objetivo = posicion_inicial
    arrastrando = false
    dir_gatillos = Vector2.ZERO
    puede_moverse = true
    _aplicar_skin_equipada()


func _crear_gatillos() -> void:
    capa_gatillos = CanvasLayer.new()
    capa_gatillos.name = "CapaGatillos"
    capa_gatillos.layer = 20
    capa_gatillos.visible = modo_mano
    add_child(capa_gatillos)
    var datos := [
        ["<", Vector2(18, 470), Vector2.LEFT],
        [">", Vector2(148, 470), Vector2.RIGHT],
        ["^", Vector2(1090, 410), Vector2.UP],
        ["v", Vector2(1090, 540), Vector2.DOWN],
    ]
    for dato in datos:
        var boton := Button.new()
        boton.text = dato[0]
        boton.position = dato[1]
        boton.size = Vector2(120, 120)
        boton.custom_minimum_size = Vector2(120, 120)
        boton.focus_mode = Control.FOCUS_NONE
        boton.add_theme_font_size_override("font_size", 44)
        EstiloLED.aplicar_estilo_circular(boton, EstiloLED.COLOR_CIAN)
        var direccion: Vector2 = dato[2]
        boton.button_down.connect(func() -> void: dir_gatillos += direccion)
        boton.button_up.connect(func() -> void: dir_gatillos -= direccion)
        capa_gatillos.add_child(boton)
    _reposicionar_gatillos()


func _enter_tree() -> void:
    call_deferred("_conectar_reposicion_gatillos")


func _conectar_reposicion_gatillos() -> void:
    if not get_viewport().size_changed.is_connected(_reposicionar_gatillos):
        get_viewport().size_changed.connect(_reposicionar_gatillos)
    _reposicionar_gatillos()


func _reposicionar_gatillos() -> void:
    # Gatillos alcanzables en horizontal y en celular vertical.
    if capa_gatillos == null:
        return
    var vista := get_viewport_rect().size
    var posiciones := [
        Vector2(18, vista.y - 250),
        Vector2(148, vista.y - 250),
        Vector2(vista.x - 190, vista.y - 380),
        Vector2(vista.x - 190, vista.y - 250),
    ]
    var indice := 0
    for hijo in capa_gatillos.get_children():
        if hijo is Button and indice < posiciones.size():
            (hijo as Button).position = posiciones[indice]
            indice += 1
