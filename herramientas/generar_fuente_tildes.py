# genera assets/fonts/TildesGato-Regular.ttf: una fuente pequeñita con SOLO las mayusculas con tilde
# (Á É Í Ó Ú Ü Ñ) en grande, con la tilde por encima de la letra
#   python herramientas/generar_fuente_tildes.py
#
# por que: Press Start 2P mete la tilde dentro de su casilla de 8 pixeles y aplasta la letra
# (FúTBOL, DíA). aqui la letra va entera, como la A normal, y la tilde sube por encima.
# en el juego esta fuente va primero y Press Start 2P de respaldo (fallback): Godot coge de esta
# las 7 letras que tiene y todo lo demas de Press Start (ver assets/fonts/fuente_juego.tres)
#
# las letras estan copiadas pixel a pixel de Press Start 2P (licencia OFL). la OFL deja modificarla,
# pero no con su nombre reservado "Press Start 2P": por eso esta se llama "Tildes Gato"
#
# no usa librerias: escribe el archivo .ttf a mano, tabla a tabla (es un formato binario de tablas)

import os
import struct

SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "fonts", "TildesGato-Regular.ttf")

PIXEL = 125      # unidades de la fuente por pixel: 1000 por letra de 8 pixeles, como Press Start 2P
# las letras de Press Start 2P, 7 filas (de la 0, arriba del todo de la casilla, a la 6)
A =["..###...", ".##.##..", "##...##.", "##...##.", "#######.", "##...##.", "##...##."]
E = ["#######.", "##......", "##......", "######..", "##......", "##......", "#######."]
I = [".######.", "...##...", "...##...", "...##...", "...##...", "...##...", ".######."]
O = [".#####..", "##...##.", "##...##.", "##...##.", "##...##.", "##...##.", ".#####.."]
U = ["##...##.", "##...##.", "##...##.", "##...##.", "##...##.", "##...##.", ".#####.."]
N = ["##...##.", "###..##.", "####.##.", "##.####.", "##..###.", "##...##.", "##...##."]
# las marcas, en las filas -3 y -2 (la -1 se deja vacia para que no se peguen a la letra)
AGUDA = ["....#...", "...#...."]
DIERESIS = ["........", ".##.##.."]
VIRGULILLA = ["..##.#..", ".#.##..."]   # la de la ñ

# caracter -> (marca, letra). van ordenados por codigo, como los quiere la tabla cmap
LETRAS = [
    (0xC1, AGUDA, A),       # Á
    (0xC9, AGUDA, E),       # É
    (0xCD, AGUDA, I),       # Í
    (0xD1, VIRGULILLA, N),  # Ñ
    (0xD3, AGUDA, O),       # Ó
    (0xDA, AGUDA, U),       # Ú
    (0xDC, DIERESIS, U),    # Ü
]


def rectangulos(marca, letra):
    # cada tramo seguido de pixeles de una fila es un rectangulo (x0, y0, x1, y1) en unidades
    filas = [(-3 + i, f) for i, f in enumerate(marca)] + [(i, f) for i, f in enumerate(letra)]
    rects = []
    for fila, texto in filas:
        x = 0
        while x < 8:
            if texto[x] == "#":
                inicio = x
                while x < 8 and texto[x] == "#":
                    x += 1
                arriba = 1000 - fila * PIXEL
                rects.append((inicio * PIXEL, arriba - PIXEL, x * PIXEL, arriba))
            else:
                x += 1
    return rects


def glifo(rects):
    # un glifo "simple" de truetype: cada rectangulo es un contorno de 4 puntos en el sentido de las agujas del reloj
    puntos = []
    finales = []
    for x0, y0, x1, y1 in rects:
        puntos += [(x0, y0), (x0, y1), (x1, y1), (x1, y0)]
        finales.append(len(puntos) - 1)
    xs = [p[0] for p in puntos]
    ys = [p[1] for p in puntos]
    caja = (min(xs), min(ys), max(xs), max(ys))
    datos = struct.pack(">hhhhh", len(rects), *caja)
    datos += struct.pack(">%dH" % len(finales), *finales)
    datos += struct.pack(">H", 0)                     # sin instrucciones de hinting
    datos += bytes([0x01] * len(puntos))              # todos los puntos son esquinas (sobre la curva)
    anterior = 0
    for x in xs:                                      # las coordenadas van como diferencia con la anterior
        datos += struct.pack(">h", x - anterior)
        anterior = x
    anterior = 0
    for y in ys:
        datos += struct.pack(">h", y - anterior)
        anterior = y
    while len(datos) % 4:
        datos += b"\0"
    return datos, caja, len(puntos), len(rects)


