extends CharacterBody2D

# señal propia: avisa de que el jugador quiere sacar
signal interact_requested(jugador: int)

const Saiyan = preload("res://scripts/saiyan.gd")
const AuraKi = preload("res://scripts/aura_ki.gd")

# numero de jugador: 1 usa teclas p1_..., 2 usa teclas p2_...
@export var jugador: int = 1
# sprite del gato, si se deja vacio usa el que trae la escena
@export var textura: Texture2D
# nombre del gato para los mensajes y el marcador
@export var nombre: String = "Miguel"
@export var velocidad: float = 340.0
# dash: acelerón corto en la direccion en la que se mueve
@export var velocidad_dash: float = 900.0
@export var duracion_dash: float = 0.1
var tiempo_dash: float = 0.0          # lo que queda de dash, 0 = no esta en dash
var direccion_dash: Vector2 = Vector2.ZERO
# estamina: el dash gasta, se recupera sola (mas rapido si estas quieto)
@export var estamina_max: float = 100.0
@export var coste_dash: float = 60.0
@export var recuperacion_quieto: float = 40.0    # por segundo
@export var recuperacion_moviendo: float = 12.0  # por segundo
var estamina: float = 100.0
# dormido: si intenta un dash sin estamina se queda frito un rato
@export var duracion_sueno: float = 1.0
var tiempo_sueno: float = 0.0   # lo que le queda de siesta, 0 = despierto
# ultima direccion de cada eje, para saber que tecla se pulso primero
var eje_x: int = 0
var eje_y: int = 0
var textura_dormido: Texture2D
# distraido: mientras el pajaro cruza la pista los controles van al reves
var distraido: bool = false
var textura_distraido: Texture2D
# prendido: tras coger la bola de fuego, sus siguientes golpes salen al doble
# y mientras tanto se pone en modo super saiyan: pelo dorado, ojos de anime y aura de ki
@export var golpes_por_fuego: int = 2
var golpes_fuego: int = 0       # los que le quedan, 0 = no esta prendido
var saiyan: Node2D              # pelo y ojos, encima del sprite
var aura: Node2D                # aura de ki, detras del sprite
var zumbido: AudioStreamPlayer  # el zumbido del aura, en bucle mientras es super saiyan
var voz: AudioStreamPlayer      # la transformacion (dura 12 s: hay que poder cortarla si se le pasa antes)
# las caras del gato en dorado, para el super saiyan (se preparan al elegir gato)
var textura_dorada: Texture2D
var textura_dorada_dormido: Texture2D
var textura_dorada_distraido: Texture2D
var tween_zumbido: Tween
# hielo: arranca casi normal, pero al girar derrapa y al frenar o dar la vuelta resbala
var en_hielo: bool = false
@export var arranque_hielo: float = 2500.0  # lo que gana por segundo al acelerar hacia donde va
@export var agarre_hielo: float = 1000.0    # lo que pierde por segundo al frenar o derrapar, mas bajo = resbala mas
# aplastar y estirar: la animacion que lo deforma y lo devuelve a su forma
var tween_forma: Tween

func _ready() -> void:
	# si le hemos puesto otra textura desde el inspector la cargamos
	if textura:
		$Sprite2D.texture = textura
	else:
		# sin textura en el inspector nos quedamos con la de la escena
		textura = $Sprite2D.texture
	$Barra.max_value = estamina_max
	# modo super saiyan, escondido hasta que coja la bola de fuego
	aura = AuraKi.new()
	add_child(aura)
	# la primera hija se pinta la primera: asi el aura queda por detras del sprite
	move_child(aura, 0)
	saiyan = Saiyan.new()
	add_child(saiyan)
	# por si nadie llama a poner_gato (main si lo llama, con las tres caras)
	textura_dorada = Saiyan.dorar(textura)
	saiyan.poner_silueta(textura)
	# reproductor propio para el zumbido (los de Sonido van por turnos y lo cortarian)
	zumbido = AudioStreamPlayer.new()
	zumbido.stream = Sonido.sonidos.get("aura")
	zumbido.volume_db = -9.0
	add_child(zumbido)
	voz = AudioStreamPlayer.new()
	voz.stream = Sonido.sonidos.get("transformacion")
	add_child(voz)
	poner_saiyan(false)
	reiniciar()

