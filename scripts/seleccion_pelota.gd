extends Control

var cambiando: bool = false  # para no cargar el partido dos veces

func _ready() -> void:
	actualizar()

func _unhandled_input(event: InputEvent) -> void:
	if cambiando:
		return
	# cualquiera de los dos jugadores puede cambiar la pelota
	if event.is_action_pressed("p1_izquierda") or event.is_action_pressed("p2_izquierda"):
		cambiar(-1)
	elif event.is_action_pressed("p1_derecha") or event.is_action_pressed("p2_derecha"):
		cambiar(1)
	# y cualquiera de los dos la confirma
	elif event.is_action_pressed("p1_saque") or event.is_action_pressed("p2_saque"):
		empezar_partido()

func cambiar(paso: int) -> void:
	Sonido.tocar("menu_mover")
	# avanza por la lista dando la vuelta, igual que con los gatos
	var total: int = Global.PELOTAS.size()
	Global.pelota = (Global.pelota + paso + total) % total
	actualizar()

func actualizar() -> void:
	# dibujo, nombre y una frase: lo justo para elegir
	var datos: Dictionary = Global.PELOTAS[Global.pelota]
	$Centro/Foto.texture = datos["textura"]
	$Centro/Nombre.text = "< " + datos["nombre"].to_upper() + " >"
	$Centro/Texto.text = datos["texto"]

func empezar_partido() -> void:
	cambiando = true
	Sonido.tocar("menu_elegir")
	$Centro/Nombre.text = Global.PELOTAS[Global.pelota]["nombre"].to_upper() + " !"
	await get_tree().create_timer(0.5).timeout
	# despues de la pelota toca elegir el clima
	get_tree().change_scene_to_file("res://scenes/ui/seleccion_clima.tscn")
