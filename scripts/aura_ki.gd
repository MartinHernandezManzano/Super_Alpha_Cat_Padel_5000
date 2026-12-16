extends Node2D

# aura de ki, como en dragon ball: una llama dorada que rodea al gato,
# redonda por abajo y con tres lenguas de fuego arriba que tiemblan y se mecen.
# el borde brilla y el interior es flojito, para que se vea la pista por debajo.
# ademas salen rayitas de luz hacia arriba
# va por detras del sprite del gato (gato.gd la pone la primera de sus hijas)

const CELDA: float = 2.0
const CENTRO: float = 6.0        # altura de la parte mas ancha (el gato va de -32 a 32)
const ANCHO: float = 42.0        # medio ancho
const ALTO_ARRIBA: float = 50.0  # lo que sube la cupula desde el centro, sin contar las lenguas
const ALTO_ABAJO: float = 30.0   # lo que baja desde el centro
# lenguas de arriba: donde estan (de -1, el borde izquierdo, a 1, el derecho) y lo que suben
const LENGUAS = [
	{"donde": -0.5, "alto": 16.0},
	{"donde": 0.0, "alto": 26.0},
	{"donde": 0.5, "alto": 16.0},
]
# colores medio transparentes: el borde casi opaco (dorado por fuera, claro por dentro) y el relleno flojito
const BORDE_FUERA := Color(1.0, 0.75, 0.15, 0.95)
const BORDE := Color(1.0, 0.97, 0.6, 0.85)
const RELLENO := Color(1.0, 0.8, 0.15, 0.3)
const NUCLEO := Color(1.0, 0.97, 0.7, 0.28)

var tiempo: float = 0.0          # el tiempo de la animacion, avanza a saltos
var espera: float = 0.0
var rayos: CPUParticles2D

func _ready() -> void:
	# rayitas de ki: lineas finas que suben rapido y se quedan atras al moverse
	var imagen := Image.create(1, 4, false, Image.FORMAT_RGBA8)
	imagen.fill(Color(1, 1, 1))
	rayos = CPUParticles2D.new()
	rayos.texture = ImageTexture.create_from_image(imagen)
	rayos.amount = 24
	rayos.lifetime = 0.45
	rayos.local_coords = false
	rayos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rayos.emission_rect_extents = Vector2(30, 20)
	rayos.position = Vector2(0, 10)
	rayos.direction = Vector2(0, -1)
	rayos.spread = 0.0
	rayos.gravity = Vector2(0, -400)
	rayos.initial_velocity_min = 120.0
	rayos.initial_velocity_max = 220.0
	rayos.scale_amount_min = 2.0
	rayos.scale_amount_max = 2.0
	var colores := Gradient.new()
	colores.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	colores.colors = PackedColorArray([Color(1, 1, 0.85), Color(1, 0.85, 0.3), Color(1, 0.7, 0.1, 0.0)])
	rayos.color_ramp = colores
	add_child(rayos)
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()

func _on_visibility_changed() -> void:
	# las rayitas solo salen cuando el aura se ve
	rayos.emitting = visible

func _process(delta: float) -> void:
	if not visible:
		return
	# se redibuja a saltos (15 veces por segundo), que queda mas pixel art que suave
	espera -= delta
	if espera <= 0:
		espera = 1.0 / 15.0
		tiempo += 1.0 / 15.0
		queue_redraw()

func _draw() -> void:
	# dos llamas: la grande con su borde, y otra mas pequeña dentro, desfasada, que le da volumen
	pintar_llama(1.0, 0.0, true, RELLENO)
	pintar_llama(0.7, 2.5, false, NUCLEO)

func alto_lenguas(u: float, desfase: float) -> float:
	# lo que suben las lenguas en la columna u (de -1 a 1)
	var alto: float = 0.0
	for i in LENGUAS.size():
		var lengua: Dictionary = LENGUAS[i]
		# cada lengua se mece de lado y crece y encoge, cada una a su ritmo
		var donde: float = lengua["donde"] + 0.07 * sin(tiempo * 5.0 + i * 2.0 + desfase)
		var crece: float = 0.75 + 0.25 * sin(tiempo * 11.0 + i * 1.7 + desfase)
		var cerca: float = 1.0 - absf(u - donde) / 0.32
		if cerca > 0.0:
			# al cuadrado para que acabe en punta
			alto = maxf(alto, lengua["alto"] * crece * cerca * cerca)
	return alto

func pintar_llama(tamano: float, desfase: float, con_borde: bool, color: Color) -> void:
	# primero se calcula donde empieza y acaba cada columna, y luego se pinta
	var columnas: Array[float] = []
	var arribas: Array[float] = []
	var abajos: Array[float] = []
	var x: float = -ANCHO * tamano
	while x <= ANCHO * tamano:
		var u: float = x / (ANCHO * tamano)
		var dentro: float = 1.0 - u * u
		if dentro > 0.0:
			var curva: float = sqrt(dentro)
			var arriba: float = CENTRO - (ALTO_ARRIBA * curva + alto_lenguas(u, desfase)) * tamano
			# un temblor pequeño por todo el borde de arriba
			arriba += 2.0 * sin(u * 23.0 - tiempo * 20.0 + desfase)
			var abajo: float = CENTRO + ALTO_ABAJO * curva * tamano
			columnas.append(snappedf(x, CELDA))
			arribas.append(snappedf(arriba, CELDA))
			abajos.append(snappedf(abajo, CELDA))
		x += CELDA
	for i in columnas.size():
		draw_rect(Rect2(columnas[i], arribas[i], CELDA, abajos[i] - arribas[i]), color)
		if not con_borde:
			continue
		if i == 0 or i == columnas.size() - 1:
			# las columnas de los lados son todo borde de fuera
			draw_rect(Rect2(columnas[i], arribas[i], CELDA, abajos[i] - arribas[i]), BORDE_FUERA)
			continue
		if i == 1 or i == columnas.size() - 2:
			# y las de al lado, borde de dentro
			draw_rect(Rect2(columnas[i], arribas[i], CELDA, abajos[i] - arribas[i]), BORDE)
		# borde de arriba: desde esta columna hasta donde empiezan sus vecinas, para que no queden huecos.
		# primero el claro, una celda mas largo, y encima el dorado
		var hasta: float = maxf(arribas[i - 1], arribas[i + 1])
		hasta = maxf(hasta, arribas[i] + CELDA)
		draw_rect(Rect2(columnas[i], arribas[i], CELDA, hasta - arribas[i] + CELDA), BORDE)
		draw_rect(Rect2(columnas[i], arribas[i], CELDA, hasta - arribas[i]), BORDE_FUERA)
		# borde de abajo, igual pero al reves
		var desde: float = minf(abajos[i - 1], abajos[i + 1])
		desde = minf(desde, abajos[i] - CELDA)
		draw_rect(Rect2(columnas[i], desde - CELDA, CELDA, abajos[i] - desde + CELDA), BORDE)
		draw_rect(Rect2(columnas[i], desde, CELDA, abajos[i] - desde), BORDE_FUERA)
