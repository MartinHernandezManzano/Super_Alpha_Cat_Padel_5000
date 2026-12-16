extends Node2D

# capa de hielo pintada encima de la pista: placas de escarcha y brillos
# a cuadraditos de 4 px, para que pegue con el pixel art
# va como hija de la Pista, asi se pinta encima de la foto pero debajo de los gatos

const CELDA: float = 4.0
# zona jugable de la pista
const X_MIN: float = 103.0
const X_MAX: float = 857.0
const Y_MIN: float = 51.0
const Y_MAX: float = 430.0

func _draw() -> void:
	# semilla fija: el hielo sale siempre igual (y no cambia en cada redibujado)
	var azar := RandomNumberGenerator.new()
	azar.seed = 1234
	# escarcha en los bordes: mas tupida pegada a la pared
	var x: float = X_MIN
	while x < X_MAX:
		var y: float = Y_MIN
		while y < Y_MAX:
			var al_borde: float = minf(minf(x - X_MIN, X_MAX - x), minf(y - Y_MIN, Y_MAX - y))
			var probabilidad: float = 0.7 - al_borde / 40.0
			if azar.randf() < probabilidad:
				draw_rect(Rect2(x, y, CELDA, CELDA), Color(0.9, 0.97, 1.0, 0.55))
			y += CELDA
		x += CELDA
	# placas de hielo por la pista (manchas ovaladas con el borde deshilachado)
	for i in 14:
		var centro := Vector2(azar.randf_range(X_MIN + 40, X_MAX - 40), azar.randf_range(Y_MIN + 30, Y_MAX - 30))
		var ancho: float = azar.randf_range(30, 75)
		var alto: float = azar.randf_range(18, 40)
		var cx: float = -ancho
		while cx < ancho:
			var cy: float = -alto
			while cy < alto:
				var d: float = Vector2(cx / ancho, cy / alto).length()
				# dentro de la mancha, y en el borde solo algunas celdas sueltas
				if d < 0.75 or (d < 1.0 and azar.randf() < 0.5):
					var punto := Vector2(snappedf(centro.x + cx, CELDA), snappedf(centro.y + cy, CELDA))
					draw_rect(Rect2(punto, Vector2(CELDA, CELDA)), Color(0.82, 0.93, 1.0, 0.4))
				cy += CELDA
			cx += CELDA
	# brillos sueltos, blancos del todo
	for i in 90:
		var punto := Vector2(snappedf(azar.randf_range(X_MIN, X_MAX), CELDA), snappedf(azar.randf_range(Y_MIN, Y_MAX), CELDA))
		draw_rect(Rect2(punto, Vector2(CELDA, CELDA)), Color(1, 1, 1, 0.75))
