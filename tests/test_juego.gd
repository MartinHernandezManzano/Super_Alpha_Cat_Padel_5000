extends Node

# pruebas automaticas del juego
# se lanzan sin abrir el editor, desde la carpeta del proyecto:
#   godot --headless --path . res://tests/test_juego.tscn
# al final dice cuantas han pasado y cuantas han fallado

const ESCENA_MAIN = preload("res://scenes/main.tscn")
const Pajaro = preload("res://scripts/pajaro.gd")

var pasadas: int = 0
var fallidas: int = 0

func _ready() -> void:
	# semilla fija: el azar sale igual en cada ejecucion y los resultados se pueden repetir
	seed(20261216)
	print("\n===== PRUEBAS SUPER ALPHA CAT AIR PADEL 5000 =====")
	await prueba_pajaro_sale_en_el_toque_8()
	await prueba_pajaro_siguiente_entre_4_y_16()
	await prueba_pajaro_cruza_y_se_borra()
	await prueba_ventaja_e_iguales()
	await prueba_saque_normal_y_en_iguales()
	await prueba_dos_paredes_vale_tres_es_falta()
	await prueba_doble_toque_es_falta()
	await prueba_gato_en_la_red_no_es_doble_toque()
	await prueba_cruzar_la_red_entera()
	await prueba_manda_la_primera_tecla()
	await prueba_dash_gasta_estamina()
	await prueba_dash_quieto_no_hace_nada()
	await prueba_dash_sin_estamina_se_duerme()
	await prueba_reiniciar_despierta_al_gato()
	await prueba_mismo_golpe_cuenta_una_vez()
	print("===== RESULTADO: ", pasadas, " bien, ", fallidas, " mal =====\n")
	get_tree().quit(1 if fallidas > 0 else 0)

# --- utilidades ---

func comprobar(condicion: bool, que: String) -> void:
	if condicion:
		pasadas += 1
		print("  [OK]    ", que)
	else:
		fallidas += 1
		print("  [FALLO] ", que)

func nuevo_partido() -> Node:
	# monta un partido de verdad (con sus gatos, pelota y marcador)
	var main = ESCENA_MAIN.instantiate()
	add_child(main)
	await get_tree().process_frame
	return main

func cerrar(main: Node) -> void:
	main.queue_free()
	await get_tree().process_frame

func contar_pajaros(main: Node) -> int:
	var n: int = 0
	for hijo in main.get_children():
		if hijo.get_script() == Pajaro:
			n += 1
	return n

