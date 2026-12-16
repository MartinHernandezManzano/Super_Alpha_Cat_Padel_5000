extends Node2D

# gorrion que cruza la pista de lado a lado (no choca con nada: no tiene colision)
# main distrae a los gatos mientras esta en pantalla, asi que su velocidad marca
# cuanto dura la distraccion: 1060 px a 700 px/s = 1.5 s

@export var velocidad: float = 700.0
var direccion: int = 1        # 1 = hacia la derecha, -1 = hacia la izquierda
var tiempo: float = 0.0
var y_base: float = 0.0
var sprite: Sprite2D

func _ready() -> void:
	# por encima de la pista, los gatos y la pelota (el marcador va aparte, siempre encima)
	z_index = 10
	sprite = Sprite2D.new()
	# load y no preload: si el png aun no esta importado, el resto del juego compila igual
	# (el pajaro solo saldria invisible y con un aviso en la consola)
	sprite.texture = load("res://assets/sprites/pajaro.png")
	sprite.hframes = 2  # la imagen tiene 2 fotogramas: alas arriba y alas abajo
	add_child(sprite)
	# entra por un lado al azar y a una altura al azar
	if randi_range(0, 1) == 0:
		direccion = 1
		position.x = -40.0
	else:
		direccion = -1
		position.x = 1000.0
	y_base = randf_range(70.0, 410.0)
	position.y = y_base
	# el dibujo mira a la derecha, si va a la izquierda le damos la vuelta
	sprite.flip_h = direccion == -1

func _process(delta: float) -> void:
	tiempo += delta
	position.x += velocidad * direccion * delta
	# sube y baja un poco, como cuando aletea
	position.y = y_base + sin(tiempo * 5.0) * 8.0
	# cambia de fotograma cada 0.12 segundos
	sprite.frame = int(tiempo / 0.12) % 2
	# cuando sale por el otro lado, se borra
	if position.x < -60.0 or position.x > 1020.0:
		queue_free()
