class_name DatosSalas
## Definición de cada sala: color provisional, zonas clicables (hotspots) y posición de Alicia.
## Coordenadas en un lienzo de 1280x720. Cuando existan los fondos reales
## (assets/fondos/<id>.png) las zonas pasan a ser invisibles automáticamente.

const ROJO := Color(0.8, 0.15, 0.15, 0.45)
const MARRON := Color(0.45, 0.28, 0.12, 0.45)
const AZUL := Color(0.15, 0.3, 0.85, 0.45)
const MORADO := Color(0.55, 0.15, 0.65, 0.45)
const OBJETO := Color(0.95, 0.9, 0.35, 0.25)
const VOLVER := Color(0.9, 0.9, 0.9, 0.2)


## Zona clicable: el polígono sale de ZonasFondos (escrito a mano sobre los fondos).
static func _h(sala: String, id: String, etiqueta: String, accion: String, valor: String, color: Color, zona := "") -> Dictionary:
	var nombre_zona := zona if zona != "" else id
	return {
		"id": id, "poly": ZonasFondos.poligono(sala, nombre_zona), "rect": ZonasFondos.rect(sala, nombre_zona),
		"etiqueta": etiqueta, "accion": accion, "valor": valor, "color": color,
	}


## Marca una zona que solo existe con la vista normal (no con el fondo macabro): las ayudas ocultas del cuadro y la libreta.
static func _normal(h: Dictionary) -> Dictionary:
	h["solo_normal"] = true
	return h


## Sala a la que lleva el botón «Volver» de la barra inferior ("" = no hay vuelta atrás: habitación y pasillo alterado).
## En la recepción, «Volver» es darse la vuelta hacia la puerta de entrada (recepcion_reverso); ya no hay recuadro en pantalla.
const VOLVER_A := {
	"recepcion": "recepcion_reverso",
	"recepcion_reverso": "recepcion",
	"pasillo": "recepcion",
	"vigilancia": "pasillo",
	"laboratorio": "pasillo",
	"oficina": "laboratorio",
}


static func volver_a(sala: String) -> String:
	return VOLVER_A.get(sala, "")


## Salas donde «Volver» no lleva a ningún sitio y avisa de que la puerta está bloqueada (solo se avanza).
const VOLVER_BLOQUEADO := ["pasillo_alterado"]


static func volver_bloqueado(sala: String) -> bool:
	return sala in VOLVER_BLOQUEADO


static func nombre(id: String) -> String:
	return obtener(id).get("nombre", id)


