# Pruebas y TDD — Super Alpha Cat Air Padel 5000

Este documento recoge cómo se prueba el juego. Es un documento **vivo**: cada mecánica nueva o fallo corregido añade aquí su prueba y su ejecución.

- **Código de las pruebas:** `tests/test_juego.gd` (escena `tests/test_juego.tscn`).
- **Pruebas manuales de la práctica T2.2:** `docs/pruebas.md`.

---

## 1. Objetivo

Las reglas del juego (paredes, doble toque, cruce de la red, saque, ventaja) y sus mecánicas (dash, estamina, siesta, gorrión, gato distraído, bola de fuego, climas) tienen muchos casos límite, y varios fallos aparecieron solo jugando. Las pruebas automáticas sirven para tres cosas:

1. **Asegurar que cada regla hace lo que dice el diseño**, sin tener que jugar un partido entero para comprobarlo.
2. **Evitar regresiones:** que un cambio nuevo rompa algo que ya funcionaba sin que nadie se dé cuenta.
3. **Documentar el comportamiento esperado:** cada prueba es un ejemplo ejecutable de cómo debe comportarse el juego.

## 2. Metodología: TDD

Se sigue el ciclo de **desarrollo guiado por pruebas** (*Test-Driven Development*), adaptado a un proyecto de juego:

1. **Rojo:** antes de programar una mecánica o arreglar un fallo, se escribe la prueba que describe el comportamiento esperado. Al ejecutarla, **falla**, porque la mecánica aún no existe o el fallo sigue ahí.
2. **Verde:** se programa lo mínimo para que esa prueba pase, sin romper las demás.
3. **Refactorizar:** con todas las pruebas en verde, se limpia el código (nombres, duplicados, estructura). Las pruebas garantizan que el comportamiento no cambia.

**Lo que no se prueba de forma automática:** lo que depende del ojo o de las sensaciones (que un sprite se vea bien, que una velocidad sea divertida, el bote "loco" del rugby) se prueba **jugando** con F5. Las pruebas automáticas cubren la **lógica**; el juego en sí lo valida una persona.

**Comprobación de las propias pruebas (mutaciones):** de vez en cuando se rompe el código a propósito, en un solo punto, para confirmar que alguna prueba lo detecta. Si ninguna falla, falta una prueba. Las comprobaciones hechas están en el registro (sección 7).

## 3. Ejecución

Las pruebas se lanzan con Godot **sin abrir el editor** (modo *headless*), desde la carpeta del proyecto:

```
godot --headless --path . res://tests/test_juego.tscn
```

En Windows hay que usar el ejecutable de consola de Godot, el que acaba en `_console.exe`, para que se vea la salida:

```
"C:\ruta\a\Godot_v4.7.2-stable_win64_console.exe" --headless --path . res://tests/test_juego.tscn
```

- **Duración:** unos 15 segundos, porque algunas pruebas esperan a que termine la animación del marcador o a que el gorrión cruce la pantalla.
- **Salida:** cada prueba con su identificador y cada comprobación con `[OK]` o `[FALLO]`. Al final, `RESULTADO: X bien, Y mal`.
- **Código de salida:** `0` si todo pasa y `1` si algo falla, para poder automatizarlo más adelante (por ejemplo, en GitHub Actions).
- **Mensajes del juego:** entre las líneas de las pruebas salen también los `print` del juego (`saca el jugador...`, `PUNTO para...`). Son normales.
- **Ojo con `SCRIPT ERROR`:** si una prueba llama a algo que no existe (lo normal en la fase roja), Godot corta esa prueba con un `SCRIPT ERROR` y sigue con la siguiente, **sin contarla como fallo**. El `RESULTADO` solo cuenta los `comprobar`. Antes de dar la batería por buena, mira que no haya ningún `SCRIPT ERROR` en la salida.

## 4. Organización del código de pruebas

**Estructura.** `tests/test_juego.gd` es un `Node` que, en su `_ready()`, ejecuta las pruebas en orden y cierra Godot con el resultado. Cada prueba es una función `prueba_<lo_que_comprueba>()`.

**Funciones de apoyo:**

