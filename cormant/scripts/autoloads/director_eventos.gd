extends Node

signal evento_iniciado(evento)
signal evento_terminado(evento, resultado: String)
signal terminal_bloqueado(segundos: float)
signal silueta_cambiada(visible: bool)
signal silueta_fase_cambiada(fase: int)
signal advertencia_iniciada
signal advertencia_terminada(sobrevivio: bool)
signal mensaje(texto: String)
signal jugador_muerto
signal ataque_sobrevivido
signal pitidos_cambiados(activo: bool)
signal parpadeo_cambiado(activo: bool)
signal apagon_cambiado(activo: bool)

const SEMILLA_FIJA := -1
const PROBABILIDAD_FALSO := 0.4
const MINIMO_ENTRE_EVENTOS := 4.0
const CAP_SIN_ANOMALIA := 15.0
const GRACIA_TRAS_ERROR := 10.0
const BLOQUEO_FALSA_ALARMA := 8.0
const PENALIZA_IGNORAR := 10.0
const PENALIZA_FALSA_ALARMA := 5.0
const ENTIDAD_REDUCCION := 0.08
const ENTIDAD_FACTOR_MIN := 0.65
const ENTIDAD_FASE_MIN := 0.4
const ENTIDAD_PENALIZA := 40.0
const ENTIDAD_PENALIZA_PREVIA := 20.0
const ENTIDAD_LENTITUD_PREVIA := 2.0
const RONDAS_SILUETA_PREVIA := 2
const ENTIDAD_PENALIZA_SALIR := 15.0
const PARPADEO_AMBIENTE_MIN := 25.0
const PARPADEO_AMBIENTE_MAX := 45.0
const DURACION_PARPADEO_AMBIENTE := 3.0
const UMBRAL_APAGON_FRECUENTE := 80.0
const APAGON_RETRASO_MIN := 1.0
const APAGON_RETRASO_MAX := 4.0
const APAGON_AVISO := 1.2
const MUSICA_MODO3_DB := -17.0
const ENTIDAD_DETENIDA := 1.4
const DURACION_PITIDOS := 30.0
const DURACION_PARPADEO := 3.5
const MINIMO_ENTRE_PARPADEOS := 45.0
const VISIBLE_GLIFO_RECEPCION := 30.0
const ESPERA_VIENTO := 40.0
const SOMBRA_SOLO_VIGILANCIA := false
const TRAMOS := [[0.0, 0.0], [10.0, 16.0], [7.0, 12.0], [5.0, 9.0]]
const UMBRAL_TONO := 30.0
const UMBRAL_ADVERTENCIA := 60.0
const UMBRAL_ALTO := 85.0
const OCULTARSE_NECESARIO := 5.0

const TIPOS := ["cuadro", "mancha", "voz", "pitidos", "silueta", "parpadeo"]
const LAB_ENTRADA_REAL := [Textos.EVENTO_ALGO_NO_CUADRA_EN_EL, Textos.EVENTO_HAY_ALGO_DISTINTO_EN_EL, Textos.EVENTO_EL_LABORATORIO_ESTA_MAS_FRIO]
const LAB_ENTRADA_FALSA := [Textos.EVENTO_EL_LABORATORIO_ESTA_IGUAL_QUE, Textos.EVENTO_NADA_HA_CAMBIADO_EN_EL, Textos.EVENTO_EL_CUADRO_ESTA_COMO_SIEMPRE]
const RECURRENTES := ["cuadro", "mancha"]
const DESCRIPCION := {
	"cuadro": Textos.EVENTO_ANOMALIA_VISUAL_CAM_1_LABORATORIO,
	"mancha": Textos.EVENTO_ANOMALIA_VISUAL_CAM_2_PASILLO,
	"voz": Textos.EVENTO_ANOMALIA_DE_AUDIO_CAM_3,
}
const FRAGMENTO_DE := {"cuadro": "retrato", "mancha": "mancha"}
const TIPO_DE_GLIFO := {"sombra": "silueta", "mancha": "mancha", "pitidos": "pitidos", "retrato": "cuadro"}

const SEGUNDOS_ESTATICA := 7.0

var rng := RandomNumberGenerator.new()
var eventos: Array = []
var bolsa: Array = []
var ultimo_tipo := ""
var fijas := {}
var gracia := 0.0
var bloqueo := 0.0
var desde_ultimo := 0.0
var proximo := -1.0
var rondas_sin_silueta := 0
var silueta_visible := false
var entidad_apariciones := 0
var entidad_fase := 0
var _silueta_restante := 0.0
var entidad_parpadeo := 0.0
var entidad_doble := false
var ventana_abierta := false
var ordenador_abierto := false
var glifo_recepcion := false
var glifo_restante := 0.0
var pitidos_glifo_falso := ""
var pitidos_escuchados := false
var viento_espera := 0.0
var viento_manchas_restante := 0.0
var bloqueo_lab := 0.0
var anomalias_desde_sombra := 0
var pitidos_restante := 0.0
var parpadeo_pendiente := false
var parpadeo_restante := 0.0
var apagon_restante := 0.0
var rondas_apagon := 0
var anomalias_ronda := 0
var tam_ronda := 0
var apagon_objetivo := 0
var apagon_aviso := 0.0
var _apagon_pendiente := false
var _hasta_apagon := -1.0
var parpadeo_ambiente := 0.0
var _hasta_parpadeo_ambiente := 0.0
var desde_parpadeo := 999.0

