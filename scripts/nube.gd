extends Node2D

# nube de niebla que cruza la pista de izquierda a derecha
# no tapa nada: con la mezcla "multiplicar" lo que queda debajo se ve igual pero mas oscuro
# se dibuja a cuadraditos de 4 px, con el borde a cuadros (tramado) para que quede pixel art

const CELDA: float = 4.0
# color por el que se multiplica lo de debajo: 1 = no cambia, mas bajo = mas oscuro
const COLOR_CENTRO := Color(0.68, 0.7, 0.75)
const COLOR_BORDE := Color(0.84, 0.85, 0.88)

var velocidad: float = 30.0
# la forma: unas cuantas bolas que se solapan (centro y radio de cada una)
var bolas: Array = []
var ancho: float = 0.0

func _init() -> void:
	# multiplicar: el color de la nube multiplica al de lo que hay debajo
	var mezcla := CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	material = mezcla
	# encima de la pelota, los gatos y la bola de fuego, debajo del pajaro
	z_index = 8
	velocidad = randf_range(20.0, 45.0)
	# entre 3 y 6 bolas en fila, unas mas grandes que otras
	var x: float = 0.0
	for i in randi_range(3, 6):
		var radio: float = randf_range(28.0, 60.0)
		bolas.append({"centro": Vector2(x, randf_range(-15.0, 15.0)), "radio": radio})
		x += radio * randf_range(0.8, 1.2)
	ancho = x + 60.0
	# empieza fuera, por la izquierda, a una altura al azar
	position = Vector2(-ancho - 20.0, randf_range(60.0, 420.0))

func _process(delta: float) -> void:
	position.x += velocidad * delta
	if position.x > 960.0 + 80.0:
		queue_free()

func _draw() -> void:
	# recorre una rejilla de celdas y pinta las que caen dentro de alguna bola
	var y: float = -80.0
	while y < 80.0:
		var x: float = -80.0
		while x < ancho:
			var cerca: float = distancia_a_la_nube(Vector2(x, y) + Vector2(CELDA, CELDA) / 2.0)
			if cerca < 0.7:
				draw_rect(Rect2(x, y, CELDA, CELDA), COLOR_CENTRO)
			elif cerca < 1.0:
				# borde: a cuadros, una celda si y otra no
				var cuadro: int = (int(x / CELDA) + int(y / CELDA)) % 2
				if cuadro == 0:
					draw_rect(Rect2(x, y, CELDA, CELDA), COLOR_BORDE)
			x += CELDA
		y += CELDA

func distancia_a_la_nube(punto: Vector2) -> float:
	# 0 = en el centro de una bola, 1 = justo en su borde, mas de 1 = fuera
	var minima: float = 99.0
	for bola in bolas:
		var d: float = punto.distance_to(bola["centro"]) / bola["radio"]
		if d < minima:
			minima = d
	return minima