| Función | Para qué |
|---|---|
| `comprobar(condicion, texto)` | La aserción: cuenta el resultado y lo imprime con `[OK]` o `[FALLO]` |
| `nuevo_partido()` | Monta un `main.tscn` real, con sus gatos, pelota y marcador, para esa prueba |
| `cerrar(main)` | Lo destruye al acabar |
| `empezar_punto(main, campo, ultimo, dueno)` | Deja un punto en marcha en un estado concreto, sin simular la física |
| `gato_moviendose(main)` / `soltar_teclas()` | Simulan teclas pulsadas con `Input.action_press` |
| `espera(segundos)` | Espera real, para lo que va con temporizadores |

**Convenciones (buenas prácticas):**

- **Identificador por prueba:** una letra por área y un número.

  | Letra | Área |
  |---|---|
  | G | Gorrión |
  | D | Gato distraído |
  | F | Bola de fuego |
  | T | Clima (*tiempo*) |
  | M | Marcador |
  | S | Saque |
  | R | Reglas |
  | C | Controles |
  | E | Estamina y siesta |
  | P | Pelota |
  | A | Audio (sonidos) |
  | H | Pantalla: cartel, pausa y revancha |
  | J | Sensación de golpe (*juice*) |
  | K | Extras (qué sorpresas salen en el partido) |

  El identificador sale en la salida y en el catálogo, para poder relacionar una prueba que falla con su requisito.
- **Una prueba, un comportamiento.** Cada función comprueba una sola idea; si hace falta comprobar otra cosa, es otra prueba.
- **Estructura Preparar–Actuar–Comprobar** (*Arrange–Act–Assert*): primero se monta el estado, luego se ejecuta la acción y al final se comprueba el resultado.
- **Pruebas independientes:** cada prueba crea su propio partido y lo destruye al acabar. Ninguna depende del orden ni del estado que deje otra.
- **Textos de comprobación en lenguaje del juego** ("con 3 paredes se acaba el punto"), no técnicos, para que el fallo se entienda sin leer el código.
- **Azar reproducible:** el `_ready()` fija la semilla (`seed(20261216)`), así que el azar (por ejemplo, el del gorrión) sale igual en cada ejecución y un fallo se puede repetir. Las pruebas de azar comprueban **propiedades** (que el hueco siempre esté entre 4 y 16, y que salgan valores variados), no un número concreto.
- **Se prueba la lógica, no la física:** las reglas se prueban llamando directamente a los manejadores de señales de Main (`_on_ovillo_toca_pared`, `_on_ovillo_toca_gato`) con un estado preparado. Simular choques reales haría las pruebas lentas e inestables.

## 5. Catálogo de pruebas

