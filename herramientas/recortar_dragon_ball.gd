extends SceneTree

# recorta los clips de dragon ball y los deja en assets/audio/dragon_ball, listos para el juego
#   godot --headless --path . --script res://herramientas/recortar_dragon_ball.gd
# (en windows, con el _console.exe de godot para ver lo que dice)
#
# los originales estan en herramientas/dragon_ball (con un .gdignore para que godot no los importe):
# - ultra_instinto.mp3 (12 s): carga hasta el 1,75 s, golpe de la transformacion, estruendo
#   y se va apagando desde el 4,8 s. a los 5,4 s empieza otra cosa (un destello agudo)
# - super_saiyan_2.mp3 (15 s): un golpe muy fuerte hasta el 1,8 s y luego el zumbido del ki
#   con rayitos cada 2 s mas o menos, igual hasta el final
# los cortes se eligieron mirando el volumen y lo agudo del sonido cada 0,05 s
# (en valles parecidos, para que no se note la costura del bucle)

const ORIGEN = "res://herramientas/dragon_ball/"
const DESTINO = "res://assets/audio/dragon_ball/"
const FRECUENCIA: int = 44100

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))
	# transformacion: del 1,55 s (justo antes del golpe) al 5,35 s, apagandose desde el 4,6 s
	var ultra: PackedVector2Array = decodificar("ultra_instinto.mp3")
	guardar(recortar(ultra, 1.55, 5.35, 0.03, 0.75), "transformacion.wav")
	# aura: el zumbido del 3,22 s al 12,28 s, con el final fundido con el principio
	var ss2: PackedVector2Array = decodificar("super_saiyan_2.mp3")
	guardar(bucle(ss2, 3.22, 12.28, 0.4), "aura.wav")
	quit()

func decodificar(nombre: String) -> PackedVector2Array:
	# un mp3 no se puede leer muestra a muestra: se "reproduce" por dentro, sin sonar, y se guarda lo que sale
	var mp3: AudioStreamMP3 = AudioStreamMP3.load_from_file(ProjectSettings.globalize_path(ORIGEN + nombre))
	var reproduccion: AudioStreamPlayback = mp3.instantiate_playback()
	reproduccion.start(0.0)
	var total: int = int(mp3.get_length() * FRECUENCIA)
	var muestras := PackedVector2Array()
	while muestras.size() < total:
		var trozo: PackedVector2Array = reproduccion.mix_audio(1.0, mini(4096, total - muestras.size()))
		# cuando el mp3 se acaba devuelve trozos vacios: si no se para aqui, el bucle no acaba nunca
		if trozo.is_empty():
			break
		muestras.append_array(trozo)
	return muestras

func recortar(muestras: PackedVector2Array, desde: float, hasta: float, entrada: float, salida: float) -> PackedVector2Array:
	# el trozo entre "desde" y "hasta" (segundos), subiendo el volumen al principio y bajandolo al final
	var trozo: PackedVector2Array = muestras.slice(int(desde * FRECUENCIA), int(hasta * FRECUENCIA))
	var n_entrada: int = int(entrada * FRECUENCIA)
	var n_salida: int = int(salida * FRECUENCIA)
	for i in trozo.size():
		var volumen: float = 1.0
		if i < n_entrada:
			volumen = float(i) / n_entrada
		var falta: int = trozo.size() - i
		if falta < n_salida:
			volumen = minf(volumen, float(falta) / n_salida)
		trozo[i] = trozo[i] * volumen
	return trozo

func bucle(muestras: PackedVector2Array, desde: float, hasta: float, cruce: float) -> PackedVector2Array:
	# trozo que se puede repetir sin que se note: lo que viene justo despues de "hasta" se funde
	# con el principio. asi, al volver del final al principio, suena igual que si siguiera el original
	var inicio: int = int(desde * FRECUENCIA)
	var largo: int = int((hasta - desde) * FRECUENCIA)
	var n_cruce: int = int(cruce * FRECUENCIA)
	var trozo: PackedVector2Array = muestras.slice(inicio, inicio + largo)
	for i in n_cruce:
		# fundido de "igual potencia" (seno y coseno): el volumen no baja a mitad del cruce
		var p: float = float(i) / n_cruce
		var entra: float = sin(p * PI / 2.0)
		var sale: float = cos(p * PI / 2.0)
		trozo[i] = trozo[i] * entra + muestras[inicio + largo + i] * sale
	return trozo

func guardar(muestras: PackedVector2Array, nombre: String) -> void:
	# wav de 16 bits en estereo
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 4)
	for i in muestras.size():
		datos.encode_s16(i * 4, int(clampf(muestras[i].x, -1.0, 1.0) * 32767.0))
		datos.encode_s16(i * 4 + 2, int(clampf(muestras[i].y, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.mix_rate = FRECUENCIA
	wav.data = datos
	wav.save_to_wav(ProjectSettings.globalize_path(DESTINO + nombre))
	print("  ", nombre, " ", snappedf(float(muestras.size()) / FRECUENCIA, 0.01), " s")
