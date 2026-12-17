extends Node

# pruebas automaticas del juego
# se lanzan sin abrir el editor, desde la carpeta del proyecto:
#   godot --headless --path . res://tests/test_juego.tscn
# al final dice cuantas han pasado y cuantas han fallado

const ESCENA_MAIN = preload("res://scenes/main.tscn")
const Pajaro = preload("res://scripts/pajaro.gd")
const Nube = preload("res://scripts/nube.gd")
const Saiyan = preload("res://scripts/saiyan.gd")
const Destello = preload("res://scripts/destello.gd")

var pasadas: int = 0
var fallidas: int = 0
var extras_al_empezar: int = -1  # los extras que trae Global de serie, antes de tocarlos

func _ready() -> void:
	# semilla fija: el azar sale igual en cada ejecucion y los resultados se pueden repetir
	seed(20261216)
	# las pruebas del gorrion y de la esfera necesitan los dos: se juega con todo
	# (lo que traia Global de serie se guarda para comprobarlo en K-01)
	extras_al_empezar = Global.extras
	Global.extras = extras_con_id("todo")
	print("\n===== PRUEBAS SUPER ALPHA CAT AIR PADEL 5000 =====")
	await prueba_pajaro_sale_en_el_toque_8()
	await prueba_pajaro_siguiente_entre_4_y_16()
	await prueba_pajaro_cruza_y_se_borra()
	await prueba_distraido_invierte_controles()
	await prueba_distraido_pone_su_cara()
	await prueba_pajaro_distrae_a_los_dos()
	await prueba_reiniciar_quita_la_distraccion()
	await prueba_fuego_sale_en_el_toque_12()
	await prueba_fuego_coger_bola_enciende_al_gato()
	await prueba_fuego_dos_golpes_al_doble()
	await prueba_fuego_pelota_en_llamas()
	await prueba_fuego_fin_de_punto_quita_la_bola()
	await prueba_fuego_gato_super_saiyan()
	await prueba_fuego_bola_revolotea()
	await prueba_fuego_gato_dorado()
	await prueba_fuego_estallido_al_transformarse()
	await prueba_fuego_esfera_sin_llamas()
	await prueba_clima_dia_cambia_de_direccion_al_instante()
	await prueba_clima_hielo_resbala()
	await prueba_clima_hielo_se_aplica_a_los_dos()
	await prueba_clima_hielo_saque_sin_inercia()
	await prueba_clima_niebla_hay_nubes()
	await prueba_clima_nube_cruza_y_se_borra()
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
	await prueba_sonidos_cargan()
	await prueba_super_saiyan_suena()
	await prueba_sonidos_dragon_ball()
	await prueba_cartel_tres_paredes()
	await prueba_cartel_otras_faltas()
	await prueba_pausa()
	await prueba_pausa_revancha_y_salir()
	await prueba_final_con_revancha()
	await prueba_mayusculas_con_tilde()
	await prueba_golpe_de_fuego_tiembla()
	await prueba_gato_se_aplasta_al_golpear()
	await prueba_polvillo_en_la_pared()
	await prueba_extras_opciones()
	await prueba_extras_normal_sin_nada()
	await prueba_extras_solo_gorrion()
	await prueba_extras_gorrion_y_saiyan()
	await prueba_extras_pantalla()
	await prueba_nombre_de_la_ventana()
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

# --- extras: que sale en el partido ---

func extras_con_id(id: String) -> int:
	# la posicion en Global.EXTRAS de la opcion con ese id (-1 si no esta)
	for i in Global.EXTRAS.size():
		if Global.EXTRAS[i]["id"] == id:
			return i
	return -1

func partido_con_extras(id: String, toques: int) -> Dictionary:
	# monta un partido con esos extras, da muchos toques y cuenta lo que ha salido
	var antes: int = Global.extras
	Global.extras = extras_con_id(id)
	var main = await nuevo_partido()
	var pajaros: int = 0
	var bolas: int = 0
	for i in toques:
		var habia: int = contar_pajaros(main)
		main.contar_toque()
		if contar_pajaros(main) > habia:
			pajaros += 1
		if is_instance_valid(main.bola_fuego):
			bolas += 1
			# se quita para que pueda salir la siguiente
			main.bola_fuego.free()
	await cerrar(main)
	Global.extras = antes
	return {"pajaros": pajaros, "bolas": bolas}

func prueba_extras_opciones() -> void:
	print("K-01 Extras: hay tres opciones (normal, gorrion, gorrion y super saiyan) y al abrir el juego esta la normal")
	comprobar(Global.EXTRAS.size() == 3, "tres opciones")
	var normal: int = extras_con_id("normal")
	var gorrion: int = extras_con_id("gorrion")
	var todo: int = extras_con_id("todo")
	comprobar(normal >= 0 and gorrion >= 0 and todo >= 0, "con los ids normal, gorrion y todo")
	if normal >= 0 and gorrion >= 0 and todo >= 0:
		comprobar(not Global.EXTRAS[normal]["pajaro"] and not Global.EXTRAS[normal]["fuego"], "normal: ni gorrion ni esfera")
		comprobar(Global.EXTRAS[gorrion]["pajaro"] and not Global.EXTRAS[gorrion]["fuego"], "gorrion: solo el gorrion")
		comprobar(Global.EXTRAS[todo]["pajaro"] and Global.EXTRAS[todo]["fuego"], "todo: gorrion y esfera")
		comprobar(extras_al_empezar == normal, "al abrir el juego esta elegida la normal")