| ID | Área | Qué comprueba | Función | Origen |
|---|---|---|---|---|
| G-01 | Gorrión | No sale con 7 toques y sí en el 8.º (el saque cuenta) | `prueba_pajaro_sale_en_el_toque_8` | Requisito del gorrión |
| G-02 | Gorrión | Los siguientes salen siempre entre 4 y 16 toques después, con huecos variados | `prueba_pajaro_siguiente_entre_4_y_16` | Requisito del gorrión |
| G-03 | Gorrión | Tiene su dibujo, empieza fuera de pantalla, se mueve y en menos de 2 s ha cruzado y se ha borrado | `prueba_pajaro_cruza_y_se_borra` | Requisito del gorrión |
| D-01 | Distraído | Con la distracción, derecha lleva a la izquierda y arriba lleva abajo; sin ella, todo normal | `prueba_distraido_invierte_controles` | Requisito del distraído |
| D-02 | Distraído | Pone la cara de distraído; dormido manda la de dormido; al despertar sigue distraído | `prueba_distraido_pone_su_cara` | Requisito del distraído |
| D-03 | Distraído | Al salir el pájaro se distraen los dos gatos; con dos pájaros, siguen hasta que se van los dos | `prueba_pajaro_distrae_a_los_dos` | Requisito del distraído |
| D-04 | Distraído | Al empezar el punto nadie está distraído | `prueba_reiniciar_quita_la_distraccion` | Requisito del distraído |
| F-01 | Fuego | La primera bola de fuego sale en el toque 12, encima de la red | `prueba_fuego_sale_en_el_toque_12` | Requisito de la bola de fuego |
| F-02 | Fuego | El gato que la toca queda con 2 golpes de fuego, el otro no, y la bola desaparece | `prueba_fuego_coger_bola_enciende_al_gato` | Requisito de la bola de fuego |
| F-03 | Fuego | Los 2 golpes siguientes salen al doble aunque pasen del tope; el tercero vuelve al tope | `prueba_fuego_dos_golpes_al_doble` | Requisito de la bola de fuego |
| F-04 | Fuego | La pelota arde (con estela) desde un golpe de fuego hasta el siguiente golpe normal o el fin del punto | `prueba_fuego_pelota_en_llamas` | Requisito de la bola de fuego |
| F-05 | Fuego | Al acabar el punto, la bola de fuego que estaba volando desaparece | `prueba_fuego_fin_de_punto_quita_la_bola` | Requisito de la bola de fuego |
| F-06 | Fuego | El gato prendido se pone super saiyan (pelo, ojos y aura detrás del sprite) y vuelve a la normalidad al gastar los 2 golpes | `prueba_fuego_gato_super_saiyan` | Requisito del super saiyan |
| F-07 | Fuego | La bola de fuego revolotea: recorre más de 250 px en 1 s, cambia de rumbo y no sale de la pista | `prueba_fuego_bola_revolotea` | Petición de Martín tras jugar |
| F-08 | Fuego | En super saiyan el gato entero se vuelve dorado, con la misma silueta (también dormido), y al gastar los 2 golpes recupera su color; los 6 gatos se doran | `prueba_fuego_gato_dorado` | Petición de Martín: gato entero dorado en vez de pelo con corona |
| F-09 | Fuego | Al coger la esfera sale un estallido blanco justo en el gato, un fogonazo en toda la pantalla y un temblor; los dos se borran solos | `prueba_fuego_estallido_al_transformarse` | Petición de Martín: "bomba blanca" al transformarse |
| F-10 | Fuego | La bola del power up ya no lleva llamas (ahora es una esfera del dragón; lo demás del dibujo se revisa en capturas) | `prueba_fuego_esfera_sin_llamas` | Petición de Martín: que se vea que da un power up |
| T-01 | Clima | De día el gato cambia de dirección al instante | `prueba_clima_dia_cambia_de_direccion_al_instante` | Requisito del clima |
| T-02 | Clima | En hielo arranca rápido (0,15 s), derrapa al girar, tarda en dar la vuelta y en frenar | `prueba_clima_hielo_resbala` | Requisito del clima y fallo 4 |
| T-03 | Clima | El clima elegido se aplica: hielo a los dos gatos; de día ni hielo ni nubes | `prueba_clima_hielo_se_aplica_a_los_dos` | Requisito del clima |
| T-04 | Clima | Al empezar el punto el gato está parado (no arrastra el resbalón) | `prueba_clima_hielo_saque_sin_inercia` | Requisito del clima |
| T-05 | Clima | Con niebla hay nubes desde el principio y van saliendo más | `prueba_clima_niebla_hay_nubes` | Requisito del clima |
| T-06 | Clima | La nube oscurece lo de debajo (mezcla multiplicar), cruza y se borra al salir | `prueba_clima_nube_cruza_y_se_borra` | Requisito del clima |
| M-01 | Marcador | Iguales desde 9-9, ventaja con el nombre del gato, se gana de 2 | `prueba_ventaja_e_iguales` | Requisito de ventaja |
| S-01 | Saque | Cambia cada 2 puntos; en iguales, cada punto; nadie encadena 3 al llegar al 9-9 | `prueba_saque_normal_y_en_iguales` | Requisito de ventaja |
| R-01 | Reglas | 2 paredes en un campo valen; la 3.ª es punto del rival | `prueba_dos_paredes_vale_tres_es_falta` | Regla 1 |
| R-02 | Reglas | El mismo gato dos veces seguidas es punto del rival | `prueba_doble_toque_es_falta` | Regla 3 |
| R-03 | Reglas | Un gato pegado a la red que toca la pelota que vuelve sin cruzar entera gana el punto, no comete doble toque | `prueba_gato_en_la_red_no_es_doble_toque` | Fallo 1 |
| R-04 | Reglas | La pelota solo cambia de campo cuando cruza la red entera (centro ± radio) | `prueba_cruzar_la_red_entera` | Fallo 1 |
| C-01 | Controles | Con dos direcciones opuestas pulsadas manda la primera; al soltarla, la otra | `prueba_manda_la_primera_tecla` | Fallo 2 |
| E-01 | Estamina | Un dash gasta 60 de estamina | `prueba_dash_gasta_estamina` | Requisito del dash |
| E-02 | Estamina | Sin dirección no hay dash ni gasto | `prueba_dash_quieto_no_hace_nada` | Requisito del dash |
| E-03 | Siesta | Un dash sin estamina duerme al gato y le pone la cara de dormido | `prueba_dash_sin_estamina_se_duerme` | Requisito de la siesta |
| E-04 | Siesta | Al empezar el punto, el gato está despierto, con la estamina llena y su cara normal | `prueba_reiniciar_despierta_al_gato` | Requisito de la siesta |
| P-01 | Pelota | El mismo contacto repetido en menos de 0,3 s cuenta como un solo toque | `prueba_mismo_golpe_cuenta_una_vez` | Fallo 3 |
| A-01 | Audio | Los 15 sonidos existen y cargan (entre ellos el golpe de fuego y la falta), no hay maullido y al tocar uno suena | `prueba_sonidos_cargan` | Arreglos rápidos: sonido; sin maullidos, a petición de Martín |
| A-03 | Audio | Al ponerse super saiyan suena la transformación (ya no hay power up) y el aura zumba en bucle, cada una con un reproductor propio del gato; con 1 golpe sigue y al gastar los 2 se apagan las dos (aunque la transformación no haya acabado) | `prueba_super_saiyan_suena` | Petición de Martín: el sonido de Dragon Ball |
| A-04 | Audio | La transformación y el aura salen de `assets/audio/dragon_ball/`, los demás (también el golpe de fuego, ya sin kamehameha) siguen sintetizados; la transformación está recortada (< 5 s), el aura es un trozo del zumbido (5–12 s, en wav para el bucle) y a los clips no se les cambia el tono | `prueba_sonidos_dragon_ball` | Petición de Martín: clips de Dragon Ball; luego, que no se pisen al repetirse y fuera el kamehameha |
| H-01 | Pantalla | Con 3 paredes sale un cartel "¡3 PAREDES!" con "PUNTO PARA <GATO>", y se quita al volver al saque | `prueba_cartel_tres_paredes` | Arreglos rápidos: motivo del punto |
| H-02 | Pantalla | El cartel dice "¡DOBLE TOQUE!" o "¡NO LA HA TOCADO!" según la falta | `prueba_cartel_otras_faltas` | Arreglos rápidos: motivo del punto |
| H-03 | Pantalla | Esc pausa el juego y enseña el menú; al seguir, todo vuelve | `prueba_pausa` | Arreglos rápidos: pausa |
| H-04 | Pantalla | Al ganar, el mensaje explica la revancha y cómo volver a elegir gatos | `prueba_final_con_revancha` | Arreglos rápidos: revancha |
| H-05 | Pantalla | La fuente del juego lleva delante Tildes Gato (solo Á É Í Ó Ú Ü Ñ) y Press Start 2P de respaldo, con la misma altura de línea | `prueba_mayusculas_con_tilde` | Petición de Martín: tildes en mayúscula |
| H-06 | Pantalla | En la pausa, R (revancha) y Q (salir al menú) marcan la tecla como usada **antes** de avisar a Main, porque al avisar Main cambia de escena y el menú sale del árbol | `prueba_pausa_revancha_y_salir` | Fallo n.º 5: R y Q rompían el juego |
| H-07 | Pantalla | La ventana lleva el nombre del juego (`application/config/name`) | `prueba_nombre_de_la_ventana` | Petición de Martín: la ventana se llamaba JUEGO |
| J-01 | Golpes | El golpe de fuego congela el tiempo un instante y hace temblar la pantalla; el normal no; luego todo vuelve | `prueba_golpe_de_fuego_tiembla` | Arreglos rápidos: sensación de golpe |
| J-02 | Golpes | El gato se aplasta al golpear y vuelve a su forma | `prueba_gato_se_aplasta_al_golpear` | Arreglos rápidos: sensación de golpe |
| J-03 | Golpes | Al rebotar en la pared salta polvillo (choque físico real contra la pared de arriba) | `prueba_polvillo_en_la_pared` | Arreglos rápidos: sensación de golpe |
| K-01 | Extras | Hay tres opciones (normal, gorrión, super saiyan) con su `pajaro` y `fuego`, y al abrir el juego está la normal (las pruebas ponen "todo" al arrancar y guardan el valor de serie para esta) | `prueba_extras_opciones` | Petición de Martín: pantalla de extras; luego, normal por defecto |
| K-02 | Extras | Con normal, en 60 toques no sale ni el gorrión ni la esfera | `prueba_extras_normal_sin_nada` | Pantalla de extras |
| K-03 | Extras | Con gorrión, en 60 toques sale el gorrión y la esfera no | `prueba_extras_solo_gorrion` | Pantalla de extras |
| K-04 | Extras | Con super saiyan, en 60 toques salen los dos | `prueba_extras_gorrion_y_saiyan` | Pantalla de extras |
| K-05 | Extras | La pantalla va después de la pelota y antes del clima, enseña la opción elegida y la cambia | `prueba_extras_pantalla` | Pantalla de extras |

