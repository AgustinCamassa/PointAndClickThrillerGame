extends Control

const DURACION_VIAJE := 0.8
const DURACION_RAPIDA := 0.15

var sala_id := ""
var _capa_fondo: Control
var _capa_anomalias: Control
var _capa_alicia: Control
var _capa_zonas: Control
var _capa_efectos: Control
var _capa_modales: Control
var _panel_abierto: PanelBase = null
var _alicia: Alicia = null
var _figura_entidad: Alicia = null
var _fondo_tr: TextureRect = null
var _cuadro_visual: Control = null
var _musica_actual := ""

var _glifo_mostrado := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_capa_fondo = _nueva_capa()
	_capa_anomalias = _nueva_capa()
	_capa_alicia = _nueva_capa()
	EstadoJuego.sangre_cambiada.connect(_sincronizar_palabra_cuadro)
	_capa_zonas = _nueva_capa()
	_capa_efectos = _nueva_capa()
	_capa_modales = _nueva_capa()
	_capa_modales.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Interfaz.activar(true)
	Director.evento_iniciado.connect(func(_e): _refrescar_anomalias())
	Director.evento_terminado.connect(func(_e, _r): _refrescar_anomalias())
	Director.silueta_cambiada.connect(func(_v): _refrescar_anomalias())
	Director.parpadeo_cambiado.connect(func(_a): _refrescar_anomalias())
	EstadoJuego.glifos_cambiado.connect(_refrescar_anomalias)
	Director.silueta_fase_cambiada.connect(_al_cambiar_fase_entidad)
	Director.apagon_cambiado.connect(_al_cambiar_apagon)
	EstadoJuego.fragmento_obtenido.connect(func(_id): _refrescar_anomalias())
	EstadoJuego.fragmento_oculto.connect(func(_id): _refrescar_anomalias())
	Interfaz.volver_pedido.connect(_volver_atras)
	Interfaz.cerrar_pedido.connect(_cerrar_panel)
	Interfaz.dev_fin_pedido.connect(_dev_fin)
	_mostrar_sala(EstadoJuego.sala_actual)


func _exit_tree() -> void:
	if Interfaz.volver_pedido.is_connected(_volver_atras):
		Interfaz.volver_pedido.disconnect(_volver_atras)
	if Interfaz.dev_fin_pedido.is_connected(_dev_fin):
		Interfaz.dev_fin_pedido.disconnect(_dev_fin)
	if Interfaz.cerrar_pedido.is_connected(_cerrar_panel):
		Interfaz.cerrar_pedido.disconnect(_cerrar_panel)
	Interfaz.set_panel_abierto(false)


func _nueva_capa() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


func _vaciar(capa: Control) -> void:
	for h in capa.get_children():
		h.queue_free()


func _mostrar_sala(id: String) -> void:
	sala_id = id
	EstadoJuego.sala_actual = id
	var datos := DatosSalas.obtener(id)
	_vaciar(_capa_fondo)
	_vaciar(_capa_anomalias)
	_vaciar(_capa_alicia)
	_vaciar(_capa_zonas)
	_vaciar(_capa_efectos)
	_alicia = null
	_fondo_tr = null
	_cuadro_visual = null
	var textura := _textura_sala(id)
	_construir_fondo(datos, textura)
	_oscurecer_capas(Director.apagon_activo())
	_construir_zonas(datos, textura != null)
	_construir_alicia(datos)
	_refrescar_anomalias()
	_actualizar_musica(datos)
	Interfaz.sala_cambiada()
	Director.entrar_sala(id)
	if id == "habitacion_secreta" and EstadoJuego.muertes > 0:
		_despertar()


