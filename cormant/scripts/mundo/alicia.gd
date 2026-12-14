class_name Alicia
extends Control

const ASPECTO_ENTIDAD := 0.3979
const ALFA_ENTIDAD := 0.9
const VELO_ENTIDAD := 0.42
const TAMANOS := {
	"de_espaldas": Vector2(87, 300),
	"sentada": Vector2(168, 337),
	"silueta": Vector2(120, 300),
	"perfil": Vector2(63, 360),
}

var pose := "de_espaldas"
var es_silueta := false
var _base_y := 0.0
var _pies := Vector2.ZERO
var _t := 0.0
var _textura: Texture2D
var _escala := 1.0
var _tween_mov: Tween = null


func configurar(nueva_pose: String, pies: Vector2, tam := Vector2.ZERO, silueta := false, escala := 1.0) -> void:
	pose = nueva_pose
	_escala = escala
	es_silueta = silueta
	_pies = pies
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aplicar_pose(tam)
	if es_silueta:
		modulate = Color(1, 1, 1, ALFA_ENTIDAD)
	queue_redraw()


func _aplicar_pose(tam := Vector2.ZERO) -> void:
	var t: Vector2 = tam if tam != Vector2.ZERO else TAMANOS.get(pose, Vector2(120, 250)) * _escala
	if pose == "perfil" and tam == Vector2.ZERO:
		var tp := Recursos.sprite("alicia_perfil")
		if tp != null:
			t.x = t.y * tp.get_width() / float(tp.get_height())
	size = t
	position = _pies - Vector2(t.x / 2.0, t.y)
	_base_y = position.y
	pivot_offset = Vector2(t.x / 2.0, t.y)
	if pose == "silueta":
		_textura = Recursos.sprite("entidad_b" if EstadoJuego.modo == 3 else "entidad_a")
	else:
		_textura = Recursos.sprite("alicia_" + pose)


func aparecer(duracion := 0.2) -> void:
	var destino := modulate.a if not es_silueta else ALFA_ENTIDAD
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", destino, duracion)


func mover_a(pies: Vector2, tam: Vector2, dur: float) -> void:
	if _tween_mov != null:
		_tween_mov.kill()
	_pies = pies
	pivot_offset = Vector2(tam.x / 2.0, tam.y)
	_tween_mov = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween_mov.tween_property(self, "size", tam, dur)
	_tween_mov.tween_property(self, "position", pies - Vector2(tam.x / 2.0, tam.y), dur)
	_tween_mov.chain().tween_callback(func():
		_base_y = position.y
		_tween_mov = null)


func _process(delta: float) -> void:
	_t += delta
	if _tween_mov != null:
		return
	position.y = _base_y + (1.0 if sin(_t * 1.8) > 0.0 else 0.0)


func _draw() -> void:
	if _textura != null:
		draw_texture_rect(_textura, Rect2(Vector2.ZERO, size), false)
		return
	var color := Color(0.08, 0.08, 0.1)
	draw_rect(Rect2(size.x * 0.15, size.y * 0.25, size.x * 0.7, size.y * 0.75), color)
	draw_circle(Vector2(size.x * 0.5, size.y * 0.14), minf(size.x, size.y) * 0.22, color)


static func crear_velo(tam: Vector2) -> ColorRect:
	var v := ColorRect.new()
	v.color = Color(0, 0, 0, VELO_ENTIDAD)
	v.size = tam
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v
