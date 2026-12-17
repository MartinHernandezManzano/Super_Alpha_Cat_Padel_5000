extends Node2D

# altura de las esquinas de saque
const Y_ARRIBA: float = 120.0
const Y_ABAJO: float = 360.0
# x donde se colocan los gatos y el ovillo en el saque
const X_GATO1: float = 150.0
const X_GATO2: float = 810.0
const X_OVILLO1: float = 205.0
const X_OVILLO2: float = 755.0
# x de la red, a la izquierda es el campo del 1 y a la derecha el del 2
const X_RED: float = 480.0

# puntos para ganar, se puede bajar desde el inspector para probar rapido
@export var puntos_victoria: int = 10
# paredes que puede tocar el ovillo en un campo, la siguiente es falta
@export var max_paredes: int = 2
var partido_terminado: bool = false

# los scripts como tipos, para poder escribir var gato: Gato
const Gato = preload("res://scripts/gato.gd")

# gorrion: sale por primera vez en el toque 8 del partido y luego cada X toques al azar
# mientras cruza (1.5 s) los dos gatos van con los controles al reves
const Pajaro = preload("res://scripts/pajaro.gd")
@export var toques_primer_pajaro: int = 8
@export var toques_entre_pajaros_min: int = 4
@export var toques_entre_pajaros_max: int = 16
var toques_partido: int = 0      # toques de gato en todo el partido, el saque cuenta
var proximo_pajaro: int = 8      # en que toque sale el siguiente pajaro
var pajaros_en_pista: int = 0    # casi siempre 0 o 1, pero por si coinciden dos
var hay_pajaros: bool = true     # segun los extras elegidos (Global.EXTRAS)

# bola de fuego: igual que el pajaro, sale segun los toques del partido
# el gato que la coge tiene sus 2 golpes siguientes al doble de velocidad
const BolaFuego = preload("res://scripts/bola_fuego.gd")
const Destello = preload("res://scripts/destello.gd")
@export var toques_primer_fuego: int = 12
@export var toques_entre_fuegos_min: int = 10
@export var toques_entre_fuegos_max: int = 20
var proximo_fuego: int = 12
var bola_fuego: Area2D = null    # la que esta en la pista, null si no hay
var hay_fuego: bool = true       # segun los extras elegidos

# clima: dia (tal cual), hielo (los gatos resbalan) o niebla (nubes que oscurecen)
const Escarcha = preload("res://scripts/escarcha.gd")
const Nube = preload("res://scripts/nube.gd")
@export var nubes_al_empezar: int = 4
@export var segundos_entre_nubes_min: float = 2.5
@export var segundos_entre_nubes_max: float = 5.0
var hay_niebla: bool = false
var tiempo_nube: float = 0.0     # lo que falta para la siguiente nube

# lo que hace que los golpes se sientan: temblor de pantalla y paron
const MenuPausa = preload("res://scripts/menu_pausa.gd")
var camara: Camera2D
var temblor: float = 0.0         # pixeles que se mueve la pantalla ahora, baja solo hasta 0
var cartel: Label                # el cartel de por que se ha acabado el punto
var menu_pausa: CanvasLayer

var sacador: int = 1
var puntos_jugados: int = 0
var esperando_saque: bool = true

# estado del punto para aplicar las reglas
var en_juego: bool = false
var campo: int = 1                   # campo donde esta el ovillo
var paredes: int = 0                 # paredes tocadas en ese campo
var dueno_ha_golpeado: bool = false  # si el gato de ese campo lo ha tocado
var ultimo_golpeador: int = 0
var puntos1: int = 0
var puntos2: int = 0

