class_name Textos
## Todos los textos largos del juego, fuera del código de lógica (fáciles de traducir o corregir).

const TITULO := "CORMANT"
const SUBTITULO := "Medical Systems"

const CUADERNO_PLANTILLA := """NOTAS DE TURNO · Vigilancia

El terminal apunta lo que detecta. Lo apuntado caduca a los %d segundos.
La cámara avisa, pero no distingue. Para saber si algo es real hay que ir a verlo.
Desde estos monitores es donde se decide: lo real se da por real, lo falso se descarta.
Me equivoqué más de una vez. Se nota.
Lo que se deja pasar se queda.
%s

No es un procedimiento. Es una costumbre."""

const REGLA_SOMBRA := {
	"suma": "Cuando las luces tiemblan y suena un tono grave, me oculto y aguanto hasta que termina. El miedo me ha dejado huella.",
	"mata": "Cuando las luces tiemblan y suena el tono grave, me oculto enseguida. No hay tiempo. Aguanto hasta que termina.",
	"pasos": "Si oigo pasos acercarse, me oculto enseguida. Apenas hay tiempo. Aguanto hasta que termina.",
}


const CUADERNO_MODO1 := "Lo apuntado en el aparato caduca a los %d segundos."


static func cuaderno(duracion: int, sombra: String) -> String:
	var plantilla := CUADERNO_PLANTILLA
	if sombra == "suma":   # solo el modo 1 (sombra que suma)
		plantilla = CUADERNO_PLANTILLA.replace("Lo apuntado caduca a los %d segundos.", CUADERNO_MODO1)
	return plantilla % [duracion, REGLA_SOMBRA[sombra]]


const EXPEDIENTES := """EXPEDIENTES · ACCESO LIMITADO

N01 .... ACTIVO
N02 .... [ARCHIVO ELIMINADO]
N03 .... [ARCHIVO ELIMINADO]
N04 .... TRASLADADO
N05 .... [SIN REGISTRO]

Para consultar ARCHIVOS se requiere secuencia de 5 glifos."""

const FICHA_14B := """HISTORIA CLÍNICA · CASO 10-B

Sujeto: ████████ (tachado)
Ingreso: fecha ilegible
Estado: sin cambios
Sustancia asociada: OF-07 · Fluido de interfaz neural. Interfiere con la señal neuronal.

Observaciones:
«Compatibilidad estable. Mantener en observación.»

El resto de la hoja está arrancado."""

## Hoja de traslados (Oficina, carpeta del mostrador). Caso 14-B = N04, el técnico del recuerdo; caso 10-B = Alicia (nunca se dice).
const TRASLADOS := """TRASLADOS · HOJA DE REGISTRO

CASO 14-B .............. N04 · TÉCNICO
Motivo: baja
Destino: Planta -2
Retorno: no previsto

CASO 10-B .............. SUJETO
Destino: habitación segura
Retorno: no previsto

Autorizado por: ████

Al margen, a lápiz: «Compatible. Mantener en observación.»"""

const MESITA := "Cajas metálicas, tarros y carpetas en la estantería. Todo en orden, como si nadie lo hubiera usado nunca. Sujeta al montante, una ficha."

## Hoja pegada bajo el monitor de la CAM 3 (Vigilancia). Sin firma y sin marcas de género. Es del técnico (primera persona: escribe para quien la lea).
## Solo el documento: lo que dice Alicia al leerla va aparte (NOTA_TECNICO_ALICIA, subtítulo).
const NOTA_TECNICO := """«Llevé la cuenta de mi último turno.
La cámara tres nunca tuvo imagen y el terminal la daba por activa. No creo que sea un fallo.
En la sala hay una figura que no consigo situar. A veces creo que la conozco.»"""
## Voz de Alicia al abrir la hoja (subtítulo, no forma parte del documento).
const NOTA_TECNICO_ALICIA := "No sé de quién es esta letra."
## Solo modo 1, con el glifo de los pitidos pedido y sin introducir (EstadoJuego.pista_pitidos).
const NOTA_TECNICO_MODO1 := """«Entre la estática suenan pitidos cortos, siempre en cuenta distinta.
Quizá lo importante no sea lo que se oye, sino cuántas veces.»"""


