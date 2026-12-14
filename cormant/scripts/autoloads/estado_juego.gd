extends Node

signal compatibilidad_cambiada(valor: float)
signal tramo_cambiado(tramo: int)
signal fragmento_obtenido(id: String)
signal fragmento_oculto(id: String)
signal glifos_cambiado
signal partida_nueva
signal detector_obtenido
signal ayudas_cambiadas
signal sangre_cambiada

const INICIO_TRAMOS := [45.0, 180.0, 360.0]
const ORDEN_FRAGMENTOS := ["mancha", "retrato", "sombra", "pitidos", "viento"]
const NUM_GLIFOS := 5
const VISIBLE_GLIFO := 30.0
const GLIFO_FIJO := "andromeda"
const GLIFO_GUIA := "ofiuco"
const GLIFO_GUIA_POS := 1
const MODOS := {
	1: {"nombre": Textos.MODO_OBSERVACION, "duracion_evento": 50.0, "max_activos": 2, "ventana_aviso": 8.0, "ocultarse": 5.0,
		"sombra": "suma", "suma_sombra": 20.0, "compat_inicial": 0.0, "compat_tras_morir": 60.0, "tramo_minimo": 0, "muertes_iniciales": 0, "parpadeo_penaliza": true, "parpadeo_factor": 1.0,
		"bloqueo_glifo": 30.0, "penaliza_glifo": 5.0, "entidad_fase": 1.25, "apagon_rondas": 3, "apagon_duracion": 5.0},
	2: {"nombre": Textos.MODO_VIGILANCIA_ESTRICTA, "duracion_evento": 35.0, "max_activos": 5, "ventana_aviso": 3.5, "ocultarse": 2.5,
		"sombra": "mata", "suma_sombra": 0.0, "compat_inicial": 0.0, "compat_tras_morir": 80.0, "tramo_minimo": 0, "muertes_iniciales": 0, "parpadeo_penaliza": true, "parpadeo_factor": 1.0,
		"bloqueo_glifo": 45.0, "penaliza_glifo": 5.0, "entidad_fase": 1.0, "apagon_rondas": 2, "apagon_duracion": 5.0},
	3: {"nombre": Textos.MODO_SESION_ROJA, "duracion_evento": 35.0, "max_activos": 5, "ventana_aviso": 3.0, "ocultarse": 1.0,
		"sombra": "pasos", "suma_sombra": 0.0, "compat_inicial": 99.0, "compat_tras_morir": 99.0, "tramo_minimo": 3, "muertes_iniciales": 1, "parpadeo_penaliza": false, "parpadeo_factor": 2.0,
		"bloqueo_glifo": 60.0, "penaliza_glifo": 0.0, "entidad_fase": 0.6667, "apagon_rondas": 1, "apagon_duracion": 2.5},
}
const SOMBRA_CADA := 4
const COMPATIBILIDAD_MAXIMA := 100.0
const SALA_INICIAL := "recepcion"
const ESTRELLAS := ["m1_bueno", "m1_malo", "m2_bueno", "m2_malo", "m3"]

var guia_activa := false
var guia_hecha := false

var compatibilidad := 0.0
var tiempo := 0.0
var tramo := 0
var jugando := false
var muertes := 0
var sala_actual := SALA_INICIAL
var visibles := {}
var glifos: Array[String] = []
var solicitados := 0
var confirmados := 0
var aciertos := 0
var falsas_alarmas := 0
var ignoradas := 0
var finalizada := false
var modo := 1
var modo_desbloqueado := 1
var desbloqueo_reciente := 0
var ruta_progreso := "user://progreso.cfg"
var estrellas: Array = []

var estrella_reciente := ""
var pin: Array[int] = []
var vigilancia_abierta := false
var tiene_tarjeta := false
var tiene_detector := false
var invulnerable := false
var ayuda_cuadro_usada := false
var ayuda_libreta_usada := false
var inmunidad := 0
var led_blanco := -1
var led_blanco_restante := 0.0
var muertes_previas := 0
var sangre_activa := false
var sesion_iniciada := false
var mensaje_sangre_visto := false
var palabra_cuadro_visible := false


