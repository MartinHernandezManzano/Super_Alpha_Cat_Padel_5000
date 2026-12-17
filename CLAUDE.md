# CLAUDE.md — Super Alpha Cat Air Padel 5000

Contexto para retomar este proyecto con Claude Code. Léelo entero antes de tocar nada.

## Qué es

Juego 1 contra 1 en **Godot 4.7 (GDScript)**: air hockey con reglas de pádel, protagonizado por gatos en pixel art. Es el proyecto de la asignatura **Motores de Videojuegos** (2.º DAM, IES Ribera de Castilla) y se va ampliando a lo largo del curso.

- El autor es Martín. Godot y GDScript son nuevos para él, aunque viene de Java/Kotlin.
- `README.md` explica el juego, las reglas y los controles al detalle.
- `CREDITS.md` tiene la autoría y las licencias.
- La ficha de diseño original es un `.docx` de Martín y no está en el repo. De ella sale el estado **"distraído"** (un pájaro cruza la pista y altera al gato), ya hecho.

## Cómo trabajar con Martín

- **Primero el plan, después el código.** En cambios no triviales, explica el enfoque y espera su confirmación. Hazle preguntas solo si cambian lo que vas a hacer.
- **Explica lo nuevo de Godot o GDScript** (señales, grupos, capas de colisión, autoloads, `await`...) en una o dos frases, sin rollos.
- **Comentarios del código en español, en minúscula y en tono informal**, con `#` cortos. Por ejemplo: `# si es el mismo gato no hace nada`.
- **Código sencillo**, mejor que elegante: `if/else` antes que ternarios o trucos raros. En el código están tipadas las variables (`var x: int`), salvo `get_collider()`, que va sin tipo a propósito.
- **Tipos de nuestros scripts con `preload`, no con `class_name`:** `const Gato = preload("res://scripts/gato.gd")` y luego `var gato: Gato`. `class_name` depende de la caché global de clases que rellena el editor, y las pruebas headless podrían no verla.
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
│   ├── ui/
│   │   ├── seleccion.tscn        elección de gatos: ESCENA PRINCIPAL del proyecto
│   │   ├── seleccion_pelota.tscn elección de pelota
│   │   ├── seleccion_extras.tscn elección de extras (copiada a mano de la de pelota, sin uid)
│   │   └── seleccion_clima.tscn  elección de clima (copiada a mano de la de pelota, sin uid)
│   └── demos/demo_*.tscn         una escena por efecto, siempre activo (F6): saiyan, transformacion, distraido,
│                                 llamas, bola_fuego, hielo, niebla. Todas con scripts/demos/demo.gd y su export `efecto`.
│                                 Y demo_sonidos.tscn (scripts/demos/demo_sonidos.gd): un sonido por tecla (Q..F; G enciende y apaga el zumbido del aura)
├── scripts/
│   ├── main.gd                   el cerebro: reglas, saque, marcador, iguales/ventaja, fin de partido
│   ├── gato.gd                   movimiento, lectura de teclas, dash, estamina, siesta
│   ├── ovillo.gd                 movimiento, rebotes, bote, aceleración, física del rugby; emite señales
│   ├── seleccion.gd              elección de gatos (no se puede repetir)
│   ├── seleccion_pelota.gd       elección de pelota
│   ├── seleccion_extras.gd       elección de extras; la foto del super saiyan lleva encima los nodos Saiyan y AuraKi de verdad
│   ├── seleccion_clima.gd        elección de clima, con el clima en vivo en el fondo
│   ├── pajaro.gd                 gorrión que cruza la pista y distrae (se crea desde código, sin escena)
│   ├── bola_fuego.gd             Area2D que vuela por la pista, dibujada como esfera del dragón; emite cogida(jugador) (desde código)
│   ├── destello.gd               estallido blanco al transformarse: círculo que crece, se vacía y se borra solo (desde código)
│   ├── llamas.gd                 CPUParticles2D de fuego pixel art: estela de la pelota (desde código)
│   ├── saiyan.gd                 `dorar(textura)` (static) hace la versión dorada del sprite; el nodo dibuja 3 MECHONES de bézier que se funden con la cabeza (`poner_silueta`), ojos de anime y cejas
│   ├── aura_ki.gd                aura de ki (llama dorada semitransparente con 3 lenguas, redibujada a 15 fps) + rayitas, detrás del sprite
│   ├── demos/demo.gd             monta main.tscn sin reglas y fuerza un efecto en _process
│   ├── escarcha.gd               dibujo del hielo con _draw, hijo de la Pista (desde código)
│   ├── nube.gd                   nube de niebla con _draw y mezcla MUL (desde código)
│   ├── menu_pausa.gd             CanvasLayer de pausa (desde código, process_mode ALWAYS); emite seguir/revancha/salir
│   ├── sonido.gd                 AUTOLOAD "Sonido": Sonido.tocar(nombre, tono), 8 reproductores por turnos
│   └── global.gd                 AUTOLOAD "Global": datos de gatos, pelotas, extras y climas + lo elegido
├── assets/
│   ├── padel.jpg                 la pista (960×481, vista cenital)
│   ├── sprites/                  gatos 64×64 (normal, _dormido y _distraido), pelotas (ovillo 32, basket 40, béisbol 24,
│   │                             rugby 40×26), pajaro.png (hoja de 2 fotogramas de aleteo, 72×30)
│   ├── audio/                    15 .wav 8-bit generados con herramientas/generar_sonidos.py (nombres = Sonido.NOMBRES)
│   │                             y dragon_ball/: clips de Dragon Ball (transformacion.wav, aura.wav) que mandan sobre el .wav sintetizado
│   └── fonts/                    fuente_juego.tres = FUENTE POR DEFECTO de toda la GUI (project.godot, theme/custom_font):
│                                 FontVariation con TildesGato-Regular.ttf delante y PressStart2P-Regular.ttf de fallback
├── herramientas/generar_sonidos.py  sintetiza los sonidos (python sin librerías); relanzarlo tras cambiarlo
├── herramientas/generar_fuente_tildes.py  escribe TildesGato-Regular.ttf a mano (tablas TrueType, sin librerías)
├── herramientas/generar_icono.gd  hace icon.png (proyecto y pantalla de carga) e icon.ico (el .exe) con Miguel y el ovillo
├── herramientas/recortar_dragon_ball.gd  recorta los clips originales (herramientas/dragon_ball/, con .gdignore) a assets/audio/dragon_ball
├── tests/test_juego.gd/.tscn     pruebas automáticas (ver docs/TDD.md)
└── docs/
    ├── TDD.md                    metodología de pruebas, catálogo, fallos y registro de ejecuciones
    └── pruebas.md                pruebas manuales de la práctica T2.2
