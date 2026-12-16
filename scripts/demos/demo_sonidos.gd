extends Control

# demo de sonidos: cada tecla toca uno, para oirlos sin jugar (abrir la escena y F6)

# tecla, sonido y lo que se ve en pantalla
const LISTA = [
	[KEY_Q, "golpe_fuego", "GOLPE DE FUEGO"],
	[KEY_W, "golpe", "GOLPE"],
	[KEY_E, "pared", "PARED"],
	[KEY_R, "saque", "SAQUE"],
	[KEY_T, "dash", "DASH"],
	[KEY_Y, "siesta", "SIESTA"],
	[KEY_U, "pio", "GORRIÓN"],
	[KEY_I, "transformacion", "SUPER SAIYAN"],
	[KEY_O, "falta", "FALTA"],
	[KEY_P, "punto", "PUNTO"],
	[KEY_A, "victoria", "VICTORIA"],
	[KEY_S, "pausa", "PAUSA"],
	[KEY_D, "menu_mover", "MENÚ: MOVER"],
	[KEY_F, "menu_elegir", "MENÚ: ELEGIR"],
	[KEY_G, "aura", "AURA (ENCIENDE Y APAGA)"],
]
const AMARILLO := Color(1.0, 0.85, 0.2)

var filas: Array[Label] = []        # una por sonido, en el orden de LISTA
var zumbido: AudioStreamPlayer      # el aura va en bucle: con su propio reproductor para poder pararla

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fondo := ColorRect.new()
	fondo.color = Color(0.08, 0.1, 0.16)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var titulo := nueva_etiqueta("DEMO: SONIDOS (PULSA LAS TECLAS)", 16, Vector2(0, 24))
	# de lado a lado de la pantalla, para que se centre
	titulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	titulo.position.y = 24
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", AMARILLO)
	# los sonidos en dos columnas
	for i in LISTA.size():
		var tecla: String = OS.get_keycode_string(LISTA[i][0])
		var x: float = 160.0
		var y: float = 90.0 + i * 28.0
		if i >= 8:
			x = 520.0
			y = 90.0 + (i - 8) * 28.0
		filas.append(nueva_etiqueta(tecla + "  " + LISTA[i][2], 8, Vector2(x, y)))

func nueva_etiqueta(texto: String, tamano: int, donde: Vector2) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.position = donde
	etiqueta.add_theme_font_size_override("font_size", tamano)
	add_child(etiqueta)
	return etiqueta

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.is_pressed() or event.is_echo():
		return
	var tecla: InputEventKey = event as InputEventKey
	for i in LISTA.size():
		if tecla.keycode == LISTA[i][0]:
			if LISTA[i][1] == "aura":
				encender_aura()
			else:
				Sonido.tocar(LISTA[i][1])
			resaltar(filas[i])

func encender_aura() -> void:
	# la primera vez crea el reproductor; luego cada pulsacion la enciende o la apaga
	if zumbido == null:
		zumbido = AudioStreamPlayer.new()
		zumbido.stream = Sonido.sonidos.get("aura")
		zumbido.volume_db = -9.0
		add_child(zumbido)
	if zumbido.playing:
		zumbido.stop()
	else:
		zumbido.play()

func resaltar(etiqueta: Label) -> void:
	# la fila del sonido que suena se pone amarilla un momento
	etiqueta.modulate = AMARILLO
	var tween := create_tween()
	tween.tween_property(etiqueta, "modulate", Color(1, 1, 1), 0.4)
