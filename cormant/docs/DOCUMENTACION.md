# Cormant · Documentación técnica del código

Godot 4.7.2 · GDScript · 35 scripts · 6354 líneas · revisión del 2026-12-01

> **Estado de verificación.** Esta documentación se ha escrito leyendo el código y comprobando automáticamente los nombres, rutas y referencias. **El proyecto no se ha podido ejecutar en Godot en este entorno**: ni el juego ni las pruebas. Ver la Parte 7.

## Cómo leer este documento

| Parte | Contenido | Para qué sirve |
|---|---|---|
| 1 | Visión general y organización | Entender las capas, el mapa de carpetas y las convenciones. |
| 2 | Relaciones entre archivos | Saber quién usa a quién, qué señales hay y cómo viajan los datos. |
| 3 | Funcionamiento integral | Seguir una partida de principio a fin. |
| 4 | Mapa de flujo | Diagramas de escenas, salas, bucle, anomalías, sombra y glifos. |
| 5 | Referencia de archivos y funciones | Qué hace y cómo funciona cada función. |
| 6 | Escenas, pruebas y herramientas | Proyecto, pruebas y generadores. |
| 7 | Verificación y límites | Qué se cambió, qué se comprobó y qué no. |

**Si solo tienes cinco minutos:** lee 1.2, 2.3 y 3.4, y mira los diagramas de la Parte 4.

---

# Parte 1 · Visión general y organización

## 1.1 Qué es el proyecto

**Cormant** es un juego de terror psicológico de tipo *point-and-click* hecho en **Godot 4.7.2** (renderizador GL Compatibility, ventana 1280×720) con **GDScript**. El jugador encarna a Alicia: recorre las salas de una planta de un centro médico, vigila cámaras, detecta anomalías, evita a una sombra y a una entidad, y debe introducir cinco glifos en un terminal para llegar al final. Hay tres modos de dificultad y cinco finales.

Todo el código está en español. No hay comentarios dentro de los scripts: **la explicación vive en este documento**.

## 1.2 Las tres capas

El código se divide en tres capas con una regla simple: **las capas de abajo no conocen a las de arriba**.

| Capa | Carpeta(s) | Qué contiene | Conoce a |
|---|---|---|---|
| **Datos** | `scripts/datos/` | Textos, salas y hotspots, polígonos de los fondos, glifos. Sin lógica de juego. | Solo a sí misma. |
| **Estado y reglas** | `scripts/autoloads/` | Seis singletons: estado de la partida, director de anomalías, interfaz, sonido, transiciones y caché de recursos. | Datos y utilidades. |
| **Presentación** | `scripts/mundo/`, `paneles/`, `pantallas/`, `utilidades/` y `escenas/` | Lo que se ve y se pulsa: el escenario, los paneles modales, las pantallas de título, muerte y final. | Todas las anteriores. |

Las **utilidades** (`Digitos`, `FiltroRojo`, `Constelacion`, `TextoTachado`) son piezas visuales reutilizables que no conocen al resto del juego (solo `Digitos` usa el autoload `Recursos` para cargar su imagen).

## 1.3 Mapa de carpetas

```
cormant/
├── project.godot
├── escenas/
├── scripts/
│   ├── autoloads/
│   ├── datos/
│   ├── mundo/
│   ├── paneles/
│   ├── pantallas/
│   └── utilidades/
├── pruebas/
├── assets/
└── herramientas/
```

| Carpeta | Archivo | Líneas | Qué es |
|---|---|---|---|
| `autoloads/` | `director_eventos.gd` | 1110 | Anomalías, sombra, entidad, apagón y muertes |
| `autoloads/` | `estado_juego.gd` | 468 | Estado de la partida y progreso guardado |
| `autoloads/` | `interfaz.gd` | 892 | HUD, libreta, detector y pausa |
| `autoloads/` | `recursos.gd` | 40 | Carga de imágenes y sonidos con caché |
| `autoloads/` | `sonido.gd` | 71 | Efectos, música y bucles |
| `autoloads/` | `transicion.gd` | 52 | Fundidos y cambio de escena |
| `datos/` | `datos_salas.gd` | 170 | Salas y hotspots |
| `datos/` | `glifos.gd` | 70 | Constelaciones del puzzle |
| `datos/` | `textos.gd` | 430 | Todos los textos visibles |
| `datos/` | `zonas_fondos.gd` | 124 | Polígonos y geometría de los fondos |
| `mundo/` | `alicia.gd` | 92 | Figura de Alicia (o de la entidad) |
| `mundo/` | `escenario.gd` | 593 | Escena de juego: sala, zonas y paneles |
| `mundo/` | `grieta.gd` | 28 | Cristal roto dibujado con líneas |
| `mundo/` | `vista_camara.gd` | 260 | Pantalla CRT de una cámara |
| `mundo/` | `vista_glifo.gd` | 30 | Dibuja un glifo |
| `mundo/` | `zona_poligono.gd` | 22 | Botón clicable con forma de polígono |
| `paneles/` | `panel_base.gd` | 40 | Clase base de los paneles |
| `paneles/` | `panel_camaras.gd` | 81 | Terminal con las tres cámaras |
| `paneles/` | `panel_correo.gd` | 58 | Correo con el PIN |
| `paneles/` | `panel_cuadro.gd` | 22 | Cuadro del laboratorio ampliado |
| `paneles/` | `panel_glifo.gd` | 38 | Hoja con un glifo grande |
| `paneles/` | `panel_pin.gd` | 98 | Teclado de la puerta de Vigilancia |
| `paneles/` | `panel_sesion.gd` | 98 | Inicio de sesión de la recepción |
| `paneles/` | `panel_terminal_lab.gd` | 184 | Terminal de los cinco glifos |
| `paneles/` | `panel_texto.gd` | 28 | Hoja con un texto largo |
| `paneles/` | `panel_ventana.gd` | 230 | Vista de cerca de las ventanas |
| `pantallas/` | `final.gd` | 235 | Documento final y cierres |
| `pantallas/` | `game_over.gd` | 42 | Segunda muerte |
| `pantallas/` | `muerte.gd` | 53 | Primera muerte |
| `pantallas/` | `pantalla_final.gd` | 33 | Cierre de la demo |
| `pantallas/` | `titulo.gd` | 425 | Título y menús |
| `utilidades/` | `constelacion.gd` | 100 | Cielo de Casiopea |
| `utilidades/` | `digitos.gd` | 30 | Dígitos 0–9 desde una tira de sprites |
| `utilidades/` | `filtro_rojo.gd` | 52 | Filtro de luz roja |
| `utilidades/` | `texto_tachado.gd` | 55 | Párrafo tachado línea a línea |

| Carpeta | Contenido |
|---|---|
| `project.godot` | Configuración, autoloads y escena principal. |
| `escenas/` | 6 escenas `.tscn` del juego: un nodo raíz con su script cada una. |
| `pruebas/` | 8 scripts de comprobación y 1 escena de prueba. |
| `assets/` | Fondos, sprites y audio (no se documentan aquí). |
| `herramientas/` | Generadores en Python, fuera del juego. |

Total: 35 scripts en `scripts/` (6354 líneas) y 8 scripts en `pruebas/` (2040 líneas).

## 1.4 Convenciones aplicadas

| Tema | Convención |
|---|---|
| **Nombres** | Archivos y funciones en `snake_case` en español; clases y autoloads en `PascalCase`; constantes en `MAYUSCULAS`; lo privado empieza por `_`. |
| **Orden dentro de un script** | Señales → enumeraciones → constantes → variables estáticas → variables exportadas → variables → `@onready` → funciones → clases internas (guía de estilo de GDScript). |
| **Funciones** | Todas con tipos en parámetros y retorno. |
| **Textos** | Ningún texto visible está dentro de la lógica: todo es una constante de `Textos` (`Textos.NOMBRE`). Traducir el juego = traducir `textos.gd`. |
| **Escenas** | Cada `.tscn` solo tiene el nodo raíz con su script; la interfaz se construye por código en `_ready()`. |
| **Paneles** | Todos heredan de `PanelBase`, se crean con una función estática `crear()` y avisan con la señal `cerrado`. El escenario los abre con `_abrir(panel)`. |
| **`class_name` o `preload`** | Las clases de datos, mundo y paneles se registran con `class_name`; `Constelacion`, `FiltroRojo` y `TextoTachado` se cargan con `preload`/`load` desde quien las usa. |
| **Ficheros `.gd.uid`** | Godot los genera junto a cada script; deben moverse con él. |

---

# Parte 2 · Relaciones entre archivos y carpetas

## 2.1 Quién usa a quién (por carpeta)

La tabla muestra los autoloads y carpetas a los que hace referencia cada carpeta (comprobado buscando los nombres en el código):

| Carpeta | Usa autoloads | Usa carpetas |
|---|---|---|
| `datos/` | ninguno | solo `datos/` (`DatosSalas` → `ZonasFondos` y `Textos`; `Glifos` → `Textos`) |
| `utilidades/` | `Recursos` (solo `digitos.gd`) | ninguna |
| `autoloads/` | los otros autoloads | `datos/` y `utilidades/` (`Interfaz` usa `FiltroRojo`) |
| `mundo/` | `Director`, `EstadoJuego`, `Interfaz`, `Recursos`, `Sonido`, `Transicion` | `datos/`, `paneles/` (el escenario crea los paneles) |
| `paneles/` | `Director`, `EstadoJuego`, `Interfaz`, `Recursos`, `Sonido` | `datos/`, `mundo/` (vistas de cámara y de glifo), `utilidades/` (`Digitos`) |
| `pantallas/` | todos | `datos/`, `mundo/` (`Alicia` en el final), `utilidades/` |

## 2.2 Quién usa a quién (por archivo)

| Archivo | Usa | Lo usan |
|---|---|---|
| `autoloads/director_eventos.gd` | `EstadoJuego`, `Glifos`, `Sonido`, `Transicion` + `Textos` | `interfaz`, `escenario`, `vista_camara`, `panel_camaras`, `panel_terminal_lab`, `panel_ventana`, `muerte` |
| `autoloads/estado_juego.gd` | `Glifos` + `Textos` | casi todos: autoloads (2), mundo (3), paneles (6), pantallas (5) |
| `autoloads/interfaz.gd` | `DatosSalas`, `Director`, `EstadoJuego`, `FiltroRojo`, `Recursos`, `Sonido`, `Transicion`, `filtro_rojo` + `Textos` | casi todos: mundo (1), paneles (3), pantallas (5) |
| `autoloads/recursos.gd` | — | casi todos: autoloads (2), mundo (3), paneles (2), pantallas (2), utilidades (1) |
| `autoloads/sonido.gd` | `Recursos` | casi todos: autoloads (2), mundo (2), paneles (5), pantallas (5) |
| `autoloads/transicion.gd` | — | casi todos: autoloads (2), mundo (1), pantallas (5) |
| `datos/datos_salas.gd` | `ZonasFondos` + `Textos` | `interfaz`, `escenario`, `final` |
| `datos/glifos.gd` | —`Textos` | `director_eventos`, `estado_juego`, `vista_camara`, `vista_glifo`, `panel_terminal_lab` |
| `datos/textos.gd` | — | casi todos: autoloads (3), datos (2), mundo (2), paneles (7), pantallas (4) |
| `datos/zonas_fondos.gd` | — | `datos_salas`, `escenario`, `vista_camara`, `panel_ventana` |
| `mundo/alicia.gd` | `EstadoJuego`, `Recursos` | `escenario`, `panel_ventana`, `final` |
| `mundo/escenario.gd` | `Alicia`, `DatosSalas`, `Director`, `EstadoJuego`, `Interfaz`, `PanelBase`, `PanelCamaras`, `PanelCorreo`, `PanelCuadro`, `PanelGlifo`, `PanelPin`, `PanelSesion`, `PanelTerminalLab`, `PanelTexto`, `PanelVentana`, `Recursos`, `Sonido`, `Transicion`, `VistaGlifo`, `ZonaPoligono`, `ZonasFondos` + `Textos` | (escena o prueba) |
| `mundo/grieta.gd` | — | `panel_correo` |
| `mundo/vista_camara.gd` | `Director`, `EstadoJuego`, `Glifos`, `Recursos`, `Sonido`, `ZonasFondos` + `Textos` | `panel_camaras` |
| `mundo/vista_glifo.gd` | `Glifos` | `escenario`, `panel_glifo`, `panel_terminal_lab`, `panel_ventana` |
| `mundo/zona_poligono.gd` | — | `escenario` |
| `paneles/panel_base.gd` | — | casi todos: mundo (1), paneles (9) |
| `paneles/panel_camaras.gd` | `Director`, `EstadoJuego`, `Interfaz`, `PanelBase`, `Sonido`, `VistaCamara` + `Textos` | `escenario` |
| `paneles/panel_correo.gd` | `Digitos`, `EstadoJuego`, `Grieta`, `PanelBase` + `Textos` | `escenario` |
| `paneles/panel_cuadro.gd` | `PanelBase`, `Recursos` + `Textos` | `escenario` |
| `paneles/panel_glifo.gd` | `PanelBase`, `VistaGlifo` | `escenario` |
| `paneles/panel_pin.gd` | `Digitos`, `EstadoJuego`, `Interfaz`, `PanelBase`, `Sonido` + `Textos` | `escenario` |
| `paneles/panel_sesion.gd` | `EstadoJuego`, `PanelBase`, `Sonido` + `Textos` | `escenario` |
| `paneles/panel_terminal_lab.gd` | `Director`, `EstadoJuego`, `Glifos`, `Interfaz`, `PanelBase`, `Sonido`, `VistaGlifo` + `Textos` | `escenario` |
| `paneles/panel_texto.gd` | `PanelBase` | `escenario` |
| `paneles/panel_ventana.gd` | `Alicia`, `Director`, `EstadoJuego`, `PanelBase`, `Recursos`, `Sonido`, `VistaGlifo`, `ZonasFondos` + `Textos` | `escenario` |
| `pantallas/final.gd` | `Alicia`, `DatosSalas`, `EstadoJuego`, `FiltroRojo`, `Interfaz`, `Recursos`, `Sonido`, `TextoTachado`, `Transicion`, `filtro_rojo`, `texto_tachado` + `Textos` | (escena o prueba) |
| `pantallas/game_over.gd` | `EstadoJuego`, `Interfaz`, `Sonido`, `Transicion` + `Textos` | (escena o prueba) |
| `pantallas/muerte.gd` | `Director`, `EstadoJuego`, `Interfaz`, `Sonido`, `Transicion` | (escena o prueba) |
| `pantallas/pantalla_final.gd` | `EstadoJuego`, `Interfaz`, `Sonido`, `Transicion` + `Textos` | (escena o prueba) |
| `pantallas/titulo.gd` | `Constelacion`, `EstadoJuego`, `Interfaz`, `Recursos`, `Sonido`, `Transicion`, `constelacion` + `Textos` | (escena o prueba) |
| `utilidades/constelacion.gd` | — | `titulo` |
| `utilidades/digitos.gd` | `Recursos` | `panel_correo`, `panel_pin` |
| `utilidades/filtro_rojo.gd` | — | `interfaz`, `final` |
| `utilidades/texto_tachado.gd` | — | `final` |

Se cuentan las referencias por nombre en el código (sin contar las cadenas de texto). Las escenas `.tscn` y las pruebas también usan estos archivos, pero no se listan aquí.

## 2.3 Los seis autoloads

Se cargan en este orden (el orden importa, porque cada uno puede usar en su `_ready` a los anteriores):

| # | Autoload | Responsabilidad en una frase |
|---|---|---|
| 1 | `Recursos` | Carga imágenes y sonidos una sola vez y los guarda en caché. |
| 2 | `EstadoJuego` | Memoria de la partida: compatibilidad, reloj, tramos, glifos, PIN, objetos, modo y progreso guardado. No decide *cuándo* ocurren las cosas. |
| 3 | `Sonido` | Reproduce efectos, música y bucles; gestiona los buses de audio. |
| 4 | `Transicion` | Fundidos a negro y cambio de escena. |
| 5 | `Director` | Decide el ritmo del juego: crea anomalías, aplica penalizaciones, controla sombra, entidad, apagón y muertes. |
| 6 | `Interfaz` | HUD siempre presente: botones, libreta, detector, subtítulos, pausa y filtro rojo. |

**Reparto de papeles.** `EstadoJuego` *guarda* los datos; `Director` *aplica las reglas* y modifica esos datos; `Interfaz` y el `Escenario` *muestran* lo que ocurre. Entre ellos no se llaman a menudo: se avisan mediante **señales**.

### 2.3.1 Señales (quién avisa a quién)

Comprobado en el código de `scripts/`:

| Emisor | Señal | La escuchan |
|---|---|---|
| `Director` | `evento_iniciado`, `evento_terminado` | `escenario`, `interfaz` |
| `Director` | `silueta_cambiada`, `silueta_fase_cambiada` | `escenario`, `panel_ventana` |
| `Director` | `apagon_cambiado` | `escenario`, `interfaz`, `panel_ventana` |
| `Director` | `parpadeo_cambiado` | `escenario` |
| `Director` | `advertencia_iniciada`, `advertencia_terminada`, `ataque_sobrevivido`, `terminal_bloqueado`, `mensaje` | `interfaz` |
| `Director` | `jugador_muerto`, `pitidos_cambiados` | nadie en `scripts/` (se emiten igualmente) |
| `EstadoJuego` | `partida_nueva` | `director_eventos`, `interfaz` |
| `EstadoJuego` | `tramo_cambiado` | `director_eventos` |
| `EstadoJuego` | `glifos_cambiado` | `director_eventos`, `escenario`, `interfaz` |
| `EstadoJuego` | `fragmento_obtenido` | `escenario`, `interfaz` |
| `EstadoJuego` | `fragmento_oculto` | `escenario` |
| `EstadoJuego` | `sangre_cambiada` (también la emite `Director`) | `escenario` |
| `EstadoJuego` | `compatibilidad_cambiada`, `detector_obtenido` | `interfaz` |
| `EstadoJuego` | `ayudas_cambiadas` | nadie en `scripts/` |
| `Interfaz` | `volver_pedido`, `cerrar_pedido`, `dev_fin_pedido` | `escenario` |
| `Sonido` | `sonido_pedido` | `interfaz` |
| `PanelBase` y derivados | `cerrado` | `escenario` |
| `PanelPin` | `pin_aceptado` | `escenario` |
| `PanelSesion` | `sesion_aceptada` | `escenario` |
| `PanelTerminalLab` | `secuencia_aceptada` | `escenario` |

El `escenario` actúa de **director de orquesta visual**: escucha estas señales y repinta (`_refrescar_anomalias`), oscurece (apagón) o abre paneles.

## 2.4 De los datos a la pantalla

- **Salas.** `DatosSalas.obtener(id)` devuelve nombre, música, posición de Alicia y la lista de *hotspots*; los polígonos vienen de `ZonasFondos`. `Escenario._mostrar_sala` construye el fondo (`Recursos.fondo`), las zonas clicables y a Alicia con esos datos.
- **Hotspots.** Cada uno tiene una acción: `ir` (viajar), `texto` (subtítulo), `panel` (abrir un panel) o `funcion` (código propio en `Escenario._funcion`). `Escenario._al_pulsar` las despacha y aplica las condiciones: la puerta de Vigilancia pide el PIN la primera vez, la del laboratorio pide la tarjeta.
- **Glifos.** `Glifos` guarda puntos y líneas de las constelaciones; `EstadoJuego` sortea cuáles toca en cada partida; `VistaGlifo`, `PanelGlifo`, `VistaCamara` y el terminal los dibujan con `Glifos.dibujar`.
- **Textos.** Todo el que se ve sale de `Textos`; los que necesitan variables son plantillas con `%d` / `%s`.

---

# Parte 3 · Funcionamiento integral

## 3.1 Arranque del programa

1. Godot lee `project.godot`, carga los seis autoloads en orden y abre `escenas/titulo.tscn`.
2. `EstadoJuego._ready` registra la acción de entrada `ocultarse` (Espacio y H), carga el progreso de `user://progreso.cfg`, crea una partida nueva y deja `jugando = false`.
3. `Director._ready` conecta tres señales de `EstadoJuego` y reinicia su estado. `Interfaz` construye el HUD, que permanece oculto en el título.
4. `titulo.gd` oculta el HUD, para la partida y el sonido, dibuja el edificio, el cielo de Casiopea (una estrella por final conseguido) y el menú principal.

## 3.2 Empezar una partida

1. En el título se elige un modo (si solo el modo 1 está desbloqueado, «Nueva partida» empieza directamente). `titulo._iniciar(modo)` fija `EstadoJuego.modo`.
2. `EstadoJuego.nueva_partida()` reinicia todo: compatibilidad y muertes iniciales según el modo, reloj a cero, objetos y ayudas a cero, sorteo del PIN y de los cinco glifos (`_sortear_glifos`); marca `jugando = true` y emite `partida_nueva`, que hace que `Director` y `Interfaz` se reinicien.
3. `Transicion.ir_a_escena("res://escenas/escenario.tscn", 0.7)` hace el fundido y carga el escenario en la **Recepción**.
4. `Escenario._ready` crea seis capas (fondo, anomalías, Alicia, zonas, efectos y modales), conecta las señales de `Director`, `EstadoJuego` e `Interfaz`, activa el HUD y muestra la sala actual.

## 3.3 La cadena de acceso

El juego no empieza «de verdad» hasta abrir Vigilancia. Antes solo hay un parpadeo de ambiente cada 25–45 s: el reloj no corre y no salen anomalías.

1. **Recepción, ordenador 1**: la primera vez pide iniciar sesión (`PanelSesion`) y después abre el correo (`PanelCorreo`), que enseña tres cifras del PIN y tapa la cuarta.
2. **Pasillo, puerta de Vigilancia**: abre `PanelPin`. El PIN se sortea en `EstadoJuego.sorteo_pin()` (la cuarta cifra, entre 2 y 9, es la suma de las otras tres). Un error no penaliza. Al acertar, `abrir_vigilancia()` pone `vigilancia_abierta = true` y **empieza el reloj**.
3. **Vigilancia**: el primer clic en los monitores da el **detector** (`obtener_detector`) y abre `PanelCamaras`; el archivero da la **tarjeta** (`obtener_tarjeta`).
4. **Laboratorio**: la puerta solo se abre con la tarjeta. Su terminal contiene los cinco glifos.

## 3.4 Qué ocurre en cada fotograma

Con la partida en marcha, `EstadoJuego._process` y `Director._process` hacen lo siguiente (ver el diagrama de la Parte 4):