static func modos_superados_de(ids: Array) -> int:
	var n := 0
	if ids.has("m1_bueno") or ids.has("m1_malo"):
		n += 1
	if ids.has("m2_bueno") or ids.has("m2_malo"):
		n += 1
	if ids.has("m3"):
		n += 1
	return n


func _ready() -> void:
	_registrar_acciones()
	cargar_progreso()
	nueva_partida()
	jugando = false


func _registrar_acciones() -> void:
	if InputMap.has_action("ocultarse"):
		return
	InputMap.add_action("ocultarse")
	for tecla in [KEY_SPACE, KEY_H]:
		var evento := InputEventKey.new()
		evento.keycode = tecla
		InputMap.action_add_event("ocultarse", evento)


func desactivar_trucos() -> void:
	invulnerable = false


func cfg(clave: String) -> Variant:
	return MODOS[modo][clave]


func _sortear_glifos(desde: int, guia: bool) -> void:
	var base: Array = Glifos.REALES.duplicate()
	if modo == 1:
		base.erase(GLIFO_FIJO)
	var libres: Array = []
	for g in base:
		if not glifos.slice(0, desde).has(g):
			libres.append(g)
	libres.shuffle()
	if guia and desde <= GLIFO_GUIA_POS:
		libres.erase(GLIFO_GUIA)
	for i in range(desde, NUM_GLIFOS):
		if modo == 1 and i == NUM_GLIFOS - 1:
			glifos[i] = GLIFO_FIJO
		elif guia and i == GLIFO_GUIA_POS:
			glifos[i] = GLIFO_GUIA
		else:
			glifos[i] = libres.pop_back()


func fin_guia_por_muerte() -> void:
	if not guia_activa:
		return
	guia_activa = false
	_sortear_glifos(solicitados, false)
	glifos_cambiado.emit()


func cargar_progreso() -> void:
	var f := ConfigFile.new()
	if f.load(ruta_progreso) == OK:
		guia_hecha = bool(f.get_value("progreso", "guia_hecha", false))
		modo_desbloqueado = clampi(int(f.get_value("progreso", "modo_desbloqueado", 1)), 1, MODOS.size())
		muertes_previas = maxi(int(f.get_value("progreso", "muertes_previas", 0)), 0)
		estrellas.clear()
		for id in f.get_value("progreso", "estrellas", []):
			if ESTRELLAS.has(str(id)) and not estrellas.has(str(id)):
				estrellas.append(str(id))


func borrar_progreso() -> void:
	modo_desbloqueado = 1
	guia_hecha = false
	estrellas.clear()
	muertes_previas = 0
	estrella_reciente = ""
	desbloqueo_reciente = 0
	if FileAccess.file_exists(ruta_progreso):
		DirAccess.remove_absolute(ruta_progreso)


func registrar_muerte_previa() -> void:
	muertes_previas += 1
	guardar_progreso()


func guardar_progreso() -> void:
	var f := ConfigFile.new()
	f.set_value("progreso", "modo_desbloqueado", modo_desbloqueado)
	f.set_value("progreso", "muertes_previas", muertes_previas)
	f.set_value("progreso", "guia_hecha", guia_hecha)
	f.set_value("progreso", "estrellas", estrellas)
	f.save(ruta_progreso)


func id_final() -> String:
	if modo >= MODOS.size():
		return "m%d" % modo
	return "m%d_%s" % [modo, "malo" if muertes > 0 else "bueno"]


func superar_modo() -> int:
	desbloqueo_reciente = 0
	var id := id_final()
	if not estrellas.has(id):
		estrellas.append(id)
		estrella_reciente = id
		guardar_progreso()
	if modo == modo_desbloqueado and modo < MODOS.size():
		modo_desbloqueado = modo + 1
		desbloqueo_reciente = modo_desbloqueado
		guardar_progreso()
	return desbloqueo_reciente