func prueba_extras_normal_sin_nada() -> void:
	print("K-02 Extras: con normal, en 60 toques no sale ni el gorrion ni la esfera")
	var salido: Dictionary = await partido_con_extras("normal", 60)
	comprobar(salido["pajaros"] == 0, "ningun gorrion (" + str(salido["pajaros"]) + ")")
	comprobar(salido["bolas"] == 0, "ninguna esfera (" + str(salido["bolas"]) + ")")

func prueba_extras_solo_gorrion() -> void:
	print("K-03 Extras: con gorrion, en 60 toques sale el gorrion y la esfera no")
	var salido: Dictionary = await partido_con_extras("gorrion", 60)
	comprobar(salido["pajaros"] > 0, "sale el gorrion (" + str(salido["pajaros"]) + ")")
	comprobar(salido["bolas"] == 0, "ninguna esfera (" + str(salido["bolas"]) + ")")

func prueba_extras_gorrion_y_saiyan() -> void:
	print("K-04 Extras: con gorrion y super saiyan, en 60 toques salen los dos")
	var salido: Dictionary = await partido_con_extras("todo", 60)
	comprobar(salido["pajaros"] > 0, "sale el gorrion (" + str(salido["pajaros"]) + ")")
	comprobar(salido["bolas"] > 0, "sale la esfera (" + str(salido["bolas"]) + ")")

func prueba_nombre_de_la_ventana() -> void:
	print("H-07 Pantalla: la ventana lleva el nombre del juego")
	var nombre: String = ProjectSettings.get_setting("application/config/name")
	comprobar(nombre == "Super Alpha Cat Air Padel 5000", "se llama Super Alpha Cat Air Padel 5000: " + nombre)

func prueba_extras_pantalla() -> void:
	print("K-05 Extras: la pantalla va despues de la pelota y antes del clima, y cambia la opcion elegida")
	comprobar(ResourceLoader.exists("res://scenes/ui/seleccion_extras.tscn"), "existe la pantalla de extras")
	var pelota: GDScript = load("res://scripts/seleccion_pelota.gd")
	comprobar(pelota.source_code.contains("seleccion_extras.tscn"), "la de pelota lleva a la de extras")
	if not ResourceLoader.exists("res://scenes/ui/seleccion_extras.tscn"):
		return
	var pantalla = load("res://scenes/ui/seleccion_extras.tscn").instantiate()
	comprobar(pantalla.get_script().source_code.contains("seleccion_clima.tscn"), "y la de extras lleva a la del clima")
	var antes: int = Global.extras
	add_child(pantalla)
	await get_tree().process_frame
	var nombre: Label = pantalla.get_node("Centro/Nombre")
	comprobar(nombre.text.contains(Global.EXTRAS[Global.extras]["nombre"].to_upper()), "ensena la opcion elegida: " + nombre.text)
	pantalla.cambiar(1)
	comprobar(Global.extras == (antes + 1) % Global.EXTRAS.size(), "con derecha pasa a la siguiente")
	comprobar(nombre.text.contains(Global.EXTRAS[Global.extras]["nombre"].to_upper()), "y la ensena: " + nombre.text)
	pantalla.queue_free()
	await get_tree().process_frame
	Global.extras = antes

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
	# la x se mira nada mas crearlo: a 700 px/s en un solo frame ya puede haber entrado
	var x_inicio: float = pajaro.position.x
	await get_tree().process_frame
	comprobar(pajaro.sprite.texture != null, "tiene su dibujo cargado")
	comprobar(x_inicio < 0 or x_inicio > 960, "empieza fuera de la pantalla")
	await espera(0.3)
	comprobar(absf(pajaro.position.x - x_inicio) > 20, "se mueve")
	# a 700 px/s tarda 1.5 s en cruzar los 1060 px (lo que dura la distraccion)
	await espera(1.6)
	comprobar(not is_instance_valid(pajaro), "en menos de 2 s ha cruzado y se ha borrado")

# --- gato distraido ---

func pajaros_de(main: Node) -> Array:
	var lista: Array = []
	for hijo in main.get_children():
		if hijo.get_script() == Pajaro:
			lista.append(hijo)
	return lista

func prueba_distraido_invierte_controles() -> void:
	print("D-01 Distraido: los controles van al reves")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	soltar_teclas()
	gato.distraer(true)
	Input.action_press("p1_derecha")
	comprobar(gato.leer_direccion() == Vector2.LEFT, "derecha lo lleva a la izquierda")
	soltar_teclas()
	Input.action_press("p1_arriba")
	comprobar(gato.leer_direccion() == Vector2.DOWN, "arriba lo lleva abajo")
	soltar_teclas()
	gato.distraer(false)
	Input.action_press("p1_derecha")
	comprobar(gato.leer_direccion() == Vector2.RIGHT, "sin distraccion, derecha vuelve a ser derecha")
	soltar_teclas()
	await cerrar(main)