- **`EstadoJuego._process`**: suma el tiempo, hace caducar los glifos revelados y calcula el **tramo** de presión según el reloj (a los 45, 180 y 360 s; el modo 3 empieza en el tramo 3). Un cambio de tramo emite `tramo_cambiado`.
- **`Director._process`**: actualiza apagón, bloqueos, viento, glifo de recepción, silueta, pitidos y parpadeo; hace caducar las anomalías activas; genera una nueva si toca; hace avanzar sombra y entidad; y si la compatibilidad llega a 100 %, llama a `morir()`.

## 3.5 Las anomalías

- **Seis tipos** (`Director.TIPOS`): `cuadro`, `mancha` y `voz` son *reportables* (se señalan desde el detector); `pitidos`, `silueta` y `parpadeo` son *ambientales* y se resuelven de otro modo.
- **Bolsa.** Cada ronda baraja los seis tipos; al vaciarse se rellena. El código intenta no repetir el mismo tipo seguido (una prueba que lo comprueba falla a veces: incidencia conocida, anterior a este refactor).
- **Ritmo.** Los intervalos dependen del tramo (`TRAMOS`: 10–16, 7–12 y 5–9 s). Nunca pasan más de 15 s sin anomalía (`CAP_SIN_ANOMALIA`), hay al menos 4 s entre dos (`MINIMO_ENTRE_EVENTOS`) y un máximo de activas según el modo (`max_activos`).
- **Real o falsa.** Cada señal reportable es falsa con probabilidad 0,4 (`PROBABILIDAD_FALSO`).
- **Respuesta del jugador.** Reportar una real es un **acierto** (y revela el glifo asociado); reportar una falsa es **falsa alarma** (+5 % de compatibilidad y 8 s con los botones de reporte bloqueados); descartar o dejar caducar una real es **ignorarla** (+10 %, y queda fija hasta resolverse). Tras cualquier error hay 10 s de gracia sin anomalías nuevas.
- **Verificar en persona.** Entrar en una sala con anomalía deja un texto del estado (`entrar_sala`) y el cuadro del laboratorio da una pista al pulsarlo (`comprobar_cuadro`).
- **Efecto visual.** `Escenario._refrescar_anomalias` repinta la sala según el estado del `Director` (cuadro cambiado, mancha, silueta, glifo visible…), y cambia al fondo «macabro» cuando corresponde (`Director.macabro(fondo)`).

## 3.6 Compatibilidad, sombra, entidad y apagón

- **Compatibilidad** (0–100 %): es la «vida» del jugador. Los errores la suben; los aciertos no la bajan. A **100 %** se muere. Desde 30 % suena un tono grave; la sombra y el apagón empiezan a partir de 60 %, el apagón pasa a ser frecuente desde 80 % y desde 85 % se acorta la espera entre avisos de la sombra.
- **Sombra** (`Director._actualizar_entidad`): modos 1 y 2, desde 60 % de compatibilidad, un aviso con luces y sonido; hay que **mantener OCULTARSE** (Espacio o H) el tiempo necesario antes de que acabe el aviso. Si falla: modo 1 suma 20 %; modo 2, muerte. **Modo 3**: no hay sombra por compatibilidad, sino «pasos» cada 4 anomalías, y hay que ocultarse 1 s dentro de 3 s o se muere. La **inmunidad** de las ayudas ocultas absorbe un golpe.
- **Entidad de la ventana**: aparece solo con el jugador en Vigilancia, avanza por tres fases mientras no mire por la ventana ni use un ordenador, y un clic en la ventana la detiene sin castigo. Si completa la fase 3: +40 % (o muerte si ya hubo una muerte).
- **Apagón**: es elegible desde 60 % de compatibilidad o tras una muerte (nunca en la habitación secreta). Se arma una vez cada 3, 2 o 1 rondas de la bolsa según el modo, y en todas las rondas si la compatibilidad es ≥ 80 %; salta tras una anomalía elegida al azar dentro de la ronda. Se corta la luz unos segundos: los fondos pasan a su versión oscura y los ordenadores y el detector no responden, pero el jugador puede moverse.
- **Parpadeo**: anomalía ambiental de Vigilancia que penaliza salvo en el modo 3.

## 3.7 Los glifos y el final

1. En el terminal del laboratorio (`PanelTerminalLab`, apartado ARCHIVOS) hay cinco casillas que se completan **de izquierda a derecha**.
2. **Solicitar** (`EstadoJuego.solicitar`) abre el siguiente glifo; cada uno se averigua con su propia anomalía: mancha (pasillo y CAM 2), cuadro (laboratorio y CAM 1), silueta (se ve 30 s en el ordenador 2 de la recepción), pitidos (CAM 3: tantos pitidos como estrellas, hay que escucharla 7 s) y viento (oficina).
3. El jugador elige con las flechas entre seis glifos (cinco reales y la Cruz del Sur, que es un señuelo) y pulsa **Confirmar** (`EstadoJuego.confirmar`).
4. Si falla, `Director.glifo_erroneo` penaliza según el modo, bloquea el terminal unos segundos y reinicia la secuencia.
5. Con los cinco confirmados, el panel emite `secuencia_aceptada` y el `Escenario` llama a `_abrir_documento_final`: `EstadoJuego.superar_modo()` registra el final y desbloquea el siguiente modo, y la escena cambia a `final.tscn`.

## 3.8 Muertes

- **Primera muerte** (`Director.morir`): detiene la partida, suma una muerte, limpia anomalías y efectos, vuelve el terminal de glifos a cero y cambia a `muerte.tscn` (6 s con estática y un pulso que se apaga). Después `muerte.gd` pone la sala en la **habitación secreta**, llama a `Director.reanudar_tras_morir()` (compatibilidad a 60/80/99 % según el modo, 10 s de gracia) y vuelve al escenario. Desde allí, puerta morada → pasillo alterado → puerta azul → oficina. Se conservan el PIN, la tarjeta, el detector y los glifos desbloqueados.
- **Segunda muerte**: `game_over.tscn`, con «Reintentar» (nueva partida del mismo modo) o «Volver al menú».
- **Modo 3** empieza con una muerte ya contada, así que cualquier muerte es la segunda.

## 3.9 Finales y progreso guardado

- `final.gd` decide por `EstadoJuego.muertes`: **bueno** (ninguna), **malo** (al menos una). El modo 3 siempre cuenta como malo porque empieza con una muerte.
- Se muestra el documento del modo (`Textos.documento`), o la hoja de sangre del modo 3; después el informe (final bueno) o el cierre con la silueta (final malo), y la pantalla `pantalla_final.tscn` con «Volver al menú».
- Los cinco finales (`m1_bueno`, `m1_malo`, `m2_bueno`, `m2_malo`, `m3`) dan una estrella cada uno en el cielo del título. Con las cinco aparece la línea que une la constelación y, al pulsar una estrella, el recuerdo final.
- El progreso (`user://progreso.cfg`) guarda: modo desbloqueado, estrellas, muertes previas y si ya se hizo la partida guía. «Borrar datos» en Opciones lo elimina.

## 3.10 Los tres modos

Valores de `EstadoJuego.MODOS`:

| | Modo 1 · Observación | Modo 2 · Vigilancia estricta | Modo 3 · Sesión roja |
|---|---|---|---|
| Duración de cada señal | 50 s | 35 s | 35 s |
| Anomalías activas (máx.) | 2 | 5 | 5 |
| Aviso de la sombra | 8 s | 3,5 s | 3 s |
| Tiempo para ocultarse | 5 s | 2,5 s | 1 s |
| Tipo de sombra | suma 20 % | mata | pasos |
| Compatibilidad inicial | 0 | 0 | 99 |
| Compatibilidad tras morir | 60 | 80 | 99 |
| Tramo mínimo | 0 | 0 | 3 |
| Muertes iniciales | 0 | 0 | 1 |
| Bloqueo del terminal tras error de glifo | 30 s | 45 s | 60 s |
| Penalización por error de glifo | 5 % | 5 % | 0 |
| Duración de cada fase de la entidad (s) | 1,25 | 1,0 | 0,6667 |
| Apagón cada (rondas) / duración | 3 / 5 s | 2 / 5 s | 1 / 2,5 s |
| Parpadeo penaliza | sí | sí | no |

---

# Parte 4 · Mapa de flujo del juego

Los diagramas se han generado con Mermaid; sus fuentes (`.mmd`) están en `docs/diagramas/`.

## 4.1 Flujo de escenas

![Flujo de escenas](diagramas/f1_escenas.png)

## 4.2 Mapa de salas y cadena de acceso

![Mapa de salas](diagramas/f2_salas.png)

## 4.3 Bucle de una partida

![Bucle de la partida](diagramas/f3_bucle.png)

## 4.4 Ciclo de vida de una anomalía

![Ciclo de una anomalía](diagramas/f4_anomalia.png)

## 4.5 Sombra y entidad de la ventana

![Sombra y entidad](diagramas/f5_sombra.png)

## 4.6 Glifos hasta el final

![Glifos y final](diagramas/f6_glifos.png)

---

# Parte 5 · Referencia de archivos y funciones

Cada archivo sigue el mismo esquema: **Propósito**, **Tipo** (autoload, clase, escena…), con qué se relaciona y, después, cada función con tres apartados: **Qué hace**, **Cómo funciona** y **Relaciones**. Las funciones privadas (con `_`) solo las usa el propio archivo, salvo las que se citan expresamente (las pruebas, por ejemplo, llaman a algunas).

Las pruebas de `pruebas/` y los generadores de `herramientas/` están en la Parte 6.

## Autoloads

### `scripts/autoloads/estado_juego.gd`

**Propósito.** Memoria global de la partida: compatibilidad, reloj, tramo de presión, glifos sorteados, progreso del terminal, ayudas ocultas, PIN, objetos conseguidos y progreso guardado en disco (modos desbloqueados, estrellas, muertes previas). No decide cuándo ocurren las anomalías (eso es del `Director`); solo guarda el estado y emite señales cuando cambia.
**Tipo.** Autoload `EstadoJuego` (`extends Node`).
**Datos relacionados.** `Glifos` (listas `REALES` y `PALETA`), `Textos` (nombres de modo).

**Estado y constantes principales.**

| Nombre | Tipo | Para qué sirve |
|---|---|---|
| `MODOS` | Dictionary (1, 2, 3) | Configuración de cada modo: duración y número de anomalías activas, ventana de aviso, tiempo de ocultarse, tipo de sombra (`suma`/`mata`/`pasos`), compatibilidad inicial y tras morir, tramo mínimo, muertes iniciales, bloqueo y penalización por glifo erróneo, duración de fase de la entidad y parámetros del apagón. Se lee siempre con `cfg(clave)`. |
| `INICIO_TRAMOS` | Array | Segundos de partida en los que empiezan los tramos 1, 2 y 3 (45, 180, 360). |
| `ORDEN_FRAGMENTOS` | Array | Orden de desbloqueo de los cinco glifos: `mancha`, `retrato`, `sombra`, `pitidos`, `viento`. |
| `NUM_GLIFOS`, `VISIBLE_GLIFO` | int, float | Cinco glifos por partida; segundos que un glifo revelado sigue a la vista (30). |
| `GLIFO_FIJO`, `GLIFO_GUIA`, `GLIFO_GUIA_POS` | String, String, int | Andrómeda es siempre el 5.º glifo en el modo 1; Ofiuco ocupa la posición 2 (índice 1) en la partida guía. |
| `SOMBRA_CADA`, `COMPATIBILIDAD_MAXIMA` | int, float | Modo 3: anomalías entre dos sombras; compatibilidad que mata (100). Los consume el `Director`. |
| `ESTRELLAS` | Array | Identificadores de final que dan estrella: `m1_bueno`, `m1_malo`, `m2_bueno`, `m2_malo`, `m3`. |
| `compatibilidad`, `tiempo`, `tramo`, `jugando`, `muertes`, `sala_actual` | varios | Estado de la partida en curso. |
| `glifos` | Array[String] | Los cinco glifos de la partida, uno por puzzle (en orden de `ORDEN_FRAGMENTOS`). |
| `solicitados`, `confirmados`, `visibles` | int, int, Dictionary | Progreso del terminal: glifos pedidos en la partida, glifos introducidos en esta vida y glifos revelados con su tiempo restante. |
| `modo`, `modo_desbloqueado`, `estrellas`, `muertes_previas`, `guia_hecha` | varios | Progreso persistente (se guarda en `user://progreso.cfg`). |
| `pin`, `vigilancia_abierta`, `tiene_tarjeta`, `tiene_detector` | varios | Cadena de acceso: PIN de Vigilancia, tarjeta del laboratorio y detector de señales. |
| `inmunidad`, `ayuda_cuadro_usada`, `ayuda_libreta_usada`, `led_blanco`, `led_blanco_restante` | varios | Ayudas ocultas y su efecto visible en el detector. |
| `invulnerable` | bool | Atajo de desarrollador: ignora el daño. |

**Señales (quién las escucha, comprobado en el código).**

| Señal | Se emite cuando… | La escuchan |
|---|---|---|
| `compatibilidad_cambiada(valor)` | cambia la compatibilidad | `interfaz` |
| `tramo_cambiado(tramo)` | cambia el tramo de presión | `director_eventos` |
| `fragmento_obtenido(id)` | se revela el glifo de un puzzle | `interfaz`, `escenario` |
| `fragmento_oculto(id)` | un glifo revelado caduca | `escenario` |
| `glifos_cambiado` | se pide, confirma, reinicia o re-sortea un glifo | `interfaz`, `director_eventos`, `escenario` |
| `partida_nueva` | empieza una partida | `interfaz`, `director_eventos` |
| `detector_obtenido` | se consigue el detector | `interfaz` |
| `sangre_cambiada` | aparece la palabra del cuadro / mensaje de sangre | `director_eventos`, `escenario` |
| `ayudas_cambiadas` | se usa o se consume una ayuda | nadie la escucha hoy (se emite igualmente) |

#### Funciones

##### `_ready() -> void`
- **Qué hace:** inicializa el autoload al arrancar el juego.
- **Cómo funciona:** registra la acción de entrada `ocultarse`, carga el progreso del disco, crea una partida nueva y deja `jugando = false` (la partida solo corre cuando una escena la activa).

##### `_registrar_acciones() -> void`
- **Qué hace:** crea por código la acción `ocultarse`, ligada a Espacio y a H.
- **Cómo funciona:** si la acción ya existe en el `InputMap` no hace nada; si no, la añade con dos `InputEventKey`.

##### `desactivar_trucos() -> void`
- **Qué hace:** apaga el atajo de invulnerabilidad del desarrollador (se llama al volver al título).

##### `cfg(clave: String) -> Variant`
- **Qué hace:** devuelve un parámetro del modo en curso.
- **Cómo funciona:** `MODOS[modo][clave]`. Es la forma única de leer la dificultad.

##### `_sortear_glifos(desde: int, guia: bool) -> void`
- **Qué hace:** rellena `glifos` desde la posición `desde` en adelante con glifos distintos.
- **Cómo funciona:** parte de `Glifos.REALES` (sin Andrómeda en el modo 1), descarta los ya fijados en posiciones anteriores, baraja y asigna. En el modo 1 la última posición es siempre `GLIFO_FIJO`; con `guia`, la posición `GLIFO_GUIA_POS` recibe `GLIFO_GUIA`.

##### `fin_guia_por_muerte() -> void`
- **Qué hace:** si la partida era la guía y el jugador muere, deja de serlo y re-sortea los glifos que aún no se han pedido.
- **Cómo funciona:** pone `guia_activa = false`, llama a `_sortear_glifos(solicitados, false)` y emite `glifos_cambiado`.

##### `cargar_progreso() -> void`
- **Qué hace:** lee `user://progreso.cfg`.
- **Cómo funciona:** con `ConfigFile` carga `guia_hecha`, `modo_desbloqueado` (acotado a 1..3), `muertes_previas` y la lista de `estrellas`, aceptando solo identificadores válidos de `ESTRELLAS` y sin duplicados. Si no hay archivo, no cambia nada.

##### `borrar_progreso() -> void`
- **Qué hace:** reinicia todo el progreso (modos, estrellas, partida guía, muertes previas) y borra el archivo (opción «Borrar datos»).

##### `registrar_muerte_previa() -> void`
- **Qué hace:** suma una muerte a `muertes_previas` y guarda el progreso; la siguiente partida abrirá con el mensaje de sangre.

##### `guardar_progreso() -> void`
- **Qué hace:** escribe en `user://progreso.cfg` el modo desbloqueado, las muertes previas, la marca de partida guía y las estrellas.

##### `id_final() -> String`
- **Qué hace:** identifica el final que se está alcanzando.
- **Cómo funciona:** en el último modo devuelve `m3`; en los demás `m<modo>_bueno` si `muertes == 0` o `m<modo>_malo` en caso contrario.

##### `superar_modo() -> int`
- **Qué hace:** registra que se llegó al documento final: añade la estrella del final y desbloquea el modo siguiente.
- **Cómo funciona:** añade `id_final()` a `estrellas` si falta (y guarda); si el modo jugado es el más alto desbloqueado y no es el último, sube `modo_desbloqueado`. Devuelve el modo recién desbloqueado o 0 (también lo deja en `desbloqueo_reciente`).

##### `trampa_superar_siguiente() -> int`
- **Qué hace:** atajo de desarrollador (tecla L en el título): da por superado el siguiente modo sin jugarlo.
- **Cómo funciona:** calcula cuántos modos están superados con `modos_superados_de(estrellas)`, añade las estrellas del siguiente (los dos finales, o `m3`), sube `modo_desbloqueado` si procede y guarda. Devuelve el modo superado o 0 si ya estaban los tres.

##### `sorteo_pin() -> void`
- **Qué hace:** genera el PIN de 4 dígitos de la puerta de Vigilancia.
- **Cómo funciona:** el cuarto dígito (el oculto) sale primero, entre 2 y 9; los tres primeros se reparten al azar con suma igual a ese dígito y se barajan.

##### `comprobar_pin(digitos: Array) -> bool`
- **Qué hace:** compara lo introducido con `pin`, dígito a dígito.

##### `abrir_vigilancia() -> void`
- **Qué hace:** marca `vigilancia_abierta`; hasta entonces no corre el reloj ni salen anomalías.

##### `obtener_tarjeta() -> void`
- **Qué hace:** marca que se tiene la tarjeta de seguridad (abre el laboratorio).

##### `obtener_detector() -> void`
- **Qué hace:** marca el detector de señales como conseguido y emite `detector_obtenido` (solo la primera vez).

##### `nueva_partida() -> void`
- **Qué hace:** reinicia todo el estado de una partida y la deja en marcha.
- **Cómo funciona:** acota `modo` a los desbloqueados; carga de `cfg` la compatibilidad inicial, el tramo mínimo y las muertes iniciales; pone a cero contadores, ayudas, objetos y sala (`SALA_INICIAL`); calcula `sangre_activa` (`muertes_previas > 0`); sortea PIN y glifos (la partida guía es la primera del modo 1); pone `jugando = true`, emite `partida_nueva` y, si el tramo inicial es mayor que 0, `tramo_cambiado`.

##### `_process(delta: float) -> void`
- **Qué hace:** hace avanzar el reloj y los tramos de presión.
- **Cómo funciona:** solo actúa con `jugando` y `vigilancia_abierta`. Suma `delta` a `tiempo`, descuenta el tiempo de los glifos visibles y calcula el tramo (el mayor entre `tramo_minimo` y el que marquen los segundos de `INICIO_TRAMOS`); si cambia, emite `tramo_cambiado`.

##### `filtro_rojo() -> bool`
- **Qué hace:** indica si debe verse el filtro rojo (hay al menos una muerte en la partida).

##### `sumar_compatibilidad(cantidad: float, forzado := false) -> void`
- **Qué hace:** suma (o resta) compatibilidad con todas las protecciones aplicadas.
- **Cómo funciona:** si es daño (`cantidad > 0`) y no es `forzado`, se ignora con `invulnerable` y se perdona si `absorber_golpe()` consume una carga de inmunidad. Si hay un LED blanco, el daño recibido lo va consumiendo y, al llegar a 0, lo apaga (`ayudas_cambiadas`). Finalmente acota a 0–100 y emite `compatibilidad_cambiada`. No mata: la muerte por llegar a 100 la decide el Director.

##### `absorber_golpe() -> bool`
- **Qué hace:** gasta una carga de `inmunidad` si hay; devuelve `true` si el golpe queda perdonado. También lo usan las muertes directas que no pasan por `sumar_compatibilidad`.

##### `nivel_detector(c: float) -> int` *(estática)*
- **Qué hace:** traduce una compatibilidad al número de LEDs del detector (0–9).
- **Cómo funciona:** <1 → 0; <16 → 1; <30 → 2; después uno por cada 10 % (90 % o más = 9).

##### `usar_ayuda_cuadro() -> bool`
- **Qué hace:** activa la inmunidad del cuadro del pasillo (una vez por partida): perdona 2 errores (1 en el modo 3). Devuelve `false` si ya se usó.

##### `usar_ayuda_libreta() -> float`
- **Qué hace:** activa la ayuda de la libreta de recepción (una vez por partida): resta 20 puntos de compatibilidad (15 en el modo 3) y deja un LED del detector en blanco.
- **Cómo funciona:** guarda la compatibilidad previa, la fija con `fijar_compatibilidad`, calcula `led_blanco_restante` (daño que hay que recibir para recuperar el color del LED) y `led_blanco` (el último LED encendido). Devuelve los puntos restados (0 si ya se usó).

##### `fijar_compatibilidad(valor: float) -> void`
- **Qué hace:** asigna la compatibilidad (acotada 0–100) sin protecciones y emite `compatibilidad_cambiada`.

##### `glifo_de(id: String) -> String`
- **Qué hace:** devuelve el glifo asignado al puzzle `id` (`glifos[índice en ORDEN_FRAGMENTOS]`).

##### `armado(id: String) -> bool`
- **Qué hace:** responde si el glifo del puzzle `id` es justo el que toca introducir ahora (pedido al terminal y aún sin confirmar).
- **Cómo funciona:** `solicitados > confirmados` y el índice del puzzle coincide con `confirmados`.

##### `reiniciar_terminal() -> void`
- **Qué hace:** tras la primera muerte pone `confirmados = 0` y vacía `visibles`: lo desbloqueado hay que reintroducirlo.

##### `quinto_disponible() -> bool`
- **Qué hace:** con 4 glifos confirmados y el terminal sin completar, indica que el laboratorio empieza a «susurrar».

##### `silueta_solicitada() -> bool`
- **Qué hace:** indica si ya se pidió el glifo de la silueta (`sombra`).

##### `silueta_en_rodaje() -> bool`
- **Qué hace:** indica si la silueta está en su fase suave: modo 1, sin muertes y sin haber pedido su glifo.