```

Flujo de pantallas: `seleccion.tscn` → `seleccion_pelota.tscn` → `seleccion_extras.tscn` → `seleccion_clima.tscn` → `main.tscn` → (al ganar) `seleccion.tscn`.

## Arquitectura: quién habla con quién

La regla de oro es que **los objetos avisan y solo Main decide**. No metas lógica de reglas en la pelota ni en los gatos.

- **Ovillo** emite `toca_pared` y `toca_gato(jugador: int)`. Main las conecta **por código** en su `_ready()`.
- **Gato** emite `interact_requested(jugador: int)` al pulsar su tecla de saque. Está conectada **en el editor**, desde Player1 y Player2, a `Main._on_player_interact_requested`. Main decide qué significa:
  - esperando el saque → saca;
  - en juego → `gato.dash()`.
- **BolaFuego** emite `cogida(jugador: int)`. Main la conecta por código al crearla y llama a `gato.encender()`.
- **MenuPausa** emite `seguir`, `revancha` y `salir`. Main lo crea en `_ready()`, lo abre con Esc (`pausar(true)`) y decide qué hacer con cada señal. **Ojo:** con `revancha` y `salir` Main cambia de escena en ese mismo momento, así que quien emite una señal así no puede hacer nada después (ni `get_viewport()`): primero todo lo suyo y la señal al final.
- **Sonido** (autoload) no decide nada: cada objeto toca sus sonidos (`ovillo.gd` golpe, pared y saque; `gato.gd` dash, siesta, transformación y el zumbido del aura; Main pío, falta, punto, victoria y pausa; las pantallas de selección, los de menú). **Sin maullidos:** se probaron (uno por golpe, con un tono por gato) y Martín pidió quitarlos.
- **Clips antes que sintetizados:** `Sonido` carga `assets/audio/dragon_ball/<nombre>.wav` o `.mp3` si existe y si no `assets/audio/<nombre>.wav`. Así entran los clips de Dragon Ball (sin licencia libre, ver CREDITS.md); si se borran, vuelven los sintetizados. A los clips no se les varía el tono (llevan voces).
- **Recorte de los clips:** `herramientas/recortar_dragon_ball.gd` (`godot --headless --path . --script res://herramientas/recortar_dragon_ball.gd`) decodifica los mp3 originales con `AudioStreamPlayback.mix_audio()` y guarda wav. La transformación es solo el golpe y su estruendo (1,55–5,35 s del ultra instinto, 3,8 s). El aura es el zumbido con rayitos del super saiyan 2 sin su golpe inicial (3,22–12,28 s), con un **fundido cruzado** de 0,4 s: el principio se mezcla con lo que venía justo después del final, y así el bucle no tiene costura. Los cortes se eligieron analizando el volumen y lo agudo cada 0,05 s (Claude no oye). Antes eran los clips enteros y, al repetirse, el aura pegaba su golpe inicial cada 15 s. Hubo también un kamehameha en el golpe de fuego: se quitó porque sobraba y se solapaba (el golpe de fuego usa el sintetizado).
- **Sonidos en bucle:** los de `Sonido.EN_BUCLE` (el `aura`) se ponen en bucle al cargarlos (`loop` en mp3, `LOOP_FORWARD` en wav). Como los reproductores de Sonido van por turnos y los cortarían, el gato lleva dos propios: `voz` (la transformación, 12 s) y `zumbido` (el aura). `poner_saiyan(false)` apaga los dos bajando el volumen con un Tween.
- **Pájaro:** Main se engancha a su `tree_exited` (señal de Godot al borrarse) para quitar la distracción.
- **Global** (autoload) guarda las listas de gatos, pelotas, extras y climas, y lo elegido (`gato1`, `gato2`, `pelota`, `extras`, `clima`). Main lo lee en `_ready()` y llama a:
  - `Player1/2.poner_gato(textura, nombre, textura_dormido, textura_distraido)`;
  - `Ovillo.poner_pelota(diccionario)`;
  - `aplicar_clima()`.
