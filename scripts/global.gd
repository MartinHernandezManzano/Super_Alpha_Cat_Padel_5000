extends Node

# los gatos, nombres y texturas en el mismo orden
const NOMBRES = ["Miguel", "Uma", "Tinsel", "Mati", "Кошка", "Yuumi"]
const TEXTURAS = [
	preload("res://assets/sprites/gato_naranja.png"),
	preload("res://assets/sprites/gato_negro.png"),
	preload("res://assets/sprites/gato_blanco.png"),
	preload("res://assets/sprites/gato_gris.png"),
	preload("res://assets/sprites/gato_koshka.png"),
	preload("res://assets/sprites/gato_yuumi.png"),
]

# los mismos gatos con los ojos cerrados, para cuando se duermen
const TEXTURAS_DORMIDO = [
	preload("res://assets/sprites/gato_naranja_dormido.png"),
	preload("res://assets/sprites/gato_negro_dormido.png"),
	preload("res://assets/sprites/gato_blanco_dormido.png"),
	preload("res://assets/sprites/gato_gris_dormido.png"),
	preload("res://assets/sprites/gato_koshka_dormido.png"),
	preload("res://assets/sprites/gato_yuumi_dormido.png"),
]

# y con las pupilas como platos, para cuando pasa el pajaro
const TEXTURAS_DISTRAIDO = [
	preload("res://assets/sprites/gato_naranja_distraido.png"),
	preload("res://assets/sprites/gato_negro_distraido.png"),
	preload("res://assets/sprites/gato_blanco_distraido.png"),
	preload("res://assets/sprites/gato_gris_distraido.png"),
	preload("res://assets/sprites/gato_koshka_distraido.png"),
	preload("res://assets/sprites/gato_yuumi_distraido.png"),
]

# las pelotas: cada una es un diccionario (como un HashMap de java) con sus datos
# radio = tamaño de la colision, inicial/maxima = velocidades, aceleracion = por golpe
# rebote = velocidad extra al chocar (1.0 = nada), frenado = lo rapido que se pierde
# forma = "circulo" si no se pone nada, "rugby" para el balon alargado
const PELOTAS = [
	{
		"nombre": "Ovillo",
		"texto": "LA MÁS NEUTRAL",
		"textura": preload("res://assets/sprites/ovillo.png"),
		"radio": 13.0, "inicial": 380.0, "aceleracion": 1.035, "maxima": 600.0,
		"rebote": 1.3, "frenado": 3.0,
	},
	{
		"nombre": "Fútbol",
		"texto": "SALE RÁPIDO PERO APENAS ACELERA",
		"textura": preload("res://assets/sprites/pelota_futbol.png"),
		"radio": 13.0, "inicial": 430.0, "aceleracion": 1.02, "maxima": 600.0,
		"rebote": 1.4, "frenado": 3.0,
	},
	{
		"nombre": "Basket",
		"texto": "BOTA MUCHO Y LUEGO SE FRENA",
		"textura": preload("res://assets/sprites/pelota_basket.png"),
		"radio": 17.0, "inicial": 330.0, "aceleracion": 1.03, "maxima": 520.0,
		"rebote": 1.8, "frenado": 2.5,
	},
	{
		"nombre": "Béisbol",
		"texto": "PEQUEÑA Y CADA VEZ MÁS RÁPIDA",
		"textura": preload("res://assets/sprites/pelota_beisbol.png"),
		"radio": 10.0, "inicial": 380.0, "aceleracion": 1.05, "maxima": 720.0,
		"rebote": 1.1, "frenado": 4.0,
	},
	{
		"nombre": "Rugby",
		"texto": "REBOTES LOCOS",
		"textura": preload("res://assets/sprites/pelota_rugby.png"),
		"radio": 20.0, "inicial": 380.0, "aceleracion": 1.035, "maxima": 600.0,
		"rebote": 1.15, "frenado": 3.0,
		"forma": "rugby",
	},
]

# los climas de la pista: id (lo que mira main), nombre y frase para el menu,
# y color = tinte que se le da a la foto de la pista (blanco = tal cual)
const CLIMAS = [
	{"id": "dia", "nombre": "Día", "texto": "LA PISTA DE SIEMPRE", "color": Color(1, 1, 1)},
	{"id": "hielo", "nombre": "Hielo", "texto": "LOS GATOS RESBALAN", "color": Color(0.8, 0.92, 1.0)},
	{"id": "niebla", "nombre": "Niebla", "texto": "UNA TARDE EN VALLADOLID", "color": Color(0.88, 0.88, 0.9)},
]

# los extras del partido: que sorpresas salen. id, nombre y frase para el menu,
# y si sale el gorrion (pajaro) y la esfera del dragon que pone super saiyan (fuego)
const EXTRAS = [
	{"id": "normal", "nombre": "Normal", "texto": "SOLO GATOS Y PELOTA", "pajaro": false, "fuego": false},
	{"id": "gorrion", "nombre": "Gorrión", "texto": "UN PÁJARO OS LÍA LOS CONTROLES", "pajaro": true, "fuego": false},
	{"id": "todo", "nombre": "Super saiyan", "texto": "GORRIÓN Y ESFERA DEL DRAGÓN", "pajaro": true, "fuego": true},
]

# posicion en la lista del gato elegido por cada jugador
var gato1: int = 0
var gato2: int = 1
# pelota elegida
var pelota: int = 0
# clima elegido
var clima: int = 0
# extras elegidos: al empezar, todo (como se jugaba antes de poder elegir)
var extras: int = 2
