extends Node

# AUTOLOAD "Sonido": desde cualquier script se toca un sonido con Sonido.tocar("pared")
# los sonidos son .wav de assets/audio, generados con herramientas/generar_sonidos.py

const NOMBRES = [
	"golpe", "golpe_fuego", "pared", "saque", "dash", "siesta", "pio",
	"power_up", "falta", "punto", "victoria", "menu_mover", "menu_elegir", "pausa",
]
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
		sonidos[nombre] = load("res://assets/audio/" + nombre + ".wav")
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
	reproductor.pitch_scale = tono * randf_range(0.95, 1.05)
	reproductor.play()
	return reproductor