- **Excepción a "solo Main decide":** el golpe de fuego lo resuelve la pelota en `golpear()`, preguntando a `gato.gastar_golpe_fuego()`, porque la velocidad se calcula ahí. Quién se prende lo decide Main.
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
- **Tras cada punto:** `fin_de_punto(ganador, motivo, falta)` toca el silbato y enseña `cartel` (Label del HUD creado por código) con `falta` ("¡3 PAREDES!", "¡DOBLE TOQUE!", "¡NO LA HA TOCADO!") y "PUNTO PARA <NOMBRE>". Luego llama con `await` a `mostrar_punto()`, con el marcador grande y el parpadeo (que quita el cartel al acabar), y después a `preparar_saque()` o a `terminar_partido()`. `motivo` es solo para el `print`.
- **`espera()` usa `create_timer(segundos, false)`:** con el juego en pausa, la animación del marcador también se para.
- **Fin del partido:** Espacio o Enter = `revancha()` (`reload_current_scene`, Global conserva lo elegido); Esc = `volver_al_menu()`.

## Sensación de golpe (main.gd, gato.gd, ovillo.gd)

- **Parón y temblor:** `efectos_de_golpe()`, al principio de `_on_ovillo_toca_gato` (antes de mirar `en_juego`, para que también vaya en las demos). Golpe de fuego: `temblor = 7` y `paron(0.09)`; golpe a ≥ 98 % de la máxima: `paron(0.035)`.
- **`paron()`** baja `Engine.time_scale` a 0,05 y espera con un temporizador que ignora la escala de tiempo. `_exit_tree()` lo deja en 1 por si se cierra la escena a medias.
- **Temblor:** Main crea una `Camera2D` con `ANCHOR_MODE_FIXED_TOP_LEFT` (se ve igual que sin cámara) y `_process` mueve su `offset` mientras `temblor` baja a 30 px/s. El HUD no tiembla porque es un CanvasLayer.
- **Aplastar y estirar:** `gato.dar_golpe(direccion)` (la llama la pelota al golpear y al sacar) llama a `cambiar_forma()`, un Tween que devuelve `Sprite2D` y `saiyan` a escala 1 con `TRANS_BACK`. El dash estira en su dirección.
- **Polvillo:** `ovillo.soltar_polvo()` en cada pared que cuenta: `CPUParticles2D` de un solo disparo, hija de Main, que se borra con su señal `finished`. `ovillo.polvos` cuenta los que salen (para las pruebas).

