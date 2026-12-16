extends Area2D

# bola de fuego: vuela al azar por la pista y el gato que la toca se prende (super saiyan)
# se dibuja como una esfera del dragon de 4 estrellas con un halo dorado que late y destellos,
# para que se vea que es algo bueno que hay que coger (antes era una bola de fuego y parecia peligrosa)
# es un Area2D: detecta cuerpos que la tocan pero no choca con nada
# (la pelota y los gatos la atraviesan). se crea desde codigo, como el pajaro

# avisa a main de que gato la ha cogido, main decide que pasa
signal cogida(jugador: int)

@export var velocidad: float = 240.0
@export var aleteo: float = 220.0       # lo que se mueve de lado a lado mientras vuela (px/s)
@export var duracion: float = 8.0       # segundos en la pista si nadie la coge
const RADIO: float = 12.0
const CELDA: float = 2.0
const NARANJA := Color(1.0, 0.62, 0.12)
const NARANJA_OSCURO := Color(0.75, 0.32, 0.05)
const NARANJA_CLARO := Color(1.0, 0.78, 0.3)
const BRILLO := Color(1.0, 1.0, 0.9)
const ROJO := Color(0.85, 0.08, 0.08)
# estrella de 5 puntas, pixel a pixel (estos van de 1 px, no de 2)
const ESTRELLA = ["..#..", "#####", ".###.", ".#.#."]
# donde va cada estrella (su esquina de arriba a la izquierda, en px desde el centro)
const ESTRELLAS = [Vector2(-6, -5), Vector2(2, -6), Vector2(-5, 2), Vector2(2, 1)]
# zona por la que vuela (un poco dentro de la pista jugable)
const X_MIN: float = 125.0
const X_MAX: float = 835.0
const Y_MIN: float = 75.0
const Y_MAX: float = 405.0

var direccion: Vector2 = Vector2.RIGHT
var tiempo: float = 0.0
var tiempo_giro: float = 0.0     # cuando le toca cambiar de rumbo

func _ready() -> void:
	# capa 0: nadie choca con ella. mascara 1: ve a los gatos (y a la pelota, que se ignora)
	collision_layer = 0
	collision_mask = 1
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = RADIO
	forma.shape = circulo
	add_child(forma)
	body_entered.connect(_on_body_entered)
	# por encima de gatos y pelota, por debajo del pajaro
	z_index = 5
	direccion = Vector2.RIGHT.rotated(randf_range(0.0, TAU))
	tiempo_giro = randf_range(0.2, 0.5)

func _process(delta: float) -> void:
	tiempo += delta
	# cada poco cambia de rumbo, para que vuele "a lo loco"
	tiempo_giro -= delta
	if tiempo_giro <= 0:
		direccion = direccion.rotated(randf_range(-2.0, 2.0))
		tiempo_giro = randf_range(0.2, 0.5)
	# avanza y ademas va de lado a lado, como revoloteando
	var lado: Vector2 = Vector2(-direccion.y, direccion.x)
	position += direccion * velocidad * delta + lado * sin(tiempo * 14.0) * aleteo * delta
	# rebota en los bordes de la pista
	if position.x < X_MIN or position.x > X_MAX:
		direccion.x = -direccion.x
		position.x = clampf(position.x, X_MIN, X_MAX)
	if position.y < Y_MIN or position.y > Y_MAX:
		direccion.y = -direccion.y
		position.y = clampf(position.y, Y_MIN, Y_MAX)
	# los 2 ultimos segundos parpadea para avisar de que se va
	if tiempo > duracion - 2.0:
		visible = int(tiempo * 10.0) % 2 == 0
	if tiempo > duracion:
		queue_free()
	queue_redraw()

func _draw() -> void:
	# halo dorado que late (crece y se aclara un poco, una y otra vez)
	var latido: float = sin(tiempo * 6.0)
	pintar_aro(21.0 + latido * 2.0, 5.0, Color(1.0, 0.85, 0.3, 0.3 + 0.1 * latido))
	pintar_aro(17.0 + latido, 2.0, Color(1.0, 0.95, 0.6, 0.5))
	# la esfera: naranja, con el borde oscuro y la parte de arriba a la izquierda mas clara (la luz)
	var radio: float = 13.0
	for i in range(-7, 8):
		for j in range(-7, 8):
			var punto := Vector2(i, j) * CELDA
			if punto.length() > radio:
				continue
			var color: Color = NARANJA
			if punto.length() > radio * 0.82:
				color = NARANJA_OSCURO
			elif (punto + Vector2(4, 4)).length() < radio * 0.55:
				color = NARANJA_CLARO
			pintar(punto, color)
	# el brillo
	for celda in [Vector2(-3, -4), Vector2(-4, -3), Vector2(-3, -3)]:
		pintar(celda * CELDA, BRILLO)
	# las 4 estrellas rojas
	for donde in ESTRELLAS:
		for fila in ESTRELLA.size():
			for col in 5:
				if ESTRELLA[fila][col] == "#":
					draw_rect(Rect2(donde + Vector2(col, fila), Vector2(1, 1)), ROJO)
	# tres destellos que dan vueltas despacio y parpadean
	for k in 3:
		var angulo: float = tiempo * 1.2 + k * TAU / 3.0
		var donde: Vector2 = Vector2(cos(angulo), sin(angulo)) * 22.0
		var largo: int = 1 + (int(tiempo * 6.0) + k) % 2
		pintar_destello(donde.snapped(Vector2(CELDA, CELDA)), largo)

func pintar(centro: Vector2, color: Color) -> void:
	# un cuadradito de 2x2 centrado en ese punto
	draw_rect(Rect2(centro - Vector2(CELDA, CELDA) / 2.0, Vector2(CELDA, CELDA)), color)

func pintar_aro(radio: float, grosor: float, color: Color) -> void:
	# anillo hecho de cuadraditos
	var n: int = int(radio / CELDA) + 1
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			var distancia: float = (Vector2(i, j) * CELDA).length()
			if distancia > radio - grosor and distancia <= radio:
				pintar(Vector2(i, j) * CELDA, color)

func pintar_destello(centro: Vector2, largo: int) -> void:
	# chispa de 4 puntas que se va apagando hacia fuera
	pintar(centro, Color(1, 1, 1))
	for k in range(1, largo + 1):
		var alfa: float = 1.0 - float(k) / (largo + 1)
		for lado in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			pintar(centro + lado * k * CELDA, Color(1.0, 0.97, 0.7, alfa))

func _on_body_entered(cuerpo: Node) -> void:
	# la pelota la atraviesa sin mas, solo cuentan los gatos
	if not cuerpo.is_in_group("gatos"):
		return
	# si dos gatos la tocan en el mismo frame, solo se la lleva el primero
	if is_queued_for_deletion():
		return
	cogida.emit(cuerpo.jugador)
	queue_free()
