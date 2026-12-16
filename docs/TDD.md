# Pruebas y TDD — Super Alpha Cat Air Padel 5000

Este documento recoge cómo se prueba el juego. Es un documento **vivo**: cada mecánica nueva o fallo corregido añade aquí su prueba y su ejecución.

- **Código de las pruebas:** `tests/test_juego.gd` (escena `tests/test_juego.tscn`).
- **Pruebas manuales de la práctica T2.2:** `docs/pruebas.md`.

---

## 1. Objetivo

Las reglas del juego (paredes, doble toque, cruce de la red, saque, ventaja) y sus mecánicas (dash, estamina, siesta, gorrión) tienen muchos casos límite, y varios fallos aparecieron solo jugando. Las pruebas automáticas sirven para tres cosas:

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
  | M | Marcador |
  | S | Saque |
  | R | Reglas |
  | C | Controles |
  | E | Estamina y siesta |
  | P | Pelota |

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
| G-03 | Gorrión | Tiene su dibujo, empieza fuera de pantalla, se mueve y se borra al salir | `prueba_pajaro_cruza_y_se_borra` | Requisito del gorrión |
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

## 6. Fallos encontrados y pruebas de regresión

Cada fallo que aparece jugando se reproduce primero con una prueba (rojo), se corrige (verde) y la prueba se queda para siempre, para que no vuelva.

| N.º | Fallo | Causa | Corrección | Prueba |
|---|---|---|---|---|
| 1 | Un gato pegado a la red provocaba un doble toque falso | El campo se decidía por el centro de la pelota; el gato la tocaba antes de que cruzara | Solo cambia de campo al cruzar entera; un toque desde la red cuenta como llegada al campo | R-03, R-04 |
| 2 | Con izquierda y derecha pulsadas, el gato se quedaba quieto | `Input.get_vector` suma -1 + 1 = 0 | Lectura por eje que recuerda la tecla que manda | C-01 |
| 3 | El rugby daba falta al tocar una sola vez tu pared | Al girar, rozaba la misma pared varios fotogramas y cada roce contaba | Un mismo choque (pared o gato) en menos de 0,3 s cuenta una vez | P-01 |

## 7. Registro de ejecuciones

| Fecha | Godot | Resultado | Notas |
|---|---|---|---|
| 2026-12-16 | 4.7.2 headless | 30 / 30 | Primera batería (G, M, S, R, C) |
| 2026-12-16 | 4.7.2 headless | 42 / 42 | Se añaden E-01 a E-04 y P-01; semilla fija |
| 2026-12-16 | 4.7.2 headless | Mutaciones detectadas | Ver detalle abajo |

**Comprobación por mutaciones** (2026-12-16). En cada una se rompió un solo punto del código y se volvió a ejecutar la batería:

| Mutación | Pruebas que la detectan | Resultado |
|---|---|---|
| Falta con 2 paredes en vez de 3 (`>=` en lugar de `>`) | R-01 | Detectada |
| Sin filtro de "mismo choque" (`TIEMPO_MISMO_CHOQUE = 0`) | P-01 | Detectada |
| Dos teclas opuestas paran al gato | C-01 | Detectada |
| Se gana sin 2 de diferencia | M-01 | Detectada |

## 8. Cobertura y pendientes

**Cubierto:** reglas del punto, marcador, iguales y ventaja, saque, gorrión (aparición y movimiento), lectura de teclas, dash, estamina, siesta y filtro de choques.

**Sin prueba automática todavía:**

| Qué | Por qué | Cómo se prueba ahora |
|---|---|---|
| Física del rugby y bote de cada pelota | Depende de la simulación física; es más de sensaciones | Jugando |
| Pantallas de selección (gatos y pelota) | Pruebas de interfaz | Jugando |
| Animación del marcador y mensajes | Visual | Jugando |
| Recuperación de estamina en el tiempo | Fácil de añadir: medir la estamina tras X segundos quieto o moviéndose | Pendiente |

**Próximas pruebas previstas:**
- el **gato distraído** cuando se defina la mecánica (a quién afecta, qué le pasa, cuánto dura);
- la **bola de fuego** (al tocarla, los 2 siguientes golpes salen al doble de velocidad).

Se escribirán **antes** de programarlas.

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