##### `puede_solicitar() -> bool`
- **Qué hace:** indica si el terminal puede pedir otro glifo (todos los pedidos ya confirmados y quedan por pedir).

##### `solicitar() -> bool`
- **Qué hace:** pide el siguiente glifo al terminal.
- **Cómo funciona:** si `puede_solicitar()`, suma 1 a `solicitados` y emite `glifos_cambiado`. En el modo 3, al pedir el 3.er glifo activa `palabra_cuadro_visible` y `mensaje_sangre_visto` y emite `sangre_cambiada`.

##### `revelar(id: String) -> bool`
- **Qué hace:** muestra el glifo de un puzzle resuelto, pero solo si el terminal lo tenía armado.
- **Cómo funciona:** si `armado(id)`, guarda en `visibles[id]` los 30 s de `VISIBLE_GLIFO` y emite `fragmento_obtenido(id)`.

##### `solicitado(id: String) -> bool`
- **Qué hace:** indica si el glifo de ese puzzle ya se pidió alguna vez en la partida, aunque el terminal se haya reiniciado.

##### `resortear_glifo(id: String) -> void`
- **Qué hace:** cambia al azar el glifo de un puzzle (se usa en la CAM 3).
- **Cómo funciona:** elige un glifo de `Glifos.PALETA` distinto del actual y de los de los demás puzzles (si no queda ninguno, cualquiera distinto del actual), borra su visibilidad y emite `glifos_cambiado`.

##### `pista_pitidos() -> bool`
- **Qué hace:** en el modo 1, indica si la nota de la CAM 3 debe añadir la pista de los pitidos (glifo pedido y aún sin introducir).

##### `glifo_visible(id: String) -> bool`
- **Qué hace:** indica si el glifo de ese puzzle está actualmente a la vista.

##### `confirmar(indice: int, valor: String) -> bool`
- **Qué hace:** confirma en el terminal un glifo introducido.
- **Cómo funciona:** acepta solo si es el siguiente (`indice == confirmados`), ya está pedido y `valor == glifos[indice]`; entonces suma 1 a `confirmados` y emite `glifos_cambiado`.

##### `glifos_completos() -> bool`
- **Qué hace:** indica si los cinco glifos están confirmados.

##### `_actualizar_visibles(delta: float) -> void`
- **Qué hace:** descuenta `delta` a cada glifo visible y, al llegar a 0, lo quita y emite `fragmento_oculto(id)`.

##### `tiempo_formateado() -> String`
- **Qué hace:** devuelve el tiempo de partida como `MM:SS`.

##### `modos_superados_de(ids: Array) -> int` *(estática)*
- **Qué hace:** cuenta cuántos modos están superados según una lista de estrellas (modo 1: `m1_bueno` o `m1_malo`; modo 2: `m2_*`; modo 3: `m3`). El título la usa para aclarar el cartel del edificio.

---

### `scripts/autoloads/recursos.gd`

**Propósito.** Carga imágenes y audio por convención de nombres y los guarda en caché; si el archivo no existe devuelve `null` en lugar de fallar, de modo que el juego funciona con o sin arte.
**Tipo.** Autoload `Recursos` (`extends Node`).

| Constante | Valor |
|---|---|
| `RUTA_FONDOS` | `res://assets/fondos/` |
| `RUTA_SPRITES` | `res://assets/sprites/` |
| `RUTA_AUDIO` | `res://assets/audio/` |
| `EXTENSIONES_IMAGEN` | `png`, `webp`, `jpg` (se prueba en ese orden) |
| `EXTENSIONES_AUDIO` | `ogg`, `wav`, `mp3` (se prueba en ese orden) |

#### Funciones

##### `_buscar(base: String, extensiones: Array) -> String`
- **Qué hace:** devuelve la primera ruta `base.ext` que exista (`ResourceLoader.exists`), o `""`.

##### `_cargar(base: String, extensiones: Array) -> Resource`
- **Qué hace:** carga un recurso con caché.
- **Cómo funciona:** si `base` ya está en `_cache` lo devuelve; si no, busca la ruta, hace `load` y guarda el resultado (incluido `null`, para no repetir la búsqueda).

##### `fondo(nombre: String) -> Texture2D`
- **Qué hace:** textura de `assets/fondos/<nombre>`.

##### `sprite(nombre: String) -> Texture2D`
- **Qué hace:** textura de `assets/sprites/<nombre>`.

##### `audio(nombre: String) -> AudioStream`
- **Qué hace:** audio de `assets/audio/<nombre>`.

---

### `scripts/autoloads/sonido.gd`

**Propósito.** Reproduce efectos y bucles de audio por nombre. Si el archivo no existe no hace nada, pero emite igualmente `sonido_pedido` (útil para subtítulos de depuración).
**Tipo.** Autoload `Sonido` (`extends Node`).
**Usa a.** `Recursos.audio`.

**Señales.** `sonido_pedido(nombre)`: se emite en cada petición de sonido o bucle.
**Constantes y estado.** `BUS_DERECHA` (`"Derecha"`): nombre del bus de audio con panorámica total a la derecha. `_bucles`: Dictionary nombre → reproductor (o `null` si el archivo no existe).

#### Funciones

##### `_asegurar_bus_derecha() -> void`
- **Qué hace:** crea, si no existe, el bus `Derecha` (envía a `Master` con un `AudioEffectPanner` con `pan = 1.0`) para sonidos que deben oírse solo por el lado derecho con auriculares.

##### `reproducir(nombre: String, volumen_db := 0.0) -> void`
- **Qué hace:** reproduce un efecto una vez.
- **Cómo funciona:** emite `sonido_pedido`, pide el audio a `Recursos`; si existe crea un `AudioStreamPlayer` hijo, lo reproduce y lo libera al terminar (`finished` → `queue_free`).

##### `bucle(nombre: String, volumen_db := 0.0, bus := "Master") -> void`
- **Qué hace:** inicia un sonido en bucle, o solo cambia su volumen si ya estaba sonando.
- **Cómo funciona:** si `_bucles` ya contiene el nombre, ajusta el volumen del reproductor existente. Si no, emite `sonido_pedido`, carga el audio (si falta, guarda `null`), activa `loop` en el flujo, crea el reproductor (asegurando el bus `Derecha` si se pide) y lo guarda en `_bucles`.

##### `detener_bucle(nombre: String) -> void`
- **Qué hace:** detiene y libera un bucle concreto.

##### `detener_todo() -> void`
- **Qué hace:** detiene todos los bucles y libera cualquier reproductor hijo.

---

### `scripts/autoloads/transicion.gd`

**Propósito.** Fundidos a negro para cambiar de sala o de escena sin saltos bruscos, y cambio de escena seguro.
**Tipo.** Autoload `Transicion` (`extends CanvasLayer`, capa 100, `process_mode = ALWAYS` para funcionar con el juego en pausa).

**Estado.** `ocupada`: hay un fundido en curso. `suprimir_cambios_escena`: solo para pruebas automáticas (las muertes simuladas no cargan escenas). `_negro`: `ColorRect` negro a pantalla completa, transparente por defecto.

#### Funciones

##### `_ready() -> void`
- **Qué hace:** crea el rectángulo negro (alfa 0, ignora el ratón, ancla a pantalla completa) y lo añade como hijo.

##### `a_negro(duracion := 0.4) -> void`
- **Qué hace:** funde a negro con un `Tween` de `modulate:a` a 1 y bloquea el ratón mientras tanto; espera a que termine (`await`).

##### `desde_negro(duracion := 0.4) -> void`
- **Qué hace:** funde de vuelta a transparente y, al terminar, vuelve a dejar pasar el ratón.

##### `cambiar(accion: Callable, duracion := 0.4) -> void`
- **Qué hace:** funde a negro, ejecuta `accion` (por ejemplo cambiar de sala) y vuelve a mostrar la imagen.
- **Cómo funciona:** si `ocupada` ya es `true` no hace nada; si no, marca `ocupada`, encadena `a_negro`, `accion.call()` y `desde_negro`, y libera `ocupada`.

##### `ir_a_escena(ruta: String, duracion := 0.4) -> void`
- **Qué hace:** cambia a otra escena con fundido.
- **Cómo funciona:** no hace nada con `suprimir_cambios_escena`; si hay un fundido en curso espera frame a frame a que acabe (evita perder el cambio de escena); después llama a `cambiar` con una acción que ejecuta `change_scene_to_file(ruta)` y espera dos frames.

### `scripts/autoloads/director_eventos.gd`

**Propósito.** Es el «director de juego»: decide cuándo ocurre cada anomalía, qué penaliza cada error, cuándo ataca la sombra/entidad, cuándo hay apagón y cuándo muere el jugador. Contiene casi toda la lógica de ritmo y dificultad. El estado numérico persistente (compatibilidad, glifos, ayudas) vive en `EstadoJuego`; el Director lo consulta y lo modifica.
**Tipo.** Autoload `Director` (`extends Node`). Define la clase interna `Evento`.
**Usa a.** `EstadoJuego`, `Sonido`, `Transicion`, `Glifos`, `Textos`.
**Lo usan.** `interfaz`, `escenario`, `panel_*`, `vista_camara`, `pantallas/*` y las pruebas.

#### Ciclo de vida (visión general)

1. `_ready` conecta tres señales de `EstadoJuego` (`glifos_cambiado` → `_priorizar`, `partida_nueva` → `reiniciar`, `tramo_cambiado` → `_al_cambiar_tramo`) y llama a `reiniciar`.
2. Mientras `EstadoJuego.jugando` es `true`, `_process` actúa cada fotograma. Antes de abrir Vigilancia con el PIN solo hay parpadeos de ambiente; después se activan apagón, bloqueos, viento, glifo de recepción, silueta, pitidos, parpadeo, caducidad de eventos, generación de anomalías y entidad.
3. Las anomalías salen de una **bolsa** (`bolsa`): cada ronda contiene los seis tipos de `TIPOS` barajados; al vaciarse se rellena (`_rellenar_bolsa`) y empieza una nueva ronda.
4. El jugador responde desde Vigilancia con `reportar`/`descartar` (anomalías reportables: `cuadro`, `mancha`, `voz`) o comprobándolas en persona (`entrar_sala`, `comprobar_cuadro`). Las ambientales (`pitidos`, `silueta`, `parpadeo`) se resuelven por otras vías (ver cada función).
5. La compatibilidad ≥ 100 o un castigo mortal llaman a `morir`, que detiene la partida y cambia a la escena de muerte (primera vez) o de game over (segunda).
6. Las señales de salida (`evento_iniciado`, `evento_terminado`, `terminal_bloqueado`, `silueta_cambiada`, `silueta_fase_cambiada`, `advertencia_iniciada`, `advertencia_terminada`, `mensaje`, `jugador_muerto`, `ataque_sobrevivido`, `pitidos_cambiados`, `parpadeo_cambiado`, `apagon_cambiado`) las consumen la interfaz, el escenario y los paneles.

#### Constantes principales

| Grupo | Constantes | Para qué sirven |
|---|---|---|
| Ritmo | `MINIMO_ENTRE_EVENTOS` (4 s), `CAP_SIN_ANOMALIA` (15 s), `TRAMOS` (intervalos [mín, máx] por tramo 0–3), `GRACIA_TRAS_ERROR` (10 s) | Separación entre anomalías; nunca pasan más de 15 s sin una; pausa tras un error. |
| Penalizaciones | `PENALIZA_IGNORAR` (10), `PENALIZA_FALSA_ALARMA` (5), `BLOQUEO_FALSA_ALARMA` (8 s), `PROBABILIDAD_FALSO` (0,4) | Daño por ignorar una anomalía real o reportar una falsa; probabilidad de que una señal sea falsa. |
| Entidad de la ventana | `ENTIDAD_PENALIZA` (40), `ENTIDAD_PENALIZA_PREVIA` (20), `ENTIDAD_LENTITUD_PREVIA` (×2), `ENTIDAD_PENALIZA_SALIR` (15), `ENTIDAD_REDUCCION` (8 %), `ENTIDAD_FACTOR_MIN` (65 %), `ENTIDAD_FASE_MIN` (0,4 s), `ENTIDAD_DETENIDA` (1,4 s), `RONDAS_SILUETA_PREVIA` (2) | Daño, velocidad y aceleración por reaparición de la entidad. |
| Sombra / aviso | `UMBRAL_TONO` (30), `UMBRAL_ADVERTENCIA` (60), `UMBRAL_ALTO` (85), `SOMBRA_SOLO_VIGILANCIA` | Compatibilidades a partir de las cuales suena el tono grave, empiezan los avisos de la sombra y se acorta su espera. |
| Apagón | `UMBRAL_APAGON_FRECUENTE` (80), `APAGON_RETRASO_MIN/MAX` (1–4 s), `APAGON_AVISO` (1,2 s) | Frecuencia y retardo del apagón. |
| Duraciones | `DURACION_PITIDOS` (30 s), `DURACION_PARPADEO` (3,5 s), `MINIMO_ENTRE_PARPADEOS` (45 s), `PARPADEO_AMBIENTE_*`, `VISIBLE_GLIFO_RECEPCION` (30 s), `ESPERA_VIENTO` (40 s), `SEGUNDOS_ESTATICA` (7 s) | Tiempos de cada anomalía. |
| Tipos y mapas | `TIPOS`, `RECURRENTES`, `FRAGMENTO_DE`, `TIPO_DE_GLIFO`, `DESCRIPCION`, `LAB_ENTRADA_REAL/FALSA` | Los seis tipos (`cuadro`, `mancha`, `voz`, `pitidos`, `silueta`, `parpadeo`); cuáles reaparecen si se ignoran; qué glifo da cada anomalía; textos asociados. |
| Otros | `SEMILLA_FIJA` (−1 = aleatorio; ≥ 0 fija el orden para depurar), `MUSICA_MODO3_DB`, `OCULTARSE_NECESARIO` | `OCULTARSE_NECESARIO` solo es el valor inicial de la barra de ocultarse; el valor real sale de `ocultarse_necesario()` (según el modo). |

#### Estado (variables relevantes)

| Variable | Significado |
|---|---|
| `eventos` | Anomalías reportables activas (objetos `Evento`). |
| `bolsa`, `ultimo_tipo`, `fijas` | Bolsa de la ronda actual; último tipo sacado; anomalías reales ignoradas que «se quedan» hasta resolverse. |
| `gracia`, `bloqueo`, `bloqueo_lab`, `desde_ultimo`, `proximo` | Temporizadores de pausa tras error, bloqueo del terminal tras falsa alarma, bloqueo del terminal del laboratorio, segundos desde la última anomalía y cuenta atrás de la siguiente. |
| `silueta_visible`, `entidad_fase` (0–3), `entidad_apariciones`, `entidad_parpadeo`, `entidad_doble` | Estado de la entidad de la ventana. |
| `ventana_abierta`, `ordenador_abierto` | La entidad no avanza mientras el jugador mira por la ventana o está en una vista de ordenador. |
| `advertencia_activa`, `aviso_restante`, `ocultacion`, `manteniendo`, `proximo_aviso`, `anomalias_desde_sombra` | Aviso de la sombra y mecánica de ocultarse (mantener pulsado). |
| `pitidos_restante`, `pitidos_escuchados`, `pitidos_glifo_falso` | Anomalía de la CAM 3. |
| `parpadeo_pendiente`, `parpadeo_restante`, `parpadeo_ambiente`, `desde_parpadeo` | Parpadeo de luces en Vigilancia y de ambiente. |
| `apagon_restante`, `apagon_aviso`, `rondas_apagon`, `anomalias_ronda`, `tam_ronda`, `apagon_objetivo` | Control del apagón. |
| `glifo_recepcion`, `glifo_restante`, `viento_espera`, `viento_manchas_restante` | Glifo del mostrador y anomalía de viento de la oficina. |
| `entidades_pausadas` | Atajo de desarrollador (tecla H): su *setter* limpia las anomalías en curso al activarse. |

#### Clase interna `Evento`

Representa una anomalía reportable: `tipo`, `real` (si es verdadera o falsa alarma), `restante` (segundos hasta caducar) y `pista` (texto que deja la comprobación en persona). `_init(t, r, d)` solo asigna esos tres campos.

#### Funciones

#### Arranque y reinicio

##### `_ready() -> void`
- **Qué hace:** conecta las señales de `EstadoJuego` y deja el Director listo (ver «Ciclo de vida»).

##### `reiniciar() -> void`
- **Qué hace:** deja el Director como al empezar una partida.
- **Cómo funciona:** fija la semilla del generador (`SEMILLA_FIJA` o aleatoria); pone a cero todos los temporizadores y estados; programa el primer parpadeo de ambiente; construye la primera bolsa (`cuadro` primero, el resto barajado, y `silueta` solo si no está «en rodaje»); reinicia el apagón y arma su primera ronda; detiene todo el sonido. Se ejecuta con la señal `partida_nueva`.

##### `_barajar(lista: Array) -> void`
- **Qué hace:** baraja una lista en el sitio (Fisher-Yates con el generador `rng`, para respetar la semilla fija).

#### Consultas de estado (las usan el escenario, las cámaras y los paneles)

##### `evento_de(tipo: String) -> Evento`
- **Qué hace:** devuelve la anomalía activa de ese tipo o `null`.

##### `invertido() -> bool`
- **Qué hace:** `true` en el modo 3, donde los fondos se invierten (el macabro es lo normal y el fondo «limpio» aparece con la anomalía).

##### `cuadro_con_anomalia() -> bool`
- **Qué hace:** hay anomalía real del cuadro (activa o fijada).

##### `cuadro_macabro() -> bool`
- **Qué hace:** si el cuadro/fondo del laboratorio en persona debe verse macabro (`cuadro_con_anomalia() != invertido()`).

##### `cuadro_en_camara() -> bool`
- **Qué hace:** si la cámara 1 muestra el laboratorio macabro: con cualquier señal del cuadro, real o falsa (invertido en el modo 3).

##### `macabro(fondo: String) -> bool`
- **Qué hace:** decide si se muestra la versión `_macabro` del fondo de una sala o vista.
- **Cómo funciona:** según el fondo toma la condición de anomalía: `laboratorio` → cuadro real; `recepcion`, `recepcion_reverso`, `ventana_recepcion` → `silueta_visible`; `vigilancia` → parpadeo en curso; `oficina`, `pasillo_secreto` → glifo del viento armado; `pasillo` → mancha visible; cualquier otro → `false`. El resultado se invierte en el modo 3.

##### `mancha_visible() -> bool`
- **Qué hace:** hay mancha real (lo que se ve en persona en el pasillo).

##### `mancha_en_camara() -> bool`
- **Qué hace:** la cámara 2 muestra señal de mancha (real o falsa; invertido en el modo 3).

##### `pitidos_activos() -> bool`
- **Qué hace:** la anomalía de pitidos está en curso.

##### `glifo_recepcion_visible() -> bool`
- **Qué hace:** el glifo del mostrador de recepción está trazado, no ha caducado y el terminal ya había pedido el de la sombra.

##### `pitidos_glifo() -> String`
- **Qué hace:** glifo que se dibuja en la estática de la CAM 3: el real si el terminal ya lo había pedido; si no, un señuelo.
- **Cómo funciona:** si `EstadoJuego.solicitado("pitidos")` devuelve el real; si no, usa/regenera `pitidos_glifo_falso` (siempre distinto del real).

##### `pitidos_cantidad() -> int`
- **Qué hace:** número de pitidos de la CAM 3 = estrellas de la constelación mostrada (`Glifos.estrellas`, 4 a 9).

##### `_glifo_falso(real: String) -> String`
- **Qué hace:** elige al azar un glifo de la paleta distinto del real.

##### `viento_activo() -> bool`
- **Qué hace:** suena el viento en la oficina (glifo del viento armado y sin manchas a la vista ni espera).

##### `manchas_viento_visibles() -> bool`
- **Qué hace:** las manchas del viento están a la vista.

##### `ver_manchas_viento() -> bool`
- **Qué hace:** el jugador mira por la ventana de la oficina con el viento activo: arranca el temporizador de manchas visibles (`VISIBLE_GLIFO`) y devuelve `true`.

##### `glifo_erroneo(indice := -1) -> void`
- **Qué hace:** castiga un glifo equivocado en el terminal del laboratorio.
- **Cómo funciona:** suma la penalización del modo (`penaliza_glifo`, si > 0), activa `bloqueo_lab` con `bloqueo_glifo`, reinicia el terminal y reproduce `error_terminal`. Si el error fue en el puzzle de la CAM 3, además re-sortea su glifo y obliga a volver a oír los pitidos.

##### `terminal_lab_ocupado() -> bool` · `terminal_ocupado() -> bool`
- **Qué hacen:** indican si el terminal del laboratorio / el de Vigilancia están bloqueados por un castigo.

##### `_activos_total() -> int`
- **Qué hace:** cuenta anomalías activas (eventos + pitidos + silueta) para respetar `maximo_activos`.

##### `maximo_activos() -> int` · `duracion_evento() -> float` · `ventana_aviso() -> float` · `ocultarse_necesario() -> float`
- **Qué hacen:** leen del modo en curso (`EstadoJuego.cfg`) el máximo de anomalías simultáneas, los segundos que dura una anomalía, los segundos del aviso de la sombra y los segundos que hay que mantenerse oculto.

#### Bucle principal

##### `_process(delta: float) -> void`
- **Qué hace:** hace avanzar toda la simulación.
- **Cómo funciona:** sin partida en marcha no hace nada. En el modo 3 mantiene el bucle de música. Con `entidades_pausadas` se detiene. Antes de abrir Vigilancia solo actualiza el parpadeo de ambiente. Después, en orden: apagón, contadores, bloqueos, viento, glifo de recepción, silueta, pitidos, parpadeo, caducidad de eventos, generación de anomalías y entidad. Si la compatibilidad llega a `COMPATIBILIDAD_MAXIMA`, llama a `morir`.

##### `_actualizar_parpadeo_ambiente(delta: float) -> void`
- **Qué hace:** antes de abrir Vigilancia, provoca parpadeos de luz de 3 s cada 25–45 s con sonido de estática y sin sumar compatibilidad.

##### `_actualizar_bloqueo(delta)` · `_actualizar_viento(delta)` · `_actualizar_glifo_recepcion(delta)` · `_actualizar_pitidos(delta)` · `_actualizar_eventos(delta)`
- **Qué hacen:** descuentan tiempo de sus temporizadores: bloqueos del terminal; manchas del viento (al acabar, `viento_espera` impide que vuelva durante 40 s); glifo del mostrador; pitidos (al acabar emite `pitidos_cambiados(false)`); y caducidad de cada `Evento` (al llegar a 0 se resuelve como `expirado`).