func _ready() -> void:
	# carga los gatos elegidos en la pantalla de seleccion
	$Player1.poner_gato(Global.TEXTURAS[Global.gato1], Global.NOMBRES[Global.gato1], Global.TEXTURAS_DORMIDO[Global.gato1], Global.TEXTURAS_DISTRAIDO[Global.gato1])
	$Player2.poner_gato(Global.TEXTURAS[Global.gato2], Global.NOMBRES[Global.gato2], Global.TEXTURAS_DORMIDO[Global.gato2], Global.TEXTURAS_DISTRAIDO[Global.gato2])
	# carga la pelota elegida
	$Ovillo.poner_pelota(Global.PELOTAS[Global.pelota])
	# conectamos por codigo las señales del ovillo
	$Ovillo.toca_pared.connect(_on_ovillo_toca_pared)
	$Ovillo.toca_gato.connect(_on_ovillo_toca_gato)
	# marcador grande oculto y textos a 0
	$HUD/Resumen.visible = false
	$HUD/Resumen/Mensaje.visible = false
	actualizar_textos()
	proximo_pajaro = toques_primer_pajaro
	proximo_fuego = toques_primer_fuego
	# los extras elegidos dicen si salen el gorrion y la esfera
	var extras: Dictionary = Global.EXTRAS[Global.extras]
	hay_pajaros = extras["pajaro"]
	hay_fuego = extras["fuego"]
	# camara quieta en la esquina de arriba a la izquierda: se ve igual que sin camara,
	# pero moviendo su offset tiembla toda la pista (el HUD no, que va en su propia capa)
	camara = Camera2D.new()
	camara.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(camara)
	crear_cartel()
	menu_pausa = MenuPausa.new()
	add_child(menu_pausa)
	menu_pausa.seguir.connect(pausar.bind(false))
	menu_pausa.revancha.connect(revancha)
	menu_pausa.salir.connect(volver_al_menu)
	aplicar_clima()
	preparar_saque()

func _exit_tree() -> void:
	# si el partido se cierra en mitad de un paron, que el tiempo no se quede congelado
	Engine.time_scale = 1.0

func _process(delta: float) -> void:
	# temblor de pantalla: se mueve al azar y cada vez menos
	if temblor > 0.0:
		temblor = maxf(temblor - 30.0 * delta, 0.0)
		camara.offset = (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * temblor).round()
	# con niebla van saliendo nubes todo el rato, tambien entre puntos
	if not hay_niebla:
		return
	tiempo_nube -= delta
	if tiempo_nube <= 0:
		soltar_nube()
		tiempo_nube = randf_range(segundos_entre_nubes_min, segundos_entre_nubes_max)

func crear_cartel() -> void:
	# cartel grande en el HUD, encima del marcador grande, escondido hasta que acabe un punto
	cartel = Label.new()
	cartel.add_theme_font_size_override("font_size", 24)
	cartel.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	cartel.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	cartel.add_theme_constant_override("outline_size", 8)
	cartel.add_theme_constant_override("line_spacing", 12)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	cartel.position.y = 90
	cartel.visible = false
	$HUD.add_child(cartel)

func aplicar_clima() -> void:
	var clima: Dictionary = Global.CLIMAS[Global.clima]
	# tinte de la foto de la pista (blanco = tal cual)
	$Pista.modulate = clima["color"]
	if clima["id"] == "hielo":
		$Player1.en_hielo = true
		$Player2.en_hielo = true
		# la escarcha va dentro de la pista: se pinta encima de la foto y debajo de todo lo demas
		$Pista.add_child(Escarcha.new())
	elif clima["id"] == "niebla":
		hay_niebla = true
		# unas cuantas nubes ya repartidas por la pista para que haya niebla desde el saque
		for i in nubes_al_empezar:
			var nube: Node2D = soltar_nube()
			nube.position.x = randf_range(-100.0, 860.0)
		tiempo_nube = randf_range(segundos_entre_nubes_min, segundos_entre_nubes_max)
	print("clima: ", clima["nombre"])

func soltar_nube() -> Node2D:
	var nube: Node2D = Nube.new()
	add_child(nube)
	return nube

func _physics_process(_delta: float) -> void:
	if not en_juego:
		return
	# regla 2: mirar si el ovillo ha cruzado entero al otro campo
	var nuevo_campo := campo_del_ovillo()
	if nuevo_campo != campo:
		cambiar_de_campo(nuevo_campo)

func cambiar_de_campo(nuevo_campo: int) -> bool:
	# devuelve false si al cruzar se acaba el punto
	if not dueno_ha_golpeado:
		fin_de_punto(rival(campo), "sale del campo " + str(campo) + " sin que su gato lo toque", "¡NO LA HA TOCADO!")
		return false
	# cruce valido: empieza la cuenta en el campo nuevo
	campo = nuevo_campo
	paredes = 0
	dueno_ha_golpeado = false
	return true

func _on_ovillo_toca_pared() -> void:
	if not en_juego:
		return
	# regla 1: mas de max_paredes paredes en el mismo campo
	paredes += 1
	if paredes > max_paredes:
		fin_de_punto(rival(campo), str(paredes) + " paredes en el campo " + str(campo), "¡" + str(paredes) + " PAREDES!")