static func nota_tecnico(con_pista: bool) -> String:
	var t := NOTA_TECNICO
	if con_pista:
		t += "\n\n" + NOTA_TECNICO_MODO1
	return t


const DETECTOR_TITULO := "Detector de señales"
const DETECTOR := "Bajo el terminal hay un aparato de mano sujeto con cinta: una radio vieja con la antena doblada. Al tocarlo se enciende solo.\n\nMarca lo que el edificio emite cuando algo no encaja.\n\nMe lo guardo.\n\n[ Has conseguido: DETECTOR DE SEÑALES ]"
const TARJETA := "Entre carpetas vacías hay una tarjeta de plástico con una banda magnética: «ACCESO · LABORATORIO». El borde está gastado.\n\nMe la guardo.\n\n[ Has conseguido: TARJETA DE SEGURIDAD ]"
const ARCHIVERO_VACIO := "Solo hay carpetas vacías, nada importante."
const LAB_CERRADO := "Lector de tarjetas. La luz está en rojo: acceso restringido. Hace falta una tarjeta de seguridad."
const CORREO_CABECERA := "CORMANT · CORREO INTERNO\nDe: Seguridad <seguridad@cormant.local>\nPara: Recepción · Planta -2 (Personal y Bajas)\nAsunto: Renovación del acceso · Sala de vigilancia"
const CORREO_CUERPO := "Se ha renovado el PIN de la puerta de Vigilancia. Memorícelo y borre este mensaje: no debe quedar escrito en ningún sitio."
const CORREO_PIE := "El PIN se renueva en cada turno. Si no puede leerlo, no insista en pedirlo por correo: avise a Mantenimiento."
const PIN_CORRECTO := "El lector pita en verde. La puerta de Vigilancia se abre."
const PIN_ERRONEO := "PIN incorrecto."
## Inicio de sesión de la empresa en el ordenador de la recepción (solo la primera vez en cada partida).
const SESION_TITULO := "Inicio de sesión · Cormant M.S."
const SESION_PERFIL := "Personal Nivel 3 Cormant M.S."
const SESION_RESPUESTA := "Por algún motivo sé la contraseña."
## Recuerdo al pulsar una estrella del cielo del menú con la constelación completa (pantallazo blanco, una línea tras otra).
## Una doctora (la madre de Alicia) y el técnico N04 (en EXPEDIENTES figura «TRASLADADO»); el jugador no sabe quiénes son. No es el técnico responsable de la planta (N01). OF-07: Ofiuco, el glifo de 7 estrellas.
const RECUERDO_ESTRELLA := [
	"— Doctora, el fluido OF-07 interfiere con la señal neuronal. No es seguro.",
	"— Siga con las pruebas.",
	"— Sienten dolor en un brazo que nunca perdieron. No coincide con ningún accidente.",
	"— No lo repetiré. Pase al siguiente sujeto.",
	"— Convulsionan, doctora. Gritan sin que nadie los toque. Yo ya no puedo…",
	"— Queda relevado, Técnico N04. Baje al piso -2 a tramitar su baja. Y recuerde lo que firmó.",
	"— ¡No están curando a nadie! Ellos todavía…",
	"— Seguridad.",
]
const CASCO := "Una incubadora de muestras con la luz encendida. Dentro hay una bandeja con restos de algo gris. El panel marca 37 grados, la temperatura de un cuerpo."

const FRAGMENTOS := {
	"sombra": "Un dibujo trazado a toda prisa en el frente del mostrador, con algo que no es tinta. Puntos unidos por líneas, como un mapa del cielo.",
}

## Lo que muestra el terminal al solicitar cada glifo (no revela dónde exactamente, solo el sitio).
const PISTA_SOLICITUD := {
	"sombra": "Registro pendiente: recepción.",
	"mancha": "Registro pendiente: pasillo.",
	"pitidos": "Registro pendiente: señal de la cámara 3.",
	"retrato": "Registro pendiente: laboratorio.",
	"viento": "Registro pendiente: oficina de la sala 5.",
}

