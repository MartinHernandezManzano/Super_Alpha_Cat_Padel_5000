extends CPUParticles2D

# llamas pixel art: cuadraditos que nacen amarillos, pasan a naranja y rojo
# y acaban en humo gris. sin textura, cada particula es un cuadrado de scale px
# se usa en la estela de la pelota, en el gato prendido y en la bola de fuego
# (se crea desde codigo con Llamas.new(), como el pajaro)

func _init() -> void:
	emitting = false
	amount = 40
	lifetime = 0.45
	# false = cada llama se queda donde nace aunque el padre se mueva: asi deja estela
	local_coords = false
	emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	emission_sphere_radius = 8.0
	direction = Vector2(0, -1)
	spread = 180.0
	gravity = Vector2.ZERO
	initial_velocity_min = 5.0
	initial_velocity_max = 30.0
	# tamaño de cada cuadradito y que se haga pequeño al apagarse
	scale_amount_min = 3.0
	scale_amount_max = 6.0
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 1.0))
	curva.add_point(Vector2(1.0, 0.3))
	scale_amount_curve = curva
	# colores del fuego, de recien nacida a humo
	var colores := Gradient.new()
	colores.offsets = PackedFloat32Array([0.0, 0.2, 0.5, 0.8, 1.0])
	colores.colors = PackedColorArray([
		Color(1.0, 1.0, 0.75),       # casi blanco
		Color(1.0, 0.85, 0.2),       # amarillo
		Color(1.0, 0.45, 0.1),       # naranja
		Color(0.8, 0.15, 0.1),       # rojo
		Color(0.25, 0.22, 0.22, 0.0) # humo que se desvanece
	])
	color_ramp = colores