func _on_ovillo_toca_gato(jugador: int) -> void:
	efectos_de_golpe()
	if not en_juego:
		return
	# si un gato pegado a la red lo toca antes de que cruce entero,
	# cuenta como que ya ha llegado a su campo (y si no era valido, punto)
	if jugador != campo:
		if not cambiar_de_campo(jugador):
			return
	# regla 3: el mismo gato no puede tocarlo dos veces seguidas
	if jugador == ultimo_golpeador:
		fin_de_punto(rival(jugador), "doble toque del jugador " + str(jugador), "¡DOBLE TOQUE!")
		return
	ultimo_golpeador = jugador
	paredes = 0
	dueno_ha_golpeado = true
	contar_toque()

func efectos_de_golpe() -> void:
	# el golpe de fuego para el tiempo un instante y hace temblar la pantalla;
	# un golpe a tope de velocidad, solo un paron cortito
	if $Ovillo.en_llamas:
		temblor = 7.0
		paron(0.09)
	elif $Ovillo.velocidad >= $Ovillo.velocidad_maxima * 0.98:
		paron(0.035)

func paron(segundos: float) -> void:
	# casi congela el juego (time_scale = velocidad del tiempo de todo el juego)
	Engine.time_scale = 0.05
	# el ultimo true: este temporizador va en tiempo real, no se congela con el resto
	await get_tree().create_timer(segundos, true, false, true).timeout
	Engine.time_scale = 1.0

func contar_toque() -> void:
	toques_partido += 1
	if hay_pajaros and toques_partido >= proximo_pajaro:
		# el siguiente sale dentro de un numero de toques al azar (todos igual de probables)
		proximo_pajaro = toques_partido + randi_range(toques_entre_pajaros_min, toques_entre_pajaros_max)
		soltar_pajaro()
	if hay_fuego and toques_partido >= proximo_fuego:
		proximo_fuego = toques_partido + randi_range(toques_entre_fuegos_min, toques_entre_fuegos_max)
		# si todavia hay una volando no sale otra
		if not is_instance_valid(bola_fuego):
			soltar_bola_fuego()

func soltar_pajaro() -> void:
	var pajaro: Node2D = Pajaro.new()
	add_child(pajaro)
	# tree_exited la emite godot solo cuando el pajaro se borra (al salir de la pantalla)
	pajaro.tree_exited.connect(_on_pajaro_se_va)
	pajaros_en_pista += 1
	Sonido.tocar("pio")
	$Player1.distraer(true)
	$Player2.distraer(true)
	print("pajaro! (toque ", toques_partido, ", el siguiente en el toque ", proximo_pajaro, ")")

func _on_pajaro_se_va() -> void:
	pajaros_en_pista -= 1
	# si aun queda otro pajaro cruzando, siguen distraidos
	if pajaros_en_pista > 0:
		return
	pajaros_en_pista = 0
	# si el partido se esta cerrando los gatos ya no estan, no hay a quien avisar
	if not is_inside_tree():
		return
	$Player1.distraer(false)
	$Player2.distraer(false)

func soltar_bola_fuego() -> void:
	bola_fuego = BolaFuego.new()
	# sale encima de la red, a una altura al azar: igual de lejos de los dos
	bola_fuego.position = Vector2(X_RED, randf_range(100.0, 380.0))
	bola_fuego.cogida.connect(_on_bola_fuego_cogida)
	add_child(bola_fuego)
	print("bola de fuego! (toque ", toques_partido, ", la siguiente en el toque ", proximo_fuego, ")")

func _on_bola_fuego_cogida(jugador: int) -> void:
	var gato: Gato = gato_de(jugador)
	# el estallido blanco tapa al gato justo cuando se transforma
	var estallido: Node2D = Destello.new()
	estallido.position = gato.position
	add_child(estallido)
	fogonazo()
	temblor = 4.0
	# el sonido de la transformacion lo toca el propio gato al encenderse
	gato.encender()
	bola_fuego = null

func fogonazo() -> void:
	# toda la pantalla se pone blanca un momento y vuelve a la normalidad
	# va en el HUD (un CanvasLayer), asi tapa la pista entera y no tiembla con la camara
	var blanco := ColorRect.new()
	blanco.name = "Fogonazo"
	blanco.color = Color(1, 1, 1, 0.55)
	blanco.set_anchors_preset(Control.PRESET_FULL_RECT)
	blanco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(blanco)
	var tween := blanco.create_tween()
	tween.tween_property(blanco, "color:a", 0.0, 0.3)
	tween.tween_callback(blanco.queue_free)

