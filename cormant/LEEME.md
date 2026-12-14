# Cormant · demo (código y mecánicas)

Godot **4.7.2 estable** (GL Compatibility), GDScript, todo en español. Abre la carpeta y pulsa F5. Sin shaders. **El código de las últimas entregas, incluida la reorganización de carpetas y la limpieza de comentarios, no se ha podido ejecutar (no había Godot): al abrirlo, borra la carpeta `.godot/` para que reimporte y lanza las pruebas de «Pruebas».** Hay una copia anterior a la reorganización en `cormant_parte1_codigo_ANTES_refactor.zip`.

## Estructura
- `scripts/autoloads/` · los seis singletons, en este orden de carga: `recursos`, `estado_juego` (compatibilidad, tiempo, tramos, glifos, modos, PIN, progreso), `sonido`, `transicion`, `director_eventos` (bolsa de anomalías, penalizaciones, entidad, sombra, apagón, muertes) e `interfaz` (HUD, detector, libreta, pausa).
- `scripts/datos/` · contenido sin lógica: `datos_salas` (salas y hotspots), `zonas_fondos` (polígonos a mano), `textos` (**todos los textos**) y `glifos` (constelaciones).
- `scripts/mundo/` · `escenario` (sala + zonas + acciones), `alicia`, `vista_camara`, `vista_glifo`, `zona_poligono` y `grieta`.
- `scripts/paneles/` · ventanas modales: `panel_base` (clase base), `_camaras`, `_ventana`, `_cuadro`, `_terminal_lab`, `_texto`, `_glifo`, `_correo`, `_pin`, `_sesion`.
- `scripts/pantallas/` · título, muerte, game over, final y pantalla final.
- `scripts/utilidades/` · piezas reutilizables: `digitos`, `filtro_rojo`, `constelacion` (cielo de Casiopea) y `texto_tachado`.
- `escenas/` · seis escenas `.tscn`, cada una con un solo nodo raíz y su script; la interfaz se construye por código.
- `docs/DOCUMENTACION.md` · **documentación técnica completa**: qué hace cada función, relación entre archivos y carpetas, funcionamiento integral y mapa de flujo (diagramas en `docs/diagramas/`). Los scripts no llevan comentarios: la explicación está ahí.
- `pruebas/` · pruebas sin pantalla. `herramientas/arte_y_audio/` · generadores Python (ver su `LEEME.txt`).

## Textos (una sola fuente)
Todo texto que ve el jugador está en `scripts/datos/textos.gd` como constante (`Textos.NOMBRE`), con prefijo: `SALA_` (objetos y salas), `EVENTO_` (avisos del terminal y anomalías), `ESC_`, `PANEL_`, `TERMINAL_`, `MENU_`, `FINAL_`, `UI_`, `MODO_`, `GLIFO_`. Para traducir basta ese archivo (+ imágenes con texto, ver Assets).
- Plantillas con variables (`%d`, `%s`): `CUADERNO_PLANTILLA`, `INFORME_BUENO`, `MODO_DESBLOQUEADO`, `TERMINAL_GLIFO_INCORRECTO_SECUENCIA_…`, `UI_CAM3_PITIDOS_S`, `UI_DATO_VISIBLE_S`, `UI_OBJETIVO_BUSCAR_GLIFO`, `UI_OBJETIVO_SOLICITAR_GLIFO`, `CAM_TERMINAL_BLOQUEADO`, `CAM_BOTON`, `ESC_FONDO_PROVISIONAL`. Hay además cuatro funciones auxiliares: `cuaderno`, `nota_tecnico`, `tapar` y `documento`. Al traducir hay que revisar el orden de las palabras.
- Texto acoplado a lógica: el terminal del laboratorio compara `TERMINAL_BLOQUEADO`, `TERMINAL_CONFIRMADO`, `TERMINAL_EN_ESPERA` y el prefijo `TERMINAL_GLIFO_INCORRECTO`. Cambiarlos todos a la vez.
- Los ids internos conservan nombres antiguos (`ficha_14b`, `FICHA_14B`: es la ficha del caso 10-B).