func trampa_superar_siguiente() -> int:
	var hecho := modos_superados_de(estrellas)
	if hecho >= MODOS.size():
		return 0
	var m := hecho + 1
	var ids: Array = ["m3"] if m >= MODOS.size() else ["m%d_bueno" % m, "m%d_malo" % m]
	desbloqueo_reciente = 0
	for id in ids:
		if not estrellas.has(id):
			estrellas.append(id)
			estrella_reciente = id
	if m < MODOS.size() and modo_desbloqueado < m + 1:
		modo_desbloqueado = m + 1
		desbloqueo_reciente = modo_desbloqueado
	guardar_progreso()
	return m


func sorteo_pin() -> void:
	var d4 := randi_range(2, 9)
	var d1 := randi_range(0, d4)
	var d2 := randi_range(0, d4 - d1)
	var d3 := d4 - d1 - d2
	var primeros: Array[int] = [d1, d2, d3]
	primeros.shuffle()
	pin = [primeros[0], primeros[1], primeros[2], d4]


func comprobar_pin(digitos: Array) -> bool:
	if digitos.size() != pin.size():
		return false
	for i in pin.size():
		if int(digitos[i]) != pin[i]:
			return false
	return true


func abrir_vigilancia() -> void:
	vigilancia_abierta = true


func obtener_tarjeta() -> void:
	tiene_tarjeta = true


func obtener_detector() -> void:
	if not tiene_detector:
		tiene_detector = true
		detector_obtenido.emit()


func nueva_partida() -> void:
	modo = clampi(modo, 1, modo_desbloqueado)
	compatibilidad = cfg("compat_inicial")
	tiempo = 0.0
	tramo = cfg("tramo_minimo")
	muertes = cfg("muertes_iniciales")
	desbloqueo_reciente = 0
	estrella_reciente = ""
	sala_actual = SALA_INICIAL
	visibles = {}
	solicitados = 0
	confirmados = 0
	aciertos = 0
	falsas_alarmas = 0
	ignoradas = 0
	finalizada = false
	ayuda_cuadro_usada = false
	ayuda_libreta_usada = false
	inmunidad = 0
	led_blanco = -1
	led_blanco_restante = 0.0
	sangre_activa = muertes_previas > 0
	mensaje_sangre_visto = false
	palabra_cuadro_visible = false
	tiene_detector = false
	tiene_tarjeta = false
	vigilancia_abierta = false
	sorteo_pin()
	sesion_iniciada = false
	guia_activa = modo == 1 and not guia_hecha
	if guia_activa:
		guia_hecha = true
		guardar_progreso()
	glifos.clear()
	glifos.resize(NUM_GLIFOS)
	_sortear_glifos(0, guia_activa)
	jugando = true
	partida_nueva.emit()
	if tramo > 0:
		tramo_cambiado.emit(tramo)


func _process(delta: float) -> void:
	if not jugando or not vigilancia_abierta:
		return
	tiempo += delta
	_actualizar_visibles(delta)
	var nuevo: int = cfg("tramo_minimo")
	for limite in INICIO_TRAMOS:
		if tiempo >= limite:
			nuevo = maxi(nuevo, INICIO_TRAMOS.find(limite) + 1)
	if nuevo != tramo:
		tramo = nuevo
		tramo_cambiado.emit(tramo)


func filtro_rojo() -> bool:
	return muertes > 0


func sumar_compatibilidad(cantidad: float, forzado := false) -> void:
	if invulnerable and cantidad > 0.0 and not forzado:
		return
	if cantidad > 0.0 and not forzado and absorber_golpe():
		return
	if cantidad > 0.0 and led_blanco >= 0:
		led_blanco_restante -= cantidad
		if led_blanco_restante <= 0.0:
			led_blanco = -1
			led_blanco_restante = 0.0
			ayudas_cambiadas.emit()
	compatibilidad = clampf(compatibilidad + cantidad, 0.0, 100.0)
	compatibilidad_cambiada.emit(compatibilidad)


func absorber_golpe() -> bool:
	if inmunidad <= 0:
		return false
	inmunidad -= 1
	ayudas_cambiadas.emit()
	return true


