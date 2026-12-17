# Super Alpha Cat Air Padel 5000

Un 1 contra 1 que mezcla el **air hockey** con las **reglas del pádel**, protagonizado por gatetes en pixel art.

Proyecto de la asignatura **Motores de Videojuegos** (2.º DAM, IES Ribera de Castilla), hecho con **Godot 4.7**.

## Cómo jugar

1. **Elige tu gatete:** cada jugador elige el suyo y marca *listo*. No se puede repetir gato.
2. **Elige la pelota:** cualquiera de los dos la cambia y la confirma.
3. **Elige los extras:** **normal** (solo gatos y pelota), **gorrión** (sale el gorrión, que lía los controles) o **super saiyan** (el gorrión y la esfera del dragón). Al abrir el juego está marcado normal. También lo elige cualquiera de los dos.
4. **Elige el clima:** día, hielo o niebla. También lo elige cualquiera de los dos.
5. **Partido:** gana quien llega antes a **10 puntos** con **2 de diferencia**.
6. Al terminar, **Espacio o Enter** da la **revancha** con los mismos gatos, pelota, extras y clima, y **Esc** vuelve a la elección de gatos.

### Controles

| Acción | Jugador 1 | Jugador 2 |
|---|---|---|
| Moverse | W A S D | Flechas |
| Elegir gato / pelota / extras / clima | A / D | ← / → |
| Listo / Sacar / Dash | Espacio | Enter |
| Pausa (Esc: seguir, R: revancha, Q: salir al menú) | Esc | Esc |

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
- **Tras cada punto**, suena el silbato, todo se para y sale el marcador grande con un **cartel que dice por qué**: "¡3 PAREDES!", "¡DOBLE TOQUE!" o "¡NO LA HA TOCADO!", y para quién es el punto. El número del que ha ganado el punto parpadea y sube.

### Sonido y sensación de golpe

- **Sonidos 8-bit** para todo: golpes, paredes, saque, dash, siesta, gorrión, silbato de falta, punto, victoria, pausa y menús. Y **clips de Dragon Ball** para el super saiyan: la transformación en ultra instinto al coger la bola de fuego y el aura del super saiyan 2 en bucle mientras dura (ver CREDITS.md).
- **Golpe de fuego:** el juego se congela una centésima y la pantalla tiembla. Un golpe a tope de velocidad también tiene un parón cortito.
- **Paredes:** salta un polvillo de píxeles en cada rebote.
- **Gatos:** se aplastan al golpear y se estiran al hacer dash.

## Gatos

Seis gatos: **Miguel**, **Uma**, **Tinsel**, **Mati**, **Кошка** y **Yuumi**. Cada uno tiene tres caras: la normal, una con los ojos cerrados para cuando se duerme y otra con las pupilas como platos para cuando se distrae.

### Dash, estamina y siesta

- Durante el punto, la tecla de saque hace un **dash**: un acelerón corto en la dirección en la que te mueves. Si estás quieto, no hace nada.
- Cada dash gasta **60 de 100** de estamina. Encima del gato aparece una barra:
  - **verde:** puedes hacer otro dash;
  - **roja:** si haces otro dash, te duermes.
- La estamina se recupera sola: **rápido si estás quieto** y lento si te mueves.
- Intentar un dash sin estamina deja al gato **dormido 1 segundo**: no se mueve y pone cara de dormido. Si la pelota le da, rebota en él y cuenta como toque.
- Cada punto empieza con los gatos descansados.

## Sorpresas del partido

Salen según los **extras** elegidos antes del partido: con *normal* no sale ninguna, con *gorrión* solo el gorrión y con *super saiyan* las dos.

### El gorrión (gato distraído)

Un gorrión cruza la pista de vez en cuando: el primero en el **toque 8** del partido y los siguientes cada **4 a 16 toques**, al azar. Mientras cruza (**1,5 segundos**), **los dos gatos se distraen** y sus **controles van al revés**: arriba es abajo y derecha es izquierda (el dash también). Al irse el pájaro, todo vuelve a la normalidad.

### La bola de fuego

En el **toque 12** del partido aparece la **bola de fuego** encima de la red, y luego otra cada **10 a 20 toques**. Aunque se llame así, se dibuja como una **esfera del dragón** de 4 estrellas, con un halo dorado que late y destellos, para que se vea que es algo bueno que hay que coger. Revolotea a lo loco por la pista unos **8 segundos** (parpadea antes de irse). La pelota la atraviesa.