## Reglas de voz de los textos
- **Alicia** (subtítulos, hotspots, avisos, flashes): primera persona o descripción de lo que percibe («Oigo una radio…», «Suena un ruido metálico…»); mezclar está bien. Nunca va dentro de un documento: si reacciona a uno, es un subtítulo aparte (p. ej. «No sé de quién es esta letra.» al abrir la hoja de la CAM 3, `NOTA_TECNICO_ALICIA`).
- **Documentos** (hojas, etiquetas, pantallas, fichas): neutros. Las notas de técnicos van en primera persona porque las escribe alguien para quien las lea. Sin firma ni marcas de género en la hoja de la CAM 3.
- «Tú» = lo que le habla a Alicia (tinta roja, sombra, «Sabes quién soy...»).

## Historia (canon de Agustin; el jugador solo ve pistas)
- Cormant Medical Systems investiga prótesis neuronales. El fluido gris **OF-07** (Ofiuco, 7 estrellas; «Tipo: GAMMA» en los tubos) interfiere con la señal neuronal (lo dice la ficha clínica 10-B, difícil de ver) y causa dolor fantasma.
- Se usó en las prótesis de los técnicos **N01** (responsable de la supervisión de la planta -2) y **N04** (el del flashback, «TRASLADADO» en EXPEDIENTES). Esas prótesis se usaron después en el cuerpo de **Alicia**: por eso sabe contraseñas y «ve» recuerdos que no son suyos. Ella no lo sabe.
- Alicia es hija de la **doctora** (la del flashback), pero no lo recuerda; no sabe que lleva prótesis ni que fue experimento de su madre. La doctora manda a N04 al piso -2 a «tramitar su baja»: es la planta de experimentación, donde ocurre el juego (la «Recepción · Personal y Bajas» es fachada).
- Casos: **14-B = N04**, **10-B = Alicia** (10 = 5 estrellas de Andrómeda + 5 de Casiopea). «B» = beta, segundo experimento de la familia; el alfa es la doctora (**no debe aparecer en ningún texto**). N01 no tiene número (cabo suelto a propósito).
- El cuerpo de Alicia es real y está en el piso -2; los recuerdos de la prótesis se mezclan con lo que vive.
- La **entidad**: no se sabe quién es; se da a entender que es el lado macabro de Alicia; no se sabe si es real o una alucinación. Seguro: es creación de la savia gris y conserva restos de las memorias de Alicia, la doctora, ambos técnicos y probablemente más.
- Documentos que lo cuentan: correo («Planta -2 (Personal y Bajas)»), hoja de traslados de la Oficina (14-B N04 y 10-B sujeto), ficha clínica 10-B (habitación secreta), expedientes (terminal), hoja de sesión del documento final y flashback del menú (`RECUERDO_ESTRELLA`).
- **El «14-B» no debe verse dibujado en ninguna imagen, puerta ni pasillo.**