##### `_actualizar_parpadeo(delta: float) -> void`
- **Qué hace:** gestiona el parpadeo de Vigilancia.
- **Cómo funciona:** el parpadeo pendiente solo se manifiesta cuando el jugador está en `vigilancia`: entonces fija su duración (×`parpadeo_factor`), cuenta una anomalía ignorada, suma `PENALIZA_IGNORAR` si el modo lo penaliza, reproduce sonidos, emite un mensaje y `parpadeo_cambiado(true)`. Al agotarse emite `parpadeo_cambiado(false)`.

#### Apagón

##### `apagon_activo() -> bool`
- **Qué hace:** hay un apagón en curso.

##### `rondas_para_apagon() -> int`
- **Qué hace:** rondas de anomalías entre apagones: las del modo (`apagon_rondas`) o 1 si la compatibilidad es ≥ 80.

##### `_apagon_elegible() -> bool`
- **Qué hace:** el apagón solo es posible con compatibilidad ≥ 60 o tras haber muerto, y nunca en la habitación secreta.

##### `_reiniciar_apagon() -> void` · `_iniciar_ronda_apagon() -> void` · `_armar_apagon() -> void`
- **Qué hacen:** reinician las variables del apagón; al empezar cada ronda (bolsa llena) cuentan la ronda si el apagón es elegible y llaman a `_armar_apagon`, que, si toca apagón en esta ronda, elige al azar tras qué anomalía de la ronda llegará (nunca la última).

##### `_actualizar_apagon(delta: float) -> void`
- **Qué hace:** máquina de estados del apagón.
- **Cómo funciona:** (1) con apagón activo, descuenta tiempo y al terminar reproduce `apagon_fin` y emite `apagon_cambiado(false)`; (2) con aviso previo activo, al terminar llama a `iniciar_apagon`; (3) si ya no es elegible cancela lo armado; (4) si hay un apagón pendiente, espera el retardo aleatorio y, cuando no hay silueta en la ventana, lanza el aviso breve (`APAGON_AVISO`).

##### `_anomalia_sacada() -> void`
- **Qué hace:** se llama cada vez que sale una anomalía de la bolsa; si es la elegida para el apagón, deja el apagón pendiente con un retardo aleatorio de 1–4 s.

##### `iniciar_apagon() -> void`
- **Qué hace:** empieza el apagón (duración `apagon_duracion` del modo), reproduce `apagon_inicio`, emite el mensaje «Se ha ido la luz» y `apagon_cambiado(true)`.

##### `_limpiar_anomalias_dev() -> void`
- **Qué hace:** atajo de desarrollador: al pausar entidades (tecla H) retira todo lo activo (eventos, entidad, apagón, pitidos, viento, parpadeo, aviso de la sombra) emitiendo las señales de fin correspondientes.

#### Entidad de la ventana (silueta)

##### `_actualizar_silueta(delta: float) -> void`
- **Qué hace:** hace avanzar a la entidad por sus tres fases.
- **Cómo funciona:** si ya ha sido «detenida» (`entidad_parpadeo > 0`) cuenta los parpadeos y la retira al terminar. Si el jugador mira por la ventana o está en un ordenador, no avanza. Si no, descuenta la fase; al agotarse pasa a la siguiente (emite `silueta_fase_cambiada`) o, tras la fase 3, aplica `_castigo_entidad`.

##### `duracion_fase_entidad() -> float`
- **Qué hace:** segundos de cada fase: la base del modo × un factor que baja un 8 % por cada reaparición (mínimo 65 %), × 2 si está «en rodaje», con un mínimo absoluto de 0,4 s.

##### `_aparece_silueta() -> void`
- **Qué hace:** hace aparecer a la entidad: fase 1, cuenta la aparición (salvo en rodaje), reproduce estática y el bucle `entidad_acecho`, emite `silueta_cambiada(true)` y `silueta_fase_cambiada(1)`; deja una sola `silueta` en la bolsa; si el jugador ya mira por la ventana, la detiene de inmediato.

##### `detener_entidad() -> void`
- **Qué hace:** el jugador hace clic en la ventana: la entidad se detiene, hay parpadeos durante `ENTIDAD_DETENIDA` y desaparece. Si el terminal tenía armado el glifo de la sombra, deja el glifo trazado en el mostrador de recepción (`VISIBLE_GLIFO_RECEPCION`).

##### `_castigo_entidad() -> void`
- **Qué hace:** la entidad alcanza al jugador al acabar la fase 3.
- **Cómo funciona:** quita la entidad y reproduce `golpe_grave`. Si ya hubo una muerte: la inmunidad lo perdona o llama a `morir`. Si no: suma 20 (en rodaje) o 40 de compatibilidad y emite mensaje. Después llama a `_ataque_sobrevivido`.

##### `_quitar_entidad() -> void`
- **Qué hace:** retira la entidad, detiene su sonido y emite `silueta_cambiada(false)`.

##### `_quitar_copias_silueta() -> void`
- **Qué hace:** deja una sola `silueta` en la bolsa.

##### `_esquivar_entidad_saliendo() -> void`
- **Qué hace:** si el jugador sale de Vigilancia con la entidad acercándose: la retira, suma `ENTIDAD_PENALIZA_SALIR` (15), marca `entidad_doble` y (fuera del rodaje) añade otra `silueta` a la bolsa en posición aleatoria; mensaje y sonido.

##### `_ataque_sobrevivido() -> void`
- **Qué hace:** si el jugador sigue vivo tras un ataque, emite `ataque_sobrevivido` (pantalla negra con rugido).

#### Generación de anomalías

##### `_al_cambiar_tramo(tramo: int) -> void`
- **Qué hace:** al cambiar el tramo de presión: en el tramo 1 fija la primera anomalía a los 8 s; reinicia `desde_ultimo`; cambia el bucle de ambiente (`ambiente_tramo_N`).

##### `_actualizar_generacion(delta: float) -> void`
- **Qué hace:** decide cuándo crear la siguiente anomalía.
- **Cómo funciona:** no actúa en el tramo 0, con aviso de sombra activo ni durante la gracia. Descuenta `proximo`; si `desde_ultimo ≥ CAP_SIN_ANOMALIA` fuerza una; si no toca aún, espera; si no ha pasado el mínimo entre eventos o ya hay el máximo activo, reintenta en 1 s; si no hay tipo elegible, reintenta en 5 s; si hay, lo crea y programa el siguiente intervalo.

##### `_forzar_anomalia() -> void`
- **Qué hace:** crea una anomalía aunque no toque por ritmo: reintenta evitar repetir el tipo anterior (salvo `parpadeo`) y, si nada es elegible, rehace la bolsa o usa `parpadeo`.

##### `_intervalo() -> float`
- **Qué hace:** intervalo aleatorio hasta la siguiente anomalía según el tramo (`TRAMOS`).

##### `_priorizar() -> void`
- **Qué hace:** cuando el terminal pide un glifo, su anomalía pasa al segundo o tercer puesto de la bolsa (nunca el primero). Si es la silueta y no estaba en la bolsa, entra en la ronda en curso.

##### `_rellenar_bolsa() -> void`
- **Qué hace:** construye una ronda nueva: añade los tipos de `TIPOS` (sin los ya fijados salvo `RECURRENTES`; la silueta solo cada 2 rondas mientras está en rodaje), baraja, evita que el primero repita el último tipo, aplica `_priorizar` y arranca la ronda de apagón.

##### `_elegir_tipo() -> String`
- **Qué hace:** saca de la bolsa el primer tipo que cumpla sus condiciones, o `""` si ninguno.
- **Cómo funciona:** rellena la bolsa si está vacía; en la habitación secreta solo permite `parpadeo`; descarta lo fijado no recurrente; `silueta` exige estar en Vigilancia sin entidad, aviso ni apagón; `pitidos` y `voz` no pueden coincidir; `parpadeo` exige tramo ≥ 2, no tener otro pendiente y respetar el mínimo de 45 s; el resto, que no haya ya una del mismo tipo. Al elegir, la quita de la bolsa y llama a `_anomalia_sacada`.

##### `forzar(tipo: String) -> void`
- **Qué hace:** crea una anomalía concreta (solo depuración y pruebas).

##### `_crear(tipo: String) -> void`
- **Qué hace:** crea la anomalía elegida.
- **Cómo funciona:** suma al contador de la sombra (modo 3); anota `ultimo_tipo`; `silueta`, `pitidos` y `parpadeo` tienen su propio camino (`_aparece_silueta`, `_aparece_pitidos`, parpadeo pendiente). Para las reportables decide si es real (siempre si ya estaba fijada; si no, 60 %), crea el `Evento`, lanza la acusación de sangre (modos 1 y 2), reproduce alerta (si no hay detector), emite mensaje y `evento_iniciado`.

##### `_aparece_pitidos() -> void`
- **Qué hace:** activa los pitidos de la CAM 3 durante 30 s con un glifo señuelo, avisa por sonido (sin detector) y emite `pitidos_cambiados(true)`.

##### `pitidos_oidos() -> void`
- **Qué hace:** la CAM 3 avisa de que el jugador ha visto el glifo en la estática; marca `pitidos_escuchados` y, si el terminal lo tenía armado, emite el mensaje de que ha contado los pitidos.

#### Sangre (acusaciones en el pasillo y el cuadro)

##### `_acusacion(tipo: String, real := true) -> void`
- **Qué hace:** revela el mensaje de sangre una sola vez por partida (modos 1 y 2): solo si la partida empieza tras una muerte previa, la anomalía es la mancha real y la compatibilidad es ≥ 80. Marca `mensaje_sangre_visto` y `palabra_cuadro_visible` y emite `EstadoJuego.sangre_cambiada`.

##### `nombre_pasillo_macabro() -> String`
- **Qué hace:** devuelve el nombre del fondo macabro del pasillo que toca (placas rasguñadas, o la frase del modo 1, 2 o 3).

##### `sprite_palabra_cuadro() -> String`
- **Qué hace:** ruta del sprite de la palabra escrita sobre el cuadro según el modo (`aqui`, `quieres`, `ser`).

#### Resolución de anomalías

##### `reportar(e: Evento) -> void` · `descartar(e: Evento) -> void`
- **Qué hacen:** el jugador reporta o descarta una anomalía desde el terminal de Vigilancia (ignorado si el terminal está bloqueado o el evento ya no existe); ambas llaman a `_resolver`.

##### `_resolver(e: Evento, como: String) -> void`
- **Qué hace:** aplica el resultado de reportar, descartar o caducar.
- **Cómo funciona:** reportar una real = acierto (la quita de las fijadas, revela su glifo si procede, mensaje, sonido). Reportar una falsa = falsa alarma (suma 5, bloquea el terminal 8 s, gracia, mensaje, sonido). Descartar/caducar una real = `_ignorada`; una falsa = descarte correcto. Emite `evento_terminado(e, resultado)`.

##### `_ignorada(e: Evento) -> void`
- **Qué hace:** contabiliza la anomalía real ignorada: suma 10, la deja fijada (`fijas`), gracia, mensaje específico y sonido de error.

##### `_texto_falsa_alarma(e: Evento) -> String`
- **Qué hace:** texto de la falsa alarma según el tipo.

##### `_tras_error() -> void`
- **Qué hace:** inicia la gracia de 10 s tras un error.

#### Verificación en persona

##### `entrar_sala(id: String) -> void`
- **Qué hace:** el escenario lo llama al llegar a cualquier sala: deja la pista del evento correspondiente (pasillo → mancha; oficina → voz y aviso del quinto glifo; laboratorio → cuadro) y emite el mensaje de estado de la sala; si la entidad estaba visible y el jugador sale de Vigilancia, la esquiva con castigo.

##### `comprobar_cuadro() -> void`
- **Qué hace:** al pulsar el cuadro del laboratorio, deja en la anomalía del cuadro la pista real o falsa.

#### Entidad de ocultarse (sombra / pasos)

##### `_actualizar_entidad(delta: float) -> void`
- **Qué hace:** gestiona el tono grave y el aviso de la sombra.
- **Cómo funciona:** con compatibilidad ≥ 30 mantiene el bucle `tono_grave` (volumen creciente); si no, lo detiene. Con aviso activo cuenta el tiempo, acumula `ocultacion` mientras se mantiene pulsado y termina el aviso con éxito (ocultación suficiente) o sin él (tiempo agotado). Si el modo es de `pasos`, delega en `_actualizar_sombra_pasos`. En los otros modos, con compatibilidad ≥ 60 programa y lanza el aviso (espera a que no haya silueta).

##### `_actualizar_sombra_pasos() -> void`
- **Qué hace:** modo 3: cada `SOMBRA_CADA` anomalías (si no hay silueta) reinicia el contador e inicia el aviso.

##### `_iniciar_advertencia() -> void`
- **Qué hace:** inicia el aviso de la sombra (`ventana_aviso` segundos), con sonido de pasos o de advertencia según el modo, y emite `advertencia_iniciada`.

##### `_terminar_advertencia(sobrevivio: bool) -> void`
- **Qué hace:** termina el aviso. Si el jugador se ocultó, programa el siguiente aviso (25–35 s con compatibilidad ≥ 85; si no, 45–60 s) y emite mensaje. Si no: modo 1 suma `suma_sombra` y sigue; con inmunidad del cuadro la sombra se perdona; en caso contrario llama a `morir`.

##### `mantener(valor: bool) -> void`
- **Qué hace:** informa de si el jugador mantiene pulsado «ocultarse»; si lo suelta con el aviso activo, reinicia la ocultación.

#### Muerte

##### `morir() -> void`
- **Qué hace:** termina la vida actual.
- **Cómo funciona:** no actúa con la partida parada o con `invulnerable`. Detiene la partida, suma una muerte, registra la muerte previa, termina la partida guía, reinicia terminal, apagón, entidad, pitidos, viento y avisos, detiene todo el sonido, emite `jugador_muerto` y cambia con `Transicion` a `muerte.tscn` (primera muerte) o `game_over.tscn` (segunda).

##### `reanudar_tras_morir() -> void`
- **Qué hace:** tras despertar en la habitación secreta, fija la compatibilidad de reaparición del modo, reprioriza la bolsa, programa el próximo aviso, da gracia, reactiva la partida y reanuda el ambiente del tramo.

**Observaciones.**
- `entidades_pausadas`, `forzar` y `_limpiar_anomalias_dev` son herramientas de desarrollo.
- `OCULTARSE_NECESARIO` solo sirve de valor inicial de la barra en `interfaz.gd`; el tiempo real depende del modo.
- `sprite_palabra_cuadro` devuelve rutas `res://assets/sprites/…` escritas a mano.

### `scripts/autoloads/interfaz.gd`

**Propósito.** Interfaz persistente (HUD) que se dibuja por encima de todas las escenas de juego: botones inferiores Volver/Cerrar, libreta de objetivos, detector de señales (LCD + 9 LEDs), botones de decisión (descartar/reportar/otra señal), botón y barra de ocultarse, mensajes flotantes, filtros de color (tinte de compatibilidad, filtro rojo, parpadeo, apagón, ocultarse), efectos a pantalla completa (flash blanco, ataque en negro) y menú de pausa. Todo se construye por código en `_construir`.
**Tipo.** Autoload `Interfaz` (`extends CanvasLayer`, capa 10, `process_mode = ALWAYS` para seguir activa en pausa).
**Usa a.** `EstadoJuego`, `Director`, `Sonido`, `Recursos`, `Transicion`, `DatosSalas`, `Textos`, `utilidades/filtro_rojo.gd` (precargado como `FiltroRojo`).
**Lo usan.** `escenario` (activa/desactiva el HUD, avisa de la sala y de los paneles abiertos), `panel_*` y `pantallas/*` (mensajes, flash) y las pruebas.

**Señales.** `volver_pedido` y `cerrar_pedido` (se emiten al pulsar los botones inferiores; las escucha el escenario); `dev_fin_pedido` (atajo de desarrollador: pide lanzar el documento final).

#### Cómo se comunica

- **Entrada de datos:** se suscribe a `EstadoJuego` (compatibilidad, fragmentos, glifos, partida nueva, detector obtenido), a `Director` (mensajes, apagón, aviso de la sombra, ataque sobrevivido, bloqueo del terminal, eventos iniciados/terminados) y a `Sonido.sonido_pedido`.
- **Entrada de usuario:** botones propios y `_unhandled_input` (pausa, ocultarse, atajos de depuración).
- **Salida:** llama a `Director.reportar/descartar/mantener` y emite `volver_pedido`/`cerrar_pedido`.

#### Constantes del detector

| Constante | Valor / uso |
|---|---|
| `DETECTOR_TAM` | Tamaño del detector en pantalla (161,5 × 358,7). |
| `DET_ORIGINAL` | Tamaño del PNG original (468 × 1040), base de la escala. |
| `LCD_REL` | Rectángulo del LCD en proporciones del sprite. |
| `LEDS_X`, `LEDS_Y`, `LEDS_COLOR` | Posición (en píxeles del PNG original) y color de los 9 LEDs (5 verdes, 3 ámbar, 1 roja). |
| `ALARMA_PERIODO`, `ALARMA_APAGADO` | Periodo del pitido de alarma (1,5 s) y fracción en que los LEDs se apagan al destellar (0,45). |
| `NOMBRE_SENAL` | Rótulo de cada señal reportable en el LCD (el dónde se ve cada dato resuelto está en `Textos.DONDE_DATO`). |

#### Funciones

#### Construcción

##### `_ready() -> void`
- **Qué hace:** inicializa el HUD: capa 10, procesa en pausa, lo construye, conecta las señales de `EstadoJuego`, `Director` y `Sonido` y lo deja oculto (`activar(false)`).

##### `_construir() -> void`
- **Qué hace:** crea todos los nodos del HUD por código.
- **Cómo funciona:** raíz a pantalla completa; filtros (tinte de compatibilidad, parpadeo, ocultarse, apagón) como `ColorRect`; el filtro rojo en una `CanvasLayer` aparte por encima (capa +1) para teñir también el detector; el detector (`_construir_detector`); la etiqueta de desarrollo; botón de la libreta, botones Volver/Cerrar, los tres botones de decisión (descartar, reportar, otra señal) centrados sobre ellos, caja de mensajes, botón y barra de ocultarse, aviso «algo se acerca», libreta (`_construir_notas`), pausa (`_construir_pausa`) y etiqueta de depuración.

##### `_rect_filtro(color: Color) -> ColorRect`
- **Qué hace:** crea un rectángulo de pantalla completa que ignora el ratón y lo añade a la raíz (base de todos los filtros).

##### `_construir_notas() -> void`
- **Qué hace:** crea la hoja de la libreta (papel con margen rojo y un `Label` con autoajuste), oculta al inicio.

##### `_escala_det() -> Vector2`
- **Qué hace:** escala del detector (`DETECTOR_TAM / DET_ORIGINAL`) para colocar los LEDs.

##### `_construir_detector() -> void`
- **Qué hace:** construye el detector pegado a la esquina inferior derecha.
- **Cómo funciona:** sprite `detector` (o un cuerpo de color si falta); dos `Label` en el LCD (lista de señales arriba, texto de la señal elegida debajo); 9 LEDs, cada uno con un halo y una luz, ocultos al principio; visible solo si `EstadoJuego.tiene_detector`.

##### `_acomodar_lcd() -> void`
- **Qué hace:** ajusta la altura de la lista de señales a sus líneas y coloca debajo el texto de la señal elegida sin pisarla.

##### `_estilo_lcd(l, color)` · `_estilo_papel(b)` · `_estilo_boton_barra(b)`
- **Qué hacen:** aplican estilos visuales: texto pequeño verde del LCD; botón de papel de la libreta (estados normal/hover/pressed); botón oscuro con borde claro de los botones de la barra (incluye estado deshabilitado).

##### `_construir_pausa() -> void`
- **Qué hace:** crea el menú de pausa (fondo semitransparente, `CenterContainer` con título, «Continuar» y «Volver al menú»), oculto.

#### Control general y entrada

##### `activar(valor: bool) -> void`
- **Qué hace:** muestra u oculta el HUD. Al ocultarlo recoge el aviso de ocultarse, cierra la pausa y reanuda el árbol.

##### `desactivar_trucos() -> void`
- **Qué hace:** al volver al título apaga los atajos de desarrollo: invulnerabilidad, pausa de entidades y paneles de depuración.

##### `_al_cambiar_apagon(activo: bool) -> void`
- **Qué hace:** reacciona al apagón: lanza un destello oscuro breve (más fuerte al caer la luz que al volver), reinicia las «señales previas» para que lo ya existente no cuente como nuevo, detiene la animación de LEDs y refresca LEDs, menú y botones.

##### `_atenuar_ui_apagon(delta: float) -> void`
- **Qué hace:** durante el apagón oscurece progresivamente (hasta 0,45) el detector, la libreta y los botones inferiores; al volver la luz recuperan el brillo.

##### `_al_nueva_partida() -> void`
- **Qué hace:** reinicia el HUD al empezar partida: quita apagón, animaciones, libreta, aviso y ocultarse; actualiza detector, menú, botones, libreta y tinte.

##### `_volver_al_menu() -> void`
- **Qué hace:** desde la pausa: reanuda el árbol, oculta el HUD, detiene todo el sonido, marca la partida como no en curso y vuelve a `titulo.tscn` con fundido.

##### `alternar_pausa() -> void`
- **Qué hace:** activa o desactiva la pausa del árbol y muestra/oculta el menú (solo con el HUD activo).

##### `_input(evento: InputEvent) -> void`
- **Qué hace:** atajo de desarrollador **K** (solo en builds de depuración), tratado antes de que ningún botón con foco lo consuma; llama a `_dev_paso_resolver`.

##### `_unhandled_input(evento: InputEvent) -> void`
- **Qué hace:** gestiona la entrada general: `ui_cancel` (Esc) alterna la pausa; la acción `ocultarse` pulsada (con aviso activo) o soltada llama a `Director.mantener`. En depuración: **F1** panel de depuración, **F2** fuerza una anomalía reportable, **F3** +10 compatibilidad, **G** invulnerabilidad, **F** +20 forzado, **H** pausa las entidades.

##### `_dev_paso_resolver() -> void`
- **Qué hace:** atajo K: la primera pulsación abre Vigilancia (PIN resuelto); las siguientes resuelven los glifos 1–5 simulando una partida real (solicita, revela, confirma y deja pedido el siguiente); tras el quinto emite `dev_fin_pedido`.

#### Mensajes, compatibilidad y libreta

##### `mensaje(texto: String, duracion := 3.5) -> void`
- **Qué hace:** muestra un mensaje en la caja sobre los botones y lo funde tras `duracion` segundos (un `Tween` que sustituye al anterior). Es la forma estándar en que el juego habla al jugador (también lo usan `Director` y los paneles).

