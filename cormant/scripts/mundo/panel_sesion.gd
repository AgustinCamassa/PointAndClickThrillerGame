class_name PanelSesion
extends PanelBase
## Inicio de sesión de la empresa en el ordenador de la recepción. Solo aparece la primera vez que se toca el ordenador en cada partida.
## La contraseña no es real: seis puntos. El texto aparece nada más abrir, en el lugar y con el formato de los subtítulos (Interfaz._mensaje);
## al pulsar «Iniciar sesión» se abre el correo.

signal sesion_aceptada

const CAJA := Rect2(330, 130, 620, 320)
const SUBTITULO_POS := Vector2(360, 446)   # mismo sitio y tamaño que los subtítulos del juego (Interfaz._mensaje)
const SUBTITULO_TAM := Vector2(560, 100)

var _respuesta: Label
var _boton: Button
var _aceptando := false


## Seis puntos de la contraseña (sin valor real).
class Puntos extends Control:
	const CANTIDAD := 6

	func _draw() -> void:
		for i in CANTIDAD:
			draw_circle(Vector2(14.0 + i * 26.0, size.y / 2.0), 7.0, Color(0.8, 0.9, 0.85))


static func crear() -> PanelSesion:
	var p := PanelSesion.new()
	p.es_ordenador = true
	p.titulo = Textos.PANEL_ORDENADOR_DE_LA_RECEPCION
	return p


func _construir() -> void:
	var caja := ColorRect.new()
	caja.color = Color(0.12, 0.13, 0.15)
	caja.position = CAJA.position
	caja.size = CAJA.size
	contenido.add_child(caja)
	_texto(Textos.SESION_TITULO, Vector2(30, 20), Vector2(560, 40), 24, Color(0.85, 0.92, 0.9))
	_texto("Perfil", Vector2(30, 78), Vector2(300, 30), 18, Color(0.6, 0.7, 0.7))
	_campo(Vector2(30, 106), Vector2(560, 46))
	_texto(Textos.SESION_PERFIL, Vector2(44, 114), Vector2(540, 34), 22, Color(0.8, 0.95, 0.9))
	_texto("Contraseña", Vector2(30, 166), Vector2(300, 30), 18, Color(0.6, 0.7, 0.7))
	_campo(Vector2(30, 194), Vector2(560, 46))
	var puntos := Puntos.new()
	puntos.position = CAJA.position + Vector2(30, 207)
	puntos.size = Vector2(560, 20)
	puntos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenido.add_child(puntos)
	_boton = Button.new()
	_boton.text = Textos.PANEL_INICIAR_SESION
	_boton.size = Vector2(240, 50)
	_boton.position = CAJA.position + Vector2((CAJA.size.x - _boton.size.x) / 2.0, 256)   # centrado en la caja
	_boton.add_theme_font_size_override("font_size", 20)
	_boton.pressed.connect(_al_pulsar)
	contenido.add_child(_boton)
	# Respuesta: formato de los subtítulos del juego (centrado, abajo, contorno negro).
	_respuesta = Label.new()
	_respuesta.position = SUBTITULO_POS
	_respuesta.size = SUBTITULO_TAM
	_respuesta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_respuesta.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_respuesta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_respuesta.add_theme_font_size_override("font_size", 20)
	_respuesta.add_theme_color_override("font_outline_color", Color.BLACK)
	_respuesta.add_theme_constant_override("outline_size", 6)
	_respuesta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_respuesta.text = Textos.SESION_RESPUESTA   # ya visible antes de pulsar
	contenido.add_child(_respuesta)


func _campo(pos: Vector2, tam: Vector2) -> void:
	var f := ColorRect.new()
	f.color = Color(0.05, 0.1, 0.12)
	f.position = CAJA.position + pos
	f.size = tam
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenido.add_child(f)


func _texto(t: String, pos: Vector2, tam: Vector2, tamano: int, color: Color) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = CAJA.position + pos
	l.size = tam
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_color", color)
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenido.add_child(l)
	return l


func _al_pulsar() -> void:
	if _aceptando:
		return
	_aceptando = true
	_boton.disabled = true
	Sonido.reproducir("papel", -6.0)
	EstadoJuego.sesion_iniciada = true
	cerrar()                 # primero se cierra esta pantalla (el escenario queda libre)...
	sesion_aceptada.emit()   # ...y después se abre el correo
