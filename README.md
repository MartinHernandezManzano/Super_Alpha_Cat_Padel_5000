# Super Alpha Cat Air Padel 5000

Un 1 contra 1 que mezcla el **air hockey** con las **reglas del pádel**, protagonizado por gatetes en pixel art.

Proyecto de la asignatura **Motores de Videojuegos** (2.º DAM, IES Ribera de Castilla), hecho con **Godot 4.7**.

## Cómo jugar

1. **Elige tu gatete:** cada jugador elige el suyo y marca *listo*. No se puede repetir gato.
2. **Elige la pelota:** cualquiera de los dos la cambia y la confirma.
3. **Partido:** gana quien llega antes a **10 puntos** con **2 de diferencia**.
4. Al terminar, se vuelve a la elección de gatos.

### Controles

| Acción | Jugador 1 | Jugador 2 |
|---|---|---|
| Moverse | W A S D | Flechas |
| Elegir gato / pelota | A / D | ← / → |
| Listo / Sacar / Dash | Espacio | Enter |

Si pulsas a la vez dos direcciones contrarias (izquierda y derecha), **manda la que pulsaste primero**. Al soltarla, el gato pasa a la otra. Así nunca se queda parado.

## Reglas

La pelota no bota en el suelo, solo rebota en paredes y gatos. Cada campo tiene un **dueño** (el gato de ese lado), y es **punto para el rival** cuando:

1. La pelota toca **más de 2 paredes** del campo sin que su dueño la golpee entre medias.
2. La pelota **sale del campo sin que su dueño la haya golpeado**. Por ejemplo, entra, pega en el fondo y vuelve a cruzar la red.
3. El dueño la golpea **dos veces seguidas** (doble toque).

El contador de paredes vuelve a 0 cuando la pelota cruza la red o cuando la golpea el dueño. Así se puede jugar con la pared propia, como en el pádel.

Detalles de las reglas:

- **Cruzar la red:** la pelota solo cambia de campo cuando ha pasado la red **entera**, no solo su centro. Si un gato pegado a la red la toca antes, cuenta como que ya ha llegado a su campo.
- **Un choque, un toque:** si la pelota toca la misma pared o el mismo gato varias veces en menos de 0,3 segundos, cuenta como un solo toque.

### Saque y marcador

- **Saque:** el que saca cambia cada 2 puntos y la esquina alterna en cada punto. El que resta se coloca en la diagonal contraria.
- **Iguales y ventaja:** desde el 9-9 hay que ganar de 2. El saque pasa a cambiar **en cada punto** y el marcador muestra "IGUALES" o "VENTAJA" y el nombre del gato.
- **Tras cada punto**, todo se para y sale el marcador grande. El número del que ha ganado el punto parpadea y sube.

## Gatos

Cinco gatos reales: **Miguel**, **Uma**, **Tinsel**, **Mati** y **Кошка**. Cada uno tiene un sprite normal y otro con los ojos cerrados para cuando se duerme.

### Dash, estamina y siesta

- Durante el punto, la tecla de saque hace un **dash**: un acelerón corto en la dirección en la que te mueves. Si estás quieto, no hace nada.
- Cada dash gasta **60 de 100** de estamina. Encima del gato aparece una barra:
  - **verde:** puedes hacer otro dash;
  - **roja:** si haces otro dash, te duermes.
- La estamina se recupera sola: **rápido si estás quieto** y lento si te mueves.
- Intentar un dash sin estamina deja al gato **dormido 1 segundo**: no se mueve y pone cara de dormido. Si la pelota le da, rebota en él y cuenta como toque.
- Cada punto empieza con los gatos descansados.

## Pelotas

| Pelota | Descripción | Tamaño | Salida | Tope | Acelera | Bote |
|---|---|---|---|---|---|---|
| Ovillo | La más neutral | 32 px | 380 | 600 | 3,5 % | +30 % |
| Fútbol | Sale rápido pero apenas acelera | 32 px | 430 | 600 | 2 % | +40 % |
| Basket | Bota mucho y luego se frena | 40 px | 330 | 520 | 3 % | +80 % |
| Béisbol | Pequeña y cada vez más rápida | 24 px | 380 | 720 | 5 % | +10 % |
| Rugby | Rebotes locos | 40 × 25 px | 380 | 600 | 3,5 % | +15 % |