func prueba_distraido_pone_su_cara() -> void:
	print("D-02 Distraido: cara de distraido, pero si se duerme manda la de dormido")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	var sprite: Sprite2D = gato.get_node("Sprite2D")
	gato.distraer(true)
	comprobar(gato.textura_distraido != null and sprite.texture == gato.textura_distraido, "pone la cara de distraido")
	gato.dormir()
	comprobar(sprite.texture == gato.textura_dormido, "si se duerme pone la de dormido")
	gato.despertar()
	comprobar(sprite.texture == gato.textura_distraido, "al despertar sigue con la de distraido")
	gato.distraer(false)
	comprobar(sprite.texture == gato.textura, "sin distraccion vuelve su cara normal")
	await cerrar(main)

func prueba_pajaro_distrae_a_los_dos() -> void:
	print("D-03 Distraido: mientras el pajaro esta en pantalla, los dos gatos van al reves")
	var main = await nuevo_partido()
	var gato1 = main.get_node("Player1")
	var gato2 = main.get_node("Player2")
	main.soltar_pajaro()
	comprobar(gato1.distraido and gato2.distraido, "sale el pajaro: los dos distraidos")
	main.soltar_pajaro()  # dos pajaros a la vez (raro, pero puede pasar)
	var pajaros: Array = pajaros_de(main)
	pajaros[0].queue_free()
	await get_tree().process_frame
	comprobar(gato1.distraido and gato2.distraido, "se va uno pero queda otro: siguen distraidos")
	pajaros[1].queue_free()
	await get_tree().process_frame
	comprobar(not gato1.distraido and not gato2.distraido, "se van todos: los dos vuelven a la normalidad")
	await cerrar(main)

func prueba_reiniciar_quita_la_distraccion() -> void:
	print("D-04 Distraido: al empezar el punto nadie esta distraido")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	gato.distraer(true)
	gato.reiniciar()
	comprobar(not gato.distraido, "reiniciar le quita la distraccion")
	comprobar(gato.get_node("Sprite2D").texture == gato.textura, "y le pone su cara normal")
	await cerrar(main)

# --- bola de fuego ---

func prueba_fuego_sale_en_el_toque_12() -> void:
	print("F-01 Fuego: la primera bola de fuego sale en el toque 12")
	var main = await nuevo_partido()
	for i in 11:
		main.contar_toque()
	comprobar(main.bola_fuego == null, "con 11 toques todavia no hay bola de fuego")
	main.contar_toque()
	comprobar(is_instance_valid(main.bola_fuego), "en el toque 12 sale")
	var x: float = main.bola_fuego.position.x
	comprobar(absf(x - main.X_RED) < 1.0, "sale encima de la red, a la misma distancia de los dos")
	await cerrar(main)

func prueba_fuego_coger_bola_enciende_al_gato() -> void:
	print("F-02 Fuego: el gato que toca la bola de fuego se prende")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	main.soltar_bola_fuego()
	var bola = main.bola_fuego
	bola._on_body_entered(gato)  # como si el gato la tocara
	comprobar(gato.golpes_fuego == 2, "le quedan 2 golpes de fuego (" + str(gato.golpes_fuego) + ")")
	comprobar(main.get_node("Player2").golpes_fuego == 0, "el otro gato no se entera")
	await get_tree().process_frame
	comprobar(not is_instance_valid(bola), "la bola de fuego desaparece al cogerla")
	await cerrar(main)

func prueba_fuego_dos_golpes_al_doble() -> void:
	print("F-03 Fuego: los 2 golpes siguientes salen al doble, aunque pasen del tope")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	var gato = main.get_node("Player1")
	gato.encender()
	ovillo.velocidad = 500.0
	var normal: float = minf(500.0 * ovillo.aceleracion, ovillo.velocidad_maxima)
	ovillo.ultimo_gato = null
	ovillo.golpear(gato)
	comprobar(is_equal_approx(ovillo.velocidad, normal * 2.0), "primer golpe al doble: " + str(ovillo.velocidad))
	comprobar(ovillo.velocidad > ovillo.velocidad_maxima, "se pasa del tope de la pelota")
	ovillo.tiempo_desde_golpe = 0.5
	ovillo.golpear(gato)
	comprobar(is_equal_approx(ovillo.velocidad, ovillo.velocidad_maxima * 2.0), "segundo golpe tambien al doble: " + str(ovillo.velocidad))
	comprobar(gato.golpes_fuego == 0, "ya no le quedan golpes de fuego")
	ovillo.tiempo_desde_golpe = 0.5
	ovillo.golpear(gato)
	comprobar(is_equal_approx(ovillo.velocidad, ovillo.velocidad_maxima), "el tercero es normal y vuelve al tope")
	await cerrar(main)

