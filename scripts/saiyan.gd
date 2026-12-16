extends Node2D

# pelo de super saiyan y ojos de anime (blancos con el iris verde), pintados encima del sprite del gato
# todos los gatos salen de la misma plantilla de 32x32 ampliada x2, asi que
# los ojos caen siempre en el mismo sitio y el pelo encaja en todos
# se trabaja en celdas de 2 px (un pixel del dibujo original)
# el estilo sale del pixel art de goku: contorno marron, sombra naranja, amarillo y brillos casi blancos

const CELDA: float = 2.0
const PELO_CONTORNO := Color(0.45, 0.24, 0.05)
const PELO_SOMBRA := Color(0.96, 0.58, 0.06)
const PELO := Color(1.0, 0.86, 0.1)
const PELO_BRILLO := Color(1.0, 0.98, 0.75)
const OJO_BLANCO := Color(1.0, 1.0, 1.0)
const IRIS := Color(0.25, 0.78, 0.5)
const IRIS_OSCURO := Color(0.08, 0.45, 0.32)
const PARPADO := Color(0.12, 0.08, 0.06)

# mechones del pelo: salen de "base", se doblan hacia "curva" y acaban en "punta"
# (una curva de bezier, como las de los programas de dibujo). "ancho" es medio grosor en la base
# coordenadas de la plantilla 32x32. van en orden: los primeros quedan detras
const MECHONES = [
	{"base": Vector2(13, 4), "curva": Vector2(11, -5), "punta": Vector2(6, -12), "ancho": 2.5},    # dos finos de detras, entre los gordos
	{"base": Vector2(20, 4), "curva": Vector2(23, -5), "punta": Vector2(26, -11), "ancho": 2.5},
	{"base": Vector2(16, 6), "curva": Vector2(19, -4), "punta": Vector2(13, -13), "ancho": 6.0},   # el del centro, el mas alto
	{"base": Vector2(10, 6), "curva": Vector2(9, -3), "punta": Vector2(0, -9), "ancho": 5.5},      # arriba izquierda
	{"base": Vector2(22, 6), "curva": Vector2(24, -3), "punta": Vector2(32, -8), "ancho": 5.5},    # arriba derecha
	{"base": Vector2(6, 8), "curva": Vector2(2, 3), "punta": Vector2(-5, 1), "ancho": 4.5},        # izquierda
	{"base": Vector2(26, 8), "curva": Vector2(30, 3), "punta": Vector2(37, 1), "ancho": 4.5},      # derecha
	{"base": Vector2(4, 11), "curva": Vector2(-1, 12), "punta": Vector2(-3, 8), "ancho": 3.5},     # abajo izquierda
	{"base": Vector2(28, 11), "curva": Vector2(33, 12), "punta": Vector2(35, 8), "ancho": 3.5},    # abajo derecha
	{"mata": true},                                                                                 # la mata que tapa la cabeza
	{"base": Vector2(14, 7), "curva": Vector2(20, 11), "punta": Vector2(13, 14), "ancho": 2.5},    # el mechon que cae por la frente, como el de goku
]

# los mechones que llevan el brillo largo por el medio (los de arriba)
const CON_BRILLO = [2, 3, 4, 5, 6]

# el pelo se calcula una sola vez para todos los gatos: una variable "static" es de la clase,
# no de cada gato (como un static de java)
static var duenos: Dictionary = {}     # celda -> numero del mechon que se ve en ella
static var brillos: Dictionary = {}    # celdas con brillo

func _ready() -> void:
	if duenos.is_empty():
		calcular_pelo()