var advertencia_activa := false
var aviso_restante := 0.0
var ocultacion := 0.0
var entidades_pausadas := false:
	set(v):
		if v and not entidades_pausadas:
			_limpiar_anomalias_dev()
		entidades_pausadas = v
var manteniendo := false
var proximo_aviso := -1.0


func _ready() -> void:
	EstadoJuego.glifos_cambiado.connect(_priorizar)
	reiniciar()
	EstadoJuego.partida_nueva.connect(reiniciar)
	EstadoJuego.tramo_cambiado.connect(_al_cambiar_tramo)


func reiniciar() -> void:
	if SEMILLA_FIJA >= 0:
		rng.seed = SEMILLA_FIJA
	else:
		rng.randomize()
	eventos.clear()
	fijas = {}
	gracia = 0.0
	bloqueo = 0.0
	desde_ultimo = 0.0
	proximo = -1.0
	rondas_sin_silueta = 1
	silueta_visible = false
	entidad_apariciones = 0
	entidad_fase = 0
	_silueta_restante = 0.0
	entidad_parpadeo = 0.0
	entidad_doble = false
	ventana_abierta = false
	ordenador_abierto = false
	glifo_recepcion = false
	glifo_restante = 0.0
	pitidos_escuchados = false
	viento_espera = 0.0
	viento_manchas_restante = 0.0
	bloqueo_lab = 0.0
	anomalias_desde_sombra = 0
	pitidos_restante = 0.0
	parpadeo_pendiente = false
	parpadeo_restante = 0.0
	_reiniciar_apagon()
	parpadeo_ambiente = 0.0
	_hasta_parpadeo_ambiente = randf_range(PARPADEO_AMBIENTE_MIN, PARPADEO_AMBIENTE_MAX)
	desde_parpadeo = 999.0
	advertencia_activa = false
	ocultacion = 0.0
	manteniendo = false
	proximo_aviso = -1.0
	ultimo_tipo = ""
	bolsa = ["cuadro"]
	var resto := ["mancha", "voz", "pitidos", "parpadeo"]
	if not EstadoJuego.silueta_en_rodaje():
		resto.append("silueta")
	_barajar(resto)
	bolsa.append_array(resto)
	_reiniciar_apagon()
	_iniciar_ronda_apagon()
	Sonido.detener_todo()


func _barajar(lista: Array) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = lista[i]
		lista[i] = lista[j]
		lista[j] = tmp


func evento_de(tipo: String) -> Evento:
	for e in eventos:
		if e.tipo == tipo:
			return e
	return null


func invertido() -> bool:
	return EstadoJuego.modo == 3


func cuadro_con_anomalia() -> bool:
	if fijas.has("cuadro"):
		return true
	var e := evento_de("cuadro")
	return e != null and e.real


func cuadro_macabro() -> bool:
	return cuadro_con_anomalia() != invertido()


func cuadro_en_camara() -> bool:
	var senal := fijas.has("cuadro") or evento_de("cuadro") != null
	return senal != invertido()


func macabro(fondo: String) -> bool:
	var anomalia: bool
	match fondo:
		"laboratorio":
			anomalia = cuadro_con_anomalia()
		"recepcion", "recepcion_reverso", "ventana_recepcion":
			anomalia = silueta_visible
		"vigilancia":
			anomalia = parpadeo_restante > 0.0
		"oficina", "pasillo_secreto":
			anomalia = EstadoJuego.armado("viento")
		"pasillo":
			anomalia = mancha_visible()
		_:
			return false
	return anomalia != invertido()


func mancha_visible() -> bool:
	if fijas.has("mancha"):
		return true
	var e := evento_de("mancha")
	return e != null and e.real


func mancha_en_camara() -> bool:
	var senal := fijas.has("mancha") or evento_de("mancha") != null
	return senal != invertido()


func pitidos_activos() -> bool:
	return pitidos_restante > 0.0


func glifo_recepcion_visible() -> bool:
	return glifo_recepcion and glifo_restante > 0.0 and EstadoJuego.armado("sombra")


func pitidos_glifo() -> String:
	var real: String = EstadoJuego.glifo_de("pitidos")
	if EstadoJuego.solicitado("pitidos"):
		return real
	if pitidos_glifo_falso == real or pitidos_glifo_falso == "":
		pitidos_glifo_falso = _glifo_falso(real)
	return pitidos_glifo_falso


func pitidos_cantidad() -> int:
	return Glifos.estrellas(pitidos_glifo())


func _glifo_falso(real: String) -> String:
	var falsos: Array = Glifos.PALETA.duplicate()
	falsos.erase(real)
	return falsos[rng.randi() % falsos.size()]


func viento_activo() -> bool:
	return EstadoJuego.armado("viento") and viento_manchas_restante <= 0.0 and viento_espera <= 0.0


func manchas_viento_visibles() -> bool:
	return viento_manchas_restante > 0.0


func ver_manchas_viento() -> bool:
	if not viento_activo():
		return false
	viento_manchas_restante = EstadoJuego.VISIBLE_GLIFO
	return true


