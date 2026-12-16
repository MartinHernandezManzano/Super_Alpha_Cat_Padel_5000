extends Node

# escena de demostracion: monta un partido de verdad con un efecto siempre activo,
# para verlo sin tener que jugar. se abre la escena en el editor y se lanza con F6
# (ejecutar escena actual). los gatos se mueven con sus teclas, pero no hay reglas ni puntos
# el efecto se elige en el inspector (export_enum = desplegable con estas opciones)

const ESCENA_MAIN = preload("res://scenes/main.tscn")
const Gato = preload("res://scripts/gato.gd")

@export_enum("saiyan", "distraido", "llamas", "bola_fuego", "hielo", "niebla") var efecto: String = "saiyan"

const CARTELES = {
	"saiyan": "SUPER SAIYAN",
	"distraido": "GATOS DISTRAIDOS",
	"llamas": "PELOTA EN LLAMAS",
	"bola_fuego": "BOLA DE FUEGO",
	"hielo": "CLIMA: HIELO",
	"niebla": "CLIMA: NIEBLA",
}

var main: Node
var gato1: Gato
var gato2: Gato
var tiempo_pajaro: float = 0.0

func _ready() -> void:
	# el clima hay que dejarlo elegido antes de montar el partido
	Global.clima = 0
	for i in Global.CLIMAS.size():
		if Global.CLIMAS[i]["id"] == efecto:
			Global.clima = i
	main = ESCENA_MAIN.instantiate()
	add_child(main)
	gato1 = main.get_node("Player1")
	gato2 = main.get_node("Player2")
	# sin reglas: nadie espera el saque y los gatos se mueven desde el principio
	main.esperando_saque = false
	gato1.set_physics_process(true)
	gato2.set_physics_process(true)
	# en las de fuego, la pelota rebotando por ahi para ver los golpes y la estela
	if efecto == "saiyan" or efecto == "llamas" or efecto == "bola_fuego":
		main.get_node("Ovillo").sacar(Vector2(1, 0.6).normalized(), gato1)
	poner_cartel()

func _process(delta: float) -> void:
	if efecto == "saiyan":
		# siempre con golpes de fuego: en cuanto gasta los 2, se vuelve a encender
		if gato1.golpes_fuego == 0:
			gato1.encender()
		if gato2.golpes_fuego == 0:
			gato2.encender()
	elif efecto == "distraido":
		# un pajaro cada 2 s para que se vea, y los gatos distraidos todo el rato
		tiempo_pajaro -= delta
		if tiempo_pajaro <= 0:
			main.soltar_pajaro()
			tiempo_pajaro = 2.0
		if not gato1.distraido:
			gato1.distraer(true)
		if not gato2.distraido:
			gato2.distraer(true)
	elif efecto == "llamas":
		var ovillo = main.get_node("Ovillo")
		if not ovillo.en_llamas:
			ovillo.poner_llamas(true)
	elif efecto == "bola_fuego":
		# siempre hay una volando: si la coge un gato o se va, sale otra
		if not is_instance_valid(main.bola_fuego):
			main.soltar_bola_fuego()

func poner_cartel() -> void:
	# cartel abajo para saber que demo es (CanvasLayer = siempre encima, como el HUD)
	var capa := CanvasLayer.new()
	add_child(capa)
	var cartel := Label.new()
	cartel.text = "DEMO: " + CARTELES[efecto] + "   (WASD / FLECHAS PARA MOVER)"
	cartel.add_theme_font_size_override("font_size", 8)
	cartel.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	cartel.add_theme_constant_override("outline_size", 4)
	cartel.position = Vector2(12, 462)
	capa.add_child(cartel)
