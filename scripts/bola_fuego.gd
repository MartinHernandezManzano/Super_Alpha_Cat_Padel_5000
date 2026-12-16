extends Area2D

# bola de fuego: vuela al azar por la pista y el gato que la toca se prende
# es un Area2D: detecta cuerpos que la tocan pero no choca con nada
# (la pelota y los gatos la atraviesan). se crea desde codigo, como el pajaro

# avisa a main de que gato la ha cogido, main decide que pasa
signal cogida(jugador: int)

const Llamas = preload("res://scripts/llamas.gd")

@export var velocidad: float = 240.0
@export var aleteo: float = 220.0       # lo que se mueve de lado a lado mientras vuela (px/s)
@export var duracion: float = 8.0       # segundos en la pista si nadie la coge
const RADIO: float = 12.0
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
	# sus llamas, que suben un poco
	var llamas: CPUParticles2D = Llamas.new()
	llamas.emission_sphere_radius = RADIO * 0.7
	llamas.gravity = Vector2(0, -60)
	llamas.show_behind_parent = true
	add_child(llamas)
	llamas.emitting = true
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
	# bola pixel art: cuadraditos de 3 px, blanca en el centro y roja por fuera
	# late un poco para que parezca viva
	var radio: float = RADIO + sin(tiempo * 12.0) * 1.5
	var celda: float = 3.0
	var n: int = int(radio / celda) + 1
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			var centro := Vector2(i, j) * celda
			var distancia: float = centro.length() / radio
			if distancia > 1.0:
				continue
			var color := Color(0.85, 0.15, 0.1)
			if distancia < 0.35:
				color = Color(1.0, 1.0, 0.8)
			elif distancia < 0.6:
				color = Color(1.0, 0.85, 0.2)
			elif distancia < 0.85:
				color = Color(1.0, 0.45, 0.1)
			draw_rect(Rect2(centro - Vector2(celda, celda) / 2.0, Vector2(celda, celda)), color)

func _on_body_entered(cuerpo: Node) -> void:
	# la pelota la atraviesa sin mas, solo cuentan los gatos
	if not cuerpo.is_in_group("gatos"):
		return
	# si dos gatos la tocan en el mismo frame, solo se la lleva el primero
	if is_queued_for_deletion():
		return
	cogida.emit(cuerpo.jugador)
	queue_free()