func _construir_fondo(datos: Dictionary, textura: Texture2D) -> void:
	if textura != null:
		var tr := TextureRect.new()
		tr.texture = textura
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_capa_fondo.add_child(tr)
		_fondo_tr = tr
		_poner_palabra_cuadro()
		return
	var color := ColorRect.new()
	color.color = datos["color"]
	color.set_anchors_preset(Control.PRESET_FULL_RECT)
	color.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_fondo.add_child(color)
	var etiqueta := Label.new()
	etiqueta.text = Textos.ESC_FONDO_PROVISIONAL % datos["nombre"]
	etiqueta.position = Vector2(0, 340)
	etiqueta.size = Vector2(1280, 40)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", 30)
	etiqueta.modulate = Color(1, 1, 1, 0.18)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_fondo.add_child(etiqueta)


func _poner_palabra_cuadro() -> void:
	if _fondo_tr == null:
		return
	var viejo := _fondo_tr.get_node_or_null("palabra_cuadro")
	if viejo != null:
		_fondo_tr.remove_child(viejo)
		viejo.queue_free()
	if not (EstadoJuego.palabra_cuadro_visible and sala_id == "pasillo" and _es_macabra("pasillo")):
		return
	var t := TextureRect.new()
	t.name = "palabra_cuadro"
	t.texture = load(Director.sprite_palabra_cuadro())
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fondo_tr.add_child(t)


func _sincronizar_palabra_cuadro() -> void:
	_actualizar_fondo()
	_poner_palabra_cuadro()


func _construir_zonas(datos: Dictionary, con_fondo_real: bool) -> void:
	var clave := EstadoJuego.sala_actual + "_macabro"
	var con_macabro := ZonasFondos.ZONAS.has(clave) and _es_macabra(EstadoJuego.sala_actual)
	var vista_macabra := _es_macabra(EstadoJuego.sala_actual)
	for h in datos["hotspots"]:
		if h.get("solo_normal", false) and vista_macabra:
			continue
		if con_macabro and not ZonasFondos.poligono(clave, h["id"]).is_empty():
			h = h.duplicate()
			h["poly"] = ZonasFondos.poligono(clave, h["id"])
			h["rect"] = ZonasFondos.rect(clave, h["id"])
		if h["rect"].size == Vector2.ZERO:
			continue
		var b := ZonaPoligono.new()
		b.position = h["rect"].position
		b.size = h["rect"].size
		var local := PackedVector2Array()
		for v in h["poly"]:
			local.append(v - h["rect"].position)
		b.poligono = local
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.tooltip_text = h["etiqueta"]
		if con_fondo_real:
			var vacio := StyleBoxEmpty.new()
			for estado in ["normal", "pressed", "focus", "disabled", "hover"]:
				b.add_theme_stylebox_override(estado, vacio)
			b.insinuar = true
		else:
			b.text = h["etiqueta"]
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.add_theme_font_size_override("font_size", 15)
			for estado in ["normal", "hover", "pressed"]:
				var caja := StyleBoxFlat.new()
				var c: Color = h["color"]
				caja.bg_color = c if estado == "normal" else c.lightened(0.3)
				caja.border_color = Color(1, 1, 1, 0.5)
				caja.set_border_width_all(2)
				b.add_theme_stylebox_override(estado, caja)
		b.pressed.connect(_al_pulsar.bind(h))
		_capa_zonas.add_child(b)


func _construir_alicia(datos: Dictionary) -> void:
	if not datos.has("alicia"):
		return
	var d: Dictionary = datos["alicia"]
	_alicia = Alicia.new()
	_alicia.configurar(d["pose"], d["pos"], Vector2.ZERO, false, d.get("escala", 1.0))
	_capa_alicia.add_child(_alicia)
	_alicia.aparecer(0.2)