func prueba_fuego_pelota_en_llamas() -> void:
	print("F-04 Fuego: la pelota va en llamas desde un golpe de fuego hasta el siguiente golpe normal")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	var gato = main.get_node("Player1")
	comprobar(not ovillo.en_llamas, "al empezar no arde")
	gato.golpes_fuego = 1
	ovillo.ultimo_gato = null
	ovillo.golpear(gato)
	comprobar(ovillo.en_llamas and ovillo.estela.emitting, "golpe de fuego: arde y suelta la estela")
	ovillo.tiempo_desde_golpe = 0.5
	ovillo.golpear(gato)
	comprobar(not ovillo.en_llamas and not ovillo.estela.emitting, "golpe normal: se apaga")
	gato.golpes_fuego = 1
	ovillo.tiempo_desde_golpe = 0.5
	ovillo.golpear(gato)
	ovillo.parar()
	comprobar(not ovillo.en_llamas, "al acabar el punto se apaga")
	await cerrar(main)

func prueba_fuego_fin_de_punto_quita_la_bola() -> void:
	print("F-05 Fuego: al acabar el punto la bola de fuego desaparece")
	var main = await nuevo_partido()
	main.soltar_bola_fuego()
	var bola = main.bola_fuego
	empezar_punto(main, 1, 2, false)
	main.fin_de_punto(2, "prueba")
	await get_tree().process_frame
	comprobar(not is_instance_valid(bola), "no queda bola de fuego en la pista")
	await cerrar(main)

func prueba_fuego_gato_super_saiyan() -> void:
	print("F-06 Fuego: el gato prendido se pone super saiyan (pelo, ojos y aura) mientras le queden golpes")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	comprobar(not gato.saiyan.visible and not gato.aura.visible, "al empezar es un gato normal")
	gato.encender()
	comprobar(gato.saiyan.visible and gato.aura.visible, "al encenderse: pelo, ojos y aura")
	comprobar(gato.aura.get_index() < gato.get_node("Sprite2D").get_index(), "el aura va por detras del gato")
	gato.gastar_golpe_fuego()
	comprobar(gato.saiyan.visible, "con 1 golpe todavia es super saiyan")
	gato.gastar_golpe_fuego()
	comprobar(not gato.saiyan.visible and not gato.aura.visible, "gastados los 2 golpes vuelve a la normalidad")
	await cerrar(main)

func es_dorado(textura: Texture2D) -> bool:
	# mira la frente del gato (filas 8 a 14 de la plantilla de 32x32): al menos la mitad amarilla
	# (no basta un pixel: en los atigrados puede caer en una raya, que se vuelve naranja)
	var imagen: Image = textura.get_image()
	var amarillas: int = 0
	var total: int = 0
	for fila in range(8, 15):
		for col in range(6, 26):
			var color: Color = imagen.get_pixel(col * 2, fila * 2)
			if color.a > 0.5:
				total += 1
				if color.r > 0.9 and color.g > 0.75 and color.b < 0.6:
					amarillas += 1
	return total > 0 and amarillas * 2 >= total

func prueba_fuego_gato_dorado() -> void:
	print("F-08 Fuego: el super saiyan vuelve dorado al gato entero (tambien dormido) y luego recupera su color")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	var sprite: Sprite2D = gato.get_node("Sprite2D")
	comprobar(sprite.texture == gato.textura and not es_dorado(sprite.texture), "al empezar tiene su color")
	gato.encender()
	comprobar(sprite.texture != gato.textura and es_dorado(sprite.texture), "al encenderse se vuelve dorado")
	var original: Image = gato.textura.get_image()
	var dorada: Image = sprite.texture.get_image()
	var misma_forma: bool = original.get_size() == dorada.get_size()
	if misma_forma:
		for y in range(0, 64, 2):
			for x in range(0, 64, 2):
				if (original.get_pixel(x, y).a > 0.5) != (dorada.get_pixel(x, y).a > 0.5):
					misma_forma = false
	comprobar(misma_forma, "con la misma silueta (solo cambia el color)")
	gato.dormir()
	comprobar(sprite.texture != gato.textura_dormido and es_dorado(sprite.texture), "dormido tambien es dorado")
	gato.despertar()
	gato.gastar_golpe_fuego()
	gato.gastar_golpe_fuego()
	comprobar(sprite.texture == gato.textura, "gastados los 2 golpes vuelve a su color")
	var todos: bool = true
	for i in Global.TEXTURAS.size():
		if not es_dorado(Saiyan.dorar(Global.TEXTURAS[i])):
			todos = false
			print("    no se dora ", Global.NOMBRES[i])
	comprobar(todos, "los " + str(Global.TEXTURAS.size()) + " gatos se doran")
	await cerrar(main)

