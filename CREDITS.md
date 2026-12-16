# Créditos

## Autor

- **Martín Hernández Manzano**: idea, diseño del juego, desarrollo en Godot y pruebas.
  Motores de Videojuegos · 2.º DAM · IES Ribera de Castilla · Curso 2026/2027.

## Gatos

Los gatos del juego son gatos reales:

- **Miguel**, **Uma**, **Tinsel** y **Mati**.
- **Кошка** y **Tinsel**, sus sprites están hechos a partir de una foto suya.

## Recursos

- **Sprites** de los gatos (Miguel, Uma, Tinsel, Mati y Кошка, despiertos y dormidos) y de las pelotas (ovillo, fútbol, basket, béisbol y rugby): pixel art generado para este proyecto con Claude (Anthropic).
- **Fuente** *Press Start 2P* (`assets/fonts/PressStart2P-Regular.ttf`), de CodeMan38, con licencia SIL Open Font License 1.1 (ver `assets/fonts/OFL.txt`).
- **Fuente** *Tildes Gato* (`assets/fonts/TildesGato-Regular.ttf`): versión modificada de Press Start 2P con solo las mayúsculas con tilde (Á É Í Ó Ú Ü Ñ) redibujadas con la letra entera y la tilde encima, generada con `herramientas/generar_fuente_tildes.py`. Misma licencia SIL OFL 1.1; lleva otro nombre porque "Press Start 2P" es un nombre reservado.
- **Sonidos** (`assets/audio/*.wav`): efectos 8-bit sintetizados por código para este proyecto (`herramientas/generar_sonidos.py`), sin muestras de terceros.
- **Clips de Dragon Ball** (`assets/audio/dragon_ball/`, recortados de los originales de `herramientas/dragon_ball/`): la transformación en ultra instinto de Goku y el super saiyan 2, de la serie *Dragon Ball* (© Bird Studio/Shueisha, Toei Animation). Sacados de [myinstants.com](https://www.myinstants.com) y de un archivo de Martín. **No tienen licencia libre**: se usan solo en este proyecto educativo y sin ánimo de lucro. Si se quitan, el juego vuelve solo a los sonidos sintetizados (los `.wav` del mismo nombre).
- **Imagen de la pista** (`assets/padel.jpg`): fotografía aérea de una pista de pádel. 

## Asistencia

- **Claude** (Anthropic): asistente de IA durante el desarrollo. Ayudó con el planteamiento de la arquitectura en Godot, con explicaciones de GDScript, con el código de las reglas, el marcador y la ventaja, el dash con estamina, la física del rugby y las pantallas de selección, con los sprites y con la presentación del proyecto.

## Motor

- Hecho con [Godot Engine](https://godotengine.org) 4.7 (licencia MIT).