func _despertar() -> void:
	var id_sala := sala_id
	await get_tree().create_timer(3.0).timeout
	if sala_id != id_sala or not is_instance_valid(_fondo_tr):
		return
	var sentada := Recursos.fondo("habitacion_secreta_sentada")
	if sentada == null:
		return
	var negro := ColorRect.new()
	negro.color = Color.BLACK
	negro.size = Vector2(1280, 720)
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	negro.modulate.a = 0.0
	_capa_efectos.add_child(negro)
	var t := create_tween()
	t.tween_property(negro, "modulate:a", 1.0, 0.09)
	t.tween_callback(func():
		if is_instance_valid(_fondo_tr) and sala_id == id_sala:
			_fondo_tr.texture = sentada
			Sonido.reproducir("golpe_grave", -12.0))
	t.tween_interval(0.16)
	t.tween_property(negro, "modulate:a", 0.0, 0.2)
	t.tween_callback(negro.queue_free)


func _rect_de(datos: Dictionary, id: String) -> Rect2:
	var clave := sala_id + "_macabro"
	if ZonasFondos.ZONAS.has(clave) and _es_macabra(sala_id) and not ZonasFondos.poligono(clave, id).is_empty():
		return ZonasFondos.rect(clave, id)
	for h in datos["hotspots"]:
		if h["id"] == id:
			return h["rect"]
	return Rect2()


func _refrescar_anomalias() -> void:
	if not is_instance_valid(_capa_anomalias):
		return
	_vaciar(_capa_anomalias)
	_figura_entidad = null
	_cuadro_visual = null
	_actualizar_fondo()
	var datos := DatosSalas.obtener(sala_id)
	match sala_id:
		"laboratorio":
			_anomalia_cuadro(_rect_de(datos, "cuadro"))
		"vigilancia":
			if Director.silueta_visible:
				_anomalia_silueta_ventana(_rect_de(datos, "ventana"))
		"recepcion":
			if Director.glifo_recepcion_visible():
				_anomalia_glifo(_rect_de(datos, "pc2"))


func _anomalia_cuadro(rect: Rect2) -> void:
	var textura := Recursos.sprite("cuadro_macabro" if Director.cuadro_macabro() else "cuadro")
	var nodo: Control
	if textura != null:
		var tr := TextureRect.new()
		tr.texture = textura
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		nodo = tr
	else:
		var cr := ColorRect.new()
		cr.color = Color(0.5, 0.45, 0.35)
		nodo = cr
	nodo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nodo.size = rect.size
	nodo.position = rect.position
	_capa_anomalias.add_child(nodo)
	_cuadro_visual = nodo


func _actualizar_fondo() -> void:
	if not is_instance_valid(_fondo_tr) or sala_id == "habitacion_secreta":
		return
	var tex := _textura_sala(sala_id)
	if tex != null and _fondo_tr.texture != tex:
		_fondo_tr.texture = tex
		_vaciar(_capa_zonas)
		_construir_zonas(DatosSalas.obtener(sala_id), true)
		_poner_palabra_cuadro()
		_destello_cambio()


func _destello_cambio() -> void:
	var id_sala := sala_id
	for v in [0.25, 1.0, 0.5, 1.0]:
		if sala_id != id_sala or not is_instance_valid(_fondo_tr):
			return
		_fondo_tr.modulate = Color(v, v, v, 1.0)
		await get_tree().create_timer(0.07).timeout
	if is_instance_valid(_fondo_tr) and sala_id == id_sala:
		_fondo_tr.modulate = Color.WHITE


func _anomalia_silueta_ventana(_rect: Rect2) -> void:
	var d: Dictionary = ZonasFondos.ENTIDAD_FONDO
	var clip := Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.position = d["clip"].position
	clip.size = d["clip"].size
	_capa_anomalias.add_child(clip)
	var velo := Alicia.crear_velo(clip.size)
	clip.add_child(velo)
	velo.modulate.a = 0.0
	create_tween().tween_property(velo, "modulate:a", 1.0, 0.4)
	_figura_entidad = Alicia.new()
	var g := _geometria_entidad(maxi(Director.entidad_fase, 1))
	_figura_entidad.configurar("silueta", g["pies"] - clip.position, g["tam"], true)
	clip.add_child(_figura_entidad)
	_figura_entidad.aparecer(0.05)


