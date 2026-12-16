extends Control

# eleccion del clima, igual que la de la pelota
# el fondo muestra el clima en vivo: tinte, escarcha o nubes pasando

const Escarcha = preload("res://scripts/escarcha.gd")
const Nube = preload("res://scripts/nube.gd")

var cambiando: bool = false  # para no cargar el partido dos veces
var efectos: Node2D          # aqui van la escarcha o las nubes del fondo
var tiempo_nube: float = 0.0

func _ready() -> void:
	# los efectos van dentro del fondo: encima de la foto y debajo del velo oscuro
	efectos = Node2D.new()
	$Fondo.add_child(efectos)
	actualizar()

func _process(delta: float) -> void:
	# con la niebla elegida van pasando nubes por el fondo
	if Global.CLIMAS[Global.clima]["id"] != "niebla":
		return
	tiempo_nube -= delta
	if tiempo_nube <= 0:
		poner_nube(false)
		tiempo_nube = randf_range(1.5, 3.0)

func _unhandled_input(event: InputEvent) -> void:
	if cambiando:
		return
	# cualquiera de los dos jugadores puede cambiar el clima
	if event.is_action_pressed("p1_izquierda") or event.is_action_pressed("p2_izquierda"):
		cambiar(-1)
	elif event.is_action_pressed("p1_derecha") or event.is_action_pressed("p2_derecha"):
		cambiar(1)
	# y cualquiera de los dos lo confirma
	elif event.is_action_pressed("p1_saque") or event.is_action_pressed("p2_saque"):
		empezar_partido()

func cambiar(paso: int) -> void:
	Sonido.tocar("menu_mover")
	# avanza por la lista dando la vuelta, igual que con las pelotas
	var total: int = Global.CLIMAS.size()
	Global.clima = (Global.clima + paso + total) % total
	actualizar()

func actualizar() -> void:
	var datos: Dictionary = Global.CLIMAS[Global.clima]
	$Centro/Foto.modulate = datos["color"]
	$Fondo.modulate = datos["color"]
	$Centro/Nombre.text = "< " + datos["nombre"].to_upper() + " >"
	$Centro/Texto.text = datos["texto"]
	# quita los efectos del clima anterior y pone los del nuevo
	for hijo in efectos.get_children():
		hijo.queue_free()
	if datos["id"] == "hielo":
		efectos.add_child(Escarcha.new())
	elif datos["id"] == "niebla":
		for i in 4:
			poner_nube(true)
		tiempo_nube = 1.5

func poner_nube(repartida: bool) -> void:
	var nube: Node2D = Nube.new()
	# en el menu va al nivel del fondo, no por encima de los textos
	nube.z_index = 0
	if repartida:
		nube.position.x = randf_range(-100.0, 860.0)
	efectos.add_child(nube)

func empezar_partido() -> void:
	cambiando = true
	Sonido.tocar("menu_elegir")
	$Centro/Nombre.text = Global.CLIMAS[Global.clima]["nombre"].to_upper() + " !"
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://scenes/main.tscn")