## 6. Fallos encontrados y pruebas de regresión

Cada fallo que aparece jugando se reproduce primero con una prueba (rojo), se corrige (verde) y la prueba se queda para siempre, para que no vuelva.

| N.º | Fallo | Causa | Corrección | Prueba |
|---|---|---|---|---|
| 1 | Un gato pegado a la red provocaba un doble toque falso | El campo se decidía por el centro de la pelota; el gato la tocaba antes de que cruzara | Solo cambia de campo al cruzar entera; un toque desde la red cuenta como llegada al campo | R-03, R-04 |
| 2 | Con izquierda y derecha pulsadas, el gato se quedaba quieto | `Input.get_vector` suma -1 + 1 = 0 | Lectura por eje que recuerda la tecla que manda | C-01 |
| 3 | El rugby daba falta al tocar una sola vez tu pared | Al girar, rozaba la misma pared varios fotogramas y cada roce contaba | Un mismo choque (pared o gato) en menos de 0,3 s cuenta una vez | P-01 |
| 4 | En el hielo los gatos tardaban mucho en arrancar | Toda la velocidad cambiaba despacio (`move_toward` con el mismo agarre para acelerar y frenar) | La velocidad se parte en "hacia donde quiere ir" (acelera rápido con `arranque_hielo`) y "de lado o al revés" (se pierde despacio con `agarre_hielo`) | T-02 |
| 5 | En la pausa, R y Q paraban el juego con un error ("Cannot call method 'set_input_as_handled' on a null value") | El menú avisaba con su señal y luego llamaba a `get_viewport()`, pero al avisar Main ya había cambiado de escena: el menú estaba fuera del árbol y no tenía viewport | Marcar la tecla como usada antes de emitir la señal | H-06 |