func _geometria_entidad(fase: int) -> Dictionary:
	var d: Dictionary = ZonasFondos.ENTIDAD_FONDO
	var f: Vector2 = d["fases"][clampi(fase, 1, 3) - 1]
	return {"pies": Vector2(d["x"], f.y), "tam": Vector2(f.x * Alicia.ASPECTO_ENTIDAD, f.x)}


func _es_macabra(id: String) -> bool:
	return Director.macabro(id) and Recursos.fondo(id + "_macabro") != null


func _textura_sala(id: String) -> Texture2D:
	var base := id
	if _es_macabra(id):
		base = id + "_macabro"
		if id == "pasillo":
			base = Director.nombre_pasillo_macabro()
		elif Director.invertido() and Recursos.fondo(base + "_m3") != null:
			base += "_m3"
		if Recursos.fondo(base) == null:
			base = id + "_macabro"
	if Director.apagon_activo():
		var oscura := Recursos.fondo(base + "_apagon")
		if oscura != null:
			return oscura
	return Recursos.fondo(base)


func _oscurecer_capas(activo: bool) -> void:
	var tono := Color(0.4, 0.42, 0.48) if activo else Color.WHITE
	_capa_anomalias.modulate = tono
	_capa_alicia.modulate = tono


func _al_cambiar_apagon(activo: bool) -> void:
	if is_instance_valid(_fondo_tr) and sala_id != "habitacion_secreta":
		var tex := _textura_sala(sala_id)
		if tex != null:
			_fondo_tr.texture = tex
	_oscurecer_capas(activo)
	if activo and _panel_abierto != null and is_instance_valid(_panel_abierto) and _panel_abierto.es_ordenador:
		_cerrar_panel()


func _sin_corriente() -> bool:
	if not Director.apagon_activo():
		return false
	Sonido.reproducir("error_terminal", -8.0)
	Interfaz.mensaje(Textos.ESC_SIN_CORRIENTE_EL_EQUIPO_NO, 3.5)
	return true


func _al_cambiar_fase_entidad(fase: int) -> void:
	if sala_id != "vigilancia" or not is_instance_valid(_figura_entidad):
		return
	if fase <= 1:
		return
	var g := _geometria_entidad(fase)
	var clip: Control = _figura_entidad.get_parent()
	_figura_entidad.mover_a(g["pies"] - clip.position, g["tam"], Director.duracion_fase_entidad() * 0.8)


func _anomalia_glifo(rect: Rect2) -> void:
	var pantalla := ColorRect.new()
	pantalla.color = Color(0.02, 0.03, 0.03, 0.92)
	pantalla.position = rect.position
	pantalla.size = rect.size
	pantalla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_anomalias.add_child(pantalla)
	var v := VistaGlifo.crear(EstadoJuego.glifo_de("sombra"), rect.size)
	v.position = rect.position
	v.color = Color(0.85, 0.2, 0.2, 0.95)
	v.radio = 2.5
	v.grosor = 1.8
	v.margen = 0.12
	v.pivot_offset = rect.size / 2.0
	_capa_anomalias.add_child(v)
	var tw := v.create_tween().set_loops()
	tw.tween_property(v, "modulate:a", 0.1, 0.05)
	tw.tween_property(v, "modulate:a", 1.0, 0.07)
	tw.tween_interval(randf_range(0.6, 2.2))
	tw.tween_property(v, "modulate:a", 0.0, 0.09)
	tw.tween_property(v, "modulate:a", 1.0, 0.12)
	tw.tween_interval(randf_range(0.3, 1.4))


func _actualizar_musica(datos: Dictionary) -> void:
	var nueva: String = datos.get("musica", "")
	if nueva != _musica_actual:
		if _musica_actual != "":
			Sonido.detener_bucle(_musica_actual)
		_musica_actual = nueva
		if nueva != "":
			Sonido.bucle(nueva)
	if sala_id == "oficina" and Director.fijas.has("voz"):
		Sonido.bucle("susurro_fijo", -14.0)
	else:
		Sonido.detener_bucle("susurro_fijo")