func _physics_process(delta: float) -> void:
	if tiempo_sueno > 0:
		# dormido: no se mueve, pero sigue ahi y el ovillo puede rebotar en el
		tiempo_sueno -= delta
		velocity = Vector2.ZERO
		if tiempo_sueno <= 0:
			despertar()
		return
	if tiempo_dash > 0:
		# durante el dash va recto y rapido, ignora las teclas
		tiempo_dash -= delta
		velocity = direccion_dash * velocidad_dash
	else:
		var direccion := leer_direccion()
		velocity = calcular_velocidad(direccion, delta)
		# recupera estamina, poco si se mueve y mucho si esta quieto
		var recupera: float = recuperacion_moviendo
		if direccion == Vector2.ZERO:
			recupera = recuperacion_quieto
		estamina = min(estamina + recupera * delta, estamina_max)
	actualizar_barra()
	move_and_slide()
	# si al moverse el gato ha chocado con el ovillo, se lo dice al ovillo
	for i in get_slide_collision_count():
		var otro = get_slide_collision(i).get_collider()
		if otro.is_in_group("ovillo"):
			otro.golpear(self)

func _unhandled_input(event: InputEvent) -> void:
	# cada jugador saca con su propia tecla
	if event.is_action_pressed("p" + str(jugador) + "_saque"):
		interact_requested.emit(jugador)

func poner_gato(nueva_textura: Texture2D, nuevo_nombre: String, nueva_textura_dormido: Texture2D, nueva_textura_distraido: Texture2D) -> void:
	# cambia el aspecto, el nombre y las caras de dormido y distraido del gato
	textura = nueva_textura
	nombre = nuevo_nombre
	textura_dormido = nueva_textura_dormido
	textura_distraido = nueva_textura_distraido
	textura_dorada = Saiyan.dorar(textura)
	textura_dorada_dormido = Saiyan.dorar(textura_dormido)
	textura_dorada_distraido = Saiyan.dorar(textura_distraido)
	saiyan.poner_silueta(textura)
	poner_cara()

func calcular_velocidad(direccion: Vector2, delta: float) -> Vector2:
	# a la que quiere ir el jugador
	var objetivo: Vector2 = direccion * velocidad
	if not en_hielo:
		# suelo normal: cambia de direccion al instante
		return objetivo
	if direccion == Vector2.ZERO:
		# hielo sin teclas: resbala hasta pararse
		return velocity.move_toward(Vector2.ZERO, agarre_hielo * delta)
	# partimos la velocidad en dos: lo que va hacia donde quiere ir (adelante) y lo que va de lado
	var adelante: float = velocity.dot(direccion)
	var de_lado: Vector2 = velocity - direccion * adelante
	if adelante < 0:
		# va justo al reves: primero frena despacio, resbalando
		adelante = minf(adelante + agarre_hielo * delta, 0.0)
	elif adelante < velocidad:
		# arrancar o acelerar hacia donde va: rapido, casi como en suelo normal
		adelante = minf(adelante + arranque_hielo * delta, velocidad)
	else:
		# va mas rapido de lo normal (despues de un dash): pierde la velocidad despacio
		adelante = maxf(adelante - agarre_hielo * delta, velocidad)
	# lo que iba de lado se pierde despacio: asi derrapa al girar
	de_lado = de_lado.move_toward(Vector2.ZERO, agarre_hielo * delta)
	return direccion * adelante + de_lado

func leer_direccion() -> Vector2:
	# monta el nombre de las acciones segun el jugador, ej: "p2_arriba"
	var p := "p" + str(jugador) + "_"
	# cada eje por separado para que mande la primera tecla pulsada
	eje_x = leer_eje(eje_x, p + "izquierda", p + "derecha")
	eje_y = leer_eje(eje_y, p + "arriba", p + "abajo")
	# normalized para que en diagonal no vaya mas rapido
	var direccion: Vector2 = Vector2(eje_x, eje_y).normalized()
	# con el pajaro delante se lia: todo al reves
	if distraido:
		direccion = -direccion
	return direccion

func leer_eje(actual: int, tecla_menos: String, tecla_mas: String) -> int:
	# devuelve -1, 0 o 1 para un eje (izquierda/derecha o arriba/abajo)
	var menos := Input.is_action_pressed(tecla_menos)
	var mas := Input.is_action_pressed(tecla_mas)
	if menos and mas:
		# las dos a la vez: sigue la que ya estaba pulsada antes
		if actual != 0:
			return actual
		return -1  # pulsadas en el mismo instante, gana cualquiera
	if menos:
		return -1
	if mas:
		return 1
	return 0

