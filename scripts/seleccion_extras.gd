extends Control

# eleccion de los extras (que sorpresas salen en el partido), igual que la de la pelota
# el dibujo: el gato del jugador 1 tal cual, el gorrion, o el gato del jugador 1 en super saiyan
# (dorado, con el pelo, los ojos y el aura de verdad, los mismos nodos que lleva el gato en el partido)

const Saiyan = preload("res://scripts/saiyan.gd")
const AuraKi = preload("res://scripts/aura_ki.gd")
# la foto mide 144 px y el gato 64: lo que hay que ampliar el pelo y el aura para que encajen
const ESCALA: float = 144.0 / 64.0

var cambiando: bool = false  # para no cargar la siguiente pantalla dos veces
var fotos: Array[Texture2D] = []  # un dibujo por opcion, en el mismo orden que Global.EXTRAS
var saiyan: Node2D   # pelo y ojos, encima de la foto
var aura: Node2D     # aura de ki, detras de la foto

func _ready() -> void:
	var gato: Texture2D = Global.TEXTURAS[Global.gato1]
	# del gorrion solo el primer fotograma (la hoja tiene 2, uno al lado del otro)
	var hoja: Texture2D = load("res://assets/sprites/pajaro.png")
	var pajaro := AtlasTexture.new()
	pajaro.atlas = hoja
	pajaro.region = Rect2(0, 0, hoja.get_width() / 2.0, hoja.get_height())
	for datos in Global.EXTRAS:
		if datos["fuego"]:
			fotos.append(Saiyan.dorar(gato))
		elif datos["pajaro"]:
			fotos.append(pajaro)
		else:
			fotos.append(gato)
	saiyan = Saiyan.new()
	saiyan.poner_silueta(gato)
	aura = AuraKi.new()
	# show_behind_parent: se pinta antes que la foto, asi queda por detras del gato
	aura.show_behind_parent = true
	for nodo in [aura, saiyan]:
		nodo.scale = Vector2(ESCALA, ESCALA)
		$Centro/Foto.add_child(nodo)
	# la foto aun no tiene su tamaño hasta que el contenedor la coloca: se centran cuando cambia
	$Centro/Foto.resized.connect(centrar)
	centrar()
	actualizar()

func centrar() -> void:
	# el gato del partido esta centrado en su nodo: aqui, en el centro de la foto
	saiyan.position = $Centro/Foto.size / 2.0
	aura.position = $Centro/Foto.size / 2.0

func _unhandled_input(event: InputEvent) -> void:
	if cambiando:
		return
	# cualquiera de los dos jugadores puede cambiar
	if event.is_action_pressed("p1_izquierda") or event.is_action_pressed("p2_izquierda"):
		cambiar(-1)
	elif event.is_action_pressed("p1_derecha") or event.is_action_pressed("p2_derecha"):
		cambiar(1)
	# y cualquiera de los dos lo confirma
	elif event.is_action_pressed("p1_saque") or event.is_action_pressed("p2_saque"):
		elegir()

func cambiar(paso: int) -> void:
	Sonido.tocar("menu_mover")
	# avanza por la lista dando la vuelta
	var total: int = Global.EXTRAS.size()
	Global.extras = (Global.extras + paso + total) % total
	actualizar()

func actualizar() -> void:
	var datos: Dictionary = Global.EXTRAS[Global.extras]
	$Centro/Foto.texture = fotos[Global.extras]
	saiyan.visible = datos["fuego"]
	aura.visible = datos["fuego"]
	$Centro/Nombre.text = "< " + datos["nombre"].to_upper() + " >"
	$Centro/Texto.text = datos["texto"]

func elegir() -> void:
	cambiando = true
	Sonido.tocar("menu_elegir")
	$Centro/Nombre.text = Global.EXTRAS[Global.extras]["nombre"].to_upper() + " !"
	await get_tree().create_timer(0.5).timeout
	# despues de los extras toca elegir el clima
	get_tree().change_scene_to_file("res://scenes/ui/seleccion_clima.tscn")