## 7. Registro de ejecuciones

| Fecha | Godot | Resultado | Notas |
|---|---|---|---|
| 2026-12-16 | 4.7.2 headless | 30 / 30 | Primera batería (G, M, S, R, C) |
| 2026-12-16 | 4.7.2 headless | 42 / 42 | Se añaden E-01 a E-04 y P-01; semilla fija |
| 2026-12-16 | 4.7.2 headless | Mutaciones detectadas | Ver detalle abajo |
| 2026-12-16 | 4.7.2 headless | 41 / 42 + errores | Rojo de D-01 a D-04 (aún no existía la distracción) y G-03 (el pájaro tardaba 4,6 s) |
| 2026-12-16 | 4.7.2 headless | 54 / 54 | Gato distraído en verde. G-03 cambiado: la x se mira nada más crear el pájaro |
| 2026-12-16 | 4.7.2 headless | 54 / 54 + errores | Rojo de F-01 a F-05 (no existía la bola de fuego) |
| 2026-12-16 | 4.7.2 headless | 70 / 70 | Bola de fuego en verde |
| 2026-12-16 | 4.7.2 headless | 70 / 76 + errores | Rojo de T-01 a T-06 (no existían los climas) |
| 2026-12-16 | 4.7.2 headless | 83 / 83 | Climas en verde |
| 2026-12-16 | 4.7.2 headless | 84 / 87 + errores | Rojo: arranque en hielo (T-02), super saiyan (F-06) y bola que revolotea (F-07) |
| 2026-12-16 | 4.7.2 headless | 93 / 93 | En verde. F-07 mide en segundos y no en frames (sin ventana Godot va a más de 60 fps) |
| 2026-12-16 | 4.7.2 headless | 93 / 93 | Super saiyan rehecho (solo dibujo: pelo, ojos y aura). F-06 sigue valiendo; lo visual se revisa con `demo_saiyan` |
| 2026-12-16 | 4.7.2 headless | No compila (rojo) | Rojo de A, H y J: no existía el autoload `Sonido`. El script de pruebas no compila y Godot no se cierra: desde aquí se lanza con `timeout` |
| 2026-12-16 | 4.7.2 headless | 124 / 124 | Sonido, cartel, pausa, revancha y sensación de golpe en verde |
| 2026-12-16 | 4.7.2 headless | 120 / 121 | Rojo: A-01 ahora pide que no haya maullido (A-02, la del tono de cada gato, se retira) |
| 2026-12-16 | 4.7.2 headless | 121 / 122 | Rojo de H-05 con la fuente vieja puesta en `project.godot` (la nueva ya estaba hecha y vista en captura) |
| 2026-12-16 | 4.7.2 headless | 126 / 126 | Sin maullidos y con la fuente de las tildes |
| 2026-12-16 | 4.7.2 headless | 126 / 129 + error | Rojo de A-03: no existen la transformación ni el aura, y el gato no tiene `zumbido` |
| 2026-12-16 | 4.7.2 headless | 134 / 134 | Transformación y zumbido del aura; pelo del super saiyan más pequeño (lo visual, revisado en capturas) |
| 2026-12-16 | 4.7.2 headless | No compila (rojo) | F-08 antes de existir `Saiyan.dorar()` |
| 2026-12-16 | 4.7.2 headless | 137 / 140 | F-08 fallaba por la prueba: miraba un solo píxel de la frente y en los atigrados cae en una raya (naranja). Ahora mira toda la frente |
| 2026-12-16 | 4.7.2 headless | 140 / 140 | Gato entero dorado en super saiyan |
| 2026-12-16 | 4.7.2 headless | 136 / 138 + error | Rojo de A-03 (el gato aún no tiene `voz`) y A-04 (aún no hay mp3) |
| 2026-12-16 | 4.7.2 headless | 144 / 144 | Clips de Dragon Ball en mp3, con los sintetizados de respaldo |
| 2026-12-16 | 4.7.2 headless | No compila (rojo) | F-09 antes de existir `destello.gd` |
| 2026-12-16 | 4.7.2 headless | 151 / 151 | Esfera del dragón, estallido blanco y fogonazo |
| 2026-12-16 | 4.7.2 headless | 151 / 151 | Tinsel repintado como blue point (F-08 sigue dorándolo) |
| 2026-12-16 | 4.7.2 headless | 150 / 153 | Rojo de A-04: los clips aún son los mp3 enteros |
| 2026-12-16 | 4.7.2 headless | 153 / 153 | Clips recortados: transformación de 3,8 s y aura en bucle de 9 s sin costura |
| 2026-12-16 | 4.7.2 headless | 153 / 154 | Rojo de A-04: el golpe de fuego aún es el kamehameha |
| 2026-12-16 | 4.7.2 headless | 154 / 154 | Fuera el kamehameha: el golpe de fuego vuelve al sintetizado |
| 2026-12-16 | 4.7.2 headless | 158 / 160 + 2 errores | Rojo de H-06: R y Q de la pausa dan `SCRIPT ERROR` (viewport null) |
| 2026-12-16 | 4.7.2 headless | 160 / 160 | Pausa arreglada; además, partido real abierto desde una escena temporal: R, Q, Espacio y Esc del final, en mitad del punto, en super saiyan, en el parón y con esfera y gorrión volando, sin errores |
| 2026-12-17 | 4.7.2 headless | 160 / 162 + 7 errores | Rojo de K-01 a K-05: aún no hay `Global.EXTRAS` ni pantalla de extras |
| 2026-12-17 | 4.7.2 headless | 178 / 178 | Pantalla de extras; después, icono del juego (sin cambios en las pruebas) |
| 2026-12-17 | 4.7.2 headless | 177 / 179 | Rojo de K-01 (aún sale super saiyan por defecto) y H-07 (la ventana aún se llama JUEGO) |
| 2026-12-17 | 4.7.2 headless | 179 / 179 | Normal por defecto y la ventana con el nombre del juego |

