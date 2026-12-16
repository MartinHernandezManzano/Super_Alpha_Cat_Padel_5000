# genera los sonidos 8-bit del juego en assets/audio (archivos .wav)
# no necesita librerias: solo python normal
#   python herramientas/generar_sonidos.py
# si se cambia algo aqui, hay que volver a lanzarlo y luego abrir godot para que los importe

import math
import os
import random
import struct
import wave

FREC = 22050   # muestras por segundo
CARPETA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")

random.seed(5000)   # el ruido sale igual cada vez que se genera


# --- piezas basicas ---

def onda(forma, fase, ciclo=0.5):
    # valor de la onda (-1 a 1) en un punto de su ciclo (fase de 0 a 1)
    x = fase % 1.0
    if forma == "cuadrada":
        return 1.0 if x < ciclo else -1.0
    if forma == "triangulo":
        return 4.0 * abs(x - 0.5) - 1.0
    if forma == "sierra":
        return 2.0 * x - 1.0
    return math.sin(2.0 * math.pi * x)


def tono(duracion, frec, forma="cuadrada", ciclo=0.5, envolvente=None, vibrato=0.0, vel_vibrato=6.0):
    # una nota; frec y envolvente pueden ser numeros o funciones del avance p (0 al principio, 1 al final)
    n = int(duracion * FREC)
    fase = 0.0
    muestras = []
    for i in range(n):
        p = i / n
        t = i / FREC
        f = frec(p) if callable(frec) else frec
        f = f * (1.0 + vibrato * math.sin(2.0 * math.pi * vel_vibrato * t))
        fase += f / FREC
        volumen = envolvente(p) if envolvente else 1.0
        muestras.append(onda(forma, fase, ciclo) * volumen)
    return muestras


def ruido(duracion, frec=8000.0, envolvente=None):
    # ruido estilo consola antigua: un valor al azar que se mantiene un rato (mas frec = mas agudo)
    n = int(duracion * FREC)
    muestras = []
    valor = 0.0
    cuenta = 0.0
    for i in range(n):
        p = i / n
        f = frec(p) if callable(frec) else frec
        cuenta += f / FREC
        if cuenta >= 1.0:
            cuenta -= 1.0
            valor = random.uniform(-1.0, 1.0)
        volumen = envolvente(p) if envolvente else 1.0
        muestras.append(valor * volumen)
    return muestras


def filtro(muestras, corte):
    # quita agudos (paso bajo de un polo); corte puede ser una funcion del avance
    n = len(muestras)
    salida = []
    y = 0.0
    for i, x in enumerate(muestras):
        c = corte(i / n) if callable(corte) else corte
        a = 1.0 - math.exp(-2.0 * math.pi * c / FREC)
        y += a * (x - y)
        salida.append(y)
    return salida


def mezclar(*pistas):
    # suma varias pistas, cada una como (muestras, volumen, empieza_en_segundos)
    largo = max(int(empieza * FREC) + len(m) for m, _, empieza in pistas)
    salida = [0.0] * largo
    for muestras, volumen, empieza in pistas:
        inicio = int(empieza * FREC)
        for i, x in enumerate(muestras):
            salida[inicio + i] += x * volumen
    return salida


def seguidas(*trozos):
    salida = []
    for trozo in trozos:
        salida += trozo
    return salida


def silencio(duracion):
    return [0.0] * int(duracion * FREC)


def caida(fuerza):
    # envolvente que empieza fuerte y se apaga (mas fuerza = se apaga antes)
    return lambda p: math.exp(-fuerza * p)


def golpecito(ataque=0.05, final=0.25):
    # sube rapido, se mantiene y baja al final
    def env(p):
        if p < ataque:
            return p / ataque
        if p > 1.0 - final:
            return (1.0 - p) / final
        return 1.0
    return env


def desliza(desde, hasta):
    # frecuencia que va de una a otra (en escala de notas, que suena mas natural que en linea recta)
    return lambda p: desde * (hasta / desde) ** p


def nota(nombre):
    # "C5", "G#4"... a hercios
    notas = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}
    altura = notas[nombre[:-1]] + 12 * (int(nombre[-1]) + 1)
    return 440.0 * 2.0 ** ((altura - 69) / 12.0)


def melodia(notas, forma="cuadrada", ciclo=0.5, fuerza=3.0):
    # lista de (nota, duracion)
    return seguidas(*[tono(d, nota(n), forma, ciclo, caida(fuerza)) for n, d in notas])