func prueba_fuego_estallido_al_transformarse() -> void:
	print("F-09 Fuego: al coger la esfera sale un estallido blanco en el gato y un fogonazo en la pantalla, y luego se van")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	main.soltar_bola_fuego()
	main.bola_fuego._on_body_entered(gato)
	var estallido: Node2D = null
	for hijo in main.get_children():
		if hijo.get_script() == Destello:
			estallido = hijo
	comprobar(estallido != null, "sale el estallido")
	comprobar(estallido != null and estallido.position == gato.position, "justo en el gato")
	comprobar(main.get_node("HUD").has_node("Fogonazo"), "y un fogonazo blanco en toda la pantalla")
	comprobar(main.temblor > 0.0, "la pantalla tiembla un poco")
	await get_tree().create_timer(0.7).timeout
	comprobar(not is_instance_valid(estallido), "el estallido se borra solo")
	comprobar(not main.get_node("HUD").has_node("Fogonazo"), "y el fogonazo tambien")
	await cerrar(main)

func prueba_fuego_esfera_sin_llamas() -> void:
	print("F-10 Fuego: la bola del power up es una esfera del dragon: ya no lleva llamas (no tiene que parecer peligrosa)")
	var main = await nuevo_partido()
	main.soltar_bola_fuego()
	var llamas: int = 0
	for hijo in main.bola_fuego.get_children():
		if hijo is CPUParticles2D:
			llamas += 1
	comprobar(llamas == 0, "sin llamas")
	await cerrar(main)

func prueba_fuego_bola_revolotea() -> void:
	print("F-07 Fuego: la bola de fuego revolotea por la pista sin salirse")
	var main = await nuevo_partido()
	main.soltar_bola_fuego()
	var bola = main.bola_fuego
	var recorrido: float = 0.0
	var anterior: Vector2 = bola.position
	var dentro: bool = true
	var giros: int = 0
	var rumbo: Vector2 = bola.direccion
	# un segundo de vuelo (en segundos y no en frames: sin ventana godot va a mas de 60 fps)
	var inicio: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - inicio < 1000:
		await get_tree().process_frame
		var paso: Vector2 = bola.position - anterior
		recorrido += paso.length()
		# cuenta las veces que cambia de rumbo (giros al azar y rebotes en los bordes)
		if not bola.direccion.is_equal_approx(rumbo):
			giros += 1
			rumbo = bola.direccion
		anterior = bola.position
		if bola.position.x < 100 or bola.position.x > 860 or bola.position.y < 48 or bola.position.y > 433:
			dentro = false
	comprobar(recorrido > 250.0, "no se queda parada: recorre " + str(int(recorrido)) + " px en 1 s")
	comprobar(giros >= 2, "cambia de rumbo a menudo (" + str(giros) + " cambios en 1 s)")
	comprobar(dentro, "no se sale de la pista")
	await cerrar(main)

# --- clima ---

func poner_clima(id: String) -> void:
	# elige en Global el clima con ese id, como si se hubiera elegido en el menu
	for i in Global.CLIMAS.size():
		if Global.CLIMAS[i]["id"] == id:
			Global.clima = i

func contar_nubes(main: Node) -> int:
	var n: int = 0
	for hijo in main.get_children():
		if hijo.get_script() == Nube:
			n += 1
	return n

func prueba_clima_dia_cambia_de_direccion_al_instante() -> void:
	print("T-01 Clima dia: el gato cambia de direccion al instante")
	poner_clima("dia")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	gato.velocity = Vector2(gato.velocidad, 0)
	var v: Vector2 = gato.calcular_velocidad(Vector2.LEFT, 1.0 / 60.0)
	comprobar(v == Vector2(-gato.velocidad, 0), "de ir a la derecha a ir a la izquierda en un frame")
	await cerrar(main)

func prueba_clima_hielo_resbala() -> void:
	print("T-02 Clima hielo: el gato resbala, no cambia de direccion al instante")
	poner_clima("dia")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	gato.en_hielo = true
	var paso: float = 1.0 / 60.0
	# arrancar desde parado tiene que ser casi como en el suelo normal
	gato.velocity = Vector2.ZERO
	for i in 9:
		gato.velocity = gato.calcular_velocidad(Vector2.RIGHT, paso)
	comprobar(gato.velocity.is_equal_approx(Vector2(gato.velocidad, 0)), "desde parado arranca rapido: en 0,15 s ya va a su velocidad")
	# girar 90 grados: va hacia arriba enseguida, pero sigue derrapando hacia la derecha
	for i in 8:
		gato.velocity = gato.calcular_velocidad(Vector2.UP, paso)
	comprobar(gato.velocity.y < -gato.velocidad * 0.9 and gato.velocity.x > 0, "al girar derrapa: ya sube pero aun se va de lado")
	gato.velocity = Vector2(gato.velocidad, 0)
	gato.velocity = gato.calcular_velocidad(Vector2.LEFT, paso)
	comprobar(gato.velocity.x > 0, "al pulsar izquierda, en el primer frame sigue yendo a la derecha")
	for i in 120:
		gato.velocity = gato.calcular_velocidad(Vector2.LEFT, paso)
	comprobar(gato.velocity.is_equal_approx(Vector2(-gato.velocidad, 0)), "al rato ya va a la izquierda a su velocidad")
	for i in 3:
		gato.velocity = gato.calcular_velocidad(Vector2.ZERO, paso)
	comprobar(gato.velocity.x < 0, "al soltar las teclas no frena en seco")
	await cerrar(main)