## Gatos

Seis gatos en `global.gd` (`NOMBRES`, `TEXTURAS`, `TEXTURAS_DORMIDO`, `TEXTURAS_DISTRAIDO`, en el mismo orden): **Miguel** (naranja), **Uma** (negra), **Tinsel** (ragdoll blue point: cara gris azulada, orejas oscuras, pelo crema alrededor y ojos azul claro, repintado a partir de una foto suya con un script de Godot que cambia los colores del dibujo anterior), **Mati** (gris atigrada), **Кошка** (atigrada, sacada de una foto de la gata de Martín) y **Yuumi** (gris entera, ojos azules). Cada uno tiene sprite normal, `_dormido` y `_distraido` (pupilas dilatadas). Los sprites se generan por código (Pillow), partiendo de un dibujo a 32×32 ampliado ×2 con vecino más próximo.

## Gato (gato.gd)

- **Teclas:** con las acciones `p1_*`/`p2_*` (arriba, abajo, izquierda, derecha y saque). El P1 juega con WASD y Espacio, y el P2 con las flechas y Enter.
- **Lectura por eje:** `leer_direccion()` lee cada eje con `leer_eje()`. Con dos teclas opuestas pulsadas, **manda la primera** (no uses `Input.get_vector`, que deja el gato parado).
- **Dash:** dura `duracion_dash` y gasta `coste_dash` (60) de `estamina_max` (100). La estamina se recupera más rápido quieto que en movimiento.
- **Siesta:** intentar un dash sin estamina llama a `dormir()`, que dura `duracion_sueno` (1 s). El gato dormido sigue siendo un cuerpo y la pelota rebota en él.
- **Barra de estamina:** es un ProgressBar llamado `Barra`, teñido con `modulate` (verde si se puede hacer dash, roja si no). Solo se ve si no está llena.
- **Caras:** `poner_cara()` elige el sprite: dormido manda sobre distraído, y si no, el normal. En super saiyan (`golpes_fuego > 0`) usa las mismas en dorado (`textura_dorada*`, hechas en `poner_gato()` con `Saiyan.dorar()`).
- **Distraído:** `distraer(si)` lo pone o lo quita. `leer_direccion()` devuelve la dirección al revés mientras dure (y el dash, que la usa, también).
- **Prendido = super saiyan:** `encender()` le da `golpes_por_fuego` (2) en `golpes_fuego` toca "transformacion" y llama a `poner_saiyan(true)`, que pone las caras doradas (`poner_cara()`), enciende el `zumbido` y enseña `saiyan` (pelo y ojos, última hija, encima del sprite) y `aura` (primera hija con `move_child(aura, 0)`, detrás del sprite). `gastar_golpe_fuego()` la llama la pelota y devuelve si ese golpe va con fuego; al llegar a 0 quita el modo saiyan. **No** se apaga entre puntos.
- **Plantilla de los sprites:** los seis gatos comparten la plantilla de 32×32: ojos en las columnas 8–11 y 20–23, filas 16–19; la cabeza ocupa las columnas 3–28. `saiyan.gd` depende de eso. Si se añade un gato con otra plantilla, el pelo y los ojos no encajarán.
- **Hielo:** con `en_hielo`, `calcular_velocidad()` parte la velocidad en "hacia donde quiere ir" (acelera rápido con `arranque_hielo`, 2500) y "de lado o al revés" (se pierde despacio con `agarre_hielo`, 1000). Así arranca casi normal, pero derrapa al girar y resbala al frenar. El dash y la siesta no cambian.
- **`reiniciar()`:** se llama al empezar cada punto. Despierta, quita la distracción y pone `velocity` a cero (si no, en hielo arrastraría el resbalón del punto anterior).

## Pelota (ovillo.gd)

- **Datos:** vienen de `Global.PELOTAS`, una lista de diccionarios con: `nombre`, `texto`, `textura`, `radio`, `inicial`, `aceleracion`, `maxima`, `rebote`, `frenado` y, opcional, `forma` (`"circulo"` por defecto o `"rugby"`).
- **Golpe estilo air hockey:** la dirección va del centro del gato hacia la pelota, y la velocidad se multiplica por `aceleracion` hasta `maxima`.
- **Bote:** `impulso` es velocidad extra al chocar, `velocidad * (rebote - 1)`, que se frena con `frenado`.
- **Rugby:**
  - La colisión es un `ConvexPolygonShape2D` (`PUNTOS_RUGBY`) y el cuerpo **rota** con `giro`.
  - El rebote en las paredes (`rebote_rugby`) es física de sólido rígido simplificada: impulso normal más rozamiento, sin nada aleatorio.
  - Con los gatos (`golpe_rugby`) se desvía como mucho `desvio_gato` grados.