static func calcular_pelo() -> void:
	for i in MECHONES.size():
		var mechon: Dictionary = MECHONES[i]
		if mechon.has("mata"):
			# mata de pelo: media elipse encima de la cabeza (tapa tambien las orejas)
			for fila in range(1, 11):
				for col in range(1, 31):
					var dx: float = (col + 0.5 - 16.0) / 14.5
					var dy: float = (fila + 0.5 - 9.0) / 8.0
					if dx * dx + dy * dy <= 1.0:
						duenos[Vector2i(col, fila)] = i
			# un brillo pequeño arriba a la izquierda
			for celda in [Vector2i(9, 4), Vector2i(10, 4), Vector2i(10, 3), Vector2i(11, 3), Vector2i(9, 5)]:
				brillos[celda] = true
			continue
		# mechon: se recorre la curva en pasos y se marcan las celdas que caen cerca
		var pasos: int = 40
		for paso in pasos + 1:
			var t: float = float(paso) / pasos
			var punto: Vector2 = bezier(mechon["base"], mechon["curva"], mechon["punta"], t)
			# se va afilando hasta acabar en una celda (con el pow < 1 aguanta gordo y se afila al final)
			var radio: float = mechon["ancho"] * pow(1.0 - t, 0.55) + 0.4
			for fila in range(int(punto.y - radio) - 1, int(punto.y + radio) + 2):
				for col in range(int(punto.x - radio) - 1, int(punto.x + radio) + 2):
					var distancia: float = Vector2(col + 0.5, fila + 0.5).distance_to(punto)
					if distancia <= radio:
						duenos[Vector2i(col, fila)] = i
						# brillo: una raya fina por el centro del mechon, en su primera mitad
						if i in CON_BRILLO and t > 0.1 and t < 0.5 and distancia < 1.1:
							brillos[Vector2i(col, fila)] = true

static func bezier(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
	# curva de bezier de 3 puntos: pasa por a y por c, y b la dobla
	var ab: Vector2 = a.lerp(b, t)
	var bc: Vector2 = b.lerp(c, t)
	return ab.lerp(bc, t)

func _draw() -> void:
	for celda in duenos:
		pintar(celda.x, celda.y, color_pelo(celda))
	pintar_ojo(8)
	pintar_ojo(20)
	# cejas: rubias como el pelo (en el anime tambien cambian), de enfadado,
	# mas altas por fuera y bajando hacia el centro de la cara
	pintar(8, 14, PELO_SOMBRA)
	pintar(9, 14, PELO_SOMBRA)
	pintar(10, 15, PELO_SOMBRA)
	pintar(11, 15, PELO_SOMBRA)
	pintar(20, 15, PELO_SOMBRA)
	pintar(21, 15, PELO_SOMBRA)
	pintar(22, 14, PELO_SOMBRA)
	pintar(23, 14, PELO_SOMBRA)

func color_pelo(celda: Vector2i) -> Color:
	var dueno: int = duenos[celda]
	var es_mata: bool = MECHONES[dueno].has("mata")
	var sombra: bool = false
	for vecina in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if not duenos.has(celda + vecina):
			# borde de fuera del pelo
			return PELO_CONTORNO
		var otro: int = duenos[celda + vecina]
		if not es_mata and otro < dueno:
			# este mechon esta delante del de al lado: raya marron que los separa
			return PELO_CONTORNO
	# la luz viene de arriba a la izquierda: lo que esta pegado al borde por abajo o por la derecha va en sombra
	for vecina in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		if not duenos.has(celda + vecina * 2) or not duenos.has(celda + vecina):
			sombra = true
	if sombra:
		return PELO_SOMBRA
	if brillos.has(celda):
		return PELO_BRILLO
	return PELO

func pintar_ojo(col: int) -> void:
	# ojo de anime: parpado oscuro arriba, blanco, y el iris verde en el centro
	for x in range(col, col + 4):
		pintar(x, 16, PARPADO)
		pintar(x, 17, OJO_BLANCO)
		pintar(x, 18, OJO_BLANCO)
	# abajo es mas estrecho, para que tenga forma de almendra
	pintar(col + 1, 19, OJO_BLANCO)
	pintar(col + 2, 19, OJO_BLANCO)
	# iris de 2x2 con la parte de arriba mas oscura (le hace sombra el parpado)
	pintar(col + 1, 17, IRIS_OSCURO)
	pintar(col + 2, 17, IRIS_OSCURO)
	pintar(col + 1, 18, IRIS)
	pintar(col + 2, 18, IRIS)

func pintar(col: int, fila: int, color: Color) -> void:
	# de la plantilla (0..31) a coordenadas del gato (el sprite va centrado: -32..32)
	draw_rect(Rect2(col * CELDA - 32.0, fila * CELDA - 32.0, CELDA, CELDA), color)