const NOMBRE_FRAGMENTO := {
	"sombra": "Recepción",
	"mancha": "Pasillo",
	"retrato": "Laboratorio",
	"pitidos": "Señal",
	"viento": "Oficina",
}

# --- Documento final -------------------------------------------------------

## Dos tintas: la normal se lee siempre que el bloque esté visible; la roja solo se revela con el filtro rojo.
const BLOQUE_A := """CORMANT MEDICAL SYSTEMS
HOJA DE SESIÓN · USO INTERNO

Proyecto ..................... Interfaz neural de continuidad
Objetivo ..................... Verificar la continuidad del recuerdo tras la transferencia
Sala de observación .......... Vigilancia
Ubicación .................... Planta -2 · Unidad de Pruebas
Técnico responsable .......... N01
Sujeto ....................... ████████
Sesión ....................... 2 de 2
Estado ....................... EN CURSO"""

const BLOQUE_B := """Resultado de la transferencia ....... PARCIAL
Recuerdo de la sesión 1 ............. CONSERVADO (parcial)

Observaciones del técnico:
«El sujeto reconoce la sala antes de entrar.
 Cuenta los pitidos sin que nadie se lo pida.
 Si alguien lee esto, la transferencia ha funcionado.»

Firma ............................... N01"""

const BLOQUE_C := """Registro de lectura ................. 2
Esta es la segunda vez que lees esto."""

const BLOQUE_D := """VERIFICACIÓN DE SALA · VIGILANCIA

Personas registradas en el acceso ..... 1
Perfiles de memoria activos ........... 4
Presencias detectadas en sala ......... 2
Discrepancia .......................... SIN RESOLVER"""
## Modo 2 malo: nota en tinta roja junto a la línea «Presencias detectadas» (índice de línea del bloque D).
const BLOQUE_D_NOTA := "Una de ellas eres tú."
const BLOQUE_D_NOTA_LINEA := 4

const BLOQUE_E := "Verificación de firma ............... NO CONCLUYENTE"


## Convierte cada letra en ▒ respetando espacios, puntos y signos; `conservar` líneas iniciales se dejan legibles.
static func tapar(texto: String, conservar := 0) -> String:
	var r := RegEx.new()
	r.compile("[^\\s.·:«»\\[\\]]")
	var lineas := texto.split("\n")
	for i in range(conservar, lineas.size()):
		lineas[i] = r.sub(lineas[i], "▒", true)
	return "\n".join(lineas)


## Bloques del documento final: [{texto, rojo, nota, nota_linea}]. Modo 3 no usa esto (hoja de sangre).
static func documento(modo: int, malo: bool) -> Array:
	var bloques: Array = []
	if modo == 2:
		bloques = [{"texto": BLOQUE_A}, {"texto": BLOQUE_D}, {"texto": BLOQUE_B}, {"texto": BLOQUE_E}]
		if malo:
			bloques[1]["nota"] = BLOQUE_D_NOTA
			bloques[1]["nota_linea"] = BLOQUE_D_NOTA_LINEA
			bloques.append({"texto": BLOQUE_C, "rojo": true})
	elif malo:
		bloques = [{"texto": tapar(BLOQUE_A, 2)}, {"texto": BLOQUE_B}, {"texto": BLOQUE_C, "rojo": true}]
	else:
		bloques = [{"texto": BLOQUE_A}, {"texto": tapar(BLOQUE_B)}]
	for b in bloques:
		if not b.has("rojo"):
			b["rojo"] = false
	return bloques


const INFORME_BUENO := """INFORME DE SESIÓN

Tiempo de observación ......... %s
Aciertos ......... %d
Falsas alarmas ......... %d
Compatibilidad final ......... %d %%

Áreas sin registro: 1"""

# --- Pantalla final --------------------------------------------------------

const FIN_DEMO := "FIN DE LA DEMO"
const MODO_DESBLOQUEADO := "Modo %d desbloqueado: %s."
const FIN_GRACIAS := "Gracias por jugar."
const FIN_LISTA_DESEOS := "Cormant llegará completo. Añádelo a tu lista de deseos."

# --- Muerte ----------------------------------------------------------------