func glifo_erroneo(indice := -1) -> void:
	var penaliza: float = EstadoJuego.cfg("penaliza_glifo")
	if penaliza > 0.0:
		EstadoJuego.sumar_compatibilidad(penaliza)
	bloqueo_lab = EstadoJuego.cfg("bloqueo_glifo")
	EstadoJuego.reiniciar_terminal()
	if indice == EstadoJuego.ORDEN_FRAGMENTOS.find("pitidos"):
		EstadoJuego.resortear_glifo("pitidos")
		pitidos_escuchados = false
		pitidos_glifo_falso = ""
	Sonido.reproducir("error_terminal")


func terminal_lab_ocupado() -> bool:
	return bloqueo_lab > 0.0


func _activos_total() -> int:
	return eventos.size() + (1 if pitidos_activos() else 0) + (1 if silueta_visible else 0)


func terminal_ocupado() -> bool:
	return bloqueo > 0.0


func maximo_activos() -> int:
	return EstadoJuego.cfg("max_activos")


func duracion_evento() -> float:
	return EstadoJuego.cfg("duracion_evento")


func ventana_aviso() -> float:
	return EstadoJuego.cfg("ventana_aviso")


func ocultarse_necesario() -> float:
	return EstadoJuego.cfg("ocultarse")


func _process(delta: float) -> void:
	if not EstadoJuego.jugando:
		return
	if EstadoJuego.modo == 3:
		Sonido.bucle("musica_modo3", MUSICA_MODO3_DB)
	if entidades_pausadas:
		return
	if not EstadoJuego.vigilancia_abierta:
		_actualizar_parpadeo_ambiente(delta)
		return
	parpadeo_ambiente = 0.0
	_actualizar_apagon(delta)
	desde_ultimo += delta
	desde_parpadeo += delta
	gracia = maxf(0.0, gracia - delta)
	_actualizar_bloqueo(delta)
	_actualizar_viento(delta)
	_actualizar_glifo_recepcion(delta)
	if not entidades_pausadas:
		_actualizar_silueta(delta)
	_actualizar_pitidos(delta)
	_actualizar_parpadeo(delta)
	_actualizar_eventos(delta)
	_actualizar_generacion(delta)
	if not entidades_pausadas:
		_actualizar_entidad(delta)
	if EstadoJuego.compatibilidad >= EstadoJuego.COMPATIBILIDAD_MAXIMA:
		morir()


func _actualizar_parpadeo_ambiente(delta: float) -> void:
	if parpadeo_ambiente > 0.0:
		parpadeo_ambiente = maxf(0.0, parpadeo_ambiente - delta)
		return
	_hasta_parpadeo_ambiente -= delta
	if _hasta_parpadeo_ambiente <= 0.0:
		_hasta_parpadeo_ambiente = randf_range(PARPADEO_AMBIENTE_MIN, PARPADEO_AMBIENTE_MAX)
		parpadeo_ambiente = DURACION_PARPADEO_AMBIENTE
		Sonido.reproducir("estatica_breve", -10.0)


func apagon_activo() -> bool:
	return apagon_restante > 0.0


func rondas_para_apagon() -> int:
	if EstadoJuego.compatibilidad >= UMBRAL_APAGON_FRECUENTE:
		return 1
	return int(EstadoJuego.cfg("apagon_rondas"))


func _apagon_elegible() -> bool:
	return (EstadoJuego.compatibilidad >= UMBRAL_ADVERTENCIA or EstadoJuego.muertes >= 1) \
		and EstadoJuego.sala_actual != "habitacion_secreta"


func _limpiar_anomalias_dev() -> void:
	for e in eventos.duplicate():
		eventos.erase(e)
		evento_terminado.emit(e, "dev")
	_quitar_entidad()
	var habia_apagon := apagon_restante > 0.0
	apagon_restante = 0.0
	apagon_aviso = 0.0
	_apagon_pendiente = false
	_hasta_apagon = -1.0
	if habia_apagon:
		apagon_cambiado.emit(false)
	var habia_pitidos := pitidos_restante > 0.0
	pitidos_restante = 0.0
	if habia_pitidos:
		pitidos_cambiados.emit(false)
	viento_manchas_restante = 0.0
	var habia_parpadeo := parpadeo_restante > 0.0 or parpadeo_pendiente
	parpadeo_pendiente = false
	parpadeo_restante = 0.0
	parpadeo_ambiente = 0.0
	if habia_parpadeo:
		parpadeo_cambiado.emit(false)
	var habia_aviso := advertencia_activa
	advertencia_activa = false
	manteniendo = false
	if habia_aviso:
		advertencia_terminada.emit(false)
	Sonido.detener_bucle("entidad_acecho")


func _reiniciar_apagon() -> void:
	apagon_restante = 0.0
	apagon_aviso = 0.0
	_apagon_pendiente = false
	_hasta_apagon = -1.0
	apagon_objetivo = 0
	rondas_apagon = 0
	anomalias_ronda = 0
	tam_ronda = bolsa.size()


func _iniciar_ronda_apagon() -> void:
	tam_ronda = bolsa.size()
	anomalias_ronda = 0
	apagon_objetivo = 0
	if _apagon_elegible():
		rondas_apagon += 1
		_armar_apagon()