func prueba_clima_hielo_se_aplica_a_los_dos() -> void:
	print("T-03 Clima: el clima elegido se aplica al empezar el partido")
	poner_clima("hielo")
	var main = await nuevo_partido()
	comprobar(main.get_node("Player1").en_hielo and main.get_node("Player2").en_hielo, "hielo: los dos gatos sobre hielo")
	await cerrar(main)
	poner_clima("dia")
	main = await nuevo_partido()
	comprobar(not main.get_node("Player1").en_hielo and contar_nubes(main) == 0, "dia: ni hielo ni nubes")
	await cerrar(main)

func prueba_clima_hielo_saque_sin_inercia() -> void:
	print("T-04 Clima hielo: al empezar el punto el gato esta parado (no arrastra el resbalon)")
	poner_clima("hielo")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	gato.velocity = Vector2(300, 0)
	gato.reiniciar()
	comprobar(gato.velocity == Vector2.ZERO, "velocidad a cero")
	await cerrar(main)
	poner_clima("dia")

func prueba_clima_niebla_hay_nubes() -> void:
	print("T-05 Clima niebla: hay nubes desde el principio y van saliendo mas")
	poner_clima("niebla")
	var main = await nuevo_partido()
	var al_empezar: int = contar_nubes(main)
	comprobar(al_empezar >= 2, "al empezar ya hay niebla (" + str(al_empezar) + " nubes)")
	main.soltar_nube()
	comprobar(contar_nubes(main) == al_empezar + 1, "soltar_nube anade una")
	await cerrar(main)
	poner_clima("dia")

func prueba_clima_nube_cruza_y_se_borra() -> void:
	print("T-06 Clima niebla: la nube cruza la pista y se borra al salir")
	var nube = Nube.new()
	add_child(nube)
	comprobar(nube.position.x < 0, "empieza fuera de la pantalla, por la izquierda")
	comprobar(nube.material != null and nube.material.blend_mode == CanvasItemMaterial.BLEND_MODE_MUL, "oscurece lo de debajo (mezcla multiplicar)")
	var x_inicio: float = nube.position.x
	await espera(0.3)
	comprobar(nube.position.x > x_inicio, "se mueve hacia la derecha")
	# la ponemos a punto de salir para no esperar medio minuto
	nube.position.x = 1200.0
	await espera(0.2)
	comprobar(not is_instance_valid(nube), "al salir por la derecha se borra")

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

# --- sonido ---

func prueba_sonidos_cargan() -> void:
	print("A-01 Sonido: todos los sonidos existen, cargan y suenan")
	var bien: bool = true
	for nombre in Sonido.NOMBRES:
		if Sonido.sonidos.get(nombre) == null:
			bien = false
			print("    falta el sonido ", nombre)
	comprobar(bien, "estan los " + str(Sonido.NOMBRES.size()) + " sonidos")
	comprobar(Sonido.NOMBRES.has("golpe_fuego") and Sonido.NOMBRES.has("falta"), "entre ellos el golpe de fuego y la falta")
	# los maullidos se quitaron porque no gustaron jugando
	comprobar(not Sonido.NOMBRES.has("miau"), "los gatos no maullan al golpear")
	var reproductor: AudioStreamPlayer = Sonido.tocar("golpe")
	comprobar(reproductor != null and reproductor.playing, "al tocar un sonido, suena")

func se_repite(sonido: AudioStream) -> bool:
	# un wav y un mp3 dicen de forma distinta si van en bucle
	if sonido is AudioStreamWAV:
		return sonido.loop_mode == AudioStreamWAV.LOOP_FORWARD
	if sonido is AudioStreamMP3:
		return sonido.loop
	return false

func prueba_super_saiyan_suena() -> void:
	print("A-03 Sonido: al ponerse super saiyan suena la transformacion y zumba el aura hasta que se le pasa")
	comprobar(Sonido.NOMBRES.has("transformacion") and Sonido.NOMBRES.has("aura"), "existen los sonidos de transformacion y de aura")
	comprobar(not Sonido.NOMBRES.has("power_up"), "el power up de antes ya no esta (lo sustituye la transformacion)")
	var aura: AudioStream = Sonido.sonidos.get("aura")
	comprobar(aura != null and se_repite(aura), "el aura se repite en bucle")
	var main = await nuevo_partido()
	var gato = main.get_node("Player1")
	comprobar(not gato.zumbido.playing and not gato.voz.playing, "un gato normal no suena")
	gato.encender()
	comprobar(gato.voz.playing and gato.voz.stream == Sonido.sonidos.get("transformacion"), "al encenderse suena la transformacion")
	comprobar(gato.zumbido.playing and gato.zumbido.stream == aura, "y zumba el aura")
	gato.gastar_golpe_fuego()
	comprobar(gato.zumbido.playing, "con 1 golpe todavia zumba")
	gato.gastar_golpe_fuego()
	await get_tree().create_timer(0.6).timeout
	comprobar(not gato.zumbido.playing, "gastados los 2 golpes el zumbido se apaga")
	comprobar(not gato.voz.playing, "y la transformacion tambien, aunque no hubiera acabado (dura 12 s)")
	await cerrar(main)