const GAME_OVER := "SESIÓN TERMINADA"
const REINTENTAR := "Reintentar"
const VOLVER_MENU := "Volver al menú"


# ======================================================================================
# Textos movidos aquí desde el resto de scripts (una sola fuente para revisar y traducir).
# La clave es el nombre de la constante. Prefijos: SALA_ (objetos y salas), EVENTO_ (avisos del terminal y de las anomalías),
# ESC_ (escenario), PANEL_ (paneles), TERMINAL_ (terminal del laboratorio), MENU_ (menú del título), FINAL_, UI_ (interfaz), MODO_.
# OJO al traducir: el terminal del laboratorio compara textos (TERMINAL_BLOQUEADO, «CONFIRMADO», «EN ESPERA», «GLIFO INCORRECTO»), no cambiarlos por separado.
# ======================================================================================

# --- SALA ---
const SALA_RECEPCION := "Recepción"
const SALA_LETRERO_CORMANT := "Letrero CORMANT"
const SALA_EL_LETRERO_ESTA_SOBRE_UN := "El letrero está sobre un cristal oscuro. Del otro lado no veo nada."
const SALA_PASILLO := "Pasillo"
const SALA_PUERTA_CERRADA := "Puerta cerrada"
const SALA_CERRADA_CON_LLAVE_OIGO_UNA := "Cerrada con llave. Oigo una radio al otro lado."
const SALA_UN_TECLADO_DE_ACCESO_PARPADEA := "Un teclado de acceso parpadea en azul junto a la puerta. Oigo un zumbido eléctrico."
const SALA_ORDENADOR_1 := "Ordenador 1"
const SALA_ORDENADOR_2 := "Ordenador 2"
const SALA_RECEPCION_ENTRADA := "Recepción (entrada)"
const SALA_PUERTA_DE_ENTRADA := "Puerta de entrada"
const SALA_CERRADA_NO_RECUERDO_HABERLA_CRUZADO := "Cerrada. No recuerdo haberla cruzado."
const SALA_LIBRETA := "Libreta"
const SALA_EL_CRISTAL_ESTA_EMPANADO_POR := "El cristal está empañado por el frío. Hay gotas de condensación del lado de dentro."
const SALA_VIGILANCIA := "Vigilancia"
const SALA_CERRADA_JUNTO_A_ELLA_HAY := "Cerrada. Junto a ella hay un rectángulo limpio en la pared, donde antes colgaba una placa."
const SALA_LABORATORIO := "Laboratorio"
const SALA_CUADRO := "Cuadro"
const SALA_TERMINAL_DE_VIGILANCIA := "Terminal de vigilancia"
const SALA_NOTAS_DE_TURNO := "Notas de turno"
const SALA_ARCHIVERO := "Archivero"
const SALA_VENTANA := "Ventana"
const SALA_TERMINAL := "Terminal"
const SALA_TUBOS_DE_MUESTRA := "Tubos de muestra"
const SALA_OF_07_TIPO_GAMMA_EN := "«OF-07 · Tipo: GAMMA.»\n\nEn el tubo del extremo, una sustancia gris se mueve despacio."
const SALA_INCUBADORA := "Incubadora"
const SALA_OFICINA := "Oficina"
const SALA_ESTANTERIA_DE_MUESTRAS := "Estantería de muestras"
const SALA_MUESTRAS_CON_FECHAS_VARIAS_ETIQUETAS := "Muestras con fechas. Varias etiquetas están rascadas."
const SALA_DOCUMENTOS_DEL_MOSTRADOR := "Documentos del mostrador"
const SALA_HOJAS_DE_TURNOS_SIN_FIRMAR := "Hojas de turnos sin firmar. Todas dicen N01. En la última, la hora de salida está escrita dos veces, con letras distintas."
const SALA_VENTANA_AL_PASILLO := "Ventana al pasillo"
const SALA_PUERTA_AZUL := "Puerta azul"
const SALA_TABLON_DE_AVISOS := "Tablón de avisos"
const SALA_NORMAS_DE_SEGURIDAD_Y_AVISOS := "Normas de seguridad y avisos de personal, unos sobre otros. Hay una chincheta sola, sin nada que sujetar."
const SALA_HOJA_DE_TRASLADOS := "Hoja de traslados"
const SALA_HABITACION := "Habitación"
const SALA_PUERTA_MORADA := "Puerta morada"
const SALA_MONITOR_DE_PULSO := "Monitor de pulso"
const SALA_EL_MONITOR_MARCA_UN_PULSO := "El monitor marca un pulso. Va al ritmo de mi respiración."
const SALA_CAMILLA := "Camilla"
const SALA_LA_SABANA_ESTA_HUNDIDA_DONDE := "La sábana está hundida donde estuve. Las correas están sueltas."
const SALA_RELOJ := "Reloj"
const SALA_EL_RELOJ_MARCA_UNA_HORA := "El reloj marca una hora. No coincide con la del reloj de la oficina."
const SALA_LAMINA_DEL_CEREBRO := "Lámina del cerebro"
const SALA_UNA_LAMINA_DE_ANATOMIA_DEL := "Una lámina de anatomía del cerebro, con anotaciones que no consigo leer. Alguien ha rodeado una zona con tinta."
const SALA_FICHA_CLINICA := "Ficha clínica"
const SALA_ESTANTERIA := "Estantería"
const SALA_GOTERO := "Gotero"
const SALA_LA_BOLSA_ESTA_VACIA_EL := "La bolsa está vacía. El tubo cuelga sin aguja."
const SALA_PASILLO_ALTERADO := "Pasillo alterado"
const SALA_EL_CRISTAL_DE_LA_OFICINA := "El cristal de la oficina, no logro ver nada, pero no dejo de sentirme observada."
const SALA_HUELLAS := "Huellas"
const SALA_HUELLAS_EN_EL_SUELO_YA := "Huellas en el suelo, ya marcadas. Todas llevan a la puerta azul. No sé decir si son mías."