func campo_del_ovillo() -> int:
	# solo cambia de campo cuando el ovillo ha pasado la red entero (centro + radio)
	var x: float = $Ovillo.position.x
	var radio: float = $Ovillo.radio
	if x < X_RED - radio:
		return 1
	if x > X_RED + radio:
		return 2
	# encima de la red: sigue contando el campo de antes
	return campo

func rival(jugador: int) -> int:
	if jugador == 1:
		return 2
	return 1

func gato_de(jugador: int) -> Gato:
	if jugador == 1:
		return $Player1
	return $Player2

func preparar_saque() -> void:
	esperando_saque = true
	# puntos 0 y 1 saca el 1, puntos 2 y 3 saca el 2, y vuelta a empezar
	if puntos_jugados % 4 < 2:
		sacador = 1
	else:
		sacador = 2
	# en iguales (9-9 en adelante) el saque cambia en cada punto
	if hay_iguales():
		var inicio: int = 2 * (puntos_victoria - 1)  # puntos jugados al llegar al 9-9
		var primero: int = 1
		if inicio % 4 >= 2:
			primero = 2
		if (puntos_jugados - inicio) % 2 == 0:
			sacador = primero
		else:
			sacador = rival(primero)
	# la esquina cambia en cada punto: par arriba, impar abajo
	var y_saque: float = Y_ARRIBA
	var y_resto: float = Y_ABAJO
	if puntos_jugados % 2 == 1:
		y_saque = Y_ABAJO
		y_resto = Y_ARRIBA
	# coloca a cada uno en su sitio: el que resta en la diagonal contraria
	if sacador == 1:
		$Player1.position = Vector2(X_GATO1, y_saque)
		$Player2.position = Vector2(X_GATO2, y_resto)
		$Ovillo.position = Vector2(X_OVILLO1, y_saque)
	else:
		$Player2.position = Vector2(X_GATO2, y_saque)
		$Player1.position = Vector2(X_GATO1, y_resto)
		$Ovillo.position = Vector2(X_OVILLO2, y_saque)
	# cada punto empieza con los gatos descansados
	$Player1.reiniciar()
	$Player2.reiniciar()
	$Ovillo.parar()
	$Player1.set_physics_process(false)
	$Player2.set_physics_process(false)
	print("saca el jugador ", sacador)

func _on_player_interact_requested(jugador: int) -> void:
	# en mitad del punto la tecla de saque sirve para hacer dash
	if en_juego:
		gato_de(jugador).dash()
		return
	if not esperando_saque or jugador != sacador:
		return
	esperando_saque = false
	var gato_saca: Gato = gato_de(sacador)
	var gato_resta: Gato = gato_de(rival(sacador))
	var direccion: Vector2 = (gato_resta.position - $Ovillo.position).normalized()
	$Ovillo.sacar(direccion, gato_saca)
	# el saque cuenta como primer golpe del que saca
	en_juego = true
	campo = sacador
	paredes = 0
	dueno_ha_golpeado = true
	ultimo_golpeador = sacador
	contar_toque()  # el saque cuenta como toque
	$Player1.set_physics_process(true)
	$Player2.set_physics_process(true)

func fin_de_punto(ganador: int, motivo: String, falta: String = "") -> void:
	# motivo es para la pestaña Salida; falta, el texto corto del cartel (ej: "¡DOBLE TOQUE!")
	en_juego = false
	$Ovillo.parar()
	$Player1.set_physics_process(false)
	$Player2.set_physics_process(false)
	print("PUNTO para el jugador ", ganador, " -> ", motivo)
	Sonido.tocar("falta")
	cartel.text = "PUNTO PARA " + gato_de(ganador).nombre.to_upper()
	if falta != "":
		cartel.text = falta + "\n" + cartel.text
	cartel.visible = true
	# la bola de fuego no pasa al punto siguiente (el gato prendido si sigue prendido)
	if is_instance_valid(bola_fuego):
		bola_fuego.queue_free()
	bola_fuego = null
	# animacion del marcador, espera a que termine antes de seguir
	await mostrar_punto(ganador)
	# se gana llegando a los puntos de victoria con 2 de diferencia
	if partido_ganado():
		terminar_partido(ganador)
		return
	puntos_jugados += 1
	preparar_saque()
	