- El gato que la toca **se pone en modo super saiyan**, tapado por un **estallido blanco** con fogonazo en toda la pantalla: el gato entero se vuelve dorado, le salen tres mechones de punta de su propio pelo, ojos de anime blancos con el iris verde, cejas de enfadado y un **aura de ki** dorada con lenguas de fuego que tiemblan y rayitas de luz que suben. Al transformarse suena la **transformación de Goku** y, mientras dura, el **aura**. Sus **2 golpes siguientes** salen al **doble de velocidad**, aunque pasen del tope de la pelota. Al gastarlos, vuelve a ser un gato normal.
- Tras un golpe de fuego, la pelota **arde** y deja una **estela de llamas** hasta el siguiente golpe normal, que la devuelve a su tope.
- El saque no gasta golpes de fuego. Si el punto acaba, el gato sigue en super saiyan, pero la bola de fuego que estuviera volando desaparece.

## Climas

| Clima | Qué pasa |
|---|---|
| Día | La pista tal cual. |
| Hielo | Pista azulada con escarcha. Los gatos **arrancan casi normal**, pero **derrapan** al girar y **resbalan** al frenar o al dar la vuelta. |
| Niebla | Van pasando nubes que **oscurecen** lo que tienen debajo, sin taparlo (un guiño a Valladolid). |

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

## Escenas de demostración

En `scenes/demos/` hay una escena por efecto, que lo deja **activo todo el rato** para verlo sin jugar un partido: `demo_saiyan`, `demo_transformacion` (la esfera va hacia un gato y lo transforma, una y otra vez), `demo_distraido`, `demo_llamas` (pelota en llamas), `demo_bola_fuego`, `demo_hielo` y `demo_niebla`.

Y `demo_sonidos`: una pantalla con todos los sonidos, uno por tecla (de la **Q** a la **F**), y con la **G** se enciende y se apaga el zumbido del aura.

- **Cómo se usan:** en el editor, abre la escena con doble clic en el panel *Sistema de archivos* y pulsa **F6** (*Ejecutar escena actual*). F5 sigue lanzando el juego normal.
- Es un partido de verdad, pero **sin reglas ni puntos**: los gatos se mueven con sus teclas desde el principio.
- Las de efectos usan el mismo script, `scripts/demos/demo.gd`. El efecto se elige en el inspector, con el desplegable `efecto`.

## Estructura

```
res://
├── scenes/
│   ├── main.tscn                 partido: pista, paredes, red, gatos, pelota y HUD
│   ├── ovillo.tscn               la pelota (cambia de aspecto y forma según la elegida)
│   ├── player/gato.tscn          un mismo gato reutilizado para los dos jugadores
│   ├── ui/
│   │   ├── seleccion.tscn        elección de gatos (escena principal)
│   │   ├── seleccion_pelota.tscn elección de pelota
│   │   ├── seleccion_extras.tscn elección de extras (normal, gorrión o super saiyan)
│   │   └── seleccion_clima.tscn  elección de clima
│   └── demos/                    una escena por efecto y otra con los sonidos, para verlo sin jugar (F6)
├── scripts/
│   ├── main.gd                   reglas, saque, marcador, ventaja y fin de partido
│   ├── gato.gd                   movimiento, teclas, dash, estamina y siesta
│   ├── ovillo.gd                 movimiento, rebotes, bote, física del rugby; avisa con señales
│   ├── seleccion.gd              elección de gatos
│   ├── seleccion_pelota.gd       elección de pelota
│   ├── seleccion_extras.gd       elección de extras
│   ├── seleccion_clima.gd        elección de clima (con el clima en vivo de fondo)
│   ├── pajaro.gd                 gorrión que cruza la pista
│   ├── bola_fuego.gd             la bola del power up (dibujada como esfera del dragón) que vuela por la pista
│   ├── destello.gd               estallido blanco de la transformación
│   ├── llamas.gd                 partículas de fuego pixel art (estela de la pelota)
│   ├── saiyan.gd                 super saiyan: dora el sprite del gato y dibuja los mechones, los ojos de anime y las cejas
│   ├── aura_ki.gd                aura de ki con forma de llama y rayitas de luz, detrás del gato
│   ├── demos/demo.gd             script de las escenas de demostración
│   ├── demos/demo_sonidos.gd     pantalla para probar los sonidos con el teclado
│   ├── menu_pausa.gd             menú de pausa (avisa con señales y main decide)
│   ├── sonido.gd                 Autoload: toca los sonidos (Sonido.tocar("pared"))
│   ├── escarcha.gd               dibujo del hielo encima de la pista
│   ├── nube.gd                   nube de niebla
│   └── global.gd                 Autoload: datos de gatos, pelotas y climas, y lo elegido
├── assets/                       sprites, sonidos (audio/), fuente e imagen de la pista
├── herramientas/                 generar_sonidos.py (sonidos 8-bit) y generar_fuente_tildes.py (mayúsculas con tilde), python sin librerías; generar_icono.gd (el icono) y recortar_dragon_ball.gd (los clips), con Godot
├── tests/                        pruebas automáticas
└── docs/                         TDD.md (pruebas) y pruebas.md (práctica T2.2)
```