# --- EVENTO ---
const EVENTO_ALGO_NO_CUADRA_EN_EL := "Algo no cuadra en el laboratorio. Las figuras del cuadro ya no están como las dejé."
const EVENTO_HAY_ALGO_DISTINTO_EN_EL := "Hay algo distinto en el laboratorio, y viene del cuadro."
const EVENTO_EL_LABORATORIO_ESTA_MAS_FRIO := "El laboratorio está más frío. Y el cuadro, distinto."
const EVENTO_EL_LABORATORIO_ESTA_IGUAL_QUE := "El laboratorio está igual que siempre."
const EVENTO_NADA_HA_CAMBIADO_EN_EL := "Nada ha cambiado en el laboratorio."
const EVENTO_EL_CUADRO_ESTA_COMO_SIEMPRE := "El cuadro está como siempre, en el laboratorio."
const EVENTO_ANOMALIA_VISUAL_CAM_1_LABORATORIO := "Anomalía visual · CAM 1 (Laboratorio)"
const EVENTO_ANOMALIA_VISUAL_CAM_2_PASILLO := "Anomalía visual · CAM 2 (Pasillo)"
const EVENTO_ANOMALIA_DE_AUDIO_CAM_3 := "Anomalía de audio · CAM 3 (sin señal)"
const EVENTO_SE_HA_IDO_LA_LUZ := "Se ha ido la luz."
const EVENTO_LA_SILUETA_CRUZO_EL_CRISTAL := "La silueta cruzó el cristal. Esta vez no me alcanzó."
const EVENTO_LA_SILUETA_CRUZO_EL_CRISTAL_2 := "La silueta cruzó el cristal. Algo me atravesó."
const EVENTO_LAS_LUCES_DE_VIGILANCIA_PARPADEAN := "Las luces de Vigilancia parpadean. No hay forma de evitarlo."
const EVENTO_LA_CAMARA_3_SIGUE_SIN := "La cámara 3 sigue sin señal, pero el altavoz susurra."
const EVENTO_EL_TERMINAL_HA_REGISTRADO_UNA := "El terminal ha registrado una señal."
const EVENTO_LA_CAMARA_3_EMITE_PITIDOS := "La cámara 3 emite pitidos."
const EVENTO_HE_CONTADO_LOS_PITIDOS := "He contado los pitidos."
const EVENTO_ANOMALIA_REGISTRADA_EL_TERMINAL_DEL := "Anomalía registrada. El terminal del laboratorio no esperaba ese dato."
const EVENTO_ANOMALIA_REGISTRADA_ESO_ERA_REAL := "Anomalía registrada. Eso era real."
const EVENTO_ERA_REAL_EN_EL_CUADRO := "Era real. En el cuadro del laboratorio se quedan así: cinco caídas y una de pie."
const EVENTO_ERA_REAL_LO_DEL_PASILLO := "Era real. Lo del pasillo se queda."
const EVENTO_ERA_REAL_EL_SUSURRO_DE := "Era real. El susurro de la cámara 3 se queda."
const EVENTO_FALSA_ALARMA_EN_EL_CUADRO := "Falsa alarma: en el cuadro las seis figuras siguen posando."
const EVENTO_FALSA_ALARMA_EL_PASILLO_ESTABA := "Falsa alarma: el pasillo estaba igual."
const EVENTO_FALSA_ALARMA_NO_HABIA_NINGUN := "Falsa alarma: no había ningún susurro."
const EVENTO_FALSA_ALARMA := "Falsa alarma."
const EVENTO_PASILLO_COMPROBADO_ALGO_HA_CAMBIADO := "Pasillo comprobado: algo ha cambiado."
const EVENTO_ALGO_HA_CAMBIADO_EN_EL := "Algo ha cambiado en el pasillo. Las paredes ya no son las mismas."
const EVENTO_PASILLO_COMPROBADO_ESTA_IGUAL := "Pasillo comprobado: está igual."
const EVENTO_EL_PASILLO_ESTA_IGUAL_QUE := "El pasillo está igual que siempre."
const EVENTO_LO_DEL_PASILLO_SIGUE_AHI := "Lo del pasillo sigue ahí."
const EVENTO_AQUI_NO_PASA_NADA_FALTA := "Aquí no pasa nada. Falta pedir el último dato al terminal."
const EVENTO_OFICINA_COMPROBADA_SE_OYE_UN := "Oficina comprobada: se oye un susurro al otro lado del cristal."
const EVENTO_UN_SUSURRO_ATRAVIESA_EL_CRISTAL := "Un susurro atraviesa el cristal."
const EVENTO_OFICINA_COMPROBADA_SILENCIO := "Oficina comprobada: silencio."
const EVENTO_LA_OFICINA_ESTA_EN_SILENCIO := "La oficina está en silencio."
const EVENTO_EL_SUSURRO_SIGUE_AHI_MUY := "El susurro sigue ahí, muy bajo."
const EVENTO_LO_DEL_LABORATORIO_SIGUE_AHI := "Lo del laboratorio sigue ahí."
const EVENTO_LABORATORIO_COMPROBADO_YA_NO_POSAN := "Laboratorio comprobado: ya no posan, cinco están caídas y una sigue de pie."
const EVENTO_LABORATORIO_COMPROBADO_LAS_SEIS_FIGURAS := "Laboratorio comprobado: las seis figuras siguen posando."
const EVENTO_APARTE_LA_VISTA_LA_SILUETA := "Aparté la vista. La silueta ya no está en la ventana."
const EVENTO_PASO_DE_LARGO := "Pasó de largo."
const EVENTO_LA_SOMBRA_ME_ATRAVIESA := "La sombra me atraviesa."