func _process(delta: float) -> void:
	if sala_id == "laboratorio" and EstadoJuego.jugando and EstadoJuego.quinto_disponible():
		Sonido.bucle("susurro_derecha", -3.0, Sonido.BUS_DERECHA)
	else:
		Sonido.detener_bucle("susurro_derecha")
	if sala_id == "oficina" and Director.viento_activo():
		Sonido.bucle("viento", -8.0)
	else:
		Sonido.detener_bucle("viento")
	if sala_id == "recepcion" and Director.glifo_recepcion_visible() != _glifo_mostrado:
		_glifo_mostrado = Director.glifo_recepcion_visible()
		_refrescar_anomalias()


func _al_pulsar(h: Dictionary) -> void:
	if Transicion.ocupada or _panel_abierto != null or not EstadoJuego.jugando:
		return
	match h["accion"]:
		"ir":
			if h["valor"] == "vigilancia" and not EstadoJuego.vigilancia_abierta:
				_abrir_pin()
				return
			if h["valor"] == "laboratorio" and not EstadoJuego.tiene_tarjeta:
				Sonido.reproducir("error_terminal", -8.0)
				Interfaz.mensaje(Textos.LAB_CERRADO, 4.5)
				return
			_viajar(h["valor"])
		"texto":
			Interfaz.mensaje(h["valor"], 4.5)
		"panel":
			_abrir_panel(h["valor"])
		"funcion":
			_funcion(h["valor"])


func _abrir_pin() -> void:
	if _sin_corriente():
		return
	var p := PanelPin.crear()
	p.pin_aceptado.connect(func(): _viajar("vigilancia"))
	_abrir(p)


func _viajar(destino: String) -> void:
	var rapida := destino == "recepcion_reverso" or sala_id == "recepcion_reverso"
	if not rapida:
		Sonido.reproducir("puerta")
	await Transicion.cambiar(func(): _mostrar_sala(destino), DURACION_RAPIDA if rapida else DURACION_VIAJE)


func _funcion(nombre: String) -> void:
	match nombre:
		"cuadro":
			var macabro := Director.cuadro_macabro()
			Director.comprobar_cuadro()
			if Director.cuadro_con_anomalia():
				Interfaz.mensaje(Textos.ESC_EL_CUADRO_HA_CAMBIADO_YA, 4.5)
			else:
				Interfaz.mensaje(Textos.ESC_UN_CUADRO_SEIS_PERSONAS_POSANDO, 3.5)
			_abrir(PanelCuadro.crear(macabro))
		"pc_senal":
			if Director.glifo_recepcion_visible():
				_abrir(PanelGlifo.crear(Textos.SALA_ORDENADOR_2, Textos.FRAGMENTOS["sombra"], EstadoJuego.glifo_de("sombra")))
				Sonido.reproducir("papel")
			else:
				Interfaz.mensaje(Textos.ESC_SIN_SENAL, 3.0)
		"mesita":
			Interfaz.mensaje(Textos.MESITA, 4.5)
		"pc_correo":
			if _sin_corriente():
				return
			Sonido.reproducir("papel", -6.0)
			if not EstadoJuego.sesion_iniciada:
				var s := PanelSesion.crear()
				s.sesion_aceptada.connect(func(): _abrir(PanelCorreo.crear()))
				_abrir(s)
				return
			_abrir(PanelCorreo.crear())
		"archivero":
			if EstadoJuego.tiene_tarjeta:
				Interfaz.mensaje(Textos.ARCHIVERO_VACIO, 4.0)
			else:
				EstadoJuego.obtener_tarjeta()
				Sonido.reproducir("papel")
				_abrir(PanelTexto.crear(Textos.ARCHIVERO_TITULO, Textos.TARJETA))
		"ayuda_cuadro":
			if _es_macabra(sala_id):
				return
			if EstadoJuego.usar_ayuda_cuadro():
				Interfaz.flash_blanco(Textos.ESC_RECUERDO_HABER_ESTADO_AHI_EN)
			else:
				Interfaz.mensaje(Textos.ESC_UNA_CIUDAD_ENTRE_LA_NIEBLA, 3.5)
		"ayuda_libreta":
			if _es_macabra(sala_id):
				return
			if EstadoJuego.ayuda_libreta_usada:
				Interfaz.mensaje(Textos.ESC_MI_LIBRETA_NO_SE_QUE, 3.0)
			else:
				EstadoJuego.usar_ayuda_libreta()
				Interfaz.flash_blanco(Textos.ESC_ESTA_ES_MI_LIBRETA)
		"puerta_azul":
			Interfaz.mensaje(Textos.ESC_PARECE_ESTAR_BLOQUEADA_NO_HAY, 4.5)