func _armar_apagon() -> void:
	if apagon_objetivo > 0 or _apagon_pendiente or rondas_apagon < rondas_para_apagon():
		return
	var primera := anomalias_ronda + 1
	if primera > tam_ronda:
		return
	apagon_objetivo = rng.randi_range(primera, maxi(primera, tam_ronda - 1))


func _actualizar_apagon(delta: float) -> void:
	if apagon_restante > 0.0:
		apagon_restante -= delta
		if apagon_restante <= 0.0:
			apagon_restante = 0.0
			Sonido.reproducir("apagon_fin")
			apagon_cambiado.emit(false)
		return
	if apagon_aviso > 0.0:
		apagon_aviso -= delta
		if apagon_aviso <= 0.0:
			apagon_aviso = 0.0
			iniciar_apagon()
		return
	if not _apagon_elegible():
		_apagon_pendiente = false
		apagon_objetivo = 0
		rondas_apagon = 0
		return
	_armar_apagon()
	if not _apagon_pendiente:
		return
	_hasta_apagon = maxf(_hasta_apagon - delta, 0.0)
	if _hasta_apagon <= 0.0 and not silueta_visible:
		_apagon_pendiente = false
		apagon_aviso = APAGON_AVISO
		Sonido.reproducir("estatica_breve", -8.0)


func _anomalia_sacada() -> void:
	anomalias_ronda += 1
	if apagon_objetivo > 0 and anomalias_ronda >= apagon_objetivo:
		apagon_objetivo = 0
		rondas_apagon = 0
		_apagon_pendiente = true
		_hasta_apagon = rng.randf_range(APAGON_RETRASO_MIN, APAGON_RETRASO_MAX)


func iniciar_apagon() -> void:
	apagon_restante = float(EstadoJuego.cfg("apagon_duracion"))
	apagon_aviso = 0.0
	Sonido.reproducir("apagon_inicio")
	mensaje.emit(Textos.EVENTO_SE_HA_IDO_LA_LUZ)
	apagon_cambiado.emit(true)


func _actualizar_bloqueo(delta: float) -> void:
	if bloqueo > 0.0:
		bloqueo = maxf(0.0, bloqueo - delta)
	if bloqueo_lab > 0.0:
		bloqueo_lab = maxf(0.0, bloqueo_lab - delta)


func _actualizar_viento(delta: float) -> void:
	if viento_manchas_restante > 0.0:
		viento_manchas_restante -= delta
		if viento_manchas_restante <= 0.0:
			viento_manchas_restante = 0.0
			viento_espera = ESPERA_VIENTO
	elif viento_espera > 0.0:
		viento_espera = maxf(0.0, viento_espera - delta)


func _actualizar_glifo_recepcion(delta: float) -> void:
	if glifo_restante > 0.0:
		glifo_restante -= delta
		if glifo_restante <= 0.0:
			glifo_restante = 0.0
			glifo_recepcion = false


func _actualizar_silueta(delta: float) -> void:
	if not silueta_visible:
		return
	if entidad_parpadeo > 0.0:
		entidad_parpadeo -= delta
		if entidad_parpadeo <= 0.0:
			entidad_parpadeo = 0.0
			_quitar_entidad()
		return
	if ventana_abierta or ordenador_abierto:
		return
	_silueta_restante -= delta
	if _silueta_restante > 0.0:
		return
	if entidad_fase < 3:
		entidad_fase += 1
		_silueta_restante = duracion_fase_entidad()
		silueta_fase_cambiada.emit(entidad_fase)
		return
	_castigo_entidad()


func _quitar_entidad() -> void:
	silueta_visible = false
	entidad_fase = 0
	entidad_parpadeo = 0.0
	Sonido.detener_bucle("entidad_acecho")
	silueta_cambiada.emit(false)


func detener_entidad() -> void:
	if not silueta_visible or entidad_parpadeo > 0.0:
		return
	entidad_parpadeo = ENTIDAD_DETENIDA
	Sonido.detener_bucle("entidad_acecho")
	Sonido.reproducir("estatica_breve")
	if EstadoJuego.armado("sombra"):
		glifo_recepcion = true
		glifo_restante = VISIBLE_GLIFO_RECEPCION


func _castigo_entidad() -> void:
	_quitar_entidad()
	Sonido.reproducir("golpe_grave")
	if EstadoJuego.muertes > 0:
		if EstadoJuego.absorber_golpe():
			mensaje.emit(Textos.EVENTO_LA_SILUETA_CRUZO_EL_CRISTAL)
		else:
			morir()
	else:
		EstadoJuego.sumar_compatibilidad(ENTIDAD_PENALIZA_PREVIA if EstadoJuego.silueta_en_rodaje() else ENTIDAD_PENALIZA)
		mensaje.emit(Textos.EVENTO_LA_SILUETA_CRUZO_EL_CRISTAL_2)
	_ataque_sobrevivido()


func _ataque_sobrevivido() -> void:
	if EstadoJuego.jugando:
		ataque_sobrevivido.emit()


func _actualizar_pitidos(delta: float) -> void:
	if pitidos_restante > 0.0:
		pitidos_restante -= delta
		if pitidos_restante <= 0.0:
			pitidos_restante = 0.0
			pitidos_cambiados.emit(false)