### Comunicación entre nodos

- **La pelota** emite `toca_pared` y `toca_gato(jugador)`. No sabe nada de reglas.
- **Los gatos** emiten `interact_requested(jugador)` al pulsar su tecla. Cada gato gestiona su propia estamina y su siesta.
- **La bola de fuego** emite `cogida(jugador)` cuando un gato la toca.
- **El menú de pausa** emite `seguir`, `revancha` y `salir`.
- **Main** escucha todas las señales y decide:
  - si estamos esperando el saque, saca; si estamos en juego, le pide al gato un dash;
  - aplica las reglas, cuenta los puntos y gestiona el saque, las iguales y la ventaja;
  - suelta el gorrión y la bola de fuego según los toques, distrae o prende a los gatos y aplica el clima.
- **Global** (Autoload) guarda los datos de gatos, pelotas y climas, y lo que se ha elegido, entre escenas.
- **Sonido** (Autoload) toca los sonidos desde cualquier script. Cada objeto toca los suyos (la pelota, el rebote; el gato, el dash); el sonido no decide nada.

## Ajustar el juego

Casi todo se ajusta sin tocar la lógica:

| Qué | Dónde |
|---|---|
| Puntos para ganar y paredes permitidas | Inspector de **Main**: `puntos_victoria`, `max_paredes` |
| Velocidad del gato, dash, estamina y siesta | Inspector de **gato.tscn** |
| Datos de cada pelota (tamaño, velocidades, bote, frenado) | `scripts/global.gd`, lista `PELOTAS` |
| Comportamiento del rugby | Inspector de **ovillo.tscn**: `friccion_rugby`, `giro_maximo`, `desvio_gato` |
| Gorrión y bola de fuego (cuándo salen) | Inspector de **Main**: `toques_primer_pajaro`, `toques_primer_fuego` y sus mínimos y máximos |
| Cuánto dura la distracción | `velocidad` de `scripts/pajaro.gd` (cruza 1060 px) |
| Golpes de fuego y cuánto multiplican | Inspector de **gato.tscn** (`golpes_por_fuego`) y de **ovillo.tscn** (`multiplicador_fuego`) |
| Cuánto resbalan los gatos en el hielo | Inspector de **gato.tscn**: `arranque_hielo` (lo rápido que arrancan) y `agarre_hielo` (más bajo = derrapa y resbala más) |
| Cómo revolotea la bola de fuego | `scripts/bola_fuego.gd`: `velocidad`, `aleteo` |
| Pelo y aura del super saiyan | `scripts/saiyan.gd` (lista `MECHONES` y colores) y `scripts/aura_ki.gd` (`LENGUAS`, tamaños y colores) |
| Nubes de la niebla | Inspector de **Main** (`nubes_al_empezar`, segundos entre nubes) y colores en `scripts/nube.gd` |
| Tinte de la pista en cada clima | `scripts/global.gd`, lista `CLIMAS` |
| Qué trae cada opción de extras | `scripts/global.gd`, lista `EXTRAS` (`pajaro` y `fuego`) |
| El icono del juego | `herramientas/generar_icono.gd` (se cambia y se vuelve a lanzar con `godot --headless --path . --script res://herramientas/generar_icono.gd`): escribe `icon.png` (proyecto y pantalla de carga) e `icon.ico` (el `.exe`) |
| Los sonidos | `herramientas/generar_sonidos.py` (se cambia y se vuelve a lanzar: `python herramientas/generar_sonidos.py`). Uno con el mismo nombre en `assets/audio/dragon_ball/` manda sobre el sintetizado; esos se recortan con `herramientas/recortar_dragon_ball.gd` |
| Las mayúsculas con tilde (Á É Í Ó Ú Ü Ñ) | `herramientas/generar_fuente_tildes.py` (se cambia y se vuelve a lanzar) |
| Temblor y parón de los golpes | `efectos_de_golpe()` en `scripts/main.gd` |

Para probar la ventaja sin jugar un partido entero, baja `puntos_victoria` a 3: las iguales empiezan al 2-2.

## Pruebas

El juego tiene pruebas automáticas en `tests/test_juego.gd` (reglas, marcador, saque, gorrión, gato distraído, bola de fuego, extras, climas, controles, dash, siesta, sonidos, cartel, pausa y sensación de golpe). Se lanzan sin abrir el editor:

```
godot --headless --path . res://tests/test_juego.tscn
```

En [docs/TDD.md](docs/TDD.md) está la metodología (TDD), el catálogo de pruebas, los fallos encontrados y el registro de ejecuciones.

## Versiones (tags)

- `T2.2`: entrega de la práctica 2.2 (señales, tiempo y arquitectura).
- `prototipo`: primer prototipo jugable completo.

## Créditos

Ver [CREDITS.md](CREDITS.md).