func prueba_sonidos_dragon_ball() -> void:
	print("A-04 Sonido: los clips de dragon ball (transformacion y aura) salen de su carpeta, recortados; el golpe de fuego es el sintetizado (sin kamehameha)")
	var bien: bool = true
	for nombre in ["transformacion", "aura"]:
		var sonido: AudioStream = Sonido.sonidos.get(nombre)
		if sonido == null or not sonido.resource_path.begins_with("res://assets/audio/dragon_ball/"):
			bien = false
			print("    ", nombre, " no sale de assets/audio/dragon_ball")
	comprobar(bien, "los dos salen de assets/audio/dragon_ball")
	comprobar(Sonido.sonidos.get("golpe").resource_path == "res://assets/audio/golpe.wav", "los demas siguen siendo los sintetizados")
	comprobar(Sonido.sonidos.get("golpe_fuego").resource_path == "res://assets/audio/golpe_fuego.wav", "el golpe de fuego ya no es el kamehameha: vuelve el sintetizado")
	var transformacion: AudioStream = Sonido.sonidos.get("transformacion")
	comprobar(transformacion != null and transformacion.get_length() < 5.0, "la transformacion esta recortada a su primera parte (menos de 5 s)")
	var aura: AudioStream = Sonido.sonidos.get("aura")
	comprobar(aura is AudioStreamWAV and aura.get_length() > 5.0 and aura.get_length() < 12.0, "el aura es un trozo del zumbido (entre 5 y 12 s), no el clip entero de 15 s")
	var reproductor: AudioStreamPlayer = Sonido.tocar("transformacion")
	comprobar(reproductor != null and reproductor.pitch_scale == 1.0, "a los clips no se les cambia el tono (llevan voces)")
	reproductor.stop()

# --- pantalla: cartel, pausa y revancha ---

func prueba_cartel_tres_paredes() -> void:
	print("H-01 Pantalla: al acabar el punto un cartel dice por que y para quien es")
	var main = await nuevo_partido()
	comprobar(not main.cartel.visible, "en juego no hay cartel")
	empezar_punto(main, 2, 1, false)
	for i in 3:
		main._on_ovillo_toca_pared()
	comprobar(main.cartel.visible, "con la falta sale el cartel")
	comprobar(main.cartel.text.contains("3 PAREDES"), "dice que han sido 3 paredes: " + main.cartel.text.replace("\n", " / "))
	comprobar(main.cartel.text.contains("PUNTO PARA " + main.get_node("Player1").nombre.to_upper()), "y para quien es el punto")
	await espera(3.6)
	comprobar(not main.cartel.visible, "al volver al saque se quita")
	await cerrar(main)

func prueba_cartel_otras_faltas() -> void:
	print("H-02 Pantalla: el cartel del doble toque y el de no tocarla")
	var main = await nuevo_partido()
	empezar_punto(main, 1, 1, true)
	main._on_ovillo_toca_gato(1)
	comprobar(main.cartel.text.contains("DOBLE TOQUE"), "doble toque: " + main.cartel.text.replace("\n", " / "))
	await cerrar(main)
	main = await nuevo_partido()
	empezar_punto(main, 1, 2, false)  # la pelota esta en el campo del 1 y el 1 no la ha tocado
	main.cambiar_de_campo(2)
	comprobar(main.cartel.text.contains("NO LA HA TOCADO"), "se va sin tocarla: " + main.cartel.text.replace("\n", " / "))
	comprobar(main.cartel.text.contains("PUNTO PARA " + main.get_node("Player2").nombre.to_upper()), "punto para el 2")
	await cerrar(main)

func prueba_pausa() -> void:
	print("H-03 Pantalla: con Esc se pausa el partido y con Esc se sigue")
	var main = await nuevo_partido()
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	main._unhandled_input(esc)
	comprobar(get_tree().paused, "con Esc el juego se congela")
	comprobar(main.menu_pausa.visible, "y sale el menu de pausa")
	main.pausar(false)
	comprobar(not get_tree().paused, "al seguir, todo vuelve a moverse")
	comprobar(not main.menu_pausa.visible, "y se quita el menu")
	await cerrar(main)

