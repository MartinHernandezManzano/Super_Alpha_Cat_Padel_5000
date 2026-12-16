# CLAUDE.md — Super Alpha Cat Air Padel 5000

Contexto para retomar este proyecto con Claude Code. Léelo entero antes de tocar nada.

## Qué es

Juego 1 contra 1 en **Godot 4.7 (GDScript)**: air hockey con reglas de pádel, protagonizado por gatos en pixel art. Es el proyecto de la asignatura **Motores de Videojuegos** (2.º DAM, IES Ribera de Castilla) y se va ampliando a lo largo del curso.

- El autor es Martín. Godot y GDScript son nuevos para él, aunque viene de Java/Kotlin.
- `README.md` explica el juego, las reglas y los controles al detalle.
- `CREDITS.md` tiene la autoría y las licencias.
- La ficha de diseño original es un `.docx` de Martín y no está en el repo. Ideas que salen de ella y aún no están hechas: el estado **"distraído"**, en el que un pájaro cruza la pista y altera el control del gato.

## Cómo trabajar con Martín

- **Primero el plan, después el código.** En cambios no triviales, explica el enfoque y espera su confirmación. Hazle preguntas solo si cambian lo que vas a hacer.
- **Explica lo nuevo de Godot o GDScript** (señales, grupos, capas de colisión, autoloads, `await`...) en una o dos frases, sin rollos.
- **Comentarios del código en español, en minúscula y en tono informal**, con `#` cortos. Por ejemplo: `# si es el mismo gato no hace nada`.
- **Código sencillo**, mejor que elegante: `if/else` antes que ternarios o trucos raros. En el código están tipadas las variables (`var x: int`), salvo `get_collider()`, que va sin tipo a propósito.
- **Sangría con tabuladores**, que es lo que usa el proyecto.
- **Sé directo:** sin peloteo, y reconociendo los errores sin rodeos.
- **No hagas commits ni push** salvo que te lo pida. Al terminar, propónle el mensaje de commit.

## Estructura

```
res://
├── scenes/
│   ├── main.tscn                 partido: Pista, Paredes, Ovillo, Player1, Player2, Red, HUD
│   ├── ovillo.tscn               la pelota (CharacterBody2D). Se llama "Ovillo" aunque sea un balón de rugby
│   ├── player/gato.tscn          un solo gato reutilizado para los dos jugadores (export `jugador`)
│   └── ui/
│       ├── seleccion.tscn        elección de gatos: ESCENA PRINCIPAL del proyecto
│       └── seleccion_pelota.tscn elección de pelota
├── scripts/
│   ├── main.gd                   el cerebro: reglas, saque, marcador, iguales/ventaja, fin de partido
│   ├── gato.gd                   movimiento, lectura de teclas, dash, estamina, siesta
│   ├── ovillo.gd                 movimiento, rebotes, bote, aceleración, física del rugby; emite señales
│   ├── seleccion.gd              elección de gatos (no se puede repetir)
│   ├── seleccion_pelota.gd       elección de pelota
│   └── global.gd                 AUTOLOAD "Global": datos de gatos y pelotas + lo elegido
├── assets/
│   ├── padel.jpg                 la pista (960×481, vista cenital)
│   ├── sprites/                  gatos 64×64 (normal y _dormido), pelotas (ovillo 32, basket 40, béisbol 24, rugby 40×26)
│   └── fonts/PressStart2P-Regular.ttf  fuente pixel (licencia OFL), fuente por defecto de toda la GUI
└── docs/pruebas.md               pruebas de la práctica T2.2
```

Flujo de pantallas: `seleccion.tscn` → `seleccion_pelota.tscn` → `main.tscn` → (al ganar) `seleccion.tscn`.

## Arquitectura: quién habla con quién

La regla de oro es que **los objetos avisan y solo Main decide**. No metas lógica de reglas en la pelota ni en los gatos.

- **Ovillo** emite `toca_pared` y `toca_gato(jugador: int)`. Main las conecta **por código** en su `_ready()`.
- **Gato** emite `interact_requested(jugador: int)` al pulsar su tecla de saque. Está conectada **en el editor**, desde Player1 y Player2, a `Main._on_player_interact_requested`. Main decide qué significa:
  - esperando el saque → saca;
  - en juego → `gato.dash()`.
- **Global** (autoload) guarda las listas de gatos y pelotas, y lo elegido (`gato1`, `gato2`, `pelota`). Main lo lee en `_ready()` y llama a:
  - `Player1/2.poner_gato(textura, nombre, textura_dormido)`;
  - `Ovillo.poner_pelota(diccionario)`.
- **Orden de `_ready`:** el de los hijos va antes que el de Main. Por eso los gatos y la pelota se configuran con `poner_gato`/`poner_pelota` y no con exports.