# --- ESC ---
const ESC_SIN_CORRIENTE_EL_EQUIPO_NO := "Sin corriente. El equipo no responde."
const ESC_EL_CUADRO_HA_CAMBIADO_YA := "El cuadro ha cambiado. Ya no posan: cinco están caídas y una sigue de pie."
const ESC_UN_CUADRO_SEIS_PERSONAS_POSANDO := "Un cuadro: seis personas posando en un laboratorio antiguo."
const ESC_SIN_SENAL := "SIN SEÑAL"
const ESC_RECUERDO_HABER_ESTADO_AHI_EN := "Recuerdo haber estado ahí en algún momento."
const ESC_UNA_CIUDAD_ENTRE_LA_NIEBLA := "Una ciudad entre la niebla. Me suena, pero no sé de qué."
const ESC_MI_LIBRETA_NO_SE_QUE := "Mi libreta. No sé qué hace aquí."
const ESC_ESTA_ES_MI_LIBRETA := "Esta es mi libreta..."
const ESC_PARECE_ESTAR_BLOQUEADA_NO_HAY := "Parece estar bloqueada. No hay forma de abrirla. Puedo sentir cómo pasa una corriente de aire entre las juntas."
const ESC_LA_PUERTA_DE_LA_HABITACION := "La puerta de la habitación se ha bloqueado."