func _actualizar_parpadeo(delta: float) -> void:
	if parpadeo_pendiente and EstadoJuego.sala_actual == "vigilancia":
		parpadeo_pendiente = false
		parpadeo_restante = DURACION_PARPADEO * EstadoJuego.cfg("parpadeo_factor")
		desde_parpadeo = 0.0
		EstadoJuego.ignoradas += 1
		if EstadoJuego.cfg("parpadeo_penaliza"):
			EstadoJuego.sumar_compatibilidad(PENALIZA_IGNORAR)
		Sonido.reproducir("golpe_grave")
		Sonido.reproducir("estatica_breve")
		mensaje.emit(Textos.EVENTO_LAS_LUCES_DE_VIGILANCIA_PARPADEAN)
		parpadeo_cambiado.emit(true)
	if parpadeo_restante > 0.0:
		parpadeo_restante -= delta
		if parpadeo_restante <= 0.0:
			parpadeo_restante = 0.0
			parpadeo_cambiado.emit(false)


func _actualizar_eventos(delta: float) -> void:
	for e in eventos.duplicate():
		e.restante -= delta
		if e.restante <= 0.0:
			_resolver(e, "expirado")


func _al_cambiar_tramo(tramo: int) -> void:
	if tramo == 1:
		proximo = 8.0
		desde_ultimo = 0.0
	Sonido.detener_bucle("ambiente_tramo_%d" % (tramo - 1))
	if tramo > 0:
		Sonido.bucle("ambiente_tramo_%d" % tramo)


func _actualizar_generacion(delta: float) -> void:
	if EstadoJuego.tramo == 0 or advertencia_activa or gracia > 0.0:
		return
	if proximo < 0.0:
		proximo = _intervalo()
	proximo -= delta
	if desde_ultimo >= CAP_SIN_ANOMALIA:
		_forzar_anomalia()
		return
	if proximo > 0.0:
		return
	if desde_ultimo < MINIMO_ENTRE_EVENTOS or _activos_total() >= maximo_activos():
		proximo = 1.0
		return
	var tipo := _elegir_tipo(true)
	if tipo == "" and not bolsa.is_empty():
		_rellenar_bolsa()
		tipo = _elegir_tipo(true)
	if tipo == "":
		proximo = 5.0
		return
	_crear(tipo)
	proximo = _intervalo()


func _forzar_anomalia() -> void:
	var tipo := _elegir_tipo(true)
	if tipo == "":
		_rellenar_bolsa()
		tipo = _elegir_tipo(true)
	if tipo == "":
		tipo = "parpadeo"
	_crear(tipo)
	proximo = _intervalo()


func _intervalo() -> float:
	var t: Array = TRAMOS[EstadoJuego.tramo]
	return rng.randf_range(t[0], t[1])


func _priorizar() -> void:
	if not EstadoJuego.jugando or EstadoJuego.solicitados <= EstadoJuego.confirmados:
		return
	var id: String = EstadoJuego.ORDEN_FRAGMENTOS[EstadoJuego.confirmados]
	if not TIPO_DE_GLIFO.has(id):
		return
	var t: String = TIPO_DE_GLIFO[id]
	var i := bolsa.find(t)
	if i == -1 and t == "silueta" and not silueta_visible:
		bolsa.insert(mini(rng.randi_range(1, 2), bolsa.size()), t)
		return
	if i == -1 or bolsa.size() < 2 or (i >= 1 and i <= 2):
		return
	bolsa.remove_at(i)
	bolsa.insert(mini(rng.randi_range(1, 2), bolsa.size()), t)


func _rellenar_bolsa() -> void:
	bolsa = []
	var silueta_ronda := true
	if EstadoJuego.silueta_en_rodaje():
		rondas_sin_silueta += 1
		silueta_ronda = rondas_sin_silueta >= RONDAS_SILUETA_PREVIA
		if silueta_ronda:
			rondas_sin_silueta = 0
	for t in TIPOS:
		if t == "silueta" and not silueta_ronda:
			continue
		if not fijas.has(t) or RECURRENTES.has(t):
			bolsa.append(t)
	_barajar(bolsa)
	if bolsa.size() > 1 and bolsa[0] == ultimo_tipo:
		var tmp = bolsa[0]
		bolsa[0] = bolsa[1]
		bolsa[1] = tmp
	_priorizar()
	_iniciar_ronda_apagon()


func _tipo_elegible(t: String) -> bool:
	if EstadoJuego.sala_actual == "habitacion_secreta" and t != "parpadeo":
		return false
	if fijas.has(t) and not RECURRENTES.has(t):
		return false
	match t:
		"silueta":
			return not (entidades_pausadas or silueta_visible or advertencia_activa or apagon_activo() or apagon_aviso > 0.0 or EstadoJuego.sala_actual != "vigilancia")
		"pitidos", "voz":
			return not (pitidos_activos() or evento_de("voz") != null)
		"parpadeo":
			return not (parpadeo_pendiente or parpadeo_restante > 0.0 or EstadoJuego.tramo < 2 or desde_parpadeo < MINIMO_ENTRE_PARPADEOS)
		_:
			return evento_de(t) == null


func _elegir_tipo(evitar_ultimo := false) -> String:
	if bolsa.is_empty():
		_rellenar_bolsa()
	for i in bolsa.size():
		var t: String = bolsa[i]
		if (t == "parpadeo" or t != ultimo_tipo) and _tipo_elegible(t):
			bolsa.remove_at(i)
			_anomalia_sacada()
			return t
	if evitar_ultimo:
		return ""
	for i in bolsa.size():
		var t: String = bolsa[i]
		if _tipo_elegible(t):
			bolsa.remove_at(i)
			_anomalia_sacada()
			return t
	return ""