- **Fuego:** en `golpear()`, si `gato.gastar_golpe_fuego()`, la velocidad (ya con su tope) se multiplica por `multiplicador_fuego` (2) y `poner_llamas(true)` enciende la `estela` y tiñe el sprite. El siguiente golpe normal la vuelve a su tope (por el `min`) y la apaga. `parar()` también la apaga. El saque no gasta fuego.
- **Detección de choques:** la detectan los dos lados. La pelota con `move_and_collide` y el gato con `get_slide_collision`, que llama a `ovillo.golpear(self)`. El filtro de 0,3 s evita contar dos veces el mismo golpe.

## Extras (global.gd + main.gd)

- `Global.EXTRAS`: diccionarios con `id` (`normal`, `gorrion`, `todo`), `nombre`, `texto`, `pajaro` y `fuego`. Se eligen en `seleccion_extras.tscn`, entre la pelota y el clima. Por defecto `Global.extras = 0` (normal). Las pruebas guardan ese valor para K-01 y ponen "todo" al arrancar, porque las del gorrión y la esfera los necesitan.
- Main copia `pajaro` y `fuego` en `hay_pajaros` y `hay_fuego` en su `_ready()`, y `contar_toque()` solo suelta el gorrión o la esfera si toca. Las demos no se ven afectadas: llaman a `soltar_pajaro()` y `soltar_bola_fuego()` directamente.

## Gorrión (pajaro.gd + main.gd)

- **Cuándo sale:** Main cuenta los toques válidos de gato de **todo el partido** en `toques_partido`. El saque cuenta; los toques que acaban en falta, no. El primer pájaro sale en el toque `toques_primer_pajaro` (8). Cada vez que sale uno, el siguiente se fija a `toques_partido + randi_range(min, max)` (4–16, uniforme). La cuenta no se reinicia entre puntos.
- **Cómo es:** `soltar_pajaro()` crea `Pajaro.new()` y lo añade a Main. Entra por un lado al azar y a una altura al azar, cruza aleteando (2 fotogramas, `sprite.hframes = 2`) con un pequeño vaivén, y se borra al salir. **No tiene colisión.** Usa `load()` y no `preload()` para el PNG.
- **Distrae a los dos gatos** mientras está en pantalla: controles al revés. La duración la marca su `velocidad` (700 px/s → 1,5 s para 1060 px). Main lleva `pajaros_en_pista` por si coinciden dos.

## Bola de fuego (bola_fuego.gd + main.gd)

- **Cuándo sale:** como el gorrión, por `toques_partido`: la primera en el toque `toques_primer_fuego` (12) y luego cada 10–20. Si ya hay una volando no sale otra.
- **Cómo es:** `Area2D` (capa 0, máscara 1) creada desde código, sale encima de la red a una altura al azar, revolotea (240 px/s, cambia de rumbo cada 0,2–0,5 s y se mueve de lado a lado con `aleteo`), rebota en los bordes de la pista y se va a los `duracion` (8) s, parpadeando los 2 últimos. Se dibuja con `_draw` como una **esfera del dragón** de 4 estrellas (cuadros de 2 px y estrellas de 1 px), con halo dorado que late y tres destellos que giran; **sin llamas**, que la hacían parecer peligrosa. La pelota la atraviesa. En el código y en la documentación se sigue llamando "bola de fuego".
- **Al cogerla:** `_on_bola_fuego_cogida()` crea un `Destello` en el gato (z 9), llama a `fogonazo()` (ColorRect blanco en el HUD llamado "Fogonazo", que se desvanece en 0,3 s), pone `temblor = 4` y enciende al gato. El estallido empieza opaco y tapa el cambio a dorado.
- **`demo_transformacion`:** `ciclo_transformacion()` de `demo.gd` suelta la esfera quieta al lado de un gato, la lleva hasta él con un Tween, lo deja 3 s en super saiyan y pasa al otro.
- **Fin de punto:** `fin_de_punto()` borra la que esté volando.