static func nivel_detector(c: float) -> int:
	if c < 1.0:
		return 0
	if c < 16.0:
		return 1
	if c < 30.0:
		return 2
	return clampi(int(floor(c / 10.0 + 0.0001)), 3, 9)


func usar_ayuda_cuadro() -> bool:
	if ayuda_cuadro_usada:
		return false
	ayuda_cuadro_usada = true
	inmunidad = 1 if modo >= MODOS.size() else 2
	ayudas_cambiadas.emit()
	return true


func usar_ayuda_libreta() -> float:
	if ayuda_libreta_usada:
		return 0.0
	ayuda_libreta_usada = true
	var quitar := 15.0 if modo >= MODOS.size() else 20.0
	var antes := compatibilidad
	fijar_compatibilidad(maxf(compatibilidad - quitar, 0.0))
	led_blanco_restante = antes - compatibilidad
	led_blanco = nivel_detector(compatibilidad) - 1 if led_blanco_restante > 0.0 else -1
	ayudas_cambiadas.emit()
	return led_blanco_restante


func fijar_compatibilidad(valor: float) -> void:
	compatibilidad = clampf(valor, 0.0, 100.0)
	compatibilidad_cambiada.emit(compatibilidad)


func glifo_de(id: String) -> String:
	return glifos[ORDEN_FRAGMENTOS.find(id)]


func armado(id: String) -> bool:
	return solicitados > confirmados and ORDEN_FRAGMENTOS.find(id) == confirmados


func reiniciar_terminal() -> void:
	confirmados = 0
	visibles = {}
	glifos_cambiado.emit()


func quinto_disponible() -> bool:
	return confirmados >= NUM_GLIFOS - 1 and not glifos_completos()


func silueta_solicitada() -> bool:
	return solicitados > ORDEN_FRAGMENTOS.find("sombra")


func silueta_en_rodaje() -> bool:
	return modo == 1 and muertes == 0 and not silueta_solicitada()


func puede_solicitar() -> bool:
	return solicitados == confirmados and solicitados < NUM_GLIFOS


func solicitar() -> bool:
	if not puede_solicitar():
		return false
	solicitados += 1
	glifos_cambiado.emit()
	if modo == 3 and solicitados >= 3 and not palabra_cuadro_visible:
		mensaje_sangre_visto = true
		palabra_cuadro_visible = true
		sangre_cambiada.emit()
	return true


func revelar(id: String) -> bool:
	if not armado(id):
		return false
	visibles[id] = VISIBLE_GLIFO
	fragmento_obtenido.emit(id)
	return true


func solicitado(id: String) -> bool:
	return solicitados > ORDEN_FRAGMENTOS.find(id)


func resortear_glifo(id: String) -> void:
	var i := ORDEN_FRAGMENTOS.find(id)
	var libres: Array = []
	for g in Glifos.PALETA:
		if g != glifos[i] and not glifos.has(g):
			libres.append(g)
	if libres.is_empty():
		for g in Glifos.PALETA:
			if g != glifos[i]:
				libres.append(g)
	glifos[i] = libres[randi() % libres.size()]
	visibles.erase(id)
	glifos_cambiado.emit()


func pista_pitidos() -> bool:
	return modo == 1 and solicitado("pitidos") and confirmados <= ORDEN_FRAGMENTOS.find("pitidos")


func glifo_visible(id: String) -> bool:
	return visibles.has(id)


func confirmar(indice: int, valor: String) -> bool:
	if indice != confirmados or indice >= solicitados or valor != glifos[indice]:
		return false
	confirmados += 1
	glifos_cambiado.emit()
	return true


func glifos_completos() -> bool:
	return confirmados >= NUM_GLIFOS


func _actualizar_visibles(delta: float) -> void:
	for id in visibles.keys():
		visibles[id] -= delta
		if visibles[id] <= 0.0:
			visibles.erase(id)
			fragmento_oculto.emit(id)


func tiempo_formateado() -> String:
	var total := int(tiempo)
	return "%02d:%02d" % [total / 60, total % 60]