##### `_al_cambiar_compatibilidad(valor: float) -> void`
- **Qué hace:** ajusta el tinte oscuro de pantalla (hasta 0,38 de alfa) y, si no hay animación de LEDs en curso, actualiza los LEDs.

##### `_al_pedir_sonido(nombre: String) -> void`
- **Qué hace:** con el panel de depuración visible, muestra el nombre de cada sonido pedido.

##### `_alternar_notas() -> void` · `_refrescar_notas() -> void` · `_ajustar_libreta() -> void`
- **Qué hacen:** abrir/cerrar la libreta; reconstruir su texto (objetivo actual, los 5 glifos con su estado `bloqueado` / `por introducir` / `confirmado` y la nota de que los dibujos no se anotan); y recolocar la hoja para que crezca hacia arriba desde su botón (se llama en diferido para medir su tamaño real).

##### `_objetivo_actual() -> String`
- **Qué hace:** devuelve el siguiente paso del puzzle sin revelar ningún glifo: encontrar el PIN → encontrar la tarjeta → terminal abierto (si están los 5) → introducir el glifo ya visto → buscar el glifo pedido (con su pista) → solicitar el siguiente.

#### Menú de señales

##### `_evento_visible() -> Evento`
- **Qué hace:** devuelve la señal activa seleccionada (`_indice_evento` módulo el número de eventos) o `null`.

##### `_refrescar_menu() -> void`
- **Qué hace:** actualiza botones y texto de la señal seleccionada.
- **Cómo funciona:** los tres botones solo se muestran en Vigilancia, con detector y alguna señal; «descartar/reportar» solo están habilitados si el terminal no está bloqueado ni hay apagón; «otra señal» requiere más de una. El texto muestra «sin energía» en apagón, un aviso si se mira desde otra sala, o la descripción de la anomalía más su pista, o «terminal bloqueado».

##### `sala_cambiada() -> void`
- **Qué hace:** lo llama el escenario al cambiar de sala: refresca menú y botones.

##### `set_panel_abierto(valor: bool) -> void`
- **Qué hace:** el escenario avisa de que hay o no un panel abierto; Cerrar solo vale con panel y Volver solo sin él.

##### `_actualizar_botones() -> void`
- **Qué hace:** habilita/deshabilita Volver (según `DatosSalas.volver_a`/`volver_bloqueado` y si hay panel) y Cerrar.

##### `_decidir(reportar: bool) -> void`
- **Qué hace:** reporta o descarta la señal seleccionada llamando al Director y refresca el menú.

#### Ocultarse y entidad

##### `_pulsar_ocultarse() -> void`
- **Qué hace:** informa al Director de que el jugador mantiene «ocultarse».

##### `_al_iniciar_advertencia() -> void` · `_al_terminar_advertencia() -> void`
- **Qué hacen:** al empezar el aviso de la sombra muestran el aviso rojo, el botón y la barra (con máximo = `Director.ocultarse_necesario()`); al terminar lo ocultan todo y retiran el oscurecimiento.

#### Bucle y efectos

##### `_process(delta: float) -> void`
- **Qué hace:** actualiza el HUD cada fotograma (si está activo y no pausado): filtro rojo (con transición suave), atenuación por apagón, etiqueta de invulnerabilidad, parpadeo, alarma del detector, lista de señales, bucle de latido mientras se mantiene ocultarse, barra y oscurecimiento de ocultarse, menú y panel de depuración.

##### `_actualizar_alarma_detector(delta: float) -> void`
- **Qué hace:** con compatibilidad ≥ 90 % (y detector, partida y sin apagón) reproduce `detector_alarma` cada 1,5 s y hace destellar los LEDs al ritmo (se silencia mientras suenan los pitidos de la CAM 3; no se superpone al parpadeo de «señal nueva»).

##### `_actualizar_parpadeo(delta: float) -> void`
- **Qué hace:** controla el parpadeo de luces con un rectángulo negro. La intensidad depende del tramo (0,15 en el 2; 0,35 en el 3), sube a 1 con aviso de sombra, entidad detenida, parpadeo de ambiente, aviso de apagón o parpadeo en Vigilancia; en el modo 3 se multiplica por `parpadeo_factor`.

##### `_refrescar_senales() -> void`
- **Qué hace:** escribe en el LCD todo lo activo, sin indicar si es real: señales con su cuenta atrás (con `>` en la seleccionada), pitidos de la CAM 3, parpadeo pendiente, viento de la oficina y datos ya resueltos con su ubicación y tiempo. En apagón muestra un error de sistema y enciende todos los LEDs. Detecta «señal nueva» comparando las claves con las del fotograma anterior y lanza `_alerta_detector`.

##### `nivel_leds() -> int`
- **Qué hace:** LEDs que deben estar encendidos: todos en apagón o con inmunidad del cuadro; si no, `EstadoJuego.nivel_detector(compatibilidad)`.

##### `flash_blanco(texto: String) -> void`
- **Qué hace:** aturdimiento de las ayudas ocultas: pantalla en blanco ~2 s con una frase negra y el sonido `aturdimiento`, sin pausar ni bloquear el ratón. Usa una capa propia por encima del filtro rojo.

##### `ataque_negro() -> void`
- **Qué hace:** tras un ataque sobrevivido: pantalla negra 1,2 s con el sonido `aliento_ataque`, vuelta con cinco parpadeos y fundido (≈2,5 s). Bloquea el ratón mientras dura y no se duplica si ya está en curso.

##### `_poner_leds(nivel: int) -> void` · `_pintar_led(i: int) -> void`
- **Qué hacen:** enciende los primeros `nivel` LEDs; y colorea cada uno (en blanco el LED marcado por la libreta o todos con inmunidad; si no, su color natural).

##### `_alerta_detector() -> void`
- **Qué hace:** con una señal nueva, los LEDs del nivel actual parpadean dos veces y el detector pita (`detector_bip`) en cada destello; con 0 % parpadea solo el primero. Solo si se tiene el detector.

##### `_actualizar_depuracion() -> void`
- **Qué hace:** compone el texto del panel de depuración (F1): tiempo, tramo, compatibilidad, muertes, temporizadores, anomalías activas, fijas, bolsa y glifos.

**Observaciones.**
- Los textos de depuración («[DEV] …», «[sonido: …]») están escritos en el propio archivo; el resto de textos visibles está en `textos.gd`.
- `_barra_ocultarse.max_value` se inicializa con `Director.OCULTARSE_NECESARIO` y se corrige al empezar cada aviso con el valor real del modo.

## Mundo

### `scripts/mundo/escenario.gd`

**Propósito.** Es la escena principal de juego (`escenas/escenario.tscn`): muestra la sala actual con su fondo, sus zonas clicables, a Alicia y las anomalías visibles; gestiona los viajes entre salas con fundido, abre los paneles y lanza el documento final. Una sala no es una escena distinta: cambiar de sala = fundido a negro + reconstrucción de las capas.
**Tipo.** Escena-script (`extends Control`).
**Usa a.** `DatosSalas` (salas y hotspots), `ZonasFondos` (polígonos y geometría), `Director`, `EstadoJuego`, `Interfaz`, `Transicion`, `Sonido`, `Recursos`, `Textos`, `Alicia`, `ZonaPoligono`, `VistaGlifo` y los paneles (`PanelPin`, `PanelCuadro`, `PanelGlifo`, `PanelSesion`, `PanelCorreo`, `PanelTexto`, `PanelCamaras`, `PanelVentana`, `PanelTerminalLab`).
**Lo usan.** `escenas/escenario.tscn` (script raíz) y las pruebas.

#### Cómo funciona (resumen)

1. `_ready` crea seis capas (fondo, anomalías, Alicia, zonas, efectos, modales), activa la interfaz, conecta las señales del Director y de `EstadoJuego` que obligan a redibujar, y muestra `EstadoJuego.sala_actual`.
2. `_mostrar_sala(id)` vacía las capas y reconstruye la sala: textura de fondo (`_textura_sala`), zonas clicables (`_construir_zonas`), Alicia (`_construir_alicia`), anomalías visibles (`_refrescar_anomalias`), música, aviso a la interfaz y al Director (`entrar_sala`).
3. Cada hotspot de `DatosSalas` se convierte en un `ZonaPoligono`; al pulsarlo, `_al_pulsar` ejecuta su acción: `ir` (viajar), `texto` (mensaje), `panel` (abrir panel) o `funcion` (lógica propia).
4. El fondo cambia sin recargar la sala cuando el Director lo pide (versión macabra, apagón): `_actualizar_fondo`.
5. Los botones Volver/Cerrar de la interfaz llegan por señal (`volver_pedido`, `cerrar_pedido`).

#### Constantes y estado

| Nombre | Para qué sirve |
|---|---|
| `DURACION_VIAJE` (0,8 s), `DURACION_RAPIDA` (0,15 s) | Duración de cada fundido al viajar; el rápido se usa entre recepción y su reverso. |
| `sala_id` | Sala mostrada. |
| `_capa_fondo`, `_capa_anomalias`, `_capa_alicia`, `_capa_zonas`, `_capa_efectos`, `_capa_modales` | Capas de dibujo en ese orden (la última contiene los paneles). |
| `_panel_abierto` | Panel modal abierto, o `null`. |
| `_alicia`, `_figura_entidad` | Figura de Alicia de la sala y entidad vista por la ventana de Vigilancia. |
| `_fondo_tr`, `_cuadro_visual`, `_musica_actual`, `_glifo_mostrado` | Textura de fondo, nodo del cuadro, música en curso y estado del glifo de recepción. |

#### Funciones

#### Ciclo de vida

##### `_ready() -> void`
- **Qué hace:** monta el escenario (ver resumen) y conecta señales: `sangre_cambiada` → `_sincronizar_palabra_cuadro`; eventos, silueta, parpadeo, glifos y fragmentos → `_refrescar_anomalias`; fase de la entidad → `_al_cambiar_fase_entidad`; apagón → `_al_cambiar_apagon`; y las tres señales de la interfaz (`volver_pedido`, `cerrar_pedido`, `dev_fin_pedido`).

##### `_exit_tree() -> void`
- **Qué hace:** al salir de la escena desconecta las tres señales de la interfaz (que es un autoload y sobrevive) y avisa de que ya no hay panel abierto.

##### `_nueva_capa() -> Control` · `_vaciar(capa: Control) -> void`
- **Qué hacen:** crear una capa a pantalla completa que ignora el ratón; liberar todos los hijos de una capa.

#### Construcción de la sala

##### `_mostrar_sala(id: String) -> void`
- **Qué hace:** cambia a la sala `id`.
- **Cómo funciona:** guarda `sala_id` y `EstadoJuego.sala_actual`; vacía capas; obtiene datos (`DatosSalas.obtener`) y textura; construye fondo, oscurecimiento por apagón, zonas, Alicia y anomalías; actualiza música; avisa a `Interfaz.sala_cambiada()` y a `Director.entrar_sala(id)`; si es la habitación secreta tras morir, llama a `_despertar`.

##### `_construir_fondo(datos: Dictionary, textura: Texture2D) -> void`
- **Qué hace:** coloca la textura de fondo (y la palabra del cuadro) o, si no hay imagen, un color liso con la etiqueta «fondo provisional».

##### `_poner_palabra_cuadro() -> void`
- **Qué hace:** sobre el fondo del pasillo, dibuja la 5.ª palabra de la acusación (`aquí`/`quieres`/`ser`) como imagen 1280×720 a pantalla completa, solo si `palabra_cuadro_visible` y la vista del pasillo es macabra; elimina la anterior si existía.

##### `_sincronizar_palabra_cuadro() -> void`
- **Qué hace:** al cambiar la sangre, actualiza el fondo (las placas) y la palabra del cuadro.

##### `_construir_zonas(datos: Dictionary, con_fondo_real: bool) -> void`
- **Qué hace:** crea un `ZonaPoligono` por hotspot de la sala.
- **Cómo funciona:** omite los hotspots «solo_normal» (ayudas ocultas) en vista macabra; en vista macabra usa los polígonos propios de `ZonasFondos.ZONAS["<sala>_macabro"]` si existen; omite los de tamaño cero. Con fondo real el botón es invisible (solo se insinúa al pasar el ratón); sin fondo muestra un rectángulo de color con la etiqueta. Cada botón conecta `pressed` con `_al_pulsar` (con el hotspot ligado).

##### `_construir_alicia(datos: Dictionary) -> void`
- **Qué hace:** si la sala define a Alicia (pose, posición, escala), crea su figura (`Alicia.configurar`) y la hace aparecer.

##### `_despertar() -> void`
- **Qué hace:** tras la primera muerte, en la habitación secreta: a los 3 s cambia el fondo a «sentada» escondiendo el cambio tras un parpadeo negro y un golpe grave. Aborta si el jugador ya cambió de sala.

#### Anomalías visibles

##### `_rect_de(datos: Dictionary, id: String) -> Rect2`
- **Qué hace:** rectángulo de un hotspot (el de la vista macabra si procede).

##### `_refrescar_anomalias() -> void`
- **Qué hace:** redibuja lo que depende del estado del Director: vacía la capa, actualiza el fondo y, según la sala, dibuja el cuadro (laboratorio), la silueta tras la ventana (vigilancia, si hay silueta) o el glifo de la pantalla 2 (recepción, si es visible).

##### `_anomalia_cuadro(rect: Rect2) -> void`
- **Qué hace:** dibuja el cuadro (normal o macabro según `Director.cuadro_macabro()`) sobre su hotspot; si falta el sprite usa un rectángulo.

##### `_actualizar_fondo() -> void`
- **Qué hace:** si la textura que toca (`_textura_sala`) difiere de la actual, la cambia sin recargar la sala, reconstruye las zonas (cambian de sitio en la vista macabra), recoloca la palabra del cuadro y lanza `_destello_cambio`. No actúa en la habitación secreta.

##### `_destello_cambio() -> void`
- **Qué hace:** parpadeo muy breve de luz sobre el fondo para que el cambio no parezca un salto de imagen (alterna el brillo 0,25 / 1 / 0,5 / 1 cada 0,07 s).

##### `_anomalia_silueta_ventana(_rect: Rect2) -> void`
- **Qué hace:** dibuja la entidad tras el cristal de la ventana de Vigilancia: un recorte con velo oscuro y la figura `Alicia` en modo silueta, en la geometría de la fase actual (`ZonasFondos.ENTIDAD_FONDO`).

##### `_geometria_entidad(fase: int) -> Dictionary`
- **Qué hace:** devuelve `pies` y `tam` de la figura para la fase 1–3, usando las medidas de `ENTIDAD_FONDO` y la proporción `Alicia.ASPECTO_ENTIDAD`.

##### `_es_macabra(id: String) -> bool`
- **Qué hace:** la sala se ve macabra si `Director.macabro(id)` lo pide **y** existe la imagen `<id>_macabro`.

##### `_textura_sala(id: String) -> Texture2D`
- **Qué hace:** elige la textura de fondo de la sala.
- **Cómo funciona:** si es macabra usa `<id>_macabro` (en el pasillo, `Director.nombre_pasillo_macabro()` con las frases en las placas; en el modo 3, la variante `_m3` si existe); con apagón usa la variante `_apagon` si existe; si falta alguna, cae a la normal.

##### `_oscurecer_capas(activo: bool) -> void`
- **Qué hace:** oscurece (modulación gris azulada) las capas de anomalías y de Alicia durante el apagón.

##### `_al_cambiar_apagon(activo: bool) -> void`
- **Qué hace:** cambia el fondo por su versión oscura o normal, oscurece las capas y, si hay un panel de ordenador abierto, lo cierra.

##### `_sin_corriente() -> bool`
- **Qué hace:** durante el apagón, bloquea el uso de ordenadores: reproduce error, muestra «Sin corriente…» y devuelve `true`.

##### `_al_cambiar_fase_entidad(fase: int) -> void`
- **Qué hace:** acerca la figura de la entidad a su nueva geometría (`Alicia.mover_a`) durante el 80 % de la duración de la fase. Solo en Vigilancia y a partir de la fase 2.

##### `_anomalia_glifo(rect: Rect2) -> void`
- **Qué hace:** dibuja en la pantalla del ordenador 2 de recepción el glifo de la silueta (rojo) con parpadeos aleatorios en bucle.

##### `_actualizar_musica(datos: Dictionary) -> void`
- **Qué hace:** cambia el bucle de música según la sala (`datos["musica"]`) y, en la oficina con la voz fijada, añade el bucle `susurro_fijo`.

##### `_process(delta: float) -> void`
- **Qué hace:** ajusta sonidos ligados a la sala: susurro a la derecha en el laboratorio cuando está disponible el 5.º glifo; viento en la oficina; y redibuja la recepción cuando aparece o desaparece el glifo del mostrador.

#### Interacción

##### `_al_pulsar(h: Dictionary) -> void`
- **Qué hace:** ejecuta la acción de un hotspot, salvo con un fundido en curso, con un panel abierto o sin partida en marcha.
- **Cómo funciona:** `ir` → si el destino es Vigilancia y falta el PIN abre el teclado (`_abrir_pin`); si es el laboratorio y falta la tarjeta, error y mensaje; si no, `_viajar`. `texto` → mensaje. `panel` → `_abrir_panel`. `funcion` → `_funcion`.

##### `_abrir_pin() -> void`
- **Qué hace:** abre el teclado del PIN (si hay corriente); al aceptarlo viaja a Vigilancia.

##### `_viajar(destino: String) -> void`
- **Qué hace:** viaja a otra sala con fundido y sonido de puerta (sin sonido y con fundido corto entre recepción y su reverso).

##### `_funcion(nombre: String) -> void`
- **Qué hace:** lógica propia de objetos concretos: `cuadro` (comprueba y abre `PanelCuadro`), `pc_senal` (glifo de la pantalla 2 o «sin señal»), `mesita`, `pc_correo` (primero `PanelSesion`, después `PanelCorreo`), `archivero` (entrega la tarjeta una vez), `ayuda_cuadro` y `ayuda_libreta` (ayudas ocultas, solo con vista normal; lanzan el flash blanco), `puerta_azul` (mensaje).

##### `_abrir_panel(nombre: String) -> void`
- **Qué hace:** abre el panel pedido: `camaras` (la primera vez concede el detector y muestra su texto; al cerrarlo abre las cámaras), `cuaderno`, `ventana` (detiene la entidad al mirarla de cerca), `ventana_secreta`, `ficha_14b`, `traslados` y `terminal_lab` (cuya secuencia aceptada lanza el documento final). Cámaras y terminal requieren corriente.

##### `_abrir(panel: PanelBase) -> void`
- **Qué hace:** registra y muestra un panel modal en `_capa_modales`; si es un ordenador, avisa al Director (`ordenador_abierto`); al cerrarse limpia el estado y avisa a la interfaz.

##### `_cerrar_panel() -> void` · `_volver_atras() -> void`
- **Qué hacen:** cerrar el panel abierto (botón Cerrar); ir a la sala anterior según `DatosSalas.volver_a` (botón Volver), o mostrar un mensaje si la puerta de entrada ya no se puede abrir.

##### `_dev_fin() -> void` · `_abrir_documento_final() -> void`
- **Qué hacen:** el primero es el atajo de desarrollador (K) que salta al final; el segundo cierra la partida (`superar_modo`, `jugando = false`, `finalizada = true`), detiene el sonido y cambia a `final.tscn`.

---

### `scripts/mundo/vista_camara.gd`

**Propósito.** Pantalla CRT de una cámara (1 laboratorio, 2 pasillo, 3 sin señal) dibujada por código con filtro verde, estática y las señales de las anomalías.
**Tipo.** `class_name VistaCamara` (`extends Control`).
**Lo usan.** `PanelCamaras` y `prueba_camaras`.

**Estado y constantes.** `camara` (id activo), `COLORES`, `FONDO_TEXTURA` (cam_1, cam_2), `VERDE` (tono del filtro), temporizadores de ruido, destellos de la CAM 3 y `_pitidos_sonando`/`_oido` (cuánto lleva mirando la estática con pitidos).

#### Funciones

##### `seleccionar(id: String) -> void`
- **Qué hace:** cambia de cámara, reproduce `cambio_camara` y actualiza el audio.

##### `_exit_tree() -> void`
- **Qué hace:** detiene el susurro fijo y los pitidos al cerrar la vista.

##### `_process(delta: float) -> void`
- **Qué hace:** avanza el tiempo, cuenta los pitidos oídos, renueva la semilla de ruido cada 0,07 s, actualiza los destellos (CAM 3) y el audio, y pide redibujar.

##### `_anomalia_audio() -> bool` · `_pitidos_audibles() -> bool`
- **Qué hacen:** hay voz o pitidos activos; los pitidos se oyen solo en la CAM 3 y con el terminal sin bloquear.

##### `_parar_pitidos() -> void` · `_contar_pitidos(delta: float) -> void`
- **Qué hacen:** detener el bucle de pitidos y reiniciar el contador de escucha; y, mientras se mira la CAM 3 con pitidos, reproducir `pitidos_<n>` (tantos como estrellas tiene el glifo) y acumular tiempo: al llegar a `Director.SEGUNDOS_ESTATICA` llama a `Director.pitidos_oidos()`.

##### `_actualizar_destellos(delta: float) -> void`
- **Qué hace:** CAM 3: programa destellos aleatorios de fondo, más largos y frecuentes si hay anomalía de audio.

##### `_actualizar_audio() -> void`
- **Qué hace:** reproduce el bucle `susurro_fijo` solo mientras se mira la CAM 3 con voz activa (volumen alto) o fijada (volumen bajo) y sin terminal bloqueado.

##### `_draw() -> void`
- **Qué hace:** dibuja la cámara activa.
- **Cómo funciona:** con el terminal bloqueado, pantalla negra con el aviso y cuenta atrás. En la CAM 3 dibuja `_dibujar_sin_senal`. En 1 y 2 dibuja la textura de fondo (en la CAM 1 la macabra si `Director.cuadro_en_camara()`), el contenido propio de la cámara, artefactos (con compatibilidad ≥ 60 y azar), ruido que aumenta con la compatibilidad y la cabecera.

##### `_dibujar_cabecera(fuente: Font) -> void`
- **Qué hace:** rótulo de la cámara, texto de acceso y punto rojo de grabación parpadeante (no en la CAM 3).

##### `_dibujar_sin_senal() -> void`
- **Qué hace:** CAM 3: fondo negro-verdoso con destellos, nieve (más densa con anomalía), texto «SIN SEÑAL» y «ERROR DE ENLACE» (parpadea y se desplaza con anomalía) y barra de nivel de audio con anomalía.