# --- PANEL ---
const PANEL_ORDENADOR_DE_LA_RECEPCION := "Ordenador de la recepción"
const PANEL_INICIAR_SESION := "Iniciar sesión"
const PANEL_PUERTA_DE_VIGILANCIA := "Puerta de Vigilancia"
const PANEL_BORRAR := "Borrar"
const PANEL_HOJA_BAJO_EL_MONITOR := "Hoja bajo el monitor"

# --- TERMINAL ---
const TERMINAL_GLIFO_INCORRECTO_SECUENCIA_REINICIADA_BLOQUEADO := "GLIFO INCORRECTO · SECUENCIA REINICIADA · BLOQUEADO (%d)"
const TERMINAL_TERMINAL_LABORATORIO := "Terminal · Laboratorio"
const TERMINAL_CORMANT_MEDICAL_SYSTEMS_TERMINAL_L := "CORMANT MEDICAL SYSTEMS · TERMINAL L-04"
const TERMINAL_ACCESO_TECNICO_N01 := "ACCESO: TECNICO_N01"
const TERMINAL_ARCHIVOS_SECUENCIA_DE_ACCESO := "ARCHIVOS · SECUENCIA DE ACCESO"
const TERMINAL_CADA_GLIFO_SE_SOLICITA_SE := "Cada glifo se solicita, se busca por el edificio y se confirma, de izquierda a derecha."
const TERMINAL_BLOQUEADO := "BLOQUEADO"
const TERMINAL_CONFIRMADO := "✓ CONFIRMADO"
const TERMINAL_CONFIRMAR := "CONFIRMAR"
const TERMINAL_EN_ESPERA := "EN ESPERA"
const TERMINAL_SOLICITAR := "SOLICITAR"
const TERMINAL_GLIFO_INCORRECTO := "GLIFO INCORRECTO"
const TERMINAL_GLIFO_SOLICITADO := "GLIFO SOLICITADO · "
const TERMINAL_ACCESO_CONCEDIDO := "ACCESO CONCEDIDO\n"
const TERMINAL_GLIFO_CONFIRMADO := "GLIFO CONFIRMADO\n"
const TERMINAL_LA_SENAL_HA_CAMBIADO := "\nLA SEÑAL HA CAMBIADO."

# --- PANEL ---
const PANEL_VENTANA_RECEPCION := "Ventana · recepción"
const PANEL_VENTANA_PASILLO := "Ventana · pasillo"
const PANEL_PASILLO_SECRETO := "[Pasillo secreto]"

# --- MENU ---
const MENU_NUEVA_PARTIDA_MAS := "Nueva partida +"
const MENU_NUEVA_PARTIDA := "Nueva partida"
const MENU_OPCIONES := "Opciones"
const MENU_SALIR := "Salir"
const MENU_VOLVER := "Volver"
const MENU_BORRAR_DATOS := "Borrar datos"
const MENU_SEGURO_QUE_QUIERES_BORRAR_TODOS := "¿Seguro que quieres borrar todos los datos?\nSe perderá todo el progreso: modos, estrellas y partida guía. No se puede deshacer."
const MENU_SI_BORRAR := "Sí, borrar"
const MENU_NO := "No"

# --- FINAL ---
const FINAL_CERRAR_LA_HOJA := "Cerrar la hoja"
const FINAL_CONTINUAR := "Continuar"