## Clima (main.gd + global.gd)

- `Global.CLIMAS`: diccionarios con `id` (`dia`, `hielo`, `niebla`), `nombre`, `texto` y `color` (tinte de la Pista). Se elige en `seleccion_clima.tscn`.
- `aplicar_clima()` en `_ready()` de Main: tiñe `$Pista`; en hielo pone `en_hielo` a los gatos y añade `Escarcha` como hija de la Pista (así se pinta debajo de los gatos); en niebla activa `hay_niebla`, reparte `nubes_al_empezar` nubes y `_process` suelta una cada 2,5–5 s.
- **Nubes:** `CanvasItemMaterial` con `BLEND_MODE_MUL`, que multiplica el color de lo de debajo: lo oscurece sin taparlo. Celdas de 4 px con borde tramado. `z_index` 8: por encima de gatos, pelota y bola de fuego (5), por debajo del pájaro (10). El HUD es un CanvasLayer y no le afecta.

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
| gatos (nombre, sprites) | `global.gd`: `NOMBRES`, `TEXTURAS`, `TEXTURAS_DORMIDO`, `TEXTURAS_DISTRAIDO` (mismo orden en las cuatro) |
| cuándo salen el gorrión y la bola de fuego | Inspector de Main |
| duración de la distracción | `velocidad` de `pajaro.gd` |
| fuego: golpes y multiplicador | `golpes_por_fuego` (gato), `multiplicador_fuego` (ovillo) |
| aspecto de las llamas | `llamas.gd` (y los ajustes de cada uso en `gato.gd`, `ovillo.gd`, `bola_fuego.gd`) |
| resbalón en el hielo | `arranque_hielo` y `agarre_hielo` (gato) |
| vuelo de la bola de fuego | `velocidad`, `aleteo` (`bola_fuego.gd`) |
| pelo y aura del super saiyan | `MECHONES` y colores en `saiyan.gd`; `LENGUAS`, tamaños y colores en `aura_ki.gd` |
| climas, tinte de la pista | `global.gd`, `CLIMAS` |
| qué trae cada opción de extras | `global.gd`, `EXTRAS` |
| icono y pantalla de carga | `herramientas/generar_icono.gd` (relanzarlo); `project.godot` (`config/icon`, `boot_splash/*`) y `export_presets.cfg` (`application/icon`) |
| niebla | Inspector de Main (`nubes_al_empezar`, segundos entre nubes); colores en `nube.gd` |
| sonidos | `herramientas/generar_sonidos.py` (relanzarlo y abrir Godot para que los importe) |
| mayúsculas con tilde | `herramientas/generar_fuente_tildes.py` (relanzarlo y abrir Godot) |
| cortes de los clips de Dragon Ball | constantes de `_init()` en `herramientas/recortar_dragon_ball.gd` (relanzarlo y abrir Godot) |
| temblor y parón | `efectos_de_golpe()` en `main.gd` |
| aplastar y estirar | `dar_golpe()` y `dash()` en `gato.gd` |

## Trampas conocidas

- **Recargar en Godot.** Si editas archivos con Godot abierto, al volver a la ventana hay que darle a **Recargar**. Si Martín guarda una pestaña antigua antes de recargar, pisa tus cambios. Avísale siempre.
- **PNG nuevos con `preload`.** Si añades un PNG y a la vez lo usas con `preload` en `global.gd`, Godot puede compilar el script antes de importar la imagen y dar errores en cascada ("Could not resolve external class member PELOTAS"). Se arregla con **Proyecto → Volver a cargar el proyecto actual**.
- **Archivos `.tscn` a mano.** Si los editas a mano, respeta el formato de Godot 4.7: tienen `uid` y `unique_id`. Para cambios grandes de escena es mejor guiar a Martín por el editor o, tras editar, pedirle que abra la escena y la guarde.
- **OneDrive.** El proyecto vive en OneDrive (`...\OneDrive - Educacyl\SEGUNDO\VIDEOJUEGOIS\juego`) y Martín trabaja desde el PC de casa y el de clase. OneDrive ha pisado archivos recién escritos alguna vez: si escribes un archivo, **comprueba que ha quedado bien**.
- **Comprobar errores de script.** Si Godot está en el PATH, `godot --headless --path . --editor --quit` importa el proyecto y muestra los errores de los scripts. La prueba real es jugar con F5.
- **Tests automáticos:** `tests/test_juego.gd` (escena `tests/test_juego.tscn`). Prueban el gorrión, el gato distraído, la bola de fuego, los climas, el marcador con iguales y ventaja, el saque, las reglas, la lectura de teclas, el dash, la estamina, la siesta, el filtro de choques, los sonidos, el cartel, la pausa, la revancha, la fuente de las tildes, la sensación de golpe y el super saiyan dorado y sus sonidos, el estallido de la transformación y los extras (179 comprobaciones). Se lanzan sin abrir el editor:
  `godot --headless --path . res://tests/test_juego.tscn`
  En Windows hay que usar el ejecutable `_console.exe` de Godot para ver la salida (en el PC de casa: `C:\Users\MartinHernandez\Desktop\GODOT\Godot_v4.7.2-stable_win64_console.exe`). Termina con `RESULTADO: X bien, Y mal` y sale con código 1 si algo falla. **Un `SCRIPT ERROR` corta la prueba sin contar como fallo:** busca también esa cadena en la salida. Tardan unos 15 segundos, porque algunas pruebas esperan a la animación del marcador.