func _abrir_panel(nombre: String) -> void:
	if (nombre == "camaras" or nombre == "terminal_lab") and _sin_corriente():
		return
	match nombre:
		"camaras":
			if not EstadoJuego.tiene_detector:
				EstadoJuego.obtener_detector()
				Sonido.reproducir("papel")
				var aviso := PanelTexto.crear(Textos.DETECTOR_TITULO, Textos.DETECTOR)
				_abrir(aviso)
				aviso.cerrado.connect(func():
					if sala_id == "vigilancia" and _panel_abierto == null:
						_abrir_panel("camaras"))
			else:
				_abrir(PanelCamaras.crear())
		"cuaderno":
			_abrir(PanelTexto.crear(Textos.SALA_NOTAS_DE_TURNO, Textos.cuaderno(int(Director.duracion_evento()), EstadoJuego.cfg("sombra"))))
		"ventana":
			Director.detener_entidad()
			_abrir(PanelVentana.crear("recepcion"))
		"ventana_secreta":
			_abrir(PanelVentana.crear("secreta"))
		"ficha_14b":
			_abrir(PanelTexto.crear(Textos.SALA_FICHA_CLINICA, Textos.FICHA_14B))
			Sonido.reproducir("papel")
		"traslados":
			_abrir(PanelTexto.crear(Textos.SALA_HOJA_DE_TRASLADOS, Textos.TRASLADOS))
			Sonido.reproducir("papel")
		"terminal_lab":
			var p := PanelTerminalLab.crear()
			p.secuencia_aceptada.connect(_abrir_documento_final)
			_abrir(p)


func _abrir(panel: PanelBase) -> void:
	_panel_abierto = panel
	if panel.es_ordenador:
		Director.ordenador_abierto = true
	panel.cerrado.connect(func():
		_panel_abierto = null
		Director.ordenador_abierto = false
		Interfaz.set_panel_abierto(false))
	_capa_modales.add_child(panel)
	Interfaz.set_panel_abierto(true)


func _cerrar_panel() -> void:
	if _panel_abierto != null and is_instance_valid(_panel_abierto):
		_panel_abierto.cerrar()


func _volver_atras() -> void:
	if Transicion.ocupada or _panel_abierto != null or not EstadoJuego.jugando:
		return
	var destino := DatosSalas.volver_a(sala_id)
	if destino != "":
		_viajar(destino)
	elif DatosSalas.volver_bloqueado(sala_id):
		Interfaz.mensaje(Textos.ESC_LA_PUERTA_DE_LA_HABITACION, 3.5)


func _dev_fin() -> void:
	if Transicion.ocupada or not EstadoJuego.jugando:
		return
	_abrir_documento_final()


func _abrir_documento_final() -> void:
	_panel_abierto = null
	EstadoJuego.superar_modo()
	EstadoJuego.jugando = false
	EstadoJuego.finalizada = true
	Sonido.detener_todo()
	Transicion.ir_a_escena("res://escenas/final.tscn", 0.8)