**Comprobación por mutaciones** (2026-12-16). En cada una se rompió un solo punto del código y se volvió a ejecutar la batería:

| Mutación | Pruebas que la detectan | Resultado |
|---|---|---|
| Falta con 2 paredes en vez de 3 (`>=` en lugar de `>`) | R-01 | Detectada |
| Sin filtro de "mismo choque" (`TIEMPO_MISMO_CHOQUE = 0`) | P-01 | Detectada |
| Dos teclas opuestas paran al gato | C-01 | Detectada |
| Se gana sin 2 de diferencia | M-01 | Detectada |

## 8. Cobertura y pendientes

**Cubierto:** reglas del punto, marcador, iguales y ventaja, saque, gorrión (aparición y movimiento), gato distraído, bola de fuego (aparición, coger, golpes al doble, llamas), climas (hielo y niebla), lectura de teclas, dash, estamina, siesta, filtro de choques, sonidos, cartel del punto, pausa, mensaje de revancha y sensación de golpe (parón, temblor, aplastar, polvillo).

**Sin prueba automática todavía:**

| Qué | Por qué | Cómo se prueba ahora |
|---|---|---|
| Física del rugby y bote de cada pelota | Depende de la simulación física; es más de sensaciones | Jugando |
| Pantallas de selección (gatos, pelota y clima) | Pruebas de interfaz (la de extras sí tiene K-05) | Jugando |
| Aspecto de llamas, escarcha, nubes, pelo y aura | Visual | Jugando, o con las escenas de `scenes/demos/` (F6) |
| Vuelo de la bola de fuego y que un gato la coja de verdad (choque físico) | Depende de la física; se prueba la señal llamando a `_on_body_entered` | Jugando |
| Animación del marcador y mensajes | Visual | Jugando |
| Que los sonidos suenen bien | Hay que escucharlos | Con `scenes/demos/demo_sonidos.tscn` (F6) |
| Que la revancha recargue la escena de verdad | `reload_current_scene` recargaría la escena de pruebas (H-06 prueba el menú quitándolo del árbol en vez de cambiar de escena) | Jugando, o con una escena temporal que abra `main.tscn` y simule las teclas con `Input.parse_input_event` |
| Recuperación de estamina en el tiempo | Fácil de añadir: medir la estamina tras X segundos quieto o moviéndose | Pendiente |