func dash() -> bool:
	# devuelve true si ha hecho el dash, false si no (quieto, ya en dash o dormido)
	if tiempo_sueno > 0:
		return false
	var direccion := leer_direccion()
	if direccion == Vector2.ZERO or tiempo_dash > 0:
		return false
	# sin estamina suficiente no hay dash: se queda dormido
	if estamina < coste_dash:
		dormir()
		return false
	estamina -= coste_dash
	direccion_dash = direccion.normalized()
	tiempo_dash = duracion_dash
	Sonido.tocar("dash")
	# se estira hacia donde sale disparado
	if absf(direccion_dash.x) > absf(direccion_dash.y):
		cambiar_forma(Vector2(1.3, 0.8))
	else:
		cambiar_forma(Vector2(0.8, 1.3))
	return true

func reiniciar() -> void:
	# despierto, sin distraer, estamina llena y sin dash, se llama al empezar cada punto
	tiempo_dash = 0.0
	distraido = false
	# parado: en hielo no puede arrastrar el resbalon del punto anterior
	velocity = Vector2.ZERO
	despertar()

func dormir() -> void:
	tiempo_sueno = duracion_sueno
	tiempo_dash = 0.0
	estamina = 0.0
	poner_cara()
	actualizar_barra()
	Sonido.tocar("siesta")
	print("jugador ", jugador, " se ha dormido")

func despertar() -> void:
	# se levanta descansado (y con la cara que toque)
	tiempo_sueno = 0.0
	estamina = estamina_max
	poner_cara()
	actualizar_barra()

func distraer(si: bool) -> void:
	# main lo llama cuando entra y cuando se va el pajaro
	distraido = si
	poner_cara()

func encender() -> void:
	# main lo llama cuando el gato coge la bola de fuego
	golpes_fuego = golpes_por_fuego
	voz.volume_db = 0.0
	voz.play()
	poner_saiyan(true)
	print("jugador ", jugador, " se ha puesto super saiyan")

func gastar_golpe_fuego() -> bool:
	# la pelota lo llama al recibir un golpe: true si este golpe va con fuego
	if golpes_fuego <= 0:
		return false
	golpes_fuego -= 1
	if golpes_fuego == 0:
		poner_saiyan(false)
	return true

func dar_golpe(direccion: Vector2) -> void:
	# la pelota lo llama cuando el gato le pega: se aplasta contra ella
	if absf(direccion.x) > absf(direccion.y):
		cambiar_forma(Vector2(0.75, 1.25))
	else:
		cambiar_forma(Vector2(1.25, 0.75))

func cambiar_forma(escala: Vector2) -> void:
	# se deforma de golpe y vuelve a su forma con un rebotito (TRANS_BACK se pasa un poco y vuelve)
	# un tween lleva una propiedad de un valor a otro en el tiempo que le digas
	if tween_forma:
		tween_forma.kill()
	$Sprite2D.scale = escala
	saiyan.scale = escala
	# set_parallel: las dos animaciones a la vez, no una detras de otra
	tween_forma = create_tween().set_parallel()
	tween_forma.tween_property($Sprite2D, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween_forma.tween_property(saiyan, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func poner_saiyan(si: bool) -> void:
	saiyan.visible = si
	aura.visible = si
	poner_cara()
	if tween_zumbido:
		tween_zumbido.kill()
	if si:
		zumbido.volume_db = -9.0
		if not zumbido.playing:
			zumbido.play()
	elif zumbido.playing or voz.playing:
		# el aura y la transformacion se apagan poco a poco (bajando el volumen) y luego se paran
		tween_zumbido = create_tween().set_parallel()
		tween_zumbido.tween_property(zumbido, "volume_db", -40.0, 0.4)
		tween_zumbido.tween_property(voz, "volume_db", -40.0, 0.4)
		tween_zumbido.chain().tween_callback(zumbido.stop)
		tween_zumbido.tween_callback(voz.stop)

func poner_cara() -> void:
	# dormido manda sobre distraido, y si no, su cara normal. en super saiyan, las mismas pero doradas
	var dorado: bool = golpes_fuego > 0 and textura_dorada != null
	if tiempo_sueno > 0 and textura_dormido:
		if dorado:
			$Sprite2D.texture = textura_dorada_dormido
		else:
			$Sprite2D.texture = textura_dormido
	elif distraido and textura_distraido:
		if dorado:
			$Sprite2D.texture = textura_dorada_distraido
		else:
			$Sprite2D.texture = textura_distraido
	else:
		if dorado:
			$Sprite2D.texture = textura_dorada
		else:
			$Sprite2D.texture = textura

func actualizar_barra() -> void:
	$Barra.value = estamina
	# solo se ve si no esta llena
	$Barra.visible = estamina < estamina_max
	# verde si puede hacer dash, roja si el siguiente dash le dormiria
	if estamina >= coste_dash:
		$Barra.modulate = Color(0.4, 1.0, 0.4)
	else:
		$Barra.modulate = Color(1.0, 0.35, 0.35)
