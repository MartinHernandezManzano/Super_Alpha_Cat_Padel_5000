extends Node2D

# super saiyan: el gato entero se vuelve dorado (dorar) y le salen tres mechones de punta
# que nacen de su propio pelo, sin raya entre el mechon y la cabeza. ademas ojos de anime
# (blancos con el iris verde) y cejas de enfadado, pintados encima del sprite
# todos los gatos salen de la misma plantilla de 32x32 ampliada x2, asi que
# los ojos caen siempre en el mismo sitio y los mechones encajan en todos
# se trabaja en celdas de 2 px (un pixel del dibujo original)
# colores del pixel art de goku: contorno marron, sombra naranja, amarillo y claro

const CELDA: float = 2.0
const PELO_CONTORNO := Color(0.45, 0.24, 0.05)
const PELO_SOMBRA := Color(0.96, 0.58, 0.06)
const PELO := Color(1.0, 0.86, 0.1)
const PELO_CLARO := Color(1.0, 0.94, 0.5)
const OJO_BLANCO := Color(1.0, 1.0, 1.0)
const IRIS := Color(0.25, 0.78, 0.5)
const IRIS_OSCURO := Color(0.08, 0.45, 0.32)
const PARPADO := Color(0.12, 0.08, 0.06)

# mechones: salen de "base", se doblan hacia "curva" y acaban en "punta"
# (una curva de bezier, como las de los programas de dibujo). "ancho" es medio grosor en la base
# coordenadas de la plantilla 32x32: la cabeza empieza en la fila 7 y las orejas acaban en la 2
# van en orden: los primeros quedan detras
const MECHONES = [
	{"base": Vector2(20, 8), "curva": Vector2(22, 3), "punta": Vector2(23, -2), "ancho": 2.6},   # derecha
	{"base": Vector2(12, 8), "curva": Vector2(10, 3), "punta": Vector2(8, -1), "ancho": 2.8},    # izquierda
	{"base": Vector2(16, 8), "curva": Vector2(17, 2), "punta": Vector2(14, -5), "ancho": 3.2},   # el del centro, el mas alto
]
# por encima de esta fila los mechones se separan con una raya; por debajo se funden con la cabeza
const FILA_CABEZA: int = 7

# celda -> numero del mechon que se ve en ella. es igual para todos los gatos, asi que se calcula
# una sola vez: una variable "static" es de la clase, no de cada gato (como un static de java)
static var mechones: Dictionary = {}

var colores: Dictionary = {}    # celda -> color de los mechones de este gato

func _ready() -> void:
	if colores.is_empty():
		poner_silueta(null)

static func calcular_mechones() -> void:
	for i in MECHONES.size():
		var mechon: Dictionary = MECHONES[i]
		# se recorre la curva en pasos y se marcan las celdas que caen cerca
		var pasos: int = 40
		for paso in pasos + 1:
			var t: float = float(paso) / pasos
			var punto: Vector2 = bezier(mechon["base"], mechon["curva"], mechon["punta"], t)
			# se va afilando hasta acabar en una celda (con el pow < 1 aguanta gordo y se afila al final)
			var radio: float = mechon["ancho"] * pow(1.0 - t, 0.6) + 0.4
			for fila in range(int(punto.y - radio) - 1, int(punto.y + radio) + 2):
				for col in range(int(punto.x - radio) - 1, int(punto.x + radio) + 2):
					if Vector2(col + 0.5, fila + 0.5).distance_to(punto) <= radio:
						mechones[Vector2i(col, fila)] = i