- Velocidades en píxeles por segundo. La **aceleración** se aplica en cada golpe de gato.
- El **bote** es la velocidad extra con la que sale tras chocar, y luego se va frenando hasta su velocidad normal.

### El rugby

Tiene forma de balón de rugby (también la colisión) y **gira** mientras vuela. Sus rebotes no son aleatorios: se calculan como los de un objeto real que gira.

- **Si choca de lado**, rebota casi normal.
- **Si choca de punta**, parte del golpe se convierte en giro y sale con un ángulo raro.
- **Si ya iba girando**, el giro lo desvía hacia un lado, como un balón con efecto.

Con los gatos se tuerce menos (hasta 20° si le das de refilón), para no perder el control.

## Estructura

```
res://
├── scenes/
│   ├── main.tscn                 partido: pista, paredes, red, gatos, pelota y HUD
│   ├── ovillo.tscn               la pelota (cambia de aspecto y forma según la elegida)
│   ├── player/gato.tscn          un mismo gato reutilizado para los dos jugadores
│   └── ui/
│       ├── seleccion.tscn        elección de gatos (escena principal)
│       └── seleccion_pelota.tscn elección de pelota
├── scripts/
│   ├── main.gd                   reglas, saque, marcador, ventaja y fin de partido
│   ├── gato.gd                   movimiento, teclas, dash, estamina y siesta
│   ├── ovillo.gd                 movimiento, rebotes, bote, física del rugby; avisa con señales
│   ├── seleccion.gd              elección de gatos
│   ├── seleccion_pelota.gd       elección de pelota
│   └── global.gd                 Autoload: datos de gatos y pelotas, y lo elegido
├── assets/                       sprites, fuente e imagen de la pista
└── docs/pruebas.md               pruebas de la práctica T2.2
```

### Comunicación entre nodos

- **La pelota** emite `toca_pared` y `toca_gato(jugador)`. No sabe nada de reglas.
- **Los gatos** emiten `interact_requested(jugador)` al pulsar su tecla. Cada gato gestiona su propia estamina y su siesta.
- **Main** escucha todas las señales y decide:
  - si estamos esperando el saque, saca; si estamos en juego, le pide al gato un dash;
  - aplica las reglas, cuenta los puntos y gestiona el saque, las iguales y la ventaja.
- **Global** (Autoload) guarda los datos de gatos y pelotas, y lo que se ha elegido, entre escenas.

## Ajustar el juego

Casi todo se ajusta sin tocar la lógica:

| Qué | Dónde |
|---|---|
| Puntos para ganar y paredes permitidas | Inspector de **Main**: `puntos_victoria`, `max_paredes` |
| Velocidad del gato, dash, estamina y siesta | Inspector de **gato.tscn** |
| Datos de cada pelota (tamaño, velocidades, bote, frenado) | `scripts/global.gd`, lista `PELOTAS` |
| Comportamiento del rugby | Inspector de **ovillo.tscn**: `friccion_rugby`, `giro_maximo`, `desvio_gato` |

Para probar la ventaja sin jugar un partido entero, baja `puntos_victoria` a 3: las iguales empiezan al 2-2.

## Pruebas

El juego tiene pruebas automáticas en `tests/test_juego.gd` (reglas, marcador, saque, gorrión, controles, dash y siesta). Se lanzan sin abrir el editor:

```
godot --headless --path . res://tests/test_juego.tscn
```

En [docs/TDD.md](docs/TDD.md) está la metodología (TDD), el catálogo de pruebas, los fallos encontrados y el registro de ejecuciones.

## Versiones (tags)

- `T2.2`: entrega de la práctica 2.2 (señales, tiempo y arquitectura).
- `prototipo`: primer prototipo jugable completo.

## Créditos

Ver [CREDITS.md](CREDITS.md).