##### `_dibujar_laboratorio(fuente: Font) -> void` · `_marca_aviso(fuente: Font, marca: Vector2) -> void` · `_centro_cuadro() -> Vector2`
- **Qué hacen:** CAM 1: dibuja el cuadro y, si hay anomalía, una marca roja «!» parpadeante (no indica si es real); la marca; y calcula el centro del cuadro con `ZonasFondos.CAMARAS`.

##### `_en_verde(textura: Texture2D, clave: String) -> Texture2D` *(estática)*
- **Qué hace:** convierte una textura a monocromo verde (luminancia × 1,15) y la guarda en caché estático (`_cache_verde`), para que lo superpuesto a la cámara respete el filtro.

##### `_dibujar_cuadro(macabro: bool) -> void`
- **Qué hace:** dibuja el sprite del cuadro (normal o macabro, en verde); si está resuelto el glifo del retrato y el cuadro es normal, dibuja el glifo sobre él.

##### `_centro_mancha() -> Vector2` · `_dibujar_pasillo(fuente: Font) -> void`
- **Qué hacen:** centro de la mancha según `ZonasFondos.CAMARAS`; y CAM 2: con señal de mancha dibuja el fondo macabro del pasillo en verde y la marca de aviso; con el glifo de la mancha visible lo traza en el suelo.

##### `_dibujar_ruido(fuerza: float) -> void` · `_dibujar_artefactos() -> void`
- **Qué hacen:** líneas de ruido proporcionales a la fuerza; y bandas desplazadas de «interferencia».

---

### `scripts/mundo/alicia.gd`

**Propósito.** Figura de Alicia (o de la entidad en modo silueta) como `Control` con sprite, respiración y movimiento.
**Tipo.** `class_name Alicia` (`extends Control`).
**Lo usan.** `escenario`, `final`, `panel_ventana` y las pruebas.

**Constantes.** `TAMANOS` (tamaño por pose: `de_espaldas`, `sentada`, `silueta`, `perfil`), `ASPECTO_ENTIDAD`, `ALFA_ENTIDAD`, `VELO_ENTIDAD`.
**Estado.** `pose`, `es_silueta`, `_pies` (punto de apoyo), `_base_y`, `_escala`, `_textura`, `_tween_mov`.

#### Funciones

##### `configurar(nueva_pose: String, pies: Vector2, tam := Vector2.ZERO, silueta := false, escala := 1.0) -> void`
- **Qué hace:** fija pose, escala, apoyo y modo silueta, aplica la pose, y si es silueta pone el alfa de la entidad.

##### `_aplicar_pose(tam := Vector2.ZERO) -> void`
- **Qué hace:** calcula tamaño (el dado o el de `TAMANOS` × escala; el perfil conserva su proporción original), coloca el control con los pies en el punto de apoyo y elige la textura (`entidad_b` en el modo 3, `entidad_a` en los demás para la silueta; `alicia_<pose>` para Alicia).

##### `aparecer(duracion := 0.2) -> void`
- **Qué hace:** fundido de entrada hasta el alfa final.

##### `mover_a(pies: Vector2, tam: Vector2, dur: float) -> void`
- **Qué hace:** mueve y escala la figura (acercamiento de la entidad): un `Tween` paralelo de `size` y `position` con curva cuadrática; al acabar fija `_base_y`.

##### `_process(delta: float) -> void`
- **Qué hace:** respiración: oscila 1 px en vertical, salvo durante un movimiento.

##### `_draw() -> void`
- **Qué hace:** dibuja la textura a tamaño completo; si falta, una figura oscura provisional.

##### `crear_velo(tam: Vector2) -> ColorRect` *(estática)*
- **Qué hace:** crea el velo oscuro que se funde sobre la zona donde aparece la entidad.

---

### `scripts/mundo/vista_glifo.gd`

**Propósito.** `Control` que dibuja un glifo (constelación) con `Glifos.dibujar`; sirve en el terminal, los paneles y la ventana.
**Tipo.** `class_name VistaGlifo` (`extends Control`).
**Lo usan.** `escenario`, `panel_glifo`, `panel_terminal_lab`, `panel_ventana`.

**Propiedades.** `glifo` (al cambiar pide redibujar), `color`, `radio`, `grosor`, `fondo`, `textura_mancha`, `tinte_mancha`, `margen` (fracción de la caja que se deja libre).

##### `crear(glifo_: String, tam: Vector2) -> VistaGlifo` *(estática)*
- **Qué hace:** crea una vista con el glifo y tamaño dados, sin capturar el ratón.

##### `_draw() -> void`
- **Qué hace:** dibuja el fondo (si tiene alfa) y el glifo dentro de la caja menos el margen.

---

### `scripts/mundo/zona_poligono.gd`

**Propósito.** Botón clicable con forma de polígono (puertas y objetos en perspectiva). Solo responde dentro del polígono; con fondo real es invisible y se insinúa al pasar el ratón.
**Tipo.** `class_name ZonaPoligono` (`extends Button`).
**Lo usa.** `escenario`.

##### `_ready() -> void`
- **Qué hace:** conecta `mouse_entered`/`mouse_exited` para redibujar.

##### `_has_point(punto: Vector2) -> bool`
- **Qué hace:** reemplaza la detección rectangular del botón por `Geometry2D.is_point_in_polygon(punto, poligono)`.

##### `_draw() -> void`
- **Qué hace:** con `insinuar` y el ratón encima, dibuja el polígono con un relleno blanco muy tenue y su contorno.

---

### `scripts/mundo/grieta.gd`

**Propósito.** Cristal roto dibujado con líneas: una mancha oscura opaca en el impacto y grietas radiales con ramas. Se dibuja una sola vez.
**Tipo.** `class_name Grieta` (`extends Control`).
**Lo usa.** `panel_correo`.

**Propiedades.** `impacto` (punto de impacto, relativo al control), `radio_mancha`, `semilla` (determina el dibujo).

##### `_draw() -> void`
- **Qué hace:** con un generador sembrado: polígono irregular de 14 puntos para la mancha y 11 grietas radiales de 6 tramos con quiebros aleatorios y ramas en el tramo 3.

## Paneles

### Paneles: visión general

Un **panel** es una ventana modal a pantalla completa que el escenario añade a su capa de modales (`Escenario._abrir`). Todos heredan de `PanelBase`, se construyen con una función estática `crear(...)` y se cierran con el botón «Cerrar» de la interfaz (que llama a `cerrar()` del panel abierto).

| Panel | Lo abre (en `escenario.gd`) | Qué permite hacer |
|---|---|---|
| `PanelPin` | `_abrir_pin`, al pulsar la puerta de Vigilancia sin haber metido el PIN | Teclado de 4 dígitos; al acertar abre Vigilancia. |
| `PanelSesion` | `_funcion("pc_correo")`, la primera vez por partida | Pantalla de inicio de sesión de la empresa; al pulsar el botón abre el correo. |
| `PanelCorreo` | `_funcion("pc_correo")` (tras la sesión) | Correo con el PIN: tres dígitos legibles y el cuarto tapado por un cristal roto. |
| `PanelCamaras` | `_abrir_panel("camaras")` | Tres monitores (CAM 1, 2 y 3) con el estado de las anomalías y la nota del técnico bajo la CAM 3. |
| `PanelCuadro` | `_funcion("cuadro")` | Vista ampliada del cuadro del laboratorio (normal o macabro). |
| `PanelGlifo` | `_funcion("pc_senal")` | Nota con el glifo de la silueta dibujado sobre ella. |
| `PanelTexto` | `_abrir_panel("cuaderno" / "ficha_14b" / "traslados")`, `_funcion("archivero")` y el aviso del detector | Hoja de papel con un texto (cuaderno, ficha clínica, traslados, tarjeta, detector). |
| `PanelVentana` | `_abrir_panel("ventana" / "ventana_secreta")` | Vista de cerca de la ventana de Vigilancia (entidad) o del pasillo secreto desde la oficina (viento y manchas). |
| `PanelTerminalLab` | `_abrir_panel("terminal_lab")` | Terminal del laboratorio: expedientes y secuencia de 5 glifos que lleva al final. |

---

### `scripts/paneles/panel_base.gd`

**Propósito.** Clase base de todos los paneles: fondo oscuro, título, un contenedor `contenido` donde cada panel pone sus nodos, señal de cierre.
**Tipo.** `class_name PanelBase` (`extends Control`).

**Señales.** `cerrado`: se emite al cerrar; la escucha el escenario para limpiar su estado.
**Propiedades.** `titulo` (texto superior izquierdo), `es_ordenador` (si es `true`, el apagón lo cierra solo y el Director sabe que se mira un ordenador), `contenido` (nodo donde se añaden los hijos).

##### `_init() -> void`
- **Qué hace:** ancla el control a pantalla completa y hace que capture el ratón (`MOUSE_FILTER_STOP`).

##### `_ready() -> void`
- **Qué hace:** crea el fondo negro semitransparente, la etiqueta del título y el nodo `contenido`, y llama a `_construir()`.

##### `_construir() -> void`
- **Qué hace:** gancho vacío que cada panel hijo sobrescribe para añadir sus controles.

##### `cerrar() -> void`
- **Qué hace:** emite `cerrado` y libera el panel.

---

### `scripts/paneles/panel_camaras.gd`

**Propósito.** Terminal de vigilancia con tres cámaras (1 laboratorio, 2 pasillo, 3 sin señal) y la hoja del técnico pegada bajo el monitor de la CAM 3.
**Tipo.** `class_name PanelCamaras` (`extends PanelBase`, es ordenador).
**Usa a.** `VistaCamara`, `Director`, `EstadoJuego`, `Sonido`, `Interfaz`, `Textos`.

##### `crear() -> PanelCamaras` *(estática)*
- **Qué hace:** crea el panel como ordenador con su título.

##### `_construir() -> void`
- **Qué hace:** marco del monitor, una `VistaCamara` recortada, tres botones `CAM n`, botón de la hoja (solo visible en la CAM 3) y el papel de la nota (se oculta al hacer clic sobre él); termina eligiendo la cámara 1.

##### `_abrir_nota() -> void`
- **Qué hace:** muestra la nota del técnico (`Textos.nota_tecnico(EstadoJuego.pista_pitidos())`, con la pista de los pitidos solo si procede), reproduce el sonido de papel y muestra como subtítulo la frase de Alicia al leerla.

##### `_elegir(id: String) -> void`
- **Qué hace:** cambia de cámara (no hace nada si el terminal está bloqueado), muestra el botón de la hoja solo en la CAM 3 y oculta el papel al salir de ella.

---

### `scripts/paneles/panel_correo.gd`

**Propósito.** Ordenador de la recepción con el correo que contiene el PIN: los tres primeros dígitos se leen; el cuarto queda tapado por una grieta.
**Tipo.** `class_name PanelCorreo` (`extends PanelBase`, es ordenador).
**Usa a.** `Digitos`, `Grieta`, `EstadoJuego.pin`, `Textos`.

**Constantes.** `PANTALLA` (rectángulo de la pantalla), `TAM_DIGITO`.

##### `crear() -> PanelCorreo` *(estática)* · `_construir() -> void` · `_texto(t, pos, tam, tamano, color) -> Label`
- **Qué hacen:** crear el panel; construir marco, pantalla, textos (cabecera, cuerpo, pie), etiqueta «PIN:», tres casillas de dígitos reales (`Digitos.casilla`) y una `Grieta` cuyo impacto cae sobre la cuarta casilla; y la utilidad que crea una etiqueta posicionada respecto a la pantalla.

---

### `scripts/paneles/panel_cuadro.gd`

**Propósito.** Vista ampliada del cuadro del laboratorio (50 % de la pantalla, centrado).
**Tipo.** `class_name PanelCuadro` (`extends PanelBase`).

##### `crear(macabro_: bool) -> PanelCuadro` *(estática)* · `_construir() -> void`
- **Qué hacen:** crear el panel indicando si el cuadro es el macabro; y mostrar el sprite `cuadro_zoom` o `cuadro_macabro_zoom` en un rectángulo de 640×360.

---

### `scripts/paneles/panel_glifo.gd`

**Propósito.** Hoja con una nota y un glifo grande dibujado encima (el trazo del mostrador de recepción).
**Tipo.** `class_name PanelGlifo` (`extends PanelBase`).

##### `crear(titulo_: String, cuerpo_: String, glifo_: String) -> PanelGlifo` *(estática)* · `_construir() -> void`
- **Qué hacen:** crear el panel con título, texto y glifo; y dibujar la hoja, el texto y un `VistaGlifo` de color rojo oscuro ligeramente girado (−4°).

---

### `scripts/paneles/panel_pin.gd`

**Propósito.** Teclado numérico de la puerta de Vigilancia. Un PIN erróneo no penaliza: se borra lo escrito.
**Tipo.** `class_name PanelPin` (`extends PanelBase`, es ordenador).
**Señales.** `pin_aceptado`: la escucha el escenario para viajar a Vigilancia.
**Estado.** `_escrito` (dígitos pulsados), `_casillas`, `_marco_visor`, `_bloqueado` (durante la comprobación).

##### `crear() -> PanelPin` *(estática)* · `_construir() -> void`
- **Qué hacen:** crear el panel; y construir la caja, el visor con 4 casillas ocultas y el teclado 3×4 (dígitos 1–9, «Borrar» y 0).

##### `_pulsar(n: int) -> void` · `_borrar() -> void` · `_refrescar() -> void`
- **Qué hacen:** añadir un dígito (y comprobar al llegar a 4); borrar el último; y redibujar las casillas con las texturas de `Digitos` y reproducir el sonido de tecla.

##### `_comprobar() -> void`
- **Qué hace:** bloquea el teclado y compara con `EstadoJuego.comprobar_pin`. Si acierta: visor verde, confirmación, mensaje, espera 0,5 s, `EstadoJuego.abrir_vigilancia()`, emite `pin_aceptado` y cierra. Si falla: visor rojo, error, mensaje, espera 0,6 s, borra lo escrito y desbloquea (no hace nada si el panel ya se cerró).

---

### `scripts/paneles/panel_sesion.gd`

**Propósito.** Pantalla de inicio de sesión de la empresa en el ordenador de recepción; aparece solo la primera vez por partida. La contraseña son seis puntos sin valor real y el texto de respuesta se ve desde el principio con el formato de los subtítulos.
**Tipo.** `class_name PanelSesion` (`extends PanelBase`, es ordenador). Define la clase interna `Puntos`.
**Señales.** `sesion_aceptada`: la escucha el escenario para abrir el correo.

##### `Puntos._draw() -> void` *(clase interna)*
- **Qué hace:** dibuja seis círculos que imitan una contraseña oculta.

##### `crear() -> PanelSesion` *(estática)* · `_construir() -> void` · `_campo(pos, tam)` · `_texto(t, pos, tam, tamano, color)`
- **Qué hacen:** crear el panel; construir caja, etiquetas, campos, los puntos, el botón «Iniciar sesión» y el subtítulo de respuesta; y dos utilidades para crear un campo y una etiqueta relativos a la caja.

##### `_al_pulsar() -> void`
- **Qué hace:** evita doble pulsación, desactiva el botón, reproduce el sonido de papel, marca `EstadoJuego.sesion_iniciada`, cierra el panel y **después** emite `sesion_aceptada` (así el escenario queda libre para abrir el correo).

---

### `scripts/paneles/panel_texto.gd`

**Propósito.** Hoja de papel con un texto largo (cuaderno de turno, ficha clínica, hoja de traslados, tarjeta, aviso del detector…).
**Tipo.** `class_name PanelTexto` (`extends PanelBase`).

##### `crear(titulo_: String, cuerpo_: String) -> PanelTexto` *(estática)* · `_construir() -> void`
- **Qué hacen:** crear el panel; y dibujar la hoja y el `Label` (primero se fija el ajuste de línea y el ancho y después el texto, porque si no el `Label` toma el ancho de una sola línea).

---

### `scripts/paneles/panel_terminal_lab.gd`

**Propósito.** Terminal CRT del laboratorio: un menú con EXPEDIENTES (texto decorativo) y ARCHIVOS, que contiene la secuencia de cinco glifos. Cada glifo se **solicita**, se **elige** con las flechas entre los de la paleta y se **confirma**, siempre de izquierda a derecha. Al completar los cinco se abre el documento final.
**Tipo.** `class_name PanelTerminalLab` (`extends PanelBase`, es ordenador).
**Señales.** `secuencia_aceptada`: la escucha el escenario (`_abrir_documento_final`).
**Estado.** `_valores` (índice en `Glifos.PALETA` elegido en cada casilla, −1 si vacía), `_vistas`, `_nombres`, `_mensaje`, `_pantalla`, constante `ERROR` (plantilla de «glifo incorrecto, secuencia reiniciada, bloqueado %d s»).
**Acoplamiento de textos.** La lógica compara cadenas de `Textos` (`TERMINAL_BLOQUEADO`, `TERMINAL_CONFIRMADO`, `TERMINAL_EN_ESPERA`, y `begins_with(TERMINAL_GLIFO_INCORRECTO)`): al traducir hay que mantenerlas coherentes.

##### `crear() -> PanelTerminalLab` *(estática)* · `_construir() -> void`
- **Qué hacen:** crear el panel; y construir el fondo y el área `_pantalla` (que se limpia y redibuja en cada cambio), mostrando el menú.

##### `_limpiar() -> void` · `_texto(t, pos, tam, fuente)` · `_boton(t, pos, tam, accion)`
- **Qué hacen:** vaciar la pantalla; y crear una etiqueta verde o un botón dentro de ella.

##### `_menu() -> void` · `_expedientes() -> void`
- **Qué hacen:** mostrar el menú principal (cabecera, acceso, botones EXPEDIENTES y ARCHIVOS); y mostrar el texto de expedientes con botón Volver.

##### `_archivos() -> void`
- **Qué hace:** dibuja las cinco casillas de la secuencia.
- **Cómo funciona:** para cada glifo calcula su estado — `hecho` (confirmado), `activo` (es el siguiente y ya está solicitado), `en_espera` (solicitado pero no es el siguiente) — y muestra su nombre, su glifo (el real si está hecho, el elegido si no), las flechas ◀ ▶ (solo en el activo) y un botón cuyo texto es `Confirmar`, `Solicitar`, `Confirmado`, `En espera` o `Bloqueado`; el botón se deshabilita para `Bloqueado`, `Confirmado`, `En espera` y para el activo sin glifo elegido. Añade una línea de mensaje y el botón Volver.

##### `_actualizar_mensaje() -> void` · `_process(_delta: float) -> void`
- **Qué hacen:** mientras el terminal está bloqueado muestran la cuenta atrás; al acabar el bloqueo borran el mensaje de error (y `_process` redibuja la pantalla) para devolver el control.

##### `_cambiar(i: int, paso: int) -> void`
- **Qué hace:** mueve la elección de la casilla `i` por la paleta (circular) y redibuja.

##### `_pulsar(i: int) -> void`
- **Qué hace:** acción del botón de una casilla.
- **Cómo funciona:** con el terminal bloqueado no hace nada. Si el glifo aún no se ha solicitado, llama a `EstadoJuego.solicitar()`, reproduce confirmación, muestra la pista de dónde buscarlo y redibuja. Si ya estaba solicitado, intenta `EstadoJuego.confirmar(i, glifo elegido)`: si acierta, muestra la «historia» del glifo y, con los cinco completos, espera 2,2 s, emite `secuencia_aceptada` y cierra; si falla, llama a `Director.glifo_erroneo(i)` (penalización y bloqueo) y muestra el error (con aviso extra si era el glifo de la CAM 3, cuya señal cambia).

---

### `scripts/paneles/panel_ventana.gd`

**Propósito.** Vista de cerca de dos ventanas: la de Vigilancia hacia la recepción (`"recepcion"`, donde se ve la entidad) y la de la oficina hacia el pasillo secreto (`"secreta"`, con el viento, las manchas y siluetas que asoman).
**Tipo.** `class_name PanelVentana` (`extends PanelBase`; no es ordenador, sigue abierta durante el apagón).
**Constantes.** `AREA_GLIFO_SUELO`: zona del suelo donde las manchas dibujan el glifo del viento.

##### `crear(tipo_: String) -> PanelVentana` *(estática)*
- **Qué hace:** crea el panel de ese tipo con el título correspondiente.

##### `_construir() -> void`
- **Qué hace:** monta el cristal de 924×520 y el fondo (`_textura_fondo`). En la ventana secreta añade la nota y llama a `Director.ver_manchas_viento()`; en la de recepción construye la entidad. Conecta el apagón.

##### `_nombre_fondo() -> String` · `_textura_fondo() -> Texture2D`
- **Qué hacen:** nombre base del fondo; y textura según el estado (macabra si `Director.macabro(base)` y existe; oscura con apagón; si no, la normal).

##### `_al_cambiar_apagon(_activo: bool) -> void`
- **Qué hace:** cambia el fondo y oscurece la silueta con el apagón.

##### `_geometria_fase(fase: int) -> Dictionary` · `_construir_entidad(cristal: ColorRect) -> void` · `_al_cambiar_fase(fase: int) -> void`
- **Qué hacen:** calcular pies y tamaño de la entidad por fase (`ZonasFondos.ENTIDAD_PANEL`); construir, en la ventana de recepción, el recorte, el velo y la silueta en la fase actual y conectar `silueta_cambiada` y `silueta_fase_cambiada` (marca `Director.ventana_abierta = true`); y acercar la silueta al cambiar de fase.

##### `_puerta_morada() -> void`
- **Qué hace:** si no hay imagen de fondo del pasillo secreto, dibuja un rectángulo morado en el lugar de la puerta.

##### `_al_cambiar_silueta(visible_: bool) -> void`
- **Qué hace:** actualiza el fondo y muestra/oculta la silueta y su velo.

##### `_mostrar_silueta() -> void` · `_ocultar_silueta() -> void`
- **Qué hacen:** en el pasillo secreto, hacer asomar la silueta entre parpadeos mientras el pasillo se oscurece (para que se funda con la escena); y retirarla con un fundido.

##### `_actualizar_manchas() -> void`
- **Qué hace:** cuando `Director.manchas_viento_visibles()` es verdadero, dibuja con manchas (`mancha_suelo`) el glifo del viento en el suelo; cuando deja de serlo, las elimina.

##### `_process(delta: float) -> void`
- **Qué hace:** en recepción, hace parpadear la silueta si ha sido detenida por el clic. En el pasillo secreto actualiza las manchas y, con compatibilidad ≥ 60, cada 6–12 s hay un 50 % de probabilidad de que asome una silueta 2 s (con estática).