func mostrar_punto(ganador: int) -> void:
	# cambia el marcador pequeño por el grande
	$HUD/MarcadorPeq.visible = false
	$HUD/Resumen.visible = true
	var numero: Label = $HUD/Resumen/Numeros/Puntos1
	if ganador == 2:
		numero = $HUD/Resumen/Numeros/Puntos2
	await espera(0.6)
	# parpadea el numero viejo, suma el punto y parpadea el nuevo
	await parpadear(numero, 3)
	if ganador == 1:
		puntos1 += 1
	else:
		puntos2 += 1
	actualizar_textos()
	Sonido.tocar("punto")
	# en iguales sale debajo quien va con ventaja
	var aviso: String = texto_iguales()
	if aviso != "":
		$HUD/Resumen/Mensaje.text = aviso
		$HUD/Resumen/Mensaje.visible = true
	await parpadear(numero, 4)
	await espera(1.0)
	# vuelta al marcador pequeño
	cartel.visible = false
	$HUD/Resumen/Mensaje.visible = false
	$HUD/Resumen.visible = false
	$HUD/MarcadorPeq.visible = true

func hay_iguales() -> bool:
	# los dos han llegado a 9 (con victoria a 10): toca ganar de 2
	return puntos1 >= puntos_victoria - 1 and puntos2 >= puntos_victoria - 1

func partido_ganado() -> bool:
	if puntos1 < puntos_victoria and puntos2 < puntos_victoria:
		return false
	return absi(puntos1 - puntos2) >= 2

func texto_iguales() -> String:
	# "IGUALES" o "VENTAJA MIGUEL"; vacio si no estamos en iguales o ya hay ganador
	if not hay_iguales() or partido_ganado():
		return ""
	if puntos1 == puntos2:
		return "IGUALES"
	if puntos1 > puntos2:
		return "VENTAJA " + $Player1.nombre.to_upper()
	return "VENTAJA " + $Player2.nombre.to_upper()

func parpadear(label: Label, veces: int) -> void:
	# lo hacemos transparente y opaco en vez de ocultarlo
	# asi el hbox no recoloca los numeros en cada parpadeo
	for i in veces:
		label.modulate.a = 0.0
		await espera(0.12)
		label.modulate.a = 1.0
		await espera(0.12)

func espera(segundos: float) -> void:
	# el false: con el juego en pausa este temporizador tambien se para
	await get_tree().create_timer(segundos, false).timeout

func actualizar_textos() -> void:
	$HUD/Resumen/Numeros/Puntos1.text = str(puntos1)
	$HUD/Resumen/Numeros/Puntos2.text = str(puntos2)
	$HUD/MarcadorPeq.text = str(puntos1) + " - " + str(puntos2)
	
func terminar_partido(ganador: int) -> void:
	partido_terminado = true
	# busca el gato que ha ganado para sacar su nombre
	var gato_ganador: Gato = gato_de(ganador)
	# deja el marcador grande fijo con el mensaje de victoria
	$HUD/MarcadorPeq.visible = false
	$HUD/Resumen.visible = true
	$HUD/Resumen/Mensaje.text = "GANA " + gato_ganador.nombre.to_upper() + "\n\nESPACIO O ENTER: REVANCHA\nESC: ELEGIR GATOS"
	# que el texto crezca hacia abajo: hacia arriba pisaria el marcador
	$HUD/Resumen/Mensaje.grow_vertical = Control.GROW_DIRECTION_END
	$HUD/Resumen/Mensaje.visible = true
	Sonido.tocar("victoria")

func _unhandled_input(event: InputEvent) -> void:
	if partido_terminado:
		# con el partido acabado: saque = revancha, Esc = elegir gatos otra vez
		if event.is_action_pressed("p1_saque") or event.is_action_pressed("p2_saque"):
			revancha()
		elif event.is_action_pressed("ui_cancel"):
			volver_al_menu()
		return
	# en mitad del partido Esc pausa (para seguir, el menu de pausa avisa con su señal)
	if event.is_action_pressed("ui_cancel"):
		pausar(true)
		get_viewport().set_input_as_handled()

func pausar(si: bool) -> void:
	# get_tree().paused congela todo lo que no tenga process_mode ALWAYS (el menu y Sonido si lo tienen)
	get_tree().paused = si
	menu_pausa.visible = si
	Sonido.tocar("pausa")

func revancha() -> void:
	# el mismo partido otra vez: Global sigue guardando gatos, pelota y clima
	get_tree().paused = false
	get_tree().reload_current_scene()

func volver_al_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/seleccion.tscn")