def chispas(duracion, cuantas, envolvente=None):
    # chisporroteo electrico: chasquidos cortitos de ruido agudo puestos al azar
    salida = [0.0] * int(duracion * FREC)
    for _ in range(cuantas):
        donde = random.uniform(0.0, duracion - 0.02)
        largo = random.uniform(0.004, 0.015)
        chasquido = ruido(largo, random.uniform(7000.0, 11000.0), caida(4))
        fuerza = envolvente(donde / duracion) if envolvente else 1.0
        inicio = int(donde * FREC)
        for i, x in enumerate(chasquido):
            salida[inicio + i] += x * fuerza * random.uniform(0.5, 1.0)
    return salida


def en_bucle(muestras, cruce):
    # para que un sonido se pueda repetir sin que se note el corte: el final
    # se funde con el principio (los ultimos "cruce" segundos se mezclan con los primeros)
    n = int(cruce * FREC)
    salida = muestras[:len(muestras) - n]
    for i in range(n):
        p = i / n
        salida[i] = salida[i] * p + muestras[len(muestras) - n + i] * (1.0 - p)
    return salida


def guardar(nombre, muestras, volumen):
    # se normaliza: el pico del sonido queda en "volumen" (de 0 a 1)
    pico = max(abs(x) for x in muestras) or 1.0
    datos = b"".join(struct.pack("<h", int(x / pico * volumen * 32767)) for x in muestras)
    ruta = os.path.join(CARPETA, nombre + ".wav")
    with wave.open(ruta, "wb") as archivo:
        archivo.setnchannels(1)
        archivo.setsampwidth(2)
        archivo.setframerate(FREC)
        archivo.writeframes(datos)
    print("  ", nombre + ".wav", round(len(muestras) / FREC, 2), "s")


# --- los sonidos ---