func forzar(tipo: String) -> void:
	_crear(tipo)


func _acusacion(tipo: String, real := true) -> void:
	if EstadoJuego.mensaje_sangre_visto or not EstadoJuego.jugando:
		return
	if not (EstadoJuego.sangre_activa and tipo == "mancha" and real and EstadoJuego.compatibilidad >= 80.0):
		return
	EstadoJuego.mensaje_sangre_visto = true
	EstadoJuego.palabra_cuadro_visible = true
	EstadoJuego.sangre_cambiada.emit()


func nombre_pasillo_macabro() -> String:
	if invertido():
		return "pasillo_macabro_m3_eres" if EstadoJuego.palabra_cuadro_visible else "pasillo_macabro_m3_previo"
	if EstadoJuego.mensaje_sangre_visto:
		return "pasillo_macabro_haces" if EstadoJuego.modo == 1 else "pasillo_macabro_quieres"
	return "pasillo_macabro"


func sprite_palabra_cuadro() -> String:
	match EstadoJuego.modo:
		1:
			return "res://assets/sprites/sangre_cuadro_aqui.png"
		2:
			return "res://assets/sprites/sangre_cuadro_quieres.png"
	return "res://assets/sprites/sangre_cuadro_ser.png"


func _crear(tipo: String) -> void:
	if not SOMBRA_SOLO_VIGILANCIA or EstadoJuego.sala_actual == "vigilancia":
		anomalias_desde_sombra += 1
	ultimo_tipo = tipo
	desde_ultimo = 0.0
	match tipo:
		"silueta":
			_aparece_silueta()
			return
		"pitidos":
			_aparece_pitidos()
			return
		"parpadeo":
			parpadeo_pendiente = true
			return
	var real := fijas.has(tipo) or rng.randf() >= PROBABILIDAD_FALSO
	var e := Evento.new(tipo, real, duracion_evento())
	eventos.append(e)
	if EstadoJuego.modo != 3:
		_acusacion(tipo, real)
	if not EstadoJuego.tiene_detector:
		Sonido.reproducir("alerta_terminal")
	if tipo == "voz":
		Sonido.reproducir("susurro_terminal")
		mensaje.emit(Textos.EVENTO_LA_CAMARA_3_SIGUE_SIN)
	else:
		mensaje.emit(Textos.EVENTO_EL_TERMINAL_HA_REGISTRADO_UNA)
	evento_iniciado.emit(e)


func _aparece_pitidos() -> void:
	pitidos_restante = DURACION_PITIDOS
	pitidos_escuchados = false
	pitidos_glifo_falso = _glifo_falso(EstadoJuego.glifo_de("pitidos"))
	if not EstadoJuego.tiene_detector:
		Sonido.reproducir("alerta_terminal")
	mensaje.emit(Textos.EVENTO_LA_CAMARA_3_EMITE_PITIDOS)
	pitidos_cambiados.emit(true)


func pitidos_oidos() -> void:
	if not pitidos_escuchados:
		pitidos_escuchados = true
		if EstadoJuego.armado("pitidos"):
			mensaje.emit(Textos.EVENTO_HE_CONTADO_LOS_PITIDOS)


func duracion_fase_entidad() -> float:
	var factor := maxf(ENTIDAD_FACTOR_MIN, 1.0 - ENTIDAD_REDUCCION * maxi(entidad_apariciones - 1, 0))
	var lentitud := ENTIDAD_LENTITUD_PREVIA if EstadoJuego.silueta_en_rodaje() else 1.0
	return maxf(ENTIDAD_FASE_MIN, float(EstadoJuego.cfg("entidad_fase")) * factor * lentitud)


func _aparece_silueta() -> void:
	silueta_visible = true
	entidad_fase = 1
	if not EstadoJuego.silueta_en_rodaje():
		entidad_apariciones += 1
	_silueta_restante = duracion_fase_entidad()
	entidad_parpadeo = 0.0
	entidad_doble = false
	_quitar_copias_silueta()
	glifo_recepcion = false
	Sonido.reproducir("estatica_breve")
	Sonido.bucle("entidad_acecho", -3.0)
	silueta_cambiada.emit(true)
	silueta_fase_cambiada.emit(1)
	if ventana_abierta:
		detener_entidad()


func _quitar_copias_silueta() -> void:
	var primera := bolsa.find("silueta")
	for i in range(bolsa.size() - 1, -1, -1):
		if bolsa[i] == "silueta" and i != primera:
			bolsa.remove_at(i)


func reportar(e: Evento) -> void:
	if bloqueo > 0.0 or not eventos.has(e):
		return
	_resolver(e, "reportado")


func descartar(e: Evento) -> void:
	if bloqueo > 0.0 or not eventos.has(e):
		return
	_resolver(e, "descartado")