## Reglas implementadas (main.gd)

Estado del punto: `en_juego`, `campo` (1 = izquierda, 2 = derecha), `paredes`, `dueno_ha_golpeado` y `ultimo_golpeador`.

**Punto para el rival del dueño del campo cuando:**
1. Hay más de `max_paredes` (2) paredes en ese campo sin que el dueño golpee.
2. La pelota sale del campo sin que el dueño la haya golpeado. Lo comprueban `cambiar_de_campo()` y `_physics_process`.
3. Hay doble toque del mismo gato.

**Detalles importantes:**
- **El cambio de campo** solo cuenta cuando la pelota cruza la red **entera**: `X_RED ± radio`, con `Ovillo.radio`. Si un gato pegado a la red la toca antes, cuenta como que ya ha llegado a su campo.
- **Un choque, un toque:** en `ovillo.gd`, la misma pared o el mismo gato en menos de `TIEMPO_MISMO_CHOQUE` (0,3 s) cuenta una sola vez. Es imprescindible para el rugby, que al girar roza varias veces.
- **Saque:** el que saca cambia cada 2 puntos (`puntos_jugados % 4`) y la esquina alterna en cada punto. El que resta se coloca en la diagonal.
- **Iguales:** desde `puntos_victoria - 1` para los dos (9-9) hay que ganar de 2 (`partido_ganado()`). El saque pasa a cambiar en cada punto y se muestra "IGUALES" o "VENTAJA <NOMBRE>".
- **Tras cada punto:** `fin_de_punto()` llama con `await` a `mostrar_punto()`, con el marcador grande y el parpadeo, y luego a `preparar_saque()` o a `terminar_partido()`.

## Gato (gato.gd)

- **Teclas:** con las acciones `p1_*`/`p2_*` (arriba, abajo, izquierda, derecha y saque). El P1 juega con WASD y Espacio, y el P2 con las flechas y Enter.
- **Lectura por eje:** `leer_direccion()` lee cada eje con `leer_eje()`. Con dos teclas opuestas pulsadas, **manda la primera** (no uses `Input.get_vector`, que deja el gato parado).
- **Dash:** dura `duracion_dash` y gasta `coste_dash` (60) de `estamina_max` (100). La estamina se recupera más rápido quieto que en movimiento.
- **Siesta:** intentar un dash sin estamina llama a `dormir()`, que dura `duracion_sueno` (1 s). El gato dormido sigue siendo un cuerpo y la pelota rebota en él.
- **Barra de estamina:** es un ProgressBar llamado `Barra`, teñido con `modulate` (verde si se puede hacer dash, roja si no). Solo se ve si no está llena.
- **`reiniciar()`:** se llama al empezar cada punto.

## Pelota (ovillo.gd)

- **Datos:** vienen de `Global.PELOTAS`, una lista de diccionarios con: `nombre`, `texto`, `textura`, `radio`, `inicial`, `aceleracion`, `maxima`, `rebote`, `frenado` y, opcional, `forma` (`"circulo"` por defecto o `"rugby"`).
- **Golpe estilo air hockey:** la dirección va del centro del gato hacia la pelota, y la velocidad se multiplica por `aceleracion` hasta `maxima`.
- **Bote:** `impulso` es velocidad extra al chocar, `velocidad * (rebote - 1)`, que se frena con `frenado`.
- **Rugby:**
  - La colisión es un `ConvexPolygonShape2D` (`PUNTOS_RUGBY`) y el cuerpo **rota** con `giro`.
  - El rebote en las paredes (`rebote_rugby`) es física de sólido rígido simplificada: impulso normal más rozamiento, sin nada aleatorio.
  - Con los gatos (`golpe_rugby`) se desvía como mucho `desvio_gato` grados.
- **Detección de choques:** la detectan los dos lados. La pelota con `move_and_collide` y el gato con `get_slide_collision`, que llama a `ovillo.golpear(self)`. El filtro de 0,3 s evita contar dos veces el mismo golpe.

## Física y colisiones

- **Capas:**
  - Paredes, gatos y pelota en la **capa 1**.
  - La **Red** está **sola en la capa 2**.
  - Los gatos tienen **Mask 1 + 2**: chocan con la red.
  - La pelota tiene **Mask 1**: atraviesa la red.
- **Grupos globales:** `gatos` y `ovillo`. Se usan para saber con qué ha chocado algo.
- **Pista:** la zona jugable va aproximadamente de x 103 a 857 e y 51 a 430, y la red está en x = 480.
- **Viewport:** 960×480, con la ventana a 1440×720 y stretch `canvas_items`. El filtro de textura por defecto es **Nearest** (pixel art).

## Dónde se ajusta cada cosa