# --- UI ---
const UI_CERRAR := "Cerrar"
const UI_DESCARTAR := "DESCARTAR"
const UI_REPORTAR := "REPORTAR"
const UI_OTRA_SENAL := "OTRA SEÑAL"
const UI_DESCARTAR_LA_SENAL_NO_ERA := "Descartar la señal: no era real"
const UI_REPORTAR_LA_SENAL_ES_UNA := "Reportar la señal: es una anomalía"
const UI_CAMBIAR_A_OTRA_SENAL_ACTIVA := "Cambiar a otra señal activa"
const UI_OCULTARSE_MANTENER := "OCULTARSE\n(mantener)"
const UI_ALGO_SE_ACERCA := "ALGO SE ACERCA"
const UI_PAUSA := "PAUSA"
const UI_VOLVER_AL_MENU := "Volver al menú"
const UI_PAUSADAS_SIN_SORTEO_NI_ANOMALIAS := "PAUSADAS: sin sorteo ni anomalías (H para reanudar)"
const UI_OBJETIVOS := "OBJETIVOS"
const UI_ABRIR_EL_TERMINAL_DEL_LABORATORIO := "Abrir el terminal del laboratorio con los 5 glifos."
const UI_AHORA := "Ahora: "
const UI_GLIFOS := "GLIFOS"
const UI_BLOQUEADO := "bloqueado"
const UI_CONFIRMADO := "confirmado"
const UI_POR_INTRODUCIR_EN_EL_TERMINAL := "por introducir en el terminal"
const UI_LOS_DIBUJOS_NO_SE_ANOTAN := "Los dibujos no se anotan solos."
const UI_ENCONTRAR_EL_PIN_DE_LA := "encontrar el PIN de la puerta de Vigilancia (el ordenador de la recepción)."
const UI_EL_TERMINAL_ESTA_ABIERTO := "El terminal está abierto."
const UI_SIN_ENERGIA := "SIN ENERGÍA"
const UI_ESTO_SE_DECIDE_DESDE_VIGILANCIA := "Esto se decide desde Vigilancia."
const UI_TERMINAL_BLOQUEADO := "TERMINAL BLOQUEADO"
const UI_CAM1_CUADRO := "CAM1 cuadro"
const UI_CAM2_MANCHA := "CAM2 mancha"
const UI_CAM3_SUSURRO := "CAM3 susurro"
const UI_ERROR_0XE5_SISTEMA_CAIDO := "ERROR 0xE5\nSISTEMA CAÍDO\n▒▒▒▒▒▒▒▒"
const UI_CAM3_PITIDOS_S := "CAM3 pitidos %ds"
const UI_PARPADEO_PEND := "Parpadeo pend."
const UI_OFICINA_VIENTO := "Oficina viento"
const UI_DATO_VISIBLE_S := "Dato visible %s %ds"
const UI_SIN_ACTIVIDAD := "Sin actividad"

# --- MODO ---
const MODO_OBSERVACION := "Observación"
const MODO_VIGILANCIA_ESTRICTA := "Vigilancia estricta"
const MODO_SESION_ROJA := "Sesión roja"

# --- GLIFO ---
const GLIFO_OFIUCO := "Ofiuco"
const GLIFO_LIRA := "Lira"
const GLIFO_ORION := "Orión"
const GLIFO_GEMINIS := "Géminis"
const GLIFO_ANDROMEDA := "Andrómeda"
const GLIFO_CRUZ_DEL_SUR := "Cruz del Sur"
const GLIFO_OFIUCO_CURABA_TANTO_QUE_DEVOLVIO := "OFIUCO · «Curaba tanto que devolvió a los muertos. Lo fulminaron por alterar el final de las cosas.»"
const GLIFO_LIRA_BAJO_A_BUSCAR_A := "LIRA · «Bajó a buscar a quien amaba. Miró atrás antes de salir.»"
const GLIFO_ORION_PRESUMIO_DE_NO_TEMER := "ORIÓN · «Presumió de no temer a ninguna criatura. Lo derribó la más pequeña.»"
const GLIFO_GEMINIS_UNO_MORTAL_Y_OTRO := "GÉMINIS · «Uno mortal y otro no. Compartieron lo que quedaba.»"
const GLIFO_ANDROMEDA_ENCADENADA_A_LA_ROCA := "ANDRÓMEDA · «Encadenada a la roca por la soberbia de otros. Esperó a que alguien la viera.»"