## Flujo y mecánicas
**Flujo**: título → Recepción (ordenador 1: inicio de sesión la primera vez + correo con el PIN) → Pasillo → puerta de Vigilancia (PIN) → Vigilancia (detector al primer clic en los monitores, notas de turno, archivero = tarjeta) → Laboratorio (terminal con 5 glifos) → Oficina (sala 5). Primera muerte → habitación secreta → pasillo alterado → Oficina. Segunda → game over.
- **Navegación**: un fondo fijo por sala + zonas clicables (`zonas_fondos.gd`, `datos_salas.gd`); puertas con fundido. **Volver** (barra inferior, `DatosSalas.VOLVER_A`): pasillo→recepción, vigilancia y laboratorio→pasillo, oficina→laboratorio y **recepción↔recepción_reverso** (la vista de la puerta de entrada; ya no hay recuadro «darse la vuelta»); desactivado en la habitación; en el pasillo alterado dice «La puerta de la habitación se ha bloqueado.». Cerrar cierra el panel.
- **PIN** (`sorteo_pin()`): 4.º dígito entre 2 y 9; los tres primeros al azar con suma igual a él. El correo enseña 3 cifras (la 4.ª, tapada). Error: sin penalización. Hasta abrir Vigilancia no corre el reloj ni salen anomalías (solo un parpadeo ambiente cada 25–45 s). Laboratorio cerrado hasta coger la tarjeta del archivero.
- **Anomalías** (`Director.TIPOS`): cuadro, mancha y voz (reportables desde el detector) + pitidos, silueta, parpadeo (ambientales). Bolsa barajada (la 1.ª siempre el cuadro; la silueta, una ronda de cada 2 hasta pedir su glifo). Real 60 % / falsa 40 %. Señal dura 50/35/35 s. Tramos de tiempo `INICIO_TRAMOS` 45/180/360 s (cada 10–16, 7–12, 5–9 s). Máx. 15 s sin anomalía.
- **Compatibilidad** 0–100 %: falsa alarma +5 % y 8 s de bloqueo; real ignorada/caducada/descartada +10 % (cuadro y mancha quedan fijos); parpadeo +10 % (no en modo 3); tras un error, 10 s de gracia. Los aciertos no la bajan. A 100 % se muere. Tono grave desde 30 %; sombra y apagón desde 60 %; desde 90 % el detector pita.
- **Verificar en persona**: al entrar en una sala con anomalía sale un texto del estado (pasillo, oficina, laboratorio al azar); el cuadro del laboratorio da la pista al pulsarlo (`comprobar_cuadro()`). Si queda fija: «Lo del … sigue ahí.».
- **Sombra** (modos 1 y 2): desde 60 %, luces + tono + botón OCULTARSE (5 s de 8 → +20 %; 2,5 s de 3,5 → muerte). **Modo 3**: sin sombra; pasos cada 4 anomalías, mantener OCULTARSE 1 s dentro de 3 s o game over.
- **Entidad de la ventana (silueta)**: solo con el jugador en Vigilancia; 3 fases (1,25/1,0/0,6667 s por modo, −8 % por reaparición, mínimo 65 %); un clic en la ventana la detiene sin castigo. Si no: muerte (si ya hubo una) o +40 % (+20 % en el «rodaje» del modo 1, antes de pedir su glifo; entonces va al doble de lento). Salir de Vigilancia con ella: +15 % y doble probabilidad la próxima vez. No ataca con un ordenador abierto ni a la vez que la sombra.
- **Apagón**: desde 60 % (o 2.ª vida) cada 3/2/1 rondas (modos 1/2/3); con ≥ 80 %, uno por ronda en modos 1 y 2. Aviso de 1,2 s; dura 5/5/2,5 s; fondos `*_apagon.png`; ordenadores y botones del detector no responden; el jugador se mueve.
- **5 glifos** (constelaciones por código en `glifos.gd`; paleta de 6, la Cruz del Sur es señuelo): se solicitan en el terminal, de izquierda a derecha: 1 mancha (pasillo, CAM 2) · 2 cuadro (laboratorio, CAM 1) · 3 silueta (se ve 30 s en el ordenador 2 de la recepción) · 4 pitidos de la CAM 3 (N pitidos = N estrellas; hay que escuchar `SEGUNDOS_ESTATICA` = 7 s) · 5 viento (oficina: manchas del suelo del pasillo secreto = Andrómeda en el modo 1). **Partida guía**: 1.ª partida del modo 1 sin morir → Ofiuco en 2.ª posición. Modo 1: Andrómeda siempre 5.ª; modos 2 y 3: orden totalmente aleatorio. Glifo erróneo: bloqueo 30/45/60 s, vuelve a 0 lo confirmado, +5 % (modos 1 y 2). La libreta no guarda dibujos.
- **Modos** (`EstadoJuego.MODOS`): 1 Observación (reaparece al 60 %), 2 Vigilancia estricta (80 %), 3 Sesión roja (99 %, frecuencias del último tramo). Cada uno se desbloquea al llegar al final del anterior.
- **Ayudas ocultas** (sin texto que las anuncie; 1 vez por partida, solo vista normal): cuadro del muro derecho del pasillo → inmunidad a 2 errores (1 en modo 3), 9 LEDs blancos; libreta de la mesita de la recepción_reverso → −20 % (−15 % modo 3) y último LED blanco. Flash blanco 2 s con pitido.
- **Acusaciones de sangre** (`Director._acusacion`, `nombre_pasillo_macabro()`): 4 palabras en las placas del pasillo macabro + 1 en el cuadro. Modo 1: SABES·LO·QUE·HACES + «aquí»; modo 2: NO·HACES·LO·QUE + «quieres» (solo si la partida empieza tras una muerte previa, mancha real y compatibilidad ≥ 80 %); modo 3: NO·ERES·QUIEN·CREES + «ser», al solicitar el 3.er glifo (antes, placas rasguñadas). Frase oculta: AQUÍ QUIERES SER. Letra propia «escrita con el dedo» (`sangre_mensajes.py`). Versión inglesa para doblaje: `cormant_frases_en_doblaje.md` (en el proyecto de claude.ai; **hay que rehacerla**, ver abajo).
- **Fondos macabros** (`Director.macabro(fondo)`): laboratorio con el cuadro, recepción/reverso/ventana con la silueta, vigilancia con el parpadeo, oficina y pasillo secreto con el viento, pasillo con la mancha. En el modo 3 se invierten (macabro por defecto; normal con la anomalía). Placas normales del pasillo: VIG · (ilegible) · ACCESO · LAB.
- **Primera muerte**: estática + monitor de pulso → habitación secreta (filtro rojo; Alicia tumbada, a los 3 s sentada) → puerta morada → pasillo alterado → puerta azul → Oficina. Se conserva PIN, tarjeta, detector y glifos desbloqueados; compatibilidad a 60/80/99 %; 10 s de gracia. Ataque sobrevivido: negro 2,5 s con aliento.
- **Finales** (`Textos.documento(modo, malo)`, `final.gd`): bloques A (hoja de sesión), B (resultado y nota de N01), C (tinta roja «Esta es la segunda vez que lees esto.»), D (verificación de sala: personas 1 / perfiles de memoria 4 / presencias 2; nota roja «Una de ellas eres tú.» en el malo del modo 2), E (firma). Modo 1 bueno: A + B tapado (▒), luego informe; modo 1 malo: A tapado salvo 2 líneas, B, C roja; modo 2: A, D, B, E (+ nota y C en el malo); modo 3: A+D y B+E tachados y «Sabes quién soy...» con sangre. Siempre «FIN DE LA DEMO».
- **Título**: menús sucesivos (Principal: Nueva partida [+] / Opciones / Salir; Nueva partida con modos; Opciones: Borrar datos + confirmación). Cielo con Casiopea: una estrella por final (5); con las 5, línea blanca, velo rojo y la estrella pulsable muestra el **flashback** (doctora y N04, línea a línea ≈22 s). Cartel del edificio siempre nítido. Con el modo 3 desbloqueado alterna fondo normal/macabro; superado, macabro con farola apagada. «Nueva partida +» del modo 3 en rojo (imagen).
- **HUD**: Volver y Cerrar (abajo centro), Libreta (abajo izq.: objetivos y estado de los glifos), detector (abajo der.; LCD con las señales y dónde se ve cada dato), botones DESCARTAR · REPORTAR · OTRA SEÑAL solo en Vigilancia, OCULTARSE, pausa (Esc). Subtítulos centrados (360,446; 20 px; contorno negro).

