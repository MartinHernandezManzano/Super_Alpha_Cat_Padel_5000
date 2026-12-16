extends Node

# AUTOLOAD "Sonido": desde cualquier script se toca un sonido con Sonido.tocar("pared")
# los sonidos son .wav de assets/audio, generados con herramientas/generar_sonidos.py
# si en assets/audio/dragon_ball hay uno con el mismo nombre (.wav o .mp3), manda ese: son los clips
# de dragon ball (transformacion y aura), recortados con herramientas/recortar_dragon_ball.gd.
# si se borra esa carpeta, vuelven solos los sintetizados

const NOMBRES = [
	"golpe", "golpe_fuego", "pared", "saque", "dash", "siesta", "pio",
	"transformacion", "aura", "falta", "punto", "victoria", "menu_mover", "menu_elegir", "pausa",
]
# los que se repiten sin parar hasta que alguien los apague (el aura del super saiyan)
const EN_BUCLE = ["aura"]
# varios reproductores para que los sonidos se puedan pisar (un golpe y una pared a la vez)
const REPRODUCTORES: int = 8

var sonidos: Dictionary = {}    # nombre -> el sonido cargado
var reproductores: Array[AudioStreamPlayer] = []
var siguiente: int = 0          # el reproductor que toca usar ahora (van por turnos)

func _ready() -> void:
	# que suene tambien con el juego en pausa (para el sonido del menu de pausa)
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nombre in NOMBRES:
		# load y no preload: asi no falla al compilar si un sonido aun no esta importado
		var ruta: String = "res://assets/audio/" + nombre + ".wav"
		for clip in ["res://assets/audio/dragon_ball/" + nombre + ".wav", "res://assets/audio/dragon_ball/" + nombre + ".mp3"]:
			if ResourceLoader.exists(clip):
				ruta = clip
		sonidos[nombre] = load(ruta)
	for nombre in EN_BUCLE:
		# que al llegar al final vuelva al principio (wav y mp3 lo dicen distinto)
		if sonidos[nombre] is AudioStreamMP3:
			var mp3: AudioStreamMP3 = sonidos[nombre]
			mp3.loop = true
		elif sonidos[nombre] is AudioStreamWAV:
			var wav: AudioStreamWAV = sonidos[nombre]
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			# loop_end va en muestras, no en segundos
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
	for i in REPRODUCTORES:
		var reproductor := AudioStreamPlayer.new()
		add_child(reproductor)
		reproductores.append(reproductor)

func tocar(nombre: String, tono: float = 1.0) -> AudioStreamPlayer:
	# toca el sonido con un tono un pelin distinto cada vez, para que no canse
	# tono = 1 normal, mas alto = mas agudo
	if not sonidos.has(nombre) or sonidos[nombre] == null:
		print("no existe el sonido ", nombre)
		return null
	var reproductor: AudioStreamPlayer = reproductores[siguiente]
	siguiente = (siguiente + 1) % REPRODUCTORES
	reproductor.stream = sonidos[nombre]
	if sonidos[nombre].resource_path.begins_with("res://assets/audio/dragon_ball/"):
		# los clips de dragon ball llevan voces: con otro tono sonarian a ardilla
		reproductor.pitch_scale = tono
	else:
		reproductor.pitch_scale = tono * randf_range(0.95, 1.05)
	reproductor.play()
	return reproductor