##### `_exit_tree() -> void`
- **Qué hace:** desconecta las señales del Director y, en recepción, marca `ventana_abierta = false`.

## Pantallas (`scripts/pantallas/`)

Cada pantalla es el script raíz de una escena de `escenas/`. Todas ocultan el HUD (`Interfaz.activar(false)`) y se construyen por código. El cambio entre ellas siempre pasa por `Transicion.ir_a_escena`.

---

### `scripts/pantallas/titulo.gd`

**Propósito.** Pantalla de título y menús: edificio con el cartel CORMANT de fondo, cielo con la constelación (una estrella por final conseguido) y menús que se sustituyen unos a otros. Es la escena principal del proyecto.
**Tipo.** Escena-script (`extends Control`). Precarga `utilidades/constelacion.gd` como `Constelacion`.
**Usa a.** `EstadoJuego`, `Interfaz`, `Sonido`, `Transicion`, `Recursos`, `Textos`.

**Menús** (`_mostrar_menu(nombre)`): `principal` (Nueva partida —con «+» al desbloquear el modo 2—, Opciones, Salir), `partidas` (modo 1, 2 y, si está desbloqueado, 3 en rojo), `opciones` (Borrar datos, Volver) y `confirmar` (ventana emergente de seguridad).
**Fondos.** Tres capas: edificio normal (`titulo`), macabro con la farola encendida (`titulo_macabro`) y macabro con la farola apagada (`titulo_macabro_apagado`). Con el modo 3 desbloqueado el edificio alterna entre normal y macabro con interferencias; al superar el modo 3 queda el macabro con la farola apagada.
**Constantes.** Medidas del menú (`MENU_POS`, `ANCHO_BOTON`, `ALTO_BOTON`, `SEPARACION`), `TEXTO_ROJO` (imagen «Nueva partida +» en letra de sangre), tiempos del recuerdo (`SEGUNDOS_LINEA`, `FUNDIDO_LINEA`, `CORTE_ULTIMA`), `VELO_ALFA` y `ATENUACION_ESTRELLAS` (fundido rojo final).

##### `_ready() -> void`
- **Qué hace:** prepara el título: apaga trucos y HUD, detiene la partida y el sonido, crea el fondo y las capas del edificio, el cielo (`Constelacion.configurar` con las estrellas conseguidas y la recién ganada), el velo rojo si la constelación está completa, el menú principal y la música del título.

##### `_input(evento: InputEvent) -> void`
- **Qué hace:** pulsar una estrella conseguida lanza `_destello` (con texto si la constelación está completa). Va en `_input` porque los controles a pantalla completa del fondo se tragarían el clic.

##### `_unhandled_input(evento: InputEvent) -> void`
- **Qué hace:** atajo de desarrollo (solo en builds de depuración): **L** supera el siguiente modo y recarga el título.

##### `_process(delta: float) -> void`
- **Qué hace:** con el modo 3 desbloqueado y sin superar, alterna el edificio entre normal y macabro cada 4–7 s (`_interferencia`) y hace titilar la farola en el macabro; si el velo rojo está puesto, lo hace parpadear cada 1,4–4,5 s.

##### `_capa(textura: String) -> Control`
- **Qué hace:** crea una capa a pantalla completa con la textura de fondo `textura`.

##### `_construir_fondos(ids: Array, nueva: String) -> void`
- **Qué hace:** crea las capas del edificio según el progreso. Siempre existe la normal; con el modo 3 desbloqueado crea la macabra y la apagada. Si el modo 3 está superado, el macabro queda fijo (si se acaba de superar, empieza normal y `_cambio_macabro` lo cambia tras dibujarse las estrellas); si no, programa la primera interferencia.

##### `_interferencia(macabro: bool) -> void`
- **Qué hace:** 4–6 destellos rápidos con el edificio descolocado (desplazamiento y brillo aleatorios) y luego se queda en el estado pedido.

##### `_cambio_macabro(espera: float) -> void`
- **Qué hace:** tras superar el modo 3, pasado `espera` parpadea, muestra el edificio macabro y apaga la farola con parpadeos.

##### `_destello(con_texto: bool) -> void`
- **Qué hace:** al pulsar una estrella. Con la constelación completa: pantallazo blanco con el recuerdo (`Textos.RECUERDO_ESTRELLA`), línea a línea con temblor y parpadeos, la última se corta en seco y todo se funde. Si no está completa: destello blanco que se atenúa en 3 s. Mientras dura, `_flash_activo` evita repetirlo.

##### `_velo_rojo(espera: float) -> void`
- **Qué hace:** fundido final con la constelación completa: velo rojo oscuro, viñeta radial y atenuación de las estrellas, con retardo `espera` (lo que tarda en dibujarse la línea); programa el primer parpadeo.

##### `_mostrar_menu(nombre: String) -> void`
- **Qué hace:** destruye el menú actual y construye `nombre`; dimensiona la cortina oscura (roja con el tema rojo) y crea los botones. El botón en rojo usa la imagen de letra de sangre (`_texto_de_dedo`).

##### `_on_nueva_partida() -> void`
- **Qué hace:** con solo el modo 1 desbloqueado empieza directamente; si hay más, abre el menú `partidas`.

##### `_iniciar(modo: int) -> void`
- **Qué hace:** fija el modo, llama a `EstadoJuego.nueva_partida()`, detiene el sonido y cambia a `escenario.tscn` con un fundido de 0,7 s (no hace nada si hay una transición en curso).

##### `_texto_de_dedo(boton: Button) -> void`
- **Qué hace:** pone sobre el botón de «Nueva partida +» del modo 3 la imagen en letra de dedo (con realce al pasar el ratón); si falta la imagen usa texto normal.

##### `_popup_borrar() -> void`
- **Qué hace:** crea la ventana emergente «¿borrar todos los datos?» con Sí/No (el foco empieza en «No» por seguridad).

##### `_borrar_datos() -> void`
- **Qué hace:** `EstadoJuego.borrar_progreso()` y recarga la escena (el título vuelve a su estado inicial).

##### `_estilo_boton(b: Button) -> void`
- **Qué hace:** estilo de los botones (azul grisáceo; tema rojo oscuro cuando el modo 3 está desbloqueado).

---

### `scripts/pantallas/final.gd`

**Propósito.** Documento final y los cierres que se resuelven aquí: **bueno** (sin muertes), **malo** (con una muerte o más) y, en el modo 3, la **hoja de sangre** (que siempre termina en el cierre malo, porque ese modo empieza con una muerte).
**Tipo.** Escena-script (`extends Control`); precarga `texto_tachado.gd` y `filtro_rojo.gd`.
**Usa a.** `EstadoJuego`, `DatosSalas`, `Recursos`, `Interfaz`, `Sonido`, `Transicion`, `Alicia`, `Textos` (bloques del documento).

**Estado.** `_malo` (`EstadoJuego.muertes > 0`), `_modo3` (último modo), `_hoja`, `_rojas` (textos en tinta roja que se revelan), `_rojo` (filtro rojo del final malo), `MESA_LINEA_Y` (borde superior de la mesa: el recorte de Alicia corta a ras).

##### `_ready() -> void`
- **Qué hace:** oculta el HUD, determina `_malo` y `_modo3`, dibuja el fondo del laboratorio, añade el filtro rojo si es el final malo y muestra la hoja.

##### `_fondo_laboratorio() -> void` · `_etiqueta(padre, t, pos, tam, fuente, color) -> Label`
- **Qué hacen:** poner la imagen del laboratorio (o un color liso); y crear una etiqueta de texto en la hoja.

##### `_mostrar_hoja() -> void`
- **Qué hace:** crea el papel y, según el modo, llama a `_hoja_sangre` (modo 3) o a `_hoja_documento`; añade el botón «Cerrar la hoja».

##### `_hoja_documento() -> void`
- **Qué hace:** compone el documento con los bloques de `Textos.documento(modo, malo)`. En el final malo los bloques rojos y la nota lateral se revelan con un fundido tras 1,5 s (la luz roja descubre la tinta), con sonido de revelación.

##### `_hoja_sangre() -> void`
- **Qué hace:** modo 3: muestra dos bloques con los textos de los finales anteriores, los tacha línea a línea (`TextoTachado`) y a continuación revela de izquierda a derecha la imagen «Sabes quién soy…» escrita en sangre, con sonidos.

##### `_cerrar_hoja(boton: Button) -> void`
- **Qué hace:** cierra la hoja y pasa al final malo (`_cierre_malo`) o al informe del final bueno (`_informe_bueno`).

##### `_informe_bueno() -> void` · `_corte_a_negro() -> void`
- **Qué hacen:** mostrar el «informe de sesión» (`Textos.INFORME_BUENO` con tiempo, aciertos, falsas alarmas y compatibilidad) con botón Continuar; y cortar a negro 2,5 s antes de pasar a `pantalla_final.tscn`.

##### `_cierre_malo() -> void`
- **Qué hace:** secuencia del final malo: Alicia de espaldas frente al ordenador (recortada a la línea de la mesa), a los 2 s la silueta aparece detrás de ella entre parpadeos y oscurecimiento, golpe grave, parpadeo de la imagen, telón negro que cae y cambio a `pantalla_final.tscn`.

---

### `scripts/pantallas/muerte.gd`

**Propósito.** Primera muerte: pantalla negra con estática y un monitor de pulso cuyos latidos se espacian hasta la línea plana; después se despierta en la habitación secreta.
**Tipo.** Escena-script (`extends Control`). **Constante:** `DURACION` (6 s).

##### `_ready() -> void` · `_process(delta: float) -> void`
- **Qué hacen:** ocultar el HUD y reproducir el pitido plano; y acumular tiempo, redibujar y, al llegar a `DURACION`, llamar a `_despertar` una sola vez.

##### `_despertar() -> void`
- **Qué hace:** fija `EstadoJuego.sala_actual = "habitacion_secreta"`, llama a `Director.reanudar_tras_morir()` y vuelve al escenario con fundido de 1,2 s.

##### `_draw() -> void` · `_latido(t: float) -> float`
- **Qué hacen:** dibujar el negro, la estática (intensa al principio, se apaga) y la polilínea del pulso, que se desplaza con el tiempo; y calcular el desplazamiento vertical de un latido (tres latidos cada vez más débiles, después plano).

---

### `scripts/pantallas/game_over.gd`

**Propósito.** Segunda muerte: pantalla «SESIÓN TERMINADA» con Reintentar y Volver al menú.
**Tipo.** Escena-script (`extends Control`).

##### `_ready() -> void`
- **Qué hace:** detiene el sonido, reproduce el pitido plano y construye el fondo negro, el título rojo y los dos botones.

##### `_reintentar() -> void`
- **Qué hace:** llama a `EstadoJuego.nueva_partida()` (mismo modo) y vuelve al escenario con fundido de 0,7 s.

---

### `scripts/pantallas/pantalla_final.gd`

**Propósito.** Cierre de la demo: agradecimiento, lista de deseos y, si se acaba de desbloquear un modo, el aviso «Modo N desbloqueado».
**Tipo.** Escena-script (`extends Control`).

##### `_ready() -> void` · `_texto(t: String, y: float, tam: int) -> void`
- **Qué hacen:** construir la pantalla (fondo negro, textos y botón «Volver al menú» hacia el título); y crear una etiqueta centrada a una altura dada.

---

## Utilidades (`scripts/utilidades/`)

Piezas reutilizables sin lógica de juego propia.

### `scripts/utilidades/constelacion.gd`

**Propósito.** Dibuja Casiopea en el cielo del título: una estrella por final conseguido (`IDS`) y, con las cinco, la línea blanca que las une. No usa autoloads: el título le pasa los datos.
**Tipo.** `extends Control` (sin `class_name`; se precarga). **Lo usa:** `titulo.gd`.
**Constantes.** `IDS` (orden de las estrellas = `EstadoJuego.ESTRELLAS`), `POSICIONES` (coordenadas de Segin, Ruchbah, Gamma, Schedar y Caph) y `ESCALA`. **Estado:** `conseguidas`, `nueva`, `origen`, `atenuacion`.

##### `configurar(ids: Array, nueva_ := "") -> void`
- **Qué hace:** fija las estrellas conseguidas; la «nueva» aparece con fundido (0,8 s de espera + 2 s) y, si la constelación se completa, la línea se dibuja después (0,6 s de pausa + 3 s).

##### `duracion_linea() -> float`
- **Qué hace:** devuelve el tiempo total hasta que se termina de dibujar la línea (6,4 s).

##### `atenuar(valor: float, duracion: float) -> void`
- **Qué hace:** atenúa estrellas y línea hasta `valor` (inmediato si `duracion` ≤ 0).

##### `estrella_en(punto: Vector2) -> bool` · `completa() -> bool` · `posicion(i: int) -> Vector2` · `_fijar(id, v)`
- **Qué hacen:** comprobar si un punto cae a menos de 16 px de una estrella conseguida; si están las cinco; la posición en pantalla de la estrella `i`; y fijar la opacidad de una estrella.

##### `_process(delta: float) -> void` · `_draw() -> void`
- **Qué hacen:** avanzar el tiempo y redibujar; y dibujar la línea (tramo a tramo) y cada estrella con brillo pulsante, halos y cruz.

### `scripts/utilidades/digitos.gd`

**Propósito.** Dígitos 0–9 a partir de una sola tira de sprites (`assets/sprites/digitos.png`, 10 casillas de 64×96) cortada en regiones con `AtlasTexture`.
**Tipo.** `class_name Digitos` (sin nodo). **Lo usan:** `panel_pin`, `panel_correo`.

##### `textura(n: int) -> Texture2D` *(estática)*
- **Qué hace:** devuelve la región del dígito `n` (acotado a 0–9); crea y guarda en caché las 10 regiones la primera vez; `null` si falta la imagen.

##### `casilla(n: int, tam: Vector2) -> TextureRect` *(estática)*
- **Qué hace:** crea un `TextureRect` con ese dígito, del tamaño dado, que ignora el ratón.

### `scripts/utilidades/filtro_rojo.gd`

**Propósito.** Filtro de luz roja: rojo apagado mezclado con negro y viñeta en los bordes. `intensidad` va de 0 a 1 y su *setter* reaplica los colores.
**Tipo.** `extends Control` (sin `class_name`; se precarga). **Lo usan:** `interfaz` (filtro tras la primera muerte) y `final` (final malo).

##### `_init() -> void` · `_capa() -> ColorRect` · `_aplicar() -> void`
- **Qué hacen:** construir las capas roja, negra y la viñeta radial (sin capturar el ratón); crear una capa de color a pantalla completa; y ajustar alfas según `intensidad` (oculta el control si es 0).

### `scripts/utilidades/texto_tachado.gd`

**Propósito.** Párrafo que se tacha línea a línea con trazos gruesos de tinta roja (final del modo 3). No usa autoloads; `tachado` (0–1) controla cuánto del tachado se ha dibujado.
**Tipo.** `extends Control` (sin `class_name`; se precarga). **Lo usa:** `final.gd`.

##### `preparar(texto_: String, ancho_: float, tam_ := 20) -> void`
- **Qué hace:** compone el párrafo con `TextParagraph`, guarda `[y, alto, ancho]` de cada línea y ajusta el tamaño del control.

##### `_draw() -> void`
- **Qué hace:** dibuja el párrafo y, línea por línea según `tachado`, dos trazos algo torcidos con generador sembrado (mismo resultado en cada fotograma).

---

## Datos (`scripts/datos/`)

Contenido del juego separado de la lógica. Nada de esto tiene comportamiento propio salvo funciones auxiliares estáticas.

### `scripts/datos/datos_salas.gd`

**Propósito.** Definición de cada sala: nombre, color provisional, música, posición de Alicia y lista de **hotspots** (zonas clicables con su acción). El escenario lo consulta al mostrar una sala.
**Tipo.** `class_name DatosSalas` (sin nodo, todo estático). **Salas:** `recepcion`, `recepcion_reverso`, `pasillo`, `vigilancia`, `laboratorio`, `oficina`, `habitacion_secreta`, `pasillo_alterado`.

**Formato de un hotspot** (diccionario): `id`, `poly` (polígono de `ZonasFondos`), `rect` (su caja), `etiqueta`, `accion` (`ir`, `texto`, `panel` o `funcion`), `valor` (destino, texto, nombre de panel o de función), `color` (solo se ve sin fondo real) y, opcionalmente, `solo_normal`.
**Constantes.** `ROJO/MARRON/AZUL/MORADO/OBJETO` (colores provisionales por tipo de zona), `VOLVER_A` (sala a la que lleva «Volver»; incluye `recepcion` ↔ `recepcion_reverso`), `VOLVER_BLOQUEADO` (`pasillo_alterado`).

##### `_h(sala, id, etiqueta, accion, valor, color, zona := "") -> Dictionary`
- **Qué hace:** crea un hotspot tomando el polígono de `ZonasFondos.poligono(sala, zona)` (si no se indica `zona`, usa `id`).

##### `_normal(h: Dictionary) -> Dictionary`
- **Qué hace:** marca un hotspot como `solo_normal` (existe solo con la vista normal: las ayudas ocultas del cuadro del pasillo y la libreta).

##### `volver_a(sala: String) -> String` · `volver_bloqueado(sala: String) -> bool` · `nombre(id: String) -> String`
- **Qué hacen:** sala de destino del botón Volver (`""` si no hay); si Volver está bloqueado en esa sala; y nombre visible de la sala.

##### `obtener(id: String) -> Dictionary`
- **Qué hace:** devuelve los datos de la sala (`nombre`, `color`, `fondo` opcional, `musica`, `alicia` y `hotspots`), construyendo los hotspots con `_h`. Para una sala desconocida devuelve un diccionario mínimo.

### `scripts/datos/zonas_fondos.gd`

**Propósito.** Geometría escrita a mano sobre los fondos de 1280×720: polígonos clicables por sala, posición de Alicia, datos de las cámaras y de la entidad de la ventana.
**Tipo.** `class_name ZonasFondos` (sin nodo).

| Constante | Contenido |
|---|---|
| `ZONAS` | `ZONAS[sala][zona]` = lista de `Vector2` (polígono). Las claves `<sala>_macabro` solo contienen lo que cambia de sitio en el fondo macabro. |
| `ALICIA` | Por sala (`vigilancia`, `laboratorio`, `oficina`): `pose`, `pos` (pies) y `escala`. |
| `CAMARAS` | Posición relativa del cuadro en CAM 1 y de la mancha en CAM 2. |
| `ENTIDAD_FONDO` | Recorte visible del cristal de Vigilancia y, por fase, alto y y de los pies. |
| `ENTIDAD_PANEL` | Lo mismo para el panel de la ventana (relativo al cristal de 924×520). |
| `SILUETA_SECRETO` | Pies y alto de la silueta que asoma en el pasillo secreto. |

##### `poligono(sala: String, zona: String) -> PackedVector2Array` *(estática)*
- **Qué hace:** devuelve el polígono de una zona (vacío si no existe).

##### `rect(sala: String, zona: String) -> Rect2` *(estática)*
- **Qué hace:** devuelve la caja que contiene el polígono (`Rect2()` si no existe).

### `scripts/datos/glifos.gd`

**Propósito.** Los glifos del puzzle (constelaciones) como datos y su dibujo con líneas y círculos, sin imágenes.
**Tipo.** `class_name Glifos` (sin nodo). **Lo usan:** `estado_juego`, `director_eventos`, `vista_glifo`, `vista_camara`, `panel_terminal_lab`.

| Constante | Contenido |
|---|---|
| `REALES` | Los cinco glifos del puzzle: `ofiuco`, `lira`, `orion`, `geminis`, `andromeda`. |
| `PALETA` | Los seis que ofrece el terminal (alfabético): los cinco más `cruz_sur`, el señuelo. |
| `NOMBRES`, `HISTORIA` | Nombre visible y texto que se muestra al confirmar cada glifo. |
| `PUNTOS` | Por glifo, lista de `Vector3(x, y, magnitud)` en una caja unitaria. |
| `LINEAS` | Por glifo, pares de índices de estrellas que se unen. |

##### `estrellas(id: String) -> int` *(estática)*
- **Qué hace:** número de estrellas del glifo (= número de pitidos de la CAM 3).

##### `nombre(id)` · `historia(id)` *(estáticas)*
- **Qué hacen:** nombre visible e historia del glifo (cadena vacía si no hay).

##### `posicion(id: String, i: int, rect: Rect2) -> Vector2` *(estática)*
- **Qué hace:** posición de la estrella `i` dentro de `rect`.

##### `dibujar(ci: CanvasItem, id, rect, color, radio := 4.0, grosor := 1.6, textura_mancha := null, tinte_mancha := Color.WHITE) -> void` *(estática)*
- **Qué hace:** dibuja un glifo sobre cualquier `CanvasItem`: líneas al 55 % de opacidad y estrellas como círculo con halo; si se pasa `textura_mancha`, las estrellas son manchas (ventana del pasillo secreto).

### `scripts/datos/textos.gd`

**Propósito.** Única fuente de todos los textos visibles. Es solo de constantes (más cuatro funciones auxiliares), de modo que traducir el juego consiste en traducir este archivo.
**Tipo.** `class_name Textos` (sin nodo).

**Convención.** Cada constante se llama `PREFIJO_FRASE_RESUMIDA`. Prefijos: `SALA_` (nombres y descripciones de objetos y salas), `EVENTO_` (avisos de anomalías), `UI_` (HUD y libreta), `TERMINAL_` (terminal del laboratorio), `GLIFO_` (nombres e historias de glifos), `ESC_` (escenario), `MENU_` (título), `PANEL_`, `SESION_`, `CORREO_`, `PIN_`, `CAM_` (cámaras), `NOTA_`, `DETECTOR_`, `CUADERNO_`, `BLOQUE_` (documento final), `FINAL_`, `FIN_`, `MODO_`. Hay además bloques temáticos sueltos (`EXPEDIENTES`, `TARJETA`, `FICHA_*`, `TRASLADOS`, `INFORME_BUENO`, `GAME_OVER`…).

**Plantillas con variables** (se completan con el operador `%`): `CUADERNO_PLANTILLA` (`%d`, `%s`), `INFORME_BUENO` (`%s`, `%d`, `%d`, `%d`), `MODO_DESBLOQUEADO` (`%d`, `%s`), `TERMINAL_GLIFO_INCORRECTO_SECUENCIA_REINICIADA_BLOQUEADO` (`%d`), `UI_CAM3_PITIDOS_S`, `UI_DATO_VISIBLE_S` (`%s`, `%d`), `UI_OBJETIVO_BUSCAR_GLIFO` (`%d`, `%s`), `UI_OBJETIVO_SOLICITAR_GLIFO` (`%d`), `CAM_TERMINAL_BLOQUEADO` (`%d`), `CAM_BOTON` (`%s`), `ESC_FONDO_PROVISIONAL` (`%s`). Al traducir hay que conservar el número y el orden de los marcadores.