func _resolver(e: Evento, como: String) -> void:
	eventos.erase(e)
	var resultado := ""
	if como == "reportado":
		if e.real:
			EstadoJuego.aciertos += 1
			resultado = "acierto"
			fijas.erase(e.tipo)
			if FRAGMENTO_DE.has(e.tipo) and not EstadoJuego.revelar(FRAGMENTO_DE[e.tipo]):
				mensaje.emit(Textos.EVENTO_ANOMALIA_REGISTRADA_EL_TERMINAL_DEL)
			else:
				mensaje.emit(Textos.EVENTO_ANOMALIA_REGISTRADA_ESO_ERA_REAL)
			Sonido.reproducir("confirmacion")
		else:
			EstadoJuego.falsas_alarmas += 1
			EstadoJuego.sumar_compatibilidad(PENALIZA_FALSA_ALARMA)
			bloqueo = BLOQUEO_FALSA_ALARMA
			_tras_error()
			resultado = "falsa_alarma"
			mensaje.emit(_texto_falsa_alarma(e))
			terminal_bloqueado.emit(bloqueo)
			Sonido.reproducir("error_terminal")
	else:
		if e.real:
			_ignorada(e)
			resultado = "ignorada"
		else:
			resultado = "descarte_correcto"
	if como == "expirado" and not e.real:
		resultado = "descarte_correcto"
	evento_terminado.emit(e, resultado)


func _ignorada(e: Evento) -> void:
	EstadoJuego.ignoradas += 1
	EstadoJuego.sumar_compatibilidad(PENALIZA_IGNORAR)
	fijas[e.tipo] = true
	_tras_error()
	var texto := ""
	match e.tipo:
		"cuadro":
			texto = Textos.EVENTO_ERA_REAL_EN_EL_CUADRO
		"mancha":
			texto = Textos.EVENTO_ERA_REAL_LO_DEL_PASILLO
		"voz":
			texto = Textos.EVENTO_ERA_REAL_EL_SUSURRO_DE
	mensaje.emit(texto)
	Sonido.reproducir("error_terminal")


func _texto_falsa_alarma(e: Evento) -> String:
	match e.tipo:
		"cuadro":
			return Textos.EVENTO_FALSA_ALARMA_EN_EL_CUADRO
		"mancha":
			return Textos.EVENTO_FALSA_ALARMA_EL_PASILLO_ESTABA
		"voz":
			return Textos.EVENTO_FALSA_ALARMA_NO_HABIA_NINGUN
	return Textos.EVENTO_FALSA_ALARMA


func _tras_error() -> void:
	gracia = GRACIA_TRAS_ERROR


func entrar_sala(id: String) -> void:
	if silueta_visible and id != "vigilancia":
		_esquivar_entidad_saliendo()
	match id:
		"pasillo":
			var m := evento_de("mancha")
			if m != null:
				if m.real:
					m.pista = Textos.EVENTO_PASILLO_COMPROBADO_ALGO_HA_CAMBIADO
					mensaje.emit(Textos.EVENTO_ALGO_HA_CAMBIADO_EN_EL)
				else:
					m.pista = Textos.EVENTO_PASILLO_COMPROBADO_ESTA_IGUAL
					mensaje.emit(Textos.EVENTO_EL_PASILLO_ESTA_IGUAL_QUE)
			elif fijas.has("mancha"):
				mensaje.emit(Textos.EVENTO_LO_DEL_PASILLO_SIGUE_AHI)
		"oficina":
			if EstadoJuego.quinto_disponible() and not EstadoJuego.armado("viento"):
				mensaje.emit(Textos.EVENTO_AQUI_NO_PASA_NADA_FALTA)
			var v := evento_de("voz")
			if v != null:
				if v.real:
					v.pista = Textos.EVENTO_OFICINA_COMPROBADA_SE_OYE_UN
					mensaje.emit(Textos.EVENTO_UN_SUSURRO_ATRAVIESA_EL_CRISTAL)
					Sonido.reproducir("susurro_pasillo")
				else:
					v.pista = Textos.EVENTO_OFICINA_COMPROBADA_SILENCIO
					mensaje.emit(Textos.EVENTO_LA_OFICINA_ESTA_EN_SILENCIO)
			elif fijas.has("voz"):
				mensaje.emit(Textos.EVENTO_EL_SUSURRO_SIGUE_AHI_MUY)
		"laboratorio":
			var c := evento_de("cuadro")
			if c != null:
				var lista: Array = LAB_ENTRADA_REAL if c.real else LAB_ENTRADA_FALSA
				mensaje.emit(lista[rng.randi() % lista.size()])
			elif fijas.has("cuadro"):
				mensaje.emit(Textos.EVENTO_LO_DEL_LABORATORIO_SIGUE_AHI)


func comprobar_cuadro() -> void:
	var c := evento_de("cuadro")
	if c != null:
		c.pista = Textos.EVENTO_LABORATORIO_COMPROBADO_YA_NO_POSAN if c.real else Textos.EVENTO_LABORATORIO_COMPROBADO_LAS_SEIS_FIGURAS


func _esquivar_entidad_saliendo() -> void:
	_quitar_entidad()
	EstadoJuego.sumar_compatibilidad(ENTIDAD_PENALIZA_SALIR)
	entidad_doble = true
	if not EstadoJuego.silueta_en_rodaje():
		bolsa.insert(rng.randi_range(0, bolsa.size()), "silueta")
	mensaje.emit(Textos.EVENTO_APARTE_LA_VISTA_LA_SILUETA)
	Sonido.reproducir("golpe_grave")


