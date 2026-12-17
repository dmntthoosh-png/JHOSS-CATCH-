extends Node

const FRECUENCIA_MUESTREO: float = 44100.0

var reproductor_musica: AudioStreamPlayer
var playback_musica: AudioStreamGeneratorPlayback
var fase_musica: float = 0.0
var tiempo_nota: float = 0.0
var indice_arpegio: int = 0

const ARPEGIO_CYBERPUNK: Array[float] = [
	110.00, 130.81, 164.81, 220.00,
	87.31,  110.00, 130.81, 174.61,
	130.81, 164.81, 196.00, 261.63,
	98.00,  123.47, 146.83, 196.00
]

var sfx_activos: Array[Dictionary] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	reproductor_musica = AudioStreamPlayer.new()
	var generador := AudioStreamGenerator.new()
	generador.mix_rate = FRECUENCIA_MUESTREO
	generador.buffer_length = 0.12
	reproductor_musica.stream = generador
	reproductor_musica.volume_db = -4.0
	add_child(reproductor_musica)
	reproductor_musica.play()
	playback_musica = reproductor_musica.get_stream_playback()

func _process(delta: float) -> void:
	if SaveManager.audio_silenciado:
		if reproductor_musica.playing:
			reproductor_musica.stop()
		return
	elif not reproductor_musica.playing:
		reproductor_musica.play()
		playback_musica = reproductor_musica.get_stream_playback()
	_llenar_buffer_audio(delta)

func _llenar_buffer_audio(_delta: float) -> void:
	if playback_musica == null:
		return
	var frames_disponibles: int = mini(playback_musica.get_frames_available(), 2048)
	var paso_tiempo: float = 1.0 / FRECUENCIA_MUESTREO
	for i in range(frames_disponibles):
		tiempo_nota += paso_tiempo
		if tiempo_nota >= 0.18:
			tiempo_nota = 0.0
			indice_arpegio = (indice_arpegio + 1) % ARPEGIO_CYBERPUNK.size()
		var freq_actual: float = ARPEGIO_CYBERPUNK[indice_arpegio]
		fase_musica = fmod(fase_musica + freq_actual * paso_tiempo, 1.0)
		var onda_seno: float = sin(fase_musica * TAU)
		var onda_cuadrada: float = 1.0 if fase_musica < 0.5 else -1.0
		var envolvente_nota: float = exp(-tiempo_nota * 8.5)
		var muestra_total: float = ((onda_seno * 0.65 + onda_cuadrada * 0.35) * 0.16) * envolvente_nota
		for j in range(sfx_activos.size() - 1, -1, -1):
			var sfx: Dictionary = sfx_activos[j]
			sfx["tiempo"] += paso_tiempo
			var t: float = sfx["tiempo"]
			var duracion: float = sfx["duracion"]
			if t < 0.0:
				continue
			if t >= duracion:
				sfx_activos.remove_at(j)
				continue
			var progreso: float = t / duracion
			var freq_sfx: float = lerp(sfx["freq_inicio"], sfx["freq_fin"], progreso)
			sfx["fase"] = fmod(sfx["fase"] + freq_sfx * paso_tiempo, 1.0)
			var senal_sfx: float = randf_range(-1.0, 1.0) if sfx["tipo"] == "ruido" else sin(sfx["fase"] * TAU)
			muestra_total += senal_sfx * sfx["volumen"] * (1.0 - progreso)
		muestra_total = clampf(muestra_total, -0.95, 0.95)
		playback_musica.push_frame(Vector2(muestra_total, muestra_total))

func tocar_atrapar() -> void:
	sfx_activos.append({"tipo": "tono", "freq_inicio": 520.0, "freq_fin": 1040.0, "duracion": 0.11, "tiempo": 0.0, "fase": 0.0, "volumen": 0.32})

func tocar_subir_nivel() -> void:
	# Arpegio ascendente de 4 notas, distinto al de jefe.
	sfx_activos.append({"tipo": "tono", "freq_inicio": 523.25, "freq_fin": 523.25, "duracion": 0.16, "tiempo": 0.0, "fase": 0.0, "volumen": 0.28})
	sfx_activos.append({"tipo": "tono", "freq_inicio": 659.25, "freq_fin": 659.25, "duracion": 0.16, "tiempo": -0.12, "fase": 0.0, "volumen": 0.28})
	sfx_activos.append({"tipo": "tono", "freq_inicio": 783.99, "freq_fin": 783.99, "duracion": 0.16, "tiempo": -0.24, "fase": 0.0, "volumen": 0.30})
	sfx_activos.append({"tipo": "tono", "freq_inicio": 1046.5, "freq_fin": 1046.5, "duracion": 0.34, "tiempo": -0.36, "fase": 0.0, "volumen": 0.32})

func tocar_compra() -> void:
	sfx_activos.append({"tipo": "tono", "freq_inicio": 660.0, "freq_fin": 1320.0, "duracion": 0.22, "tiempo": 0.0, "fase": 0.0, "volumen": 0.38})

func tocar_jefe_derrotado() -> void:
	# Secuencia descendente con ruido final, distinta a subir de nivel.
	sfx_activos.append({"tipo": "tono", "freq_inicio": 392.0, "freq_fin": 392.0, "duracion": 0.18, "tiempo": 0.0, "fase": 0.0, "volumen": 0.30})
	sfx_activos.append({"tipo": "tono", "freq_inicio": 329.63, "freq_fin": 329.63, "duracion": 0.18, "tiempo": -0.16, "fase": 0.0, "volumen": 0.30})
	sfx_activos.append({"tipo": "tono", "freq_inicio": 261.63, "freq_fin": 196.0, "duracion": 0.28, "tiempo": -0.32, "fase": 0.0, "volumen": 0.32})
	sfx_activos.append({"tipo": "ruido", "freq_inicio": 180.0, "freq_fin": 40.0, "duracion": 0.55, "tiempo": -0.32, "fase": 0.0, "volumen": 0.38})

func tocar_impacto_negativo() -> void:
	sfx_activos.append({"tipo": "tono", "freq_inicio": 240.0, "freq_fin": 75.0, "duracion": 0.25, "tiempo": 0.0, "fase": 0.0, "volumen": 0.42})

func alternar_silencio() -> bool:
	SaveManager.audio_silenciado = not SaveManager.audio_silenciado
	SaveManager.guardar_datos()
	return SaveManager.audio_silenciado