- **Sigue `docs/TDD.md`:** prueba primero (rojo), luego el código (verde). Pon un ID a cada prueba (G, D, F, T, M, S, R, C, E, P, A, H, J, K) y actualiza el catálogo, el registro de ejecuciones y, si arreglas un fallo, la tabla de fallos.
- **Al cambiar reglas o añadir mecánicas, añade su prueba en `tests/test_juego.gd`** y pásalas todas antes de dar el trabajo por bueno. Para lo visual (que se vea bien, que se sienta bien) sigue haciendo falta jugar con F5; los `print` de Main en la pestaña Salida dicen el motivo de cada punto.

## Trabajo en curso

- **Pulir con Martín jugando** (las escenas de `scenes/demos/` ayudan a verlo sin jugar a dos manos): colores y oscuridad de la niebla (si quiere niebla gris y no solo más oscura, haría falta un shader que lea la pantalla), cuánto derrapa el hielo, la duración de la distracción y el aspecto del super saiyan.
- **Sonidos sin escuchar por Claude:** están hechos a ciegas. Martín los prueba con `demo_sonidos` y se retocan en `generar_sonidos.py`.
- **Siguientes ideas que le gustaron:** rival controlado por la CPU (con niveles), mandos, golpes con técnica (remate con dash a tiempo, globo, efecto), gatos con habilidad propia, más sorpresas estilo Smash y 2 contra 2.
- **Capturas para revisar efectos:** funciona crear una escena temporal en `tests/` que instancie una demo y guarde `get_viewport().get_texture().get_image()` en PNG, lanzándola **con** ventana (sin `--headless`, que no dibuja). Bórrala después. Con `godot --script` no se cargan los autoloads (`Global`, `Sonido`): solo sirve para scripts que no los usen.
- **Si un script de pruebas no compila, Godot no se cierra:** lanza las pruebas con un límite de tiempo (`timeout 170 ...`) para que no se quede colgado.
- **Tildes en mayúscula:** Press Start 2P mete la tilde dentro de su casilla de 8 px y aplasta la letra ("FúTBOL"). Por eso la fuente del juego es `assets/fonts/fuente_juego.tres`: delante va **Tildes Gato** (solo Á É Í Ó Ú Ü Ñ, con la letra entera y la tilde por encima de la casilla) y de respaldo Press Start 2P. Tiene las mismas medidas (1000 unidades, ascenso 1000, descenso 0), así que las líneas miden igual. La licencia OFL no deja usar el nombre "Press Start 2P" en una versión modificada: por eso se llama distinto. Si hace falta otra letra con tilde (À, Ç...), se añade a `LETRAS` del generador.
- **Fuente recién generada:** la primera vez que Godot la importa da errores de "Failed loading resource" con `fuente_juego.tres`, porque carga la fuente del proyecto antes de importarla. La segunda vez ya no.

## Git