static func bezier(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
	# curva de bezier de 3 puntos: pasa por a y por c, y b la dobla
	var ab: Vector2 = a.lerp(b, t)
	var bc: Vector2 = b.lerp(c, t)
	return ab.lerp(bc, t)

static func leer_celdas(textura: Texture2D) -> Dictionary:
	# las celdas que tienen algo pintado en el sprite: celda -> su color
	var celdas: Dictionary = {}
	if textura == null:
		return celdas
	var imagen: Image = textura.get_image()
	if imagen.is_compressed():
		imagen.decompress()
	for fila in 32:
		for col in 32:
			var color: Color = imagen.get_pixel(col * 2, fila * 2)
			if color.a > 0.5:
				celdas[Vector2i(col, fila)] = color
	return celdas

static func es_rosa(color: Color) -> bool:
	# lo de dentro de las orejas, la nariz y los coloretes: se quedan rosas
	return color.r > 0.6 and color.r - color.g > 0.15 and color.b > color.g

static func dorar(textura: Texture2D) -> Texture2D:
	# devuelve el mismo gato pero dorado: cada color pasa a un tono de oro segun lo claro
	# u oscuro que sea comparado con el pelo del gato (asi funciona igual con uma, que es negra)
	if mechones.is_empty():
		calcular_mechones()
	var celdas: Dictionary = leer_celdas(textura)
	# el color del pelo: el que mas se repite en la frente
	var cuenta: Dictionary = {}
	for fila in range(8, 13):
		for col in range(6, 26):
			var celda := Vector2i(col, fila)
			if celdas.has(celda) and not es_rosa(celdas[celda]):
				var clave: String = celdas[celda].to_html()
				cuenta[clave] = cuenta.get(clave, 0) + 1
	var pelo: String = ""
	for clave in cuenta:
		if pelo == "" or cuenta[clave] > cuenta[pelo]:
			pelo = clave
	var luz_pelo: float = 0.5
	if pelo != "":
		luz_pelo = Color.html(pelo).get_luminance()
	var imagen := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for celda in celdas:
		var color: Color = celdas[celda]
		var nuevo: Color = PELO
		var luz: float = color.get_luminance()
		if es_rosa(color):
			nuevo = color
		elif es_borde(celda, celdas) or luz < luz_pelo * 0.45:
			# el borde y lo muy oscuro (boca, rayas de la cara) va marron
			nuevo = PELO_CONTORNO
		elif luz < luz_pelo - 0.06:
			# las rayas del pelo, en naranja
			nuevo = PELO_SOMBRA
		elif luz > luz_pelo + 0.12:
			# lo claro (el morro, el pecho) en amarillo claro
			nuevo = PELO_CLARO
		imagen.fill_rect(Rect2i(celda.x * 2, celda.y * 2, 2, 2), nuevo)
	return ImageTexture.create_from_image(imagen)

static func es_borde(celda: Vector2i, celdas: Dictionary) -> bool:
	# borde de fuera del gato: al lado no hay ni gato ni mechon
	for vecina in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if not celdas.has(celda + vecina) and not mechones.has(celda + vecina):
			return true
	return false

func poner_silueta(textura: Texture2D) -> void:
	# gato.gd la llama al elegir gato: los mechones solo llevan raya donde dan con el aire,
	# no donde se juntan con la cabeza, y para eso hay que saber donde esta la cabeza
	if mechones.is_empty():
		calcular_mechones()
	var celdas: Dictionary = leer_celdas(textura)
	colores.clear()
	for celda in mechones:
		var dueno: int = mechones[celda]
		var color: Color = PELO
		for vecina in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var otra: Vector2i = celda + vecina
			if not mechones.has(otra) and not celdas.has(otra):
				# da con el aire: contorno
				color = PELO_CONTORNO
			elif mechones.has(otra) and mechones[otra] < dueno and celda.y < FILA_CABEZA:
				# arriba, el mechon de delante se separa del de detras con una raya
				color = PELO_CONTORNO
		if color == PELO:
			# la luz viene de arriba a la izquierda: pegado al aire por la derecha o por abajo va en sombra
			for vecina in [Vector2i(1, 0), Vector2i(0, 1)]:
				var otra: Vector2i = celda + vecina
				if not mechones.has(otra) and not celdas.has(otra):
					color = PELO_SOMBRA
		colores[celda] = color
	queue_redraw()

func _draw() -> void:
	for celda in colores:
		pintar(celda.x, celda.y, colores[celda])
	pintar_ojo(8)
	pintar_ojo(20)
	# cejas de enfadado, mas altas por fuera y bajando hacia el centro de la cara
	pintar(8, 14, PELO_CONTORNO)
	pintar(9, 14, PELO_CONTORNO)
	pintar(10, 15, PELO_CONTORNO)
	pintar(11, 15, PELO_CONTORNO)
	pintar(20, 15, PELO_CONTORNO)
	pintar(21, 15, PELO_CONTORNO)
	pintar(22, 14, PELO_CONTORNO)
	pintar(23, 14, PELO_CONTORNO)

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
