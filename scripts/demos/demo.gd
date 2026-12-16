extends Node

# escena de demostracion: monta un partido de verdad con un efecto siempre activo,
# para verlo sin tener que jugar. se abre la escena en el editor y se lanza con F6
# (ejecutar escena actual). los gatos se mueven con sus teclas, pero no hay reglas ni puntos
# el efecto se elige en el inspector (export_enum = desplegable con estas opciones)

const ESCENA_MAIN = preload("res://scenes/main.tscn")
const Gato = preload("res://scripts/gato.gd")

@export_enum("saiyan", "transformacion", "distraido", "llamas", "bola_fuego", "hielo", "niebla") var efecto: String = "saiyan"

const CARTELES = {
	"saiyan": "SUPER SAIYAN",
	"transformacion": "TRANSFORMACIÓN",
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
	if efecto == "transformacion":
		# sin await: el ciclo va a su aire mientras la escena sigue funcionando
		ciclo_transformacion()

func ciclo_transformacion() -> void:
	# la esfera del dragon aparece al lado de un gato, va hacia el y lo transforma.
	# se queda un rato en super saiyan, vuelve a la normalidad y le toca al otro. sin fin
	while is_inside_tree():
		for gato in [gato1, gato2]:
			await get_tree().create_timer(1.0).timeout
			main.soltar_bola_fuego()
			var esfera: Area2D = main.bola_fuego
			# quieta: solo se mueve con el tween de abajo
			esfera.velocidad = 0.0
			esfera.aleteo = 0.0
			esfera.duracion = 100.0
			# sale por el lado de la red (el 1 juega a la izquierda, el 2 a la derecha)
			var lado: float = 1.0
			if gato == gato2:
				lado = -1.0
			esfera.position = gato.position + Vector2(140.0 * lado, -40.0)
			# un tween lleva la esfera hasta el gato; al tocarlo se transforma (lo hace main, como en el partido)
			var tween := esfera.create_tween()
			tween.tween_property(esfera, "position", gato.position, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			await get_tree().create_timer(1.3).timeout
			# por si el gato se ha apartado y no la ha cogido
			if is_instance_valid(esfera):
				esfera.queue_free()
			# un rato en super saiyan y luego se le pasa (como si gastara su ultimo golpe)
			await get_tree().create_timer(3.0).timeout
			if gato.golpes_fuego > 0:
				gato.golpes_fuego = 1
				gato.gastar_golpe_fuego()

func _process(delta: float) -> void:
	if efecto == "saiyan":
		# se transforman una vez (con su sonido) y luego se les rellenan los golpes en silencio,
		# sin dejar que lleguen a 0: si se volvieran a encender, la transformacion sonaria cada 2 golpes
		for gato in [gato1, gato2]:
			if gato.golpes_fuego == 0:
				gato.encender()
			elif gato.golpes_fuego < gato.golpes_por_fuego:
				gato.golpes_fuego = gato.golpes_por_fuego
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