func _actualizar_entidad(delta: float) -> void:
	var comp := EstadoJuego.compatibilidad
	if comp >= UMBRAL_TONO:
		var volumen := lerpf(-30.0, -8.0, clampf((comp - UMBRAL_TONO) / 70.0, 0.0, 1.0))
		Sonido.bucle("tono_grave", volumen)
	else:
		Sonido.detener_bucle("tono_grave")
	if advertencia_activa:
		aviso_restante -= delta
		if manteniendo:
			ocultacion += delta
			if ocultacion >= ocultarse_necesario():
				_terminar_advertencia(true)
				return
		else:
			ocultacion = 0.0
		if aviso_restante <= 0.0:
			_terminar_advertencia(false)
		return
	if EstadoJuego.cfg("sombra") == "pasos":
		_actualizar_sombra_pasos()
		return
	if comp < UMBRAL_ADVERTENCIA:
		proximo_aviso = -1.0
		return
	if proximo_aviso < 0.0:
		proximo_aviso = rng.randf_range(20.0, 30.0)
	proximo_aviso -= delta
	if proximo_aviso <= 0.0:
		if silueta_visible:
			proximo_aviso = 0.0
		else:
			_iniciar_advertencia()


func _actualizar_sombra_pasos() -> void:
	if SOMBRA_SOLO_VIGILANCIA and EstadoJuego.sala_actual != "vigilancia":
		return
	if anomalias_desde_sombra >= EstadoJuego.SOMBRA_CADA and not silueta_visible:
		anomalias_desde_sombra = 0
		_iniciar_advertencia()


func _iniciar_advertencia() -> void:
	advertencia_activa = true
	aviso_restante = ventana_aviso()
	ocultacion = 0.0
	Sonido.reproducir("pasos_entidad" if EstadoJuego.cfg("sombra") == "pasos" else "advertencia_entidad")
	advertencia_iniciada.emit()


func _terminar_advertencia(sobrevivio: bool) -> void:
	advertencia_activa = false
	ocultacion = 0.0
	if sobrevivio:
		if EstadoJuego.compatibilidad >= UMBRAL_ALTO:
			proximo_aviso = rng.randf_range(25.0, 35.0)
		else:
			proximo_aviso = rng.randf_range(45.0, 60.0)
		mensaje.emit(Textos.EVENTO_PASO_DE_LARGO)
	advertencia_terminada.emit(sobrevivio)
	if sobrevivio:
		return
	if EstadoJuego.cfg("sombra") == "suma":
		EstadoJuego.sumar_compatibilidad(EstadoJuego.cfg("suma_sombra"))
		proximo_aviso = rng.randf_range(20.0, 30.0)
		mensaje.emit(Textos.EVENTO_LA_SOMBRA_ME_ATRAVIESA)
		Sonido.reproducir("golpe_grave")
		_ataque_sobrevivido()
	elif EstadoJuego.absorber_golpe():
		proximo_aviso = rng.randf_range(20.0, 30.0)
		mensaje.emit(Textos.EVENTO_PASO_DE_LARGO)
		_ataque_sobrevivido()
	else:
		morir()


func mantener(valor: bool) -> void:
	manteniendo = valor
	if not valor and advertencia_activa:
		ocultacion = 0.0


func morir() -> void:
	if not EstadoJuego.jugando or EstadoJuego.invulnerable:
		return
	EstadoJuego.jugando = false
	EstadoJuego.muertes += 1
	EstadoJuego.registrar_muerte_previa()
	EstadoJuego.fin_guia_por_muerte()
	eventos.clear()
	EstadoJuego.reiniciar_terminal()
	var habia_apagon := apagon_restante > 0.0
	_reiniciar_apagon()
	if habia_apagon:
		apagon_cambiado.emit(false)
	silueta_visible = false
	glifo_recepcion = false
	glifo_restante = 0.0
	entidad_fase = 0
	entidad_parpadeo = 0.0
	ventana_abierta = false
	ordenador_abierto = false
	pitidos_restante = 0.0
	viento_manchas_restante = 0.0
	parpadeo_pendiente = false
	parpadeo_restante = 0.0
	var habia_aviso := advertencia_activa
	advertencia_activa = false
	manteniendo = false
	if habia_aviso:
		advertencia_terminada.emit(false)
	Sonido.detener_todo()
	jugador_muerto.emit()
	if EstadoJuego.muertes >= 2:
		Transicion.ir_a_escena("res://escenas/game_over.tscn", 0.6)
	else:
		Transicion.ir_a_escena("res://escenas/muerte.tscn", 0.6)


func reanudar_tras_morir() -> void:
	EstadoJuego.fijar_compatibilidad(EstadoJuego.cfg("compat_tras_morir"))
	_priorizar()
	proximo_aviso = rng.randf_range(20.0, 30.0)
	gracia = GRACIA_TRAS_ERROR
	proximo = -1.0
	bloqueo = 0.0
	EstadoJuego.jugando = true
	if EstadoJuego.tramo > 0:
		Sonido.bucle("ambiente_tramo_%d" % EstadoJuego.tramo)


class Evento:
	var tipo: String
	var real: bool
	var restante: float
	var pista := ""

	func _init(t: String, r: bool, d: float) -> void:
		tipo = t
		real = r
		restante = d