func espera(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout

# --- gorrion ---

func prueba_pajaro_sale_en_el_toque_8() -> void:
	print("G-01 Gorrion: el primero sale en el toque 8")
	var main = await nuevo_partido()
	for i in 7:
		main.contar_toque()
	comprobar(contar_pajaros(main) == 0, "con 7 toques todavia no hay pajaro")
	main.contar_toque()
	comprobar(contar_pajaros(main) == 1, "en el toque 8 sale un pajaro")
	await cerrar(main)

func prueba_pajaro_siguiente_entre_4_y_16() -> void:
	print("G-02 Gorrion: los siguientes salen entre 4 y 16 toques despues")
	var main = await nuevo_partido()
	var bien: bool = true
	var vistos := {}
	for i in 8:
		main.contar_toque()
	# repetimos muchas veces para ver que el hueco siempre esta entre 4 y 16
	for vuelta in 200:
		var hueco: int = main.proximo_pajaro - main.toques_partido
		vistos[hueco] = true
		if hueco < 4 or hueco > 16:
			bien = false
		# avanza justo hasta el siguiente pajaro (que ya fija el proximo)
		var objetivo: int = main.proximo_pajaro
		while main.toques_partido < objetivo:
			main.contar_toque()
	comprobar(bien, "el hueco entre pajaros siempre esta entre 4 y 16")
	comprobar(vistos.size() >= 10, "salen huecos variados (" + str(vistos.size()) + " distintos), no siempre el mismo")
	await cerrar(main)

func prueba_pajaro_cruza_y_se_borra() -> void:
	print("G-03 Gorrion: cruza la pista y se borra al salir")
	var pajaro = Pajaro.new()
	add_child(pajaro)
	await get_tree().process_frame
	var x_inicio: float = pajaro.position.x
	comprobar(pajaro.sprite.texture != null, "tiene su dibujo cargado")
	comprobar(x_inicio < 0 or x_inicio > 960, "empieza fuera de la pantalla")
	await espera(0.3)
	comprobar(absf(pajaro.position.x - x_inicio) > 20, "se mueve")
	# a 230 px/s tarda unos 4.5 s en cruzar los 1060 px
	await espera(5.0)
	comprobar(not is_instance_valid(pajaro), "al salir por el otro lado se borra")

# --- marcador ---

func prueba_ventaja_e_iguales() -> void:
	print("M-01 Marcador: iguales y ventaja desde el 9-9")
	var main = await nuevo_partido()
	main.puntos1 = 9
	main.puntos2 = 8
	comprobar(not main.hay_iguales(), "9-8 todavia no son iguales")
	main.puntos2 = 9
	comprobar(main.hay_iguales() and main.texto_iguales() == "IGUALES", "9-9 son IGUALES")
	main.puntos1 = 10
	comprobar(not main.partido_ganado(), "10-9 no gana nadie")
	comprobar(main.texto_iguales() == "VENTAJA " + main.get_node("Player1").nombre.to_upper(), "10-9 es ventaja del jugador 1 (" + main.texto_iguales() + ")")
	main.puntos2 = 10
	comprobar(main.texto_iguales() == "IGUALES", "10-10 vuelve a IGUALES")
	main.puntos1 = 12
	comprobar(main.partido_ganado(), "12-10 gana el jugador 1")
	main.puntos1 = 10
	main.puntos2 = 7
	comprobar(main.partido_ganado(), "10-7 gana normal")
	await cerrar(main)

func prueba_saque_normal_y_en_iguales() -> void:
	print("S-01 Saque: cada 2 puntos, y en iguales cada punto")
	var main = await nuevo_partido()
	var esperados := [1, 1, 2, 2, 1, 1, 2]
	var bien: bool = true
	for i in esperados.size():
		main.puntos_jugados = i
		main.preparar_saque()
		if main.sacador != esperados[i]:
			bien = false
	comprobar(bien, "puntos 0-6: sacan 1,1,2,2,1,1,2")
	# 9-9: se han jugado 18 puntos
	main.puntos1 = 9
	main.puntos2 = 9
	var saques := []
	for i in 4:
		main.puntos_jugados = 18 + i
		main.preparar_saque()
		saques.append(main.sacador)
	comprobar(saques[0] != saques[1] and saques[1] != saques[2] and saques[2] != saques[3], "en iguales el saque cambia cada punto " + str(saques))
	# el que saca en el 9-9 no puede ser el que saco los dos anteriores (puntos 16 y 17)
	main.puntos1 = 8
	main.puntos2 = 8
	main.puntos_jugados = 17
	main.preparar_saque()
	comprobar(saques[0] != main.sacador, "al llegar al 9-9 nadie encadena tres saques seguidos")
	await cerrar(main)

# --- reglas ---

func empezar_punto(main: Node, campo: int, ultimo: int, dueno: bool) -> void:
	# deja el punto en marcha como si ya se hubiera sacado
	main.esperando_saque = false
	main.en_juego = true
	main.campo = campo
	main.paredes = 0
	main.ultimo_golpeador = ultimo
	main.dueno_ha_golpeado = dueno

func prueba_dos_paredes_vale_tres_es_falta() -> void:
	print("R-01 Reglas: 2 paredes valen, la 3.a es punto del rival")
	var main = await nuevo_partido()
	empezar_punto(main, 2, 1, false)  # el 1 la ha mandado al campo del 2
	main._on_ovillo_toca_pared()
	main._on_ovillo_toca_pared()
	comprobar(main.en_juego, "con 2 paredes sigue el punto")
	main._on_ovillo_toca_pared()
	comprobar(not main.en_juego, "con 3 paredes se acaba el punto")
	await espera(1.6)
	comprobar(main.puntos1 == 1 and main.puntos2 == 0, "el punto es para el jugador 1")
	await cerrar(main)

func prueba_doble_toque_es_falta() -> void:
	print("R-02 Reglas: doble toque")
	var main = await nuevo_partido()
	empezar_punto(main, 1, 1, true)  # el 1 acaba de tocarla en su campo
	main._on_ovillo_toca_gato(1)
	comprobar(not main.en_juego, "el 1 la toca otra vez: se acaba el punto")
	await espera(1.6)
	comprobar(main.puntos2 == 1, "el punto es para el jugador 2")
	await cerrar(main)

func prueba_gato_en_la_red_no_es_doble_toque() -> void:
	print("R-03 Reglas: gato pegado a la red (el fallo que salio jugando)")
	var main = await nuevo_partido()
	# el 1 la mando, toco el fondo del 2 y vuelve sin que el 2 la toque;
	# el 1, pegado a la red, la toca antes de que cruce entera
	empezar_punto(main, 2, 1, false)
	main._on_ovillo_toca_gato(1)
	await espera(1.6)
	comprobar(main.puntos1 == 1 and main.puntos2 == 0, "es punto para el 1, no doble toque contra el 1")
	await cerrar(main)

func prueba_cruzar_la_red_entera() -> void:
	print("R-04 Reglas: la pelota solo cambia de campo al cruzar la red entera")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	main.campo = 1
	ovillo.position.x = main.X_RED + ovillo.radio - 1.0
	comprobar(main.campo_del_ovillo() == 1, "con medio cuerpo al otro lado sigue en el campo 1")
	ovillo.position.x = main.X_RED + ovillo.radio + 1.0
	comprobar(main.campo_del_ovillo() == 2, "entera al otro lado ya es campo 2")
	await cerrar(main)

# --- controles ---

func prueba_manda_la_primera_tecla() -> void:
	print("C-01 Controles: con izquierda y derecha a la vez manda la primera")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	var eje: int = 0
	Input.action_press("p1_izquierda")
	eje = gato.leer_eje(eje, "p1_izquierda", "p1_derecha")
	comprobar(eje == -1, "solo izquierda: va a la izquierda")
	Input.action_press("p1_derecha")
	eje = gato.leer_eje(eje, "p1_izquierda", "p1_derecha")
	comprobar(eje == -1, "izquierda + derecha: sigue a la izquierda")
	Input.action_release("p1_izquierda")
	eje = gato.leer_eje(eje, "p1_izquierda", "p1_derecha")
	comprobar(eje == 1, "suelta izquierda: va a la derecha")
	Input.action_release("p1_derecha")
	eje = gato.leer_eje(eje, "p1_izquierda", "p1_derecha")
	comprobar(eje == 0, "sin teclas: quieto")
	await cerrar(main)

# --- dash, estamina y siesta ---

func gato_moviendose(main: Node) -> Node:
	# el jugador 1 pulsando derecha, para que el dash tenga direccion
	var gato = main.get_node("Player1")
	Input.action_press("p1_derecha")
	return gato

func soltar_teclas() -> void:
	for accion in ["p1_derecha", "p1_izquierda", "p1_arriba", "p1_abajo"]:
		Input.action_release(accion)

func prueba_dash_gasta_estamina() -> void:
	print("E-01 Dash: gasta 60 de estamina")
	var main = await nuevo_partido()
	var gato = gato_moviendose(main)
	gato.reiniciar()
	var hecho: bool = gato.dash()
	comprobar(hecho, "moviendose y con estamina llena, hace el dash")
	comprobar(is_equal_approx(gato.estamina, gato.estamina_max - gato.coste_dash), "le quedan " + str(gato.estamina) + " de estamina")
	soltar_teclas()
	await cerrar(main)

func prueba_dash_quieto_no_hace_nada() -> void:
	print("E-02 Dash: quieto no hace nada")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	soltar_teclas()
	gato.reiniciar()
	comprobar(not gato.dash(), "sin direccion no hay dash")
	comprobar(is_equal_approx(gato.estamina, gato.estamina_max), "y no gasta estamina")
	await cerrar(main)

func prueba_dash_sin_estamina_se_duerme() -> void:
	print("E-03 Siesta: dash sin estamina duerme al gato")
	var main = await nuevo_partido()
	var gato = gato_moviendose(main)
	gato.reiniciar()
	gato.dash()
	gato.tiempo_dash = 0.0  # como si ya hubiera acabado el primer dash
	comprobar(not gato.dash(), "con la barra roja no hay segundo dash")
	comprobar(gato.tiempo_sueno > 0.0, "se queda dormido")
	comprobar(gato.get_node("Sprite2D").texture == gato.textura_dormido, "pone la cara de dormido")
	soltar_teclas()
	await cerrar(main)

func prueba_reiniciar_despierta_al_gato() -> void:
	print("E-04 Siesta: al empezar el punto el gato esta despierto y descansado")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	gato.dormir()
	gato.reiniciar()
	comprobar(gato.tiempo_sueno == 0.0, "despierto")
	comprobar(is_equal_approx(gato.estamina, gato.estamina_max), "con la estamina llena")
	comprobar(gato.get_node("Sprite2D").texture == gato.textura, "con su cara normal")
	await cerrar(main)

# --- pelota ---

func prueba_mismo_golpe_cuenta_una_vez() -> void:
	print("P-01 Pelota: el mismo gato tocandola dos veces seguidas en menos de 0,3 s cuenta una")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	var gato = main.get_node("Player1")
	var avisos: Array = []
	ovillo.toca_gato.connect(func(j): avisos.append(j))
	ovillo.ultimo_gato = null
	ovillo.golpear(gato)
	ovillo.golpear(gato)  # el mismo contacto detectado otra vez (lo pasa con el rugby al girar)
	comprobar(avisos.size() == 1, "solo avisa una vez (" + str(avisos.size()) + ")")
	ovillo.tiempo_desde_golpe = 0.5  # ya ha pasado un rato
	ovillo.golpear(gato)
	comprobar(avisos.size() == 2, "pasado ese rato, un toque nuevo si cuenta")
	await cerrar(main)