**Próximas pruebas previstas:** las de cada mecánica nueva, escritas **antes** de programarla.

## 9. Lista de comprobación antes de un commit

- [ ] La batería entera pasa: `RESULTADO: X bien, 0 mal`.
- [ ] Lo nuevo tiene su prueba en `tests/test_juego.gd`, con identificador.
- [ ] El catálogo (sección 5) y el registro (sección 7) están actualizados.
- [ ] Si se corrigió un fallo, está en la sección 6 con su prueba de regresión.
- [ ] Se ha jugado al menos un partido con F5 para lo que no cubren las pruebas.

## 10. Cómo añadir una prueba

1. Escribe una función nueva en `tests/test_juego.gd`, siguiendo el estilo de las demás:

   ```gdscript
   func prueba_lo_que_compruebe() -> void:
   	print("X-00 Area: lo que compruebe")
   	var main = await nuevo_partido()
   	# preparar: dejar el juego en el estado que interesa
   	# actuar: llamar a la funcion que se prueba
   	comprobar(condicion, "lo que deberia pasar, dicho en lenguaje del juego")
   	await cerrar(main)
   ```

2. Añade la llamada `await prueba_lo_que_compruebe()` en la lista del `_ready()`.
3. Ejecuta la batería y comprueba que la prueba nueva **falla** antes de programar la mecánica (rojo).
4. Programa la mecánica hasta que pase (verde) sin romper las demás.
5. Apúntala en el catálogo y añade una línea al registro.