def generar():
    os.makedirs(CARPETA, exist_ok=True)
    print("generando sonidos en", os.path.normpath(CARPETA))

    # golpe de gato: un "pok" corto que baja de tono y un clic de ruido
    guardar("golpe", mezclar(
        (tono(0.07, desliza(520, 260), "cuadrada", 0.5, caida(5)), 1.0, 0.0),
        (ruido(0.02, 9000, caida(6)), 0.4, 0.0),
    ), 0.5)

    # golpe de fuego: explosion de ruido y un bajo que cae, como un cañonazo
    guardar("golpe_fuego", mezclar(
        (ruido(0.4, desliza(5000, 600), caida(4)), 1.0, 0.0),
        (tono(0.35, desliza(220, 50), "cuadrada", 0.5, caida(3)), 0.8, 0.0),
        (tono(0.12, desliza(900, 220), "cuadrada", 0.25, caida(4)), 0.4, 0.0),
    ), 0.8)

    # rebote en la pared: un "toc" mas grave y mas seco que el golpe
    guardar("pared", mezclar(
        (tono(0.06, desliza(260, 170), "triangulo", 0.5, caida(6)), 1.0, 0.0),
        (ruido(0.015, 6000, caida(5)), 0.5, 0.0),
    ), 0.45)

    # saque: un "fiu" que sube
    guardar("saque", tono(0.09, desliza(392, 784), "cuadrada", 0.25, lambda p: 1.0 - p), 0.4)

    # dash: soplido de aire (ruido que se abre y se cierra)
    soplo = ruido(0.16, 12000, lambda p: math.sin(math.pi * p))
    guardar("dash", filtro(soplo, lambda p: 600.0 + 2600.0 * math.sin(math.pi * p)), 0.45)

    # siesta: un "fiuuuu" que se cae de sueño, con un poco de temblor
    guardar("siesta", tono(0.55, desliza(700, 180), "triangulo", envolvente=golpecito(0.05, 0.5), vibrato=0.03, vel_vibrato=6.0), 0.45)

    # gorrion: dos pios rapidos
    guardar("pio", seguidas(
        tono(0.06, desliza(2400, 3600), "seno", envolvente=lambda p: math.sin(math.pi * p)),
        silencio(0.04),
        tono(0.07, desliza(2700, 3900), "seno", envolvente=lambda p: math.sin(math.pi * p)),
    ), 0.35)

    # falta: silbato de arbitro (un pitido agudo que vibra, con un poco de aire)
    silbato = tono(0.45, lambda p: 2900.0, "seno", envolvente=golpecito(0.04, 0.2))
    # el silbato de bola "trina": la frecuencia salta arriba y abajo muy rapido
    trino = []
    fase = 0.0
    n = len(silbato)
    for i in range(n):
        t = i / FREC
        f = 2900.0 + (140.0 if math.sin(2.0 * math.pi * 28.0 * t) > 0 else -140.0)
        fase += f / FREC
        trino.append(math.sin(2.0 * math.pi * fase) * golpecito(0.04, 0.2)(i / n))
    guardar("falta", mezclar((trino, 1.0, 0.0), (ruido(0.45, 11000, golpecito(0.04, 0.2)), 0.12, 0.0)), 0.4)

    # punto: dos notas alegres
    guardar("punto", melodia([("G5", 0.08), ("C6", 0.22)], "cuadrada", 0.5, 2.5), 0.4)

    # victoria: fanfarria corta con su bajo
    fanfarria = melodia([("G4", 0.1), ("C5", 0.1), ("E5", 0.1), ("G5", 0.25), ("E5", 0.1), ("G5", 0.55)], "cuadrada", 0.5, 1.2)
    bajo = seguidas(
        tono(0.55, nota("C3"), "triangulo", envolvente=caida(1.0)),
        tono(0.2, nota("G2"), "triangulo", envolvente=caida(1.0)),
        tono(0.5, nota("C3"), "triangulo", envolvente=caida(1.5)),
    )
    guardar("victoria", mezclar((fanfarria, 0.8, 0.0), (bajo, 0.6, 0.0)), 0.5)

    # menus: un blip para moverse y dos para elegir
    guardar("menu_mover", tono(0.035, 880.0, "cuadrada", 0.25, caida(3)), 0.3)
    guardar("menu_elegir", seguidas(tono(0.05, 660.0, "cuadrada", 0.25, caida(2)),
                                    tono(0.09, 1320.0, "cuadrada", 0.25, caida(3))), 0.35)

    # pausa: dos notas que bajan
    guardar("pausa", seguidas(tono(0.06, nota("G5"), "cuadrada", 0.5, caida(2)),
                              tono(0.1, nota("C5"), "cuadrada", 0.5, caida(3))), 0.35)

    # (los del super saiyan van al final para no cambiar el azar de los de antes)
    # transformacion en super saiyan (al coger la bola de fuego): el ki se carga con un rugido grave
    # que sube y sube, con chispas cada vez mas seguidas, y revienta en un "fuuum" al final
    largo = 1.5
    sube = lambda p: min(1.0, p / 0.75) ** 1.5          # crece hasta el 75 % y ahi revienta
    rugido = filtro(ruido(largo, 4000, lambda p: 0.3 + 0.7 * sube(p) if p < 0.75 else caida(5)((p - 0.75) / 0.25)),
                    lambda p: 250.0 + 1800.0 * sube(p))
    motor = tono(largo, desliza(45, 180), "sierra", envolvente=lambda p: sube(p) if p < 0.75 else caida(4)((p - 0.75) / 0.25),
                 vibrato=0.04, vel_vibrato=9.0)
    zumbido = tono(largo, desliza(90, 360), "cuadrada", 0.3, lambda p: 0.5 * sube(p) if p < 0.75 else 0.0, vibrato=0.03, vel_vibrato=13.0)
    estallido = filtro(ruido(0.5, 9000, caida(4)), desliza(5000, 400))
    brillo = tono(0.45, desliza(1400, 2200), "triangulo", envolvente=caida(5), vibrato=0.02, vel_vibrato=20.0)
    guardar("transformacion", mezclar(
        (rugido, 1.0, 0.0),
        (filtro(motor, 900), 0.7, 0.0),
        (filtro(zumbido, 1500), 0.25, 0.0),
        (chispas(largo, 40, lambda p: p * p), 0.5, 0.0),
        (estallido, 0.9, largo * 0.75),
        (brillo, 0.2, largo * 0.75),
    ), 0.8)

    # aura (en bucle mientras dura el super saiyan): el zumbido grave del ki con su temblor
    # y alguna chispa suelta. lo justo para que se note sin cansar
    largo = 2.3
    temblor = lambda p: 0.75 + 0.25 * math.sin(2.0 * math.pi * 14.0 * p)
    fondo = filtro(ruido(largo, 3000, temblor), 500)
    motor = filtro(tono(largo, 55.0, "sierra", envolvente=temblor, vibrato=0.03, vel_vibrato=7.0), 400)
    quinta = filtro(tono(largo, 82.5, "cuadrada", 0.3, temblor, vibrato=0.03, vel_vibrato=5.0), 600)
    guardar("aura", en_bucle(mezclar(
        (fondo, 1.0, 0.0),
        (motor, 0.8, 0.0),
        (quinta, 0.3, 0.0),
        (chispas(largo, 6), 0.25, 0.0),
    ), 0.3), 0.6)

if __name__ == "__main__":
    generar()
