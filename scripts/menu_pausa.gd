extends CanvasLayer

# menu de pausa: lo crea main y lo enseña con Esc
# solo avisa de lo que se pulsa; lo que pasa luego lo decide main
signal seguir
signal revancha
signal salir

func _ready() -> void:
	# con el juego en pausa todo se para menos este menu (si no, no podria leer las teclas)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# por encima del HUD
	layer = 20
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.6)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var titulo := Label.new()
	titulo.text = "PAUSA"
	titulo.add_theme_font_size_override("font_size", 32)
	titulo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	titulo.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	titulo.add_theme_constant_override("outline_size", 8)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	titulo.position.y = 150
	add_child(titulo)
	var opciones := Label.new()
	opciones.text = "ESC: SEGUIR\n\nR: REVANCHA\n\nQ: SALIR AL MENÚ"
	opciones.add_theme_font_size_override("font_size", 16)
	opciones.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	opciones.add_theme_constant_override("outline_size", 4)
	opciones.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opciones.set_anchors_preset(Control.PRESET_TOP_WIDE)
	opciones.position.y = 230
	add_child(opciones)
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	# cerrado no hace nada (la tecla Esc que lo abre la lee main)
	if not visible:
		return
	# ojo: primero se marca la tecla como usada y despues se avisa. con R y Q main cambia de escena
	# en el mismo momento, este menu sale del arbol y get_viewport() ya da null
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		seguir.emit()
	elif event is InputEventKey and event.pressed and not event.echo:
		# "as" lo trata como tecla (como un cast de java) para poder mirar cual es
		var tecla: InputEventKey = event as InputEventKey
		if tecla.keycode == KEY_R:
			get_viewport().set_input_as_handled()
			revancha.emit()
		elif tecla.keycode == KEY_Q:
			get_viewport().set_input_as_handled()
			salir.emit()