- **Remoto:** `github.com/MartinHernandezManzano/Super_Alpha_Cat_Padel_5000`, rama `master`.
- **Cuentas:** el push va con la cuenta **MartinHernandezManzano** (la URL del remoto lleva ese usuario). Windows tiene guardada otra cuenta (Martin-d-abloh) que da error 403 si se cuela.
- **`.gitignore`:** ignora `.godot/`, `/android/` y `.idea/`. Los `.import` y `.uid` **sí** se suben.
- **Tags:** `T2.2` (entrega de la práctica 2.2) y `prototipo` (primer prototipo completo).
- **Exportación:** hay un preset de exportación para **Windows Desktop**, que genera `../JUEGO.exe`, fuera del repo.
- **Ojo con la carpeta:** Martín tiene más de una copia o ruta del proyecto, y alguna vez ha hecho commit en la que no era. Antes de un commit, comprueba con `git status` que aparecen los cambios esperados. La buena (PC de casa) es `C:\Users\MartinHernandez\OneDrive - Educacyl\SEGUNDO\VIDEOJUEGOIS\juego`.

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
6. **Yuumi** (sexta gata), sprites **distraídos** de todos los gatos (aún sin usar) y el **gorrión** (aparición por toques del partido, decorativo).
7. **Pruebas automáticas** (`tests/`, 42 comprobaciones) y **`docs/TDD.md`**, con metodología, catálogo, fallos y registro.
8. **Gato distraído** (el gorrión invierte los controles de los dos 1,5 s), **bola de fuego** (2 golpes al doble con estela de meteorito) y **climas** (día, hielo que resbala y niebla con nubes), con pantalla de elección de clima. 83 comprobaciones.
9. Tras jugarlo: el hielo arranca rápido (solo derrapa al girar y frenar), la bola de fuego revolotea, el gato prendido se pone **super saiyan** (pelo, ojos y aura de ki) y hay **escenas de demostración** en `scenes/demos/`. 93 comprobaciones.
10. Super saiyan rehecho siguiendo un pixel art de Goku que pasó Martín: mechones curvos y gordos con contorno marrón, sombra naranja y brillos; ojos blancos con el iris verde; cejas rubias; aura de llama dorada con tres lenguas y rayitas de ki.
11. Arreglos rápidos para que enganche: sonidos 8-bit generados por código (con maullido en cada golpe y un tono por gato), cartel con el motivo de cada punto, parón y temblor en el golpe de fuego, polvillo en las paredes, gatos que se aplastan y se estiran, pausa con Esc, revancha al acabar y `demo_sonidos`. Sin música (sintetizada no iba a quedar bien; si acaso, una canción libre elegida por Martín). 124 comprobaciones.
12. Fuera los maullidos (no gustaron) y mayúsculas con tilde de verdad: fuente **Tildes Gato** generada por código delante de Press Start 2P. 126 comprobaciones.
13. Super saiyan rehecho otra vez (el pelo encima parecía una corona): ahora **el gato entero se vuelve dorado** (`Saiyan.dorar()`, que pasa cada color a un tono de oro según su luz comparada con la del pelo del gato) y le salen 3 mechones cortos de su propio pelo, sin raya donde se juntan. Aura más ceñida. Sonido de carga de ki al transformarse (sustituye al power up) y zumbido del aura en bucle mientras dura. Después, a petición de Martín, clips de Dragon Ball en mp3: kamehameha en el golpe de fuego, transformación en ultra instinto y aura del super saiyan 2 (los sintetizados se quedan de respaldo). 144 comprobaciones.
14. La bola de fuego se dibuja como una **esfera del dragón** (sin llamas, para que se vea que es buena), **estallido blanco** con fogonazo al transformarse y `demo_transformacion`. 151 comprobaciones.
15. Tinsel repintado como en su foto (ragdoll blue point) y clips de Dragon Ball recortados: transformación corta y aura en bucle sin costura (en la demo se pisaban). Fuera el kamehameha del golpe de fuego. Arreglo de la pausa: R y Q rompían el juego (el menú usaba `get_viewport()` después de que Main cambiara de escena). En `demo_saiyan` los gatos se transforman una vez y luego se les rellenan los golpes en silencio (antes se volvían a encender cada 2 golpes y la transformación sonaba una y otra vez). 160 comprobaciones.
16. Pantalla de **extras** entre la pelota y el clima: normal (sin sorpresas), gorrión o super saiyan (gorrión y esfera). **Icono del juego** (Miguel y el ovillo en la pista) en el proyecto, la pantalla de carga y el `.exe`; fuera el `icon.svg` de Godot. Después: normal por defecto y la ventana con el nombre del juego (`config/name`; el `.exe` sigue siendo `../JUEGO.exe` porque la ruta está fija en el preset). 179 comprobaciones.