| Qué | Dónde |
|---|---|
| `puntos_victoria`, `max_paredes` | Inspector de Main (bajar `puntos_victoria` a 3 para probar la ventaja) |
| velocidad del gato, dash, estamina, siesta | Inspector de `gato.tscn` (exports de `gato.gd`) |
| datos de cada pelota | `scripts/global.gd`, `PELOTAS` |
| comportamiento del rugby | exports de `ovillo.gd`: `friccion_rugby`, `giro_maximo`, `desvio_gato` |
| gatos (nombre, sprite, sprite dormido) | `global.gd`: `NOMBRES`, `TEXTURAS`, `TEXTURAS_DORMIDO` (mismo orden en las tres) |

## Trampas conocidas

- **Recargar en Godot.** Si editas archivos con Godot abierto, al volver a la ventana hay que darle a **Recargar**. Si Martín guarda una pestaña antigua antes de recargar, pisa tus cambios. Avísale siempre.
- **PNG nuevos con `preload`.** Si añades un PNG y a la vez lo usas con `preload` en `global.gd`, Godot puede compilar el script antes de importar la imagen y dar errores en cascada ("Could not resolve external class member PELOTAS"). Se arregla con **Proyecto → Volver a cargar el proyecto actual**.
- **Archivos `.tscn` a mano.** Si los editas a mano, respeta el formato de Godot 4.7: tienen `uid` y `unique_id`. Para cambios grandes de escena es mejor guiar a Martín por el editor o, tras editar, pedirle que abra la escena y la guarde.
- **OneDrive.** El proyecto vive en OneDrive (`...\OneDrive - Educacyl\SEGUNDO\VIDEOJUEGOIS\juego`) y Martín trabaja desde el PC de casa y el de clase. OneDrive ha pisado archivos recién escritos alguna vez: si escribes un archivo, **comprueba que ha quedado bien**.
- **Comprobar errores de script.** Si Godot está en el PATH, `godot --headless --path . --editor --quit` importa el proyecto y muestra los errores de los scripts. La prueba real es jugar con F5.
- **Tests automáticos:** `tests/test_juego.gd` (escena `tests/test_juego.tscn`). Prueban el gorrión, el marcador con iguales y ventaja, el saque, las reglas, la lectura de teclas, el dash, la estamina, la siesta y el filtro de choques (42 comprobaciones). Se lanzan sin abrir el editor:
  `godot --headless --path . res://tests/test_juego.tscn`
  En Windows hay que usar el ejecutable `_console.exe` de Godot para ver la salida. Termina con `RESULTADO: X bien, Y mal` y sale con código 1 si algo falla. Tardan unos 15 segundos, porque algunas pruebas esperan a la animación del marcador.
- **Sigue `docs/TDD.md`:** prueba primero (rojo), luego el código (verde). Pon un ID a cada prueba (G, M, S, R, C, E, P...) y actualiza el catálogo, el registro de ejecuciones y, si arreglas un fallo, la tabla de fallos.
- **Al cambiar reglas o añadir mecánicas, añade su prueba en `tests/test_juego.gd`** y pásalas todas antes de dar el trabajo por bueno. Para lo visual (que se vea bien, que se sienta bien) sigue haciendo falta jugar con F5; los `print` de Main en la pestaña Salida dicen el motivo de cada punto.

## Git

- **Remoto:** `github.com/MartinHernandezManzano/Super_Alpha_Cat_Padel_5000`, rama `master`.
- **Cuentas:** el push va con la cuenta **MartinHernandezManzano** (la URL del remoto lleva ese usuario). Windows tiene guardada otra cuenta (Martin-d-abloh) que da error 403 si se cuela.
- **`.gitignore`:** ignora `.godot/`, `/android/` y `.idea/`. Los `.import` y `.uid` **sí** se suben.
- **Tags:** `T2.2` (entrega de la práctica 2.2) y `prototipo` (primer prototipo completo).
- **Exportación:** hay un preset de exportación para **Windows Desktop**, que genera `../JUEGO.exe`, fuera del repo.

## Historial resumido

1. **Práctica T2.2:** el gato emite una señal propia, un `RoundTimer` y `docs/pruebas.md`.
2. **Prototipo:**
   - dos jugadores, red y golpe estilo air hockey;
   - saque rotativo y reglas de pádel;
   - marcador pixel art con parpadeo;
   - victoria a 10 y selección de gatos.
3. **Ampliaciones:**
   - una tercera pared permitida;
   - dash con estamina y siesta, con sprites dormidos;
   - selección de pelota (ovillo, fútbol, basket, béisbol y rugby) con bote propio de cada una.
4. **Arreglos:**
   - cruzar la red entera;
   - "manda la primera tecla";
   - un choque cuenta un solo toque, que arregla los botes del rugby.
5. **Iguales y ventaja** desde el 9-9, y selección de pelota con una sola frase en vez de estrellas.
