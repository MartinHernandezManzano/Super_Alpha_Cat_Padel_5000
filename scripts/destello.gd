extends Node2D

# estallido blanco de la transformacion: sale en el gato al coger la esfera del dragon.
# empieza como un circulo blanco opaco que tapa al gato (asi no se ve el cambio a dorado,
# como en la serie), crece muy rapido, se vacia por dentro hasta quedarse en un aro y se apaga.
# main lo crea desde codigo; se borra solo al acabar

const DURACION: float = 0.35
const RADIO_INICIAL: float = 8.0
const RADIO_FINAL: float = 90.0
const CELDA: float = 3.0
const BLANCO := Color(1.0, 1.0, 1.0)
const BORDE := Color(1.0, 0.95, 0.6)

var tiempo: float = 0.0

func _ready() -> void:
	# por encima de los gatos, la pelota y la niebla (8), por debajo del pajaro (10)
	z_index = 9

func _process(delta: float) -> void:
	tiempo += delta
	if tiempo >= DURACION:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var avance: float = tiempo / DURACION
	# crece rapido al principio y frena al final
	var radio: float = lerpf(RADIO_INICIAL, RADIO_FINAL, 1.0 - pow(1.0 - avance, 3.0))
	# se va haciendo transparente
	var alfa: float = 1.0 - avance
	# el primer cuarto va relleno; luego se le abre un hueco en el centro y acaba siendo un aro
	var vaciado: float = clampf((avance - 0.25) / 0.75, 0.0, 1.0)
	var hueco: float = radio * vaciado * 0.85
	var n: int = int(radio / CELDA) + 1
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			var punto := Vector2(i, j) * CELDA
			var distancia: float = punto.length()
			if distancia > radio or distancia < hueco:
				continue
			var color: Color = BLANCO
			if distancia > radio - CELDA * 1.5:
				# el borde de fuera, un poco dorado
				color = BORDE
			color.a = alfa
			draw_rect(Rect2(punto - Vector2(CELDA, CELDA) / 2.0, Vector2(CELDA, CELDA)), color)