**Textos acoplados a lógica.** `panel_terminal_lab.gd` compara `TERMINAL_BLOQUEADO`, `TERMINAL_CONFIRMADO` y `TERMINAL_EN_ESPERA` y usa `begins_with(TERMINAL_GLIFO_INCORRECTO)`: si se traducen, deben cambiarse de forma coherente (o sustituir la comparación por un estado interno).

##### `cuaderno(duracion: int, sombra: String) -> String` *(estática)*
- **Qué hace:** texto de las notas de turno: rellena `CUADERNO_PLANTILLA` con la duración de las anotaciones y la regla de la sombra del modo (`REGLA_SOMBRA`); en el modo 1 (`sombra == "suma"`) cambia la frase de caducidad por `CUADERNO_MODO1`.

##### `nota_tecnico(con_pista: bool) -> String` *(estática)*
- **Qué hace:** nota del técnico de la CAM 3; con `con_pista` añade `NOTA_TECNICO_MODO1` (pista de contar los pitidos).

##### `tapar(texto: String, conservar := 0) -> String` *(estática)*
- **Qué hace:** sustituye cada letra por «▒» respetando espacios y signos; las primeras `conservar` líneas quedan legibles.

##### `documento(modo: int, malo: bool) -> Array` *(estática)*
- **Qué hace:** devuelve los bloques del documento final como `[{texto, rojo, nota?, nota_linea?}]`: modo 2 con los cuatro bloques (y en el malo, la nota «Una de ellas eres tú.» y el bloque rojo); modo 1 malo con el bloque A tapado salvo 2 líneas, el B y el C en rojo; modo 1 bueno con A y B tapado. El modo 3 no lo usa (hoja de sangre).

---

# Parte 6 · Escenas, configuración, pruebas y herramientas

## Escenas (`escenas/`)

Las seis escenas del juego (`escenas/*.tscn`) y la escena de prueba (`pruebas/prueba_camaras.tscn`) son mínimas: cada una contiene un único nodo raíz con su script. Todo el contenido (fondos, botones, paneles, efectos) se construye por código en `_ready()`.

| Escena | Nodo raíz | Script | Papel |
|---|---|---|---|
| `titulo.tscn` | `Control` | `pantallas/titulo.gd` | **Escena principal** (`run/main_scene`). Menús y cielo con la constelación. |
| `escenario.tscn` | `Control` | `mundo/escenario.gd` | Única escena de juego: reconstruye la sala actual y abre los paneles. |
| `muerte.tscn` | `Control` | `pantallas/muerte.gd` | Primera muerte (pulso que se apaga). |
| `game_over.tscn` | `Control` | `pantallas/game_over.gd` | Segunda muerte: reintentar o volver al menú. |
| `final.tscn` | `Control` | `pantallas/final.gd` | Documento final y cierres (bueno, malo, modo 3). |
| `pantalla_final.tscn` | `Control` | `pantallas/pantalla_final.gd` | Cierre de la demo. |
| `pruebas/prueba_camaras.tscn` | `Node` | `pruebas/prueba_camaras.gd` | Escena de prueba (no forma parte del juego). |

**Quién cambia de escena** (todos usan `Transicion.ir_a_escena`, con fundido):

| Origen | Destino | Cuándo |
|---|---|---|
| `titulo.gd` (`_iniciar`) | `escenario` | Se elige un modo (0,7 s). |
| `director_eventos.gd` | `muerte` / `game_over` | Al morir: primera muerte a `muerte`, segunda a `game_over` (0,6 s). |
| `muerte.gd` | `escenario` | Tras 6 s, en la habitación secreta (1,2 s). |
| `escenario.gd` (`_abrir_documento_final`) | `final` | Al aceptarse la secuencia de los cinco glifos en el terminal del laboratorio (señal `secuencia_aceptada`); también con la tecla de desarrollo K (0,8 s). |
| `final.gd` | `pantalla_final` | Tras el informe (final bueno), el cierre malo o la hoja del modo 3 (0,2 s). |
| `game_over.gd` | `escenario` / `titulo` | Reintentar (0,7 s) / Volver al menú. |
| `pantalla_final.gd` | `titulo` | «Volver al menú». |
| `interfaz.gd` | `titulo` | «Volver al menú» desde la pausa. |

`Transicion.suprimir_cambios_escena = true` hace que `ir_a_escena` no cambie de escena; lo usan las pruebas para que un script de prueba pueda recorrer muertes y finales sin que el árbol cambie de escena.

---

## `project.godot`

| Clave | Valor |
|---|---|
| `config/name` | `Cormant` |
| `run/main_scene` | `res://escenas/titulo.tscn` |
| `config/features` | `4.7`, `GL Compatibility` |
| Ventana | 1280×720, estiramiento `canvas_items`, aspecto `keep` |
| Renderizador | `gl_compatibility` (también en móvil) |

**Autoloads, en orden de carga** (el orden importa: un autoload puede usar en `_ready` a los que están antes que él):

| # | Nombre | Script | Rol |
|---|---|---|---|
| 1 | `Recursos` | `autoloads/recursos.gd` | Carga de imágenes y sonidos con caché. |
| 2 | `EstadoJuego` | `autoloads/estado_juego.gd` | Estado de la partida y progreso guardado. |
| 3 | `Sonido` | `autoloads/sonido.gd` | Música, efectos, bucles y buses. |
| 4 | `Transicion` | `autoloads/transicion.gd` | Fundidos y cambio de escena. |
| 5 | `Director` | `autoloads/director_eventos.gd` | Anomalías, entidad, apagón y muertes. |
| 6 | `Interfaz` | `autoloads/interfaz.gd` | HUD, pausa, libreta, detector y mensajes. |

Las clases de `datos/`, `mundo/`, `paneles/` y `utilidades/` se registran con `class_name` y no necesitan carga; las excepciones (`Constelacion`, `FiltroRojo`, `TextoTachado`) se precargan con `preload`/`load` desde quien las usa.

---

## Pruebas (`pruebas/`)

Scripts de comprobación que se ejecutan con Godot desde la línea de comandos. Ninguno forma parte del juego. Los de tipo `SceneTree` se lanzan con `--script`; imprimen `ok` / `FALLO` por cada comprobación y terminan con `quit(fallos)` (código de salida distinto de 0 si algo falla). Las que reciben carpeta de salida la leen de los argumentos tras `--`.

| Archivo | Tipo | Cómo se lanza | Qué comprueba o produce |
|---|---|---|---|
| `prueba_humo.gd` (1 416 líneas) | `SceneTree` | `godot --headless --path . --script res://pruebas/prueba_humo.gd` (~1,5 min) | Batería principal de reglas del juego (ver abajo). |
| `prueba_muerte.gd` | `SceneTree` | `godot --headless --path . --script res://pruebas/prueba_muerte.gd` | Flujo real título → partida → muerte → habitación secreta → segunda muerte → game over → reintentar. |
| `prueba_muerte_transicion.gd` | `SceneTree` | igual que la anterior (`--script res://pruebas/prueba_muerte_transicion.gd`) | Que morir durante un fundido carga igualmente la escena de muerte y deja `Transicion` libre. |
| `prueba_camaras.gd` + `.tscn` | `Node` | `godot --headless --path . pruebas/prueba_camaras.tscn` | Paneles de cámaras y terminal, `VistaCamara`, bus de audio derecho y registro de los pitidos de la CAM 3. |
| `prueba_glifos_visibles.gd` | `SceneTree` | `--script res://pruebas/prueba_glifos_visibles.gd -- /carpeta` (con pantalla o `xvfb-run`) | Que cada ruta de glifo se arma y se revela como toca, y captura la CAM 1 y la CAM 2 con el glifo resuelto. |
| `prueba_azar.gd` | `SceneTree` | `xvfb-run -a godot --path . --script res://pruebas/prueba_azar.gd` | Bot aleatorio con semilla fija (12345): 3 modos × 2 rondas × 1 400 pasos de 0,25 s con acciones al azar (viajar, pulsar hotspots, paneles, reportar/descartar, ocultarse, glifos). Pasa si no aparece `SCRIPT ERROR`; imprime `FUZZ FIN acciones=N`. |
| `capturas.gd` | `SceneTree` | `xvfb-run -a godot --path . --rendering-driver opengl3 --script res://pruebas/capturas.gd -- /carpeta` | No comprueba nada: guarda decenas de capturas PNG (salas, paneles, anomalías, apagón, título, finales) para revisar el aspecto a mano. |
| `capturas_macabro.gd` | `SceneTree` | igual que `capturas.gd` | Capturas de los fondos macabros (`m_*.png`). |

Las líneas de lanzamiento de `prueba_humo`, `prueba_muerte`, `prueba_camaras`, `prueba_azar` y `capturas` son las que ya recogía `LEEME.md`; las de `prueba_muerte_transicion`, `prueba_glifos_visibles` y `capturas_macabro` siguen el mismo patrón (son scripts `SceneTree`) pero no figuraban escritas.

**Estado de verificación.** Ninguna se ha ejecutado tras este refactor (no hay Godot en el entorno de trabajo). Se comprobó de forma estática que todo lo que las pruebas llaman (métodos, variables, constantes y clases) existe en el código actual. Se encontró y corrigió una referencia ya rota antes del refactor: `prueba_muerte.gd` llamaba a `titulo._nueva_partida(1)`, que no existe; ahora llama a `titulo._iniciar(1)`.

**Acoplamiento a miembros privados.** Las pruebas llaman a métodos y variables con guion bajo (`escena._mostrar_sala`, `escena._abrir_panel`, `escena._panel_abierto`, `director._iniciar_advertencia`, `director._silueta_restante`, `term._archivos`, `cam._contar_pitidos`…). Renombrarlos en el código obliga a actualizar las pruebas.

### Secciones de `prueba_humo.gd`

La prueba avanza el tiempo a mano (`avanzar`: llama a `estado._process` y `director._process` con paso fijo) en lugar de esperar fotogramas, y crea la escena `escenario` solo en las secciones de interfaz.

| Grupo | Secciones |
|---|---|
| Azar y reglas base | Bolsa y orden de eventos · Penalizaciones · Cámaras y verificación |
| Modos | Modo 1 (sombra suma 20 %, muerte al 100 %) · Modo 2 (sombra mortal, ventana a la mitad, 5 activas) · Modo 3 (parpadeo, empieza al máximo, pasos cada 4 anomalías) · Dificultad de la entidad |
| Herramientas | Atajos del desarrollador (G, F) |
| Progreso | Desbloqueo de modos · Estrellas de Casiopea · Borrar datos · Finales · Partida guía |
| Glifos | Glifos por orden · Error de glifo por modo y reinicio · Anomalías con glifo · Prioridad de la anomalía solicitada · Pitidos · Silueta y glifo de recepción · Viento y manchas de la sala 5 · Acusaciones de sangre |
| Salas y paneles | Habitación secreta · Botón Volver · Libreta y detector · Nota del técnico (CAM 3) · Pasillo manchado · Escena de juego y paneles · PIN, tarjeta y LEDs · Ayudas ocultas |
| Entidades y apagón | Sombra y entidad no atacan a la vez · Entidad de la ventana · Parpadeo inevitable · Apagón |
| Muerte y final | Muerte: el terminal vuelve a 0 · Documento final por bloques · Partida simulada con jugador perfecto |

---

## Herramientas (`herramientas/`)

Generadores de arte y audio provisionales y un montaje de tráiler, todos en Python. **No forman parte del juego**: no se importan en Godot (`herramientas/` lleva `.gdignore`, que cubre sus subcarpetas) y no se han modificado en este refactor salvo lo indicado abajo. El manual de uso completo, comando por comando, está en `herramientas/arte_y_audio/LEEME.txt`.

| Carpeta / archivo | Qué hace |
|---|---|
| `arte_y_audio/importar_*.py` | Importan los fondos fotorrealistas y los personajes/objetos (fondos, macabros, detector, Alicia) a `assets/`. |
| `arte_y_audio/fondos_apagon.py`, `ventana_en_vigilancia.py`, `placas_pasillo.py`, `fondo_titulo.py` | Posproducción de fondos: versión del apagón, ventana pegada en Vigilancia, placas del pasillo macabro, fondos del título. |
| `arte_y_audio/sprites.py`, `sprites_entidad.py`, `digitos.py`, `exportar.py`, `recursos_entrega2.py` | Sprites provisionales (entidad, dígitos del PIN, mancha, cuadro, Alicia de perfil). |
| `arte_y_audio/sangre.py`, `sangre_mensajes.py` | Textos escritos con el dedo en sangre (menú «Nueva partida +», final del modo 3, acusaciones). |
| `arte_y_audio/audio.py` | Todo el audio `.ogg` (efectos, música, pitidos, apagón…); acepta nombres como argumentos. |
| `arte_y_audio/constelaciones.py` | Calcula `PUNTOS` y `LINEAS` de las constelaciones desde posiciones astronómicas y, con `--escribir`, los reescribe en `scripts/datos/glifos.gd`. |
| `arte_y_audio/lib.py`, `persp.py` | Librerías comunes (dibujo, perspectiva). |
| `arte_y_audio/exportar3d.py`, `salas3d.py`, `escenas1.py`, `escenas2.py` | **Obsoletos**: generador de salas provisionales en 3D. |
| `arte_y_audio/base/`, `fuentes/` | Imágenes de partida que consumen los scripts. |
| `trailer/trailer.py` | Monta un tráiler de ~80 s a partir de los assets (`python3 trailer.py salida.mp4`). Requiere numpy, OpenCV, Pillow y ffmpeg. |

**Rutas que dependen de la estructura de `scripts/`.** Solo dos scripts escriben o nombran archivos de `scripts/`:

- `constelaciones.py`: su ruta de escritura se actualizó de `scripts/nucleo/glifos.gd` a `scripts/datos/glifos.gd`. Se comprobó que sus expresiones regulares siguen casando con el archivo actual y que el generador reproduce byte a byte las tablas `PUNTOS` y `LINEAS` existentes.
- `exportar3d.py` (obsoleto) apunta aún a `scripts/nucleo/zonas_fondos.gd`. **Se dejó así a propósito**: apuntarlo a `scripts/datos/zonas_fondos.gd` sobrescribiría las zonas escritas a mano. Aun así **no debe ejecutarse**: antes de llegar a esa escritura (que ahora fallaría, porque la carpeta no existe) ya habría regenerado `assets/fondos/*.png` con salas provisionales de los mismos nombres que los fondos reales (`laboratorio`, `pasillo`, `oficina`, `cam_1`, `cam_2`…), sobrescribiéndolos. El archivo ya se marcaba como obsoleto en su primera línea y en el `LEEME.txt`; ahora el aviso es más explícito.

---

# Parte 7 · Verificación y límites

## 7.1 Qué se cambió en esta revisión

**No se ha cambiado ninguna lógica que se ejecute.** Los cambios son de organización, forma y limpieza, incluida la eliminación de código sin uso:

| Cambio | Detalle |
|---|---|
| Carpetas | `scripts/` pasa de tres carpetas (`nucleo`, `mundo`, `escenas`) a seis, una por responsabilidad. |
| Comentarios | Se eliminaron los comentarios (537 líneas de comentario completo, además de los que iban al final de línea). La explicación vive en este documento. |
| Orden interno | Cada script sigue el orden de la guía de estilo de GDScript (señales, enums, constantes, variables, funciones, clases internas). |
| Formato | Sangría con tabuladores, sin espacios al final de línea, un salto de línea final, sin líneas en blanco sobrantes. |
| Código sin uso | Se eliminaron 14 miembros que nadie usaba (en el código anterior solo existía su definición): `Textos.TITULO` y `Textos.SUBTITULO`, `Director.AVISO_VENTANA`, `Director.DURACION_EVENTO`, la variable `Director.depuracion` y las funciones `Director.reportables` y `Director.voz_audible`, `Alicia.POSES` y `Alicia.cambiar_pose`, `Glifos.SENUELOS`, `DatosSalas.VOLVER`, `PanelPin.TAM_BOTON`, `TextoTachado.numero_lineas` e `Interfaz._mensaje_oculto_en`. |
| Textos | Unos 19 textos que seguían escritos dentro de la lógica pasaron a `Textos`, junto con cuatro funciones auxiliares (`cuaderno`, `nota_tecnico`, `tapar`, `documento`). |
| Pruebas | `prueba_muerte.gd` llamaba a `titulo._nueva_partida(1)`, que no existe (ya fallaba antes); ahora llama a `titulo._iniciar(1)`. |
| Herramientas | `constelaciones.py` escribe ahora en `scripts/datos/glifos.gd`; el aviso de `exportar3d.py` (obsoleto) es más explícito. |

**Dónde estaba cada archivo antes:**

| Antes | Ahora |
|---|---|
| `scripts/nucleo/` (estado_juego, director_eventos, interfaz, sonido, transicion, recursos) | `scripts/autoloads/` |
| `scripts/nucleo/` (datos_salas, zonas_fondos, textos, glifos) | `scripts/datos/` |
| `scripts/nucleo/` (digitos, filtro_rojo) | `scripts/utilidades/` |
| `scripts/escenas/` (titulo, final, muerte, game_over, pantalla_final) | `scripts/pantallas/` |
| `scripts/escenas/` (constelacion, texto_tachado) | `scripts/utilidades/` |
| `scripts/mundo/panel_*.gd` | `scripts/paneles/` |
| `scripts/mundo/` (escenario, alicia, vista_camara, vista_glifo, zona_poligono, grieta) | sin cambios |

Las rutas `res://` de `project.godot` (autoloads) y de las referencias entre scripts se actualizaron a las nuevas ubicaciones. Los archivos `.gd.uid` se movieron junto a cada script.

## 7.2 Qué se ha comprobado

Comprobaciones automáticas sobre el código actual:

- Todas las rutas `res://` que aparecen en scripts, escenas y `project.godot` apuntan a un archivo que existe (49 rutas).
- Todas las constantes `Textos.X` que usa el código existen en `textos.gd` (248 usadas).
- Los paréntesis, corchetes y llaves están equilibrados; la sangría no mezcla espacios con tabuladores; cada archivo termina en un solo salto de línea.
- No hay funciones duplicadas ni nombres duplicados de constantes, variables, señales o funciones en el nivel superior de ningún archivo.
- Al quitar los comentarios, los textos entre comillas de cada archivo quedaron idénticos; al reordenar los miembros, el conjunto de sentencias de cada archivo quedó idéntico.
- Las 388 funciones del código aparecen en la sección de su archivo de la Parte 5 (comprobado por nombre).
- De los 1 115 nombres que este documento escribe entre comillas invertidas (funciones, constantes, señales, clases), solo 100 no aparecen tal cual en el código; se revisaron uno a uno y son prefijos (`SALA_`), marcadores, nombres de archivos y herramientas, o etiquetas de botones.
- Todo lo que llaman las pruebas (métodos, variables, constantes y clases) existe en el código actual.
- `constelaciones.py` reproduce exactamente las tablas `PUNTOS` y `LINEAS` de `glifos.gd`.
- Las cifras y condiciones de la Parte 3 se contrastaron con el código (constantes de `Director` y `EstadoJuego`, tabla `MODOS`, hotspots de `DatosSalas`, lógica de `Escenario._al_pulsar` y `_funcion`).

## 7.3 Qué NO se ha comprobado

- **El juego y las pruebas no se han ejecutado en Godot** (no hay Godot en el entorno de trabajo). Un error de ejecución que un análisis estático no detecta (por ejemplo, un tipo incorrecto en tiempo de ejecución o una señal conectada a una función con otra firma) solo saldría al abrir el proyecto.
- Las descripciones de la Parte 5 se escribieron leyendo el código; se comprobó automáticamente la cobertura y la existencia de los nombres, pero no cada frase por separado.
- No se ha medido el rendimiento.
- El aspecto visual no se ha revisado.

**Qué hacer al abrirlo por primera vez:**

1. Borrar la carpeta `.godot/` del proyecto (caché de la estructura anterior) y abrir el proyecto con Godot 4.7.2 para que reimporte.
2. Lanzar `prueba_humo.gd`, después `prueba_muerte.gd` y `prueba_camaras.tscn` (comandos en la Parte 6).
3. Ejecutar una partida hasta el final (con la tecla K en el editor se simula).

Si algo falla, existe una copia del código anterior a este refactor (`cormant_parte1_codigo_ANTES_refactor.zip`).

## 7.4 Incidencias y observaciones conocidas

No se han corregido porque implican cambiar la lógica o el contenido:

| Observación | Detalle |
|---|---|
| Prueba intermitente | La comprobación de «nunca el mismo tipo dos veces seguidas» de la bolsa de anomalías falla a veces (ya ocurría antes). |
| Señales sin oyentes | `jugador_muerto`, `pitidos_cambiados` y `ayudas_cambiadas` se emiten, pero nada en `scripts/` las escucha. |
| Textos acoplados a lógica | El terminal del laboratorio compara cadenas de `Textos` (`TERMINAL_BLOQUEADO`, `TERMINAL_CONFIRMADO`, `TERMINAL_EN_ESPERA`, prefijo `TERMINAL_GLIFO_INCORRECTO`). Al traducir hay que cambiarlas a la vez. |
| Doblaje en inglés | No coincide con el español en algunas frases (detalle en `LEEME.md`). |
| `exportar3d.py` | Obsoleto y peligroso: regeneraría imágenes de `assets/fondos/` con salas provisionales. No ejecutar. |
| Valor inicial engañoso | `Director.OCULTARSE_NECESARIO` es solo el valor inicial de la barra de ocultarse; el valor real sale de `ocultarse_necesario()` según el modo. |

## 7.5 Posibles mejoras futuras

Ideas para una siguiente revisión, no realizadas para no tocar la lógica sin poder ejecutarla:

- **Dividir los archivos grandes.** `director_eventos.gd` (1 110 líneas) concentra anomalías, sombra, entidad, apagón y muertes; podría repartirse en varios scripts por responsabilidad. Lo mismo vale, en menor medida, para `interfaz.gd` (892) y `escenario.gd` (593).
- **Sustituir números repetidos por constantes con nombre.** Por ejemplo, el intervalo `randf_range(20.0, 30.0)` aparece cuatro veces en `director_eventos.gd`.
- **Quitar el acoplamiento de textos** del terminal del laboratorio sustituyendo las comparaciones de cadenas por un estado interno.
- **Eliminar o aprovechar las señales sin oyentes.**
- **Automatizar las pruebas** en una integración continua, ahora que su ejecución está documentada.