## Assets y herramientas
- `assets/fondos/` 1280×720: fondos fotorrealistas del autor (retocados con `importar_fondos.py`), versiones `_macabro` y `_apagon`, cámaras `cam_*`, `ventana_*`, `titulo*`, `pasillo_macabro_*` (acusaciones). `assets/sprites/` (detector, entidad_a/b, Alicia, sangre, dígitos, cuadros). `assets/audio/` (.ogg sintetizados con `audio.py`).
- Imágenes con texto: placas del pasillo (`placas_pasillo.py`), cartel del título, palabras de sangre, «Nueva partida +» rojo, «Sabes quién soy...». Ninguna lleva «14-B» (se borró de los generadores antiguos).
- Scripts Python antiguos (`exportar3d.py`, `salas3d.py`, `escenas*.py`) son de los fondos provisionales y ya no generan nada que use el juego. **No ejecutar `exportar3d.py`**: sobrescribiría `assets/fondos/` con salas provisionales.
- Zonas clicables: a mano en `zonas_fondos.gd` (los fondos macabros de recepción, vigilancia y laboratorio tienen zonas propias).
- Tráiler maqueta (no es gameplay): `herramientas/trailer/trailer.py`.

## Pruebas
```
godot --headless --path . --script res://pruebas/prueba_humo.gd        # ~1,5 min
godot --headless --path . --script res://pruebas/prueba_muerte.gd
godot --headless --path . pruebas/prueba_camaras.tscn
xvfb-run -a godot --path . --script res://pruebas/prueba_azar.gd        # bot aleatorio: sin SCRIPT ERROR
xvfb-run -a godot --path . --rendering-driver opengl3 --script res://pruebas/capturas.gd -- /carpeta
```
Falla de forma intermitente (anterior a todo lo reciente) la comprobación «nunca el mismo tipo dos veces seguidas» de la bolsa. Qué comprueba cada prueba y cómo lanzar las demás (`prueba_muerte_transicion`, `prueba_glifos_visibles`, `capturas_macabro`): `docs/DOCUMENTACION.md`, Parte 6. En la reorganización se corrigió `prueba_muerte.gd`, que llamaba a un método inexistente (`titulo._nueva_partida`).