func prueba_pausa_revancha_y_salir() -> void:
	print("H-06 Pantalla: en la pausa, R y Q acaban con la tecla antes de avisar (al avisar, main cambia de escena y el menu ya no esta)")
	for tecla in [KEY_R, KEY_Q]:
		var main = await nuevo_partido()
		var menu = main.menu_pausa
		main.pausar(true)
		# en vez de cambiar de escena de verdad, quitamos el menu del arbol, que es lo que le pasa al cambiar
		var senal: Signal = menu.revancha
		if tecla == KEY_Q:
			senal = menu.salir
		for conexion in senal.get_connections():
			senal.disconnect(conexion["callable"])
		var avisos: Array[bool] = []
		senal.connect(func():
			avisos.append(menu.get_viewport().is_input_handled())
			main.remove_child(menu))
		# soltar una tecla que nadie usa, para que el viewport olvide la ultima tecla usada
		# (con el raton no vale: el fondo del menu tapa la pantalla y se lo queda)
		var nada := InputEventKey.new()
		nada.keycode = KEY_F24
		nada.pressed = false
		get_viewport().push_input(nada)
		comprobar(not get_viewport().is_input_handled(), "(el viewport empieza sin ninguna tecla usada)")
		var evento := InputEventKey.new()
		evento.keycode = tecla
		evento.pressed = true
		menu._unhandled_input(evento)
		var nombre: String = OS.get_keycode_string(tecla)
		comprobar(avisos.size() == 1, nombre + " avisa a main una vez")
		comprobar(avisos.size() == 1 and avisos[0], nombre + " ya ha marcado la tecla como usada cuando avisa")
		main.add_child(menu)
		main.pausar(false)
		await cerrar(main)

func prueba_final_con_revancha() -> void:
	print("H-04 Pantalla: al acabar el partido se ofrece la revancha")
	var main = await nuevo_partido()
	main.terminar_partido(1)
	var mensaje: String = main.get_node("HUD/Resumen/Mensaje").text
	comprobar(mensaje.contains("REVANCHA"), "dice como pedir la revancha")
	comprobar(mensaje.contains("ESC"), "y como volver a elegir gatos")
	await cerrar(main)

func prueba_mayusculas_con_tilde() -> void:
	print("H-05 Pantalla: las mayusculas con tilde salen enteras (fuente Tildes Gato delante de Press Start 2P)")
	var etiqueta := Label.new()
	add_child(etiqueta)
	var fuente: Font = etiqueta.get_theme_font("font")
	comprobar(fuente is FontVariation, "la fuente del juego es la combinada")
	if fuente is FontVariation:
		var tildes: Font = fuente.base_font
		var tiene_todas: bool = true
		for letra in "ÁÉÍÓÚÜÑ":
			if not tildes.has_char(letra.unicode_at(0)):
				tiene_todas = false
		comprobar(tiene_todas, "la de delante tiene la Á, É, Í, Ó, Ú, Ü y Ñ grandes")
		comprobar(not tildes.has_char("A".unicode_at(0)), "y nada mas: el resto sale de Press Start 2P")
		comprobar(fuente.fallbacks.size() == 1 and fuente.fallbacks[0].has_char("a".unicode_at(0)), "con Press Start 2P de respaldo")
		comprobar(fuente.get_height(16) == fuente.fallbacks[0].get_height(16), "las lineas miden lo mismo que con Press Start 2P sola")
	etiqueta.queue_free()

# --- sensacion de golpe ---

func prueba_golpe_de_fuego_tiembla() -> void:
	print("J-01 Golpes: el de fuego congela un instante y hace temblar la pantalla; el normal no")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	var gato = main.get_node("Player1")
	ovillo.ultimo_gato = null
	ovillo.golpear(gato)
	comprobar(main.temblor == 0.0, "golpe normal: la pantalla no tiembla")
	comprobar(Engine.time_scale == 1.0, "golpe normal (lento): el tiempo sigue igual")
	gato.encender()
	ovillo.tiempo_desde_golpe = 0.5
	ovillo.golpear(gato)
	comprobar(main.temblor > 0.0, "golpe de fuego: la pantalla tiembla")
	comprobar(Engine.time_scale < 1.0, "golpe de fuego: el tiempo se congela un instante")
	await espera(0.6)
	comprobar(Engine.time_scale == 1.0, "enseguida vuelve el tiempo normal")
	comprobar(main.temblor == 0.0 and main.camara.offset == Vector2.ZERO, "y la pantalla vuelve a su sitio")
	await cerrar(main)

func prueba_gato_se_aplasta_al_golpear() -> void:
	print("J-02 Golpes: el gato se aplasta al golpear y vuelve a su forma")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	var gato = main.get_node("Player1")
	var sprite: Sprite2D = gato.get_node("Sprite2D")
	ovillo.ultimo_gato = null
	ovillo.golpear(gato)
	await get_tree().process_frame
	comprobar(not sprite.scale.is_equal_approx(Vector2.ONE), "al golpear cambia de forma: " + str(sprite.scale))
	await espera(0.4)
	comprobar(sprite.scale.is_equal_approx(Vector2.ONE), "y vuelve a su forma")
	await cerrar(main)

func prueba_polvillo_en_la_pared() -> void:
	print("J-03 Golpes: al rebotar en la pared salta polvillo")
	var main = await nuevo_partido()
	var ovillo = main.get_node("Ovillo")
	comprobar(ovillo.polvos == 0, "al empezar no hay polvo")
	# la pelota cerca de la pared de arriba y hacia ella
	ovillo.position = Vector2(300, 90)
	ovillo.sacar(Vector2(0, -1), main.get_node("Player2"))
	await espera(0.3)
	comprobar(ovillo.polvos >= 1, "al chocar con la pared salta polvo")
	await cerrar(main)