static func obtener(id: String) -> Dictionary:
	match id:
		"recepcion":
			return {
				"nombre": Textos.SALA_RECEPCION,
				"color": Color(0.16, 0.19, 0.22),
				"musica": "ambiente_recepcion",
				"hotspots": [
					_h("recepcion", "letrero", Textos.SALA_LETRERO_CORMANT, "texto",
						Textos.SALA_EL_LETRERO_ESTA_SOBRE_UN, OBJETO),
					_h("recepcion", "puerta_pasillo", Textos.SALA_PASILLO, "ir", "pasillo", ROJO),
					_h("recepcion", "puerta_izq", Textos.SALA_PUERTA_CERRADA, "texto",
						Textos.SALA_CERRADA_CON_LLAVE_OIGO_UNA, MARRON),
					_h("recepcion", "puerta_der", Textos.SALA_PUERTA_CERRADA, "texto",
						Textos.SALA_UN_TECLADO_DE_ACCESO_PARPADEA, MARRON),
					_h("recepcion", "pc1", Textos.SALA_ORDENADOR_1, "funcion", "pc_correo", OBJETO),
					_h("recepcion", "pc2", Textos.SALA_ORDENADOR_2, "funcion", "pc_senal", OBJETO),
				],
			}
		"recepcion_reverso":
			return {
				"nombre": Textos.SALA_RECEPCION_ENTRADA,
				"fondo": "recepcion",
				"color": Color(0.17, 0.2, 0.21),
				"hotspots": [
					_h("recepcion_reverso", "puerta_entrada", Textos.SALA_PUERTA_DE_ENTRADA, "texto",
						Textos.SALA_CERRADA_NO_RECUERDO_HABERLA_CRUZADO, MARRON),
					_normal(_h("recepcion_reverso", "libreta", Textos.SALA_LIBRETA, "funcion", "ayuda_libreta", OBJETO)),
				],
			}
		"pasillo":
			return {
				"nombre": Textos.SALA_PASILLO,
				"color": Color(0.14, 0.15, 0.17),
				"musica": "ambiente_pasillo",
				"hotspots": [
					_h("pasillo", "puerta_bloq1", Textos.SALA_PUERTA_CERRADA, "texto",
						Textos.SALA_EL_CRISTAL_ESTA_EMPANADO_POR, MARRON),
					_h("pasillo", "puerta_vigilancia", Textos.SALA_VIGILANCIA, "ir", "vigilancia", ROJO),
					_h("pasillo", "puerta_bloq2", Textos.SALA_PUERTA_CERRADA, "texto",
						Textos.SALA_CERRADA_JUNTO_A_ELLA_HAY, MARRON),
					_h("pasillo", "puerta_lab", Textos.SALA_LABORATORIO, "ir", "laboratorio", ROJO),
					_normal(_h("pasillo", "cuadro_pasillo", Textos.SALA_CUADRO, "funcion", "ayuda_cuadro", OBJETO)),
				],
			}
		"vigilancia":
			return {
				"nombre": Textos.SALA_VIGILANCIA,
				"color": Color(0.12, 0.13, 0.15),
				"musica": "ambiente_vigilancia",
				"alicia": ZonasFondos.ALICIA["vigilancia"],
				"hotspots": [
					_h("vigilancia", "monitores", Textos.SALA_TERMINAL_DE_VIGILANCIA, "panel", "camaras", OBJETO),
					_h("vigilancia", "cuaderno", Textos.SALA_NOTAS_DE_TURNO, "panel", "cuaderno", OBJETO),
					_h("vigilancia", "archivero", Textos.SALA_ARCHIVERO, "funcion", "archivero", OBJETO),
					_h("vigilancia", "ventana", Textos.SALA_VENTANA, "panel", "ventana", OBJETO),
					_h("vigilancia", "puerta_pasillo", Textos.SALA_PASILLO, "ir", "pasillo", ROJO),
				],
			}
		"laboratorio":
			return {
				"nombre": Textos.SALA_LABORATORIO,
				"color": Color(0.13, 0.17, 0.15),
				"musica": "ambiente_laboratorio",
				"alicia": ZonasFondos.ALICIA["laboratorio"],
				"hotspots": [
					_h("laboratorio", "terminal", Textos.SALA_TERMINAL, "panel", "terminal_lab", OBJETO),
					_h("laboratorio", "cuadro", Textos.SALA_CUADRO, "funcion", "cuadro", OBJETO),
					_h("laboratorio", "frasco", Textos.SALA_TUBOS_DE_MUESTRA, "texto", Textos.SALA_OF_07_TIPO_GAMMA_EN, OBJETO),
					_h("laboratorio", "casco", Textos.SALA_INCUBADORA, "texto", Textos.CASCO, OBJETO),
					_h("laboratorio", "puerta_oficina", Textos.SALA_OFICINA, "ir", "oficina", ROJO),
					_h("laboratorio", "armario", Textos.SALA_ESTANTERIA_DE_MUESTRAS, "texto",
						Textos.SALA_MUESTRAS_CON_FECHAS_VARIAS_ETIQUETAS, OBJETO),
				],
			}
		"oficina":
			return {
				"nombre": Textos.SALA_OFICINA,
				"color": Color(0.2, 0.18, 0.14),
				"musica": "ambiente_oficina",
				"alicia": ZonasFondos.ALICIA["oficina"],
				"hotspots": [
					_h("oficina", "mostrador", Textos.SALA_DOCUMENTOS_DEL_MOSTRADOR, "texto", Textos.SALA_HOJAS_DE_TURNOS_SIN_FIRMAR, OBJETO),
					_h("oficina", "ventana_secreta", Textos.SALA_VENTANA_AL_PASILLO, "panel", "ventana_secreta", OBJETO),
					_h("oficina", "puerta_azul", Textos.SALA_PUERTA_AZUL, "funcion", "puerta_azul", AZUL),
					_h("oficina", "tablero", Textos.SALA_TABLON_DE_AVISOS, "texto",
						Textos.SALA_NORMAS_DE_SEGURIDAD_Y_AVISOS, OBJETO),
					_h("oficina", "expediente", Textos.SALA_HOJA_DE_TRASLADOS, "panel", "traslados", OBJETO),
				],
			}
		"habitacion_secreta":
			return {
				"nombre": Textos.SALA_HABITACION,
				"color": Color(0.22, 0.06, 0.06),
				"musica": "ambiente_habitacion",
				"hotspots": [
					_h("habitacion_secreta", "puerta_morada", Textos.SALA_PUERTA_MORADA, "ir", "pasillo_alterado", MORADO),
					_h("habitacion_secreta", "monitor_pulso", Textos.SALA_MONITOR_DE_PULSO, "texto",
						Textos.SALA_EL_MONITOR_MARCA_UN_PULSO, OBJETO),
					_h("habitacion_secreta", "camilla", Textos.SALA_CAMILLA, "texto",
						Textos.SALA_LA_SABANA_ESTA_HUNDIDA_DONDE, OBJETO),
					_h("habitacion_secreta", "reloj", Textos.SALA_RELOJ, "texto",
						Textos.SALA_EL_RELOJ_MARCA_UNA_HORA, OBJETO),
					_h("habitacion_secreta", "calendario", Textos.SALA_LAMINA_DEL_CEREBRO, "texto",
						Textos.SALA_UNA_LAMINA_DE_ANATOMIA_DEL, OBJETO),
					_h("habitacion_secreta", "ficha", Textos.SALA_FICHA_CLINICA, "panel", "ficha_14b", OBJETO),
					_h("habitacion_secreta", "mesita", Textos.SALA_ESTANTERIA, "funcion", "mesita", OBJETO),
					_h("habitacion_secreta", "gotero", Textos.SALA_GOTERO, "texto",
						Textos.SALA_LA_BOLSA_ESTA_VACIA_EL, OBJETO),
				],
			}
		"pasillo_alterado":
			return {
				"nombre": Textos.SALA_PASILLO_ALTERADO,
				"color": Color(0.12, 0.09, 0.09),
				"musica": "ambiente_pasillo_alterado",
				"hotspots": [
					_h("pasillo_alterado", "ventana", Textos.SALA_VENTANA, "texto",
						Textos.SALA_EL_CRISTAL_DE_LA_OFICINA, OBJETO),
					_h("pasillo_alterado", "huellas", Textos.SALA_HUELLAS, "texto",
						Textos.SALA_HUELLAS_EN_EL_SUELO_YA, OBJETO),
					_h("pasillo_alterado", "puerta_azul", Textos.SALA_PUERTA_AZUL, "ir", "oficina", AZUL),
				],
			}
	return {"nombre": id, "color": Color(0.1, 0.1, 0.1), "hotspots": []}