## Atajos de desarrollo (solo al ejecutar desde el editor)
G invulnerabilidad · F +20 % · F1 panel · F2 fuerza señal · F3 +10 % · H congela el director · K simula la partida real hasta el final · L (título) supera el siguiente modo.

## Pendiente
- **Verificar en Godot la reorganización** (carpetas nuevas, comentarios eliminados, miembros reordenados): borrar `.godot/`, abrir, pasar las pruebas y jugar una partida. Sin cambios de lógica; si algo falla, comparar con `cormant_parte1_codigo_ANTES_refactor.zip`.
- **Verificar en Godot** todo lo reciente: unificación de textos (`Textos.*`), inicio de sesión, hoja de la CAM 3 con subtítulo, Volver en la recepción, flashback y menús del título, fondo del título con interferencia. Cartel del título: capas del edificio con `STRETCH_SCALE` y filtro lineal explícitos, y desplazamiento de la interferencia en píxeles enteros (antes decimales, que difuminan). Si sigue borroso, indicar el tamaño de la ventana: con ventana mayor de 1280×720 el escalado suaviza cualquier imagen.
- Doblaje en inglés: no coincide con el español (modo 2: «No haces lo que quieres» ≠ «The one acting isn't you»; frase oculta AQUÍ QUIERES SER ≠ HERE YOU THINK; en el modo 3 el español pone «ser» en el cuadro y el inglés «think»).
- Textos de las historias de los glifos (`GLIFO_*`) provisionales. Cifras del documento final ya cerradas (1/4/2).
- Dudas de historia abiertas a propósito: quién es la entidad, el N01 sin caso, serie alfa/beta/«GAMMA».