def suma(datos):
    # checksum de truetype: suma de enteros de 32 bits
    datos = datos + b"\0" * ((4 - len(datos) % 4) % 4)
    return sum(struct.unpack(">%dI" % (len(datos) // 4), datos)) & 0xFFFFFFFF


def texto_nombre(texto):
    return texto.encode("utf-16-be")


def generar():
    # glifo 0 = .notdef (vacio), luego las letras
    glifos = [(b"", (0, 0, 0, 0), 0, 0)]
    for codigo, marca, letra in LETRAS:
        glifos.append(glifo(rectangulos(marca, letra)))
    numero = len(glifos)

    # glyf y loca (donde empieza cada glifo)
    glyf = b""
    loca = []
    for datos, _, _, _ in glifos:
        loca.append(len(glyf))
        glyf += datos
    loca.append(len(glyf))
    loca = struct.pack(">%dI" % len(loca), *loca)

    cajas = [g[1] for g in glifos[1:]]
    x_min = min(c[0] for c in cajas)
    y_min = min(c[1] for c in cajas)
    x_max = max(c[2] for c in cajas)
    y_max = max(c[3] for c in cajas)

    # head: datos generales (checkSumAdjustment se rellena al final)
    head = struct.pack(">IIIIHHqqhhhhHHhhh", 0x00010000, 0x00010000, 0, 0x5F0F3CF5, 0x000B, 1000,
                       0, 0, x_min, y_min, x_max, y_max, 0, 8, 2, 1, 0)
    # hhea: mismas medidas que Press Start 2P (ascenso 1000, descenso 0), asi las lineas miden igual
    hhea = struct.pack(">IhhhHhhhhhhhhhhhH", 0x00010000, 1000, 0, 0, 1000, 0, 0, x_max, 1, 0, 0,
                       0, 0, 0, 0, 0, numero)
    # hmtx: todas avanzan 8 pixeles
    hmtx = b"".join(struct.pack(">Hh", 1000, g[1][0]) for g in glifos)
    # maxp
    maxp = struct.pack(">IHHHHHHHHHHHHHH", 0x00010000, numero, max(g[2] for g in glifos),
                       max(g[3] for g in glifos), 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0)
    # OS/2 (version 4)
    os2 = struct.pack(">HhHHHhhhhhhhhhhh10sIIII4sHHHhhhHHIIhhHHH",
                      4, 1000, 400, 5, 0,
                      650, 700, 0, 140, 650, 700, 0, 480, 125, 375, 0,
                      bytes(10), 0x3, 0, 0, 0, b"NONE", 0xC0, LETRAS[0][0], LETRAS[-1][0],
                      1000, 0, 0, 1375, 374, 1, 0, 625, 875, 0, 0x20, 0)
    # cmap: de cada caracter a su glifo (formato 4, un tramo por letra y el tramo final 0xFFFF)
    codigos = [l[0] for l in LETRAS] + [0xFFFF]
    tramos = len(codigos)
    rango = 2 * 2 ** (tramos.bit_length() - 1)
    selector = tramos.bit_length() - 1
    deltas = [(i + 1 - c) & 0xFFFF for i, c in enumerate(codigos[:-1])] + [1]
    sub = struct.pack(">HHHHHHH", 4, 0, 0, tramos * 2, rango, selector, tramos * 2 - rango)
    sub += struct.pack(">%dH" % tramos, *codigos) + struct.pack(">H", 0)
    sub += struct.pack(">%dH" % tramos, *codigos)
    sub += struct.pack(">%dH" % tramos, *deltas)
    sub += struct.pack(">%dH" % tramos, *([0] * tramos))
    sub = sub[:2] + struct.pack(">H", len(sub)) + sub[4:]
    cmap = struct.pack(">HHHHIHHI", 0, 2, 0, 3, 20, 3, 1, 20) + sub
    # name: nombres de la fuente (sin "Press Start 2P", que esta reservado)
    nombres = [
        (0, "Copyright 2012 The Press Start 2P Project Authors (cody@zone38.net). "
            "Accented capitals rearranged for Super Alpha Cat Air Padel 5000."),
        (1, "Tildes Gato"), (2, "Regular"), (3, "Tildes Gato Regular 1.0"), (4, "Tildes Gato Regular"),
        (5, "Version 1.0"), (6, "TildesGato-Regular"),
        (13, "This Font Software is licensed under the SIL Open Font License, Version 1.1."),
        (14, "http://scripts.sil.org/OFL"),
    ]
    almacen = b""
    registros = b""
    for id_nombre, texto in nombres:
        crudo = texto_nombre(texto)
        registros += struct.pack(">HHHHHH", 3, 1, 0x409, id_nombre, len(crudo), len(almacen))
        almacen += crudo
    name = struct.pack(">HHH", 0, len(nombres), 6 + len(registros)) + registros + almacen
    # post: version 3 (sin nombres de glifos), letra de ancho fijo
    post = struct.pack(">IihhIIIII", 0x00030000, 0, -125, 125, 1, 0, 0, 0, 0)

    tablas = {"OS/2": os2, "cmap": cmap, "glyf": glyf, "head": head, "hhea": hhea,
              "hmtx": hmtx, "loca": loca, "maxp": maxp, "name": name, "post": post}
    etiquetas = sorted(tablas)
    cuantas = len(etiquetas)
    rango = 16 * 2 ** (cuantas.bit_length() - 1)
    cabecera = struct.pack(">IHHHH", 0x00010000, cuantas, rango, cuantas.bit_length() - 1, cuantas * 16 - rango)
    directorio = b""
    cuerpo = b""
    posicion = 12 + 16 * cuantas
    for etiqueta in etiquetas:
        datos = tablas[etiqueta]
        directorio += struct.pack(">4sIII", etiqueta.encode(), suma(datos), posicion + len(cuerpo), len(datos))
        cuerpo += datos + b"\0" * ((4 - len(datos) % 4) % 4)
    fuente = bytearray(cabecera + directorio + cuerpo)
    # el ajuste del checksum de head: para que la suma de todo el archivo de 0xB1B0AFBA
    ajuste = (0xB1B0AFBA - suma(bytes(fuente))) & 0xFFFFFFFF
    inicio_head = 12 + 16 * cuantas + sum(len(tablas[e]) + (4 - len(tablas[e]) % 4) % 4 for e in etiquetas[:etiquetas.index("head")])
    fuente[inicio_head + 8:inicio_head + 12] = struct.pack(">I", ajuste)
    with open(SALIDA, "wb") as archivo:
        archivo.write(fuente)
    print("fuente escrita en", os.path.normpath(SALIDA), len(fuente), "bytes,", numero - 1, "letras")


if __name__ == "__main__":
    generar()
