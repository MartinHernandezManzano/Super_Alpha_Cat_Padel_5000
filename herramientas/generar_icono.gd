extends SceneTree

# hace el icono del juego con los sprites que ya hay: miguel y el ovillo sobre un trozo de pista
#   godot --headless --path . --script res://herramientas/generar_icono.gd
# escribe icon.png (256 px, el del proyecto y la pantalla de carga) e icon.ico (el del .exe de windows)
# se dibuja a 48x48 "pixeles gordos" y se amplia, para que siga siendo pixel art

const LADO: int = 48
const AZUL := Color("2f6fb5")         # la pista de padel
const AZUL_OSCURO := Color("1d4a7d")
const BLANCO := Color("f2f2f2")       # las lineas de la pista
const CONTORNO := Color("16223a")

func _init() -> void:
	var lienzo := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	lienzo.fill(Color(0, 0, 0, 0))
	# cuadrado con las esquinas redondeadas: la pista
	for y in LADO:
		for x in LADO:
			if dentro(x, y, 0):
				var color: Color = AZUL
				if not dentro(x, y, 2):
					color = CONTORNO
				elif not dentro(x, y, 4):
					color = AZUL_OSCURO
				lienzo.set_pixel(x, y, color)
	# la red, una linea blanca de lado a lado
	for x in range(4, LADO - 4):
		lienzo.set_pixel(x, 36, BLANCO)
	# los sprites estan hechos con pixeles de 2x2: cogiendo uno de cada dos no se pierde nada
	pegar(lienzo, encoger("res://assets/sprites/gato_naranja.png"), Vector2i(5, 3))
	pegar(lienzo, encoger("res://assets/sprites/ovillo.png"), Vector2i(29, 28))
	# 48 * 5 = 240, con un margen de 8 px alrededor llega a 256
	var grande: Image = ampliar(lienzo, 5, 256)
	grande.save_png(ProjectSettings.globalize_path("res://icon.png"))
	# el .ico lleva varios tamaños: windows coge el que le venga mejor
	var tamanos: Array[Image] = []
	for lado in [16, 32, 48]:
		var pequeno: Image = lienzo.duplicate()
		if lado != LADO:
			pequeno.resize(lado, lado, Image.INTERPOLATE_LANCZOS)
		tamanos.append(pequeno)
	tamanos.append(grande)
	guardar_ico(tamanos, ProjectSettings.globalize_path("res://icon.ico"))
	print("icon.png e icon.ico hechos")
	quit()

func dentro(x: int, y: int, margen: int) -> bool:
	# si el pixel cae dentro del cuadrado redondeado, metido "margen" pixeles hacia dentro
	var radio: float = 8.0 - margen
	var desde: float = margen
	var hasta: float = LADO - 1 - margen
	if x < desde or x > hasta or y < desde or y > hasta:
		return false
	# en las esquinas, que quede dentro del circulo
	var cx: float = clampf(x, desde + radio, hasta - radio)
	var cy: float = clampf(y, desde + radio, hasta - radio)
	return Vector2(x - cx, y - cy).length() <= radio + 0.5

func encoger(ruta: String) -> Image:
	var imagen: Image = load(ruta).get_image()
	imagen.decompress()
	imagen.convert(Image.FORMAT_RGBA8)
	var mitad := Image.create(imagen.get_width() / 2, imagen.get_height() / 2, false, Image.FORMAT_RGBA8)
	for y in mitad.get_height():
		for x in mitad.get_width():
			mitad.set_pixel(x, y, imagen.get_pixel(x * 2, y * 2))
	return mitad

func pegar(lienzo: Image, sprite: Image, donde: Vector2i) -> void:
	# blend_rect respeta la transparencia del sprite
	lienzo.blend_rect(sprite, Rect2i(Vector2i.ZERO, sprite.get_size()), donde)

func ampliar(imagen: Image, veces: int, lado: int) -> Image:
	var grande: Image = imagen.duplicate()
	grande.resize(imagen.get_width() * veces, imagen.get_height() * veces, Image.INTERPOLATE_NEAREST)
	var con_margen := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	con_margen.fill(Color(0, 0, 0, 0))
	var margen: int = (lado - grande.get_width()) / 2
	con_margen.blit_rect(grande, Rect2i(Vector2i.ZERO, grande.get_size()), Vector2i(margen, margen))
	return con_margen

func guardar_ico(imagenes: Array[Image], ruta: String) -> void:
	# un .ico es una cabecera, una ficha por tamaño y luego cada imagen guardada como png
	var pngs: Array[PackedByteArray] = []
	for imagen in imagenes:
		pngs.append(imagen.save_png_to_buffer())
	var datos := PackedByteArray()
	datos.resize(6 + 16 * imagenes.size())
	datos.encode_u16(0, 0)               # reservado
	datos.encode_u16(2, 1)               # 1 = icono
	datos.encode_u16(4, imagenes.size())
	var sitio: int = datos.size()        # donde empieza la primera imagen
	for i in imagenes.size():
		var ficha: int = 6 + 16 * i
		var lado: int = imagenes[i].get_width()
		# 256 se escribe como 0 (solo cabe un byte)
		datos.encode_u8(ficha, lado % 256)
		datos.encode_u8(ficha + 1, lado % 256)
		datos.encode_u8(ficha + 2, 0)    # sin paleta
		datos.encode_u8(ficha + 3, 0)
		datos.encode_u16(ficha + 4, 1)   # planos
		datos.encode_u16(ficha + 6, 32)  # bits por pixel
		datos.encode_u32(ficha + 8, pngs[i].size())
		datos.encode_u32(ficha + 12, sitio)
		sitio += pngs[i].size()
	for png in pngs:
		datos.append_array(png)
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	archivo.store_buffer(datos)
	archivo.close()
