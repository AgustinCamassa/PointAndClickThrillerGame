extends Node

const RUTA_FONDOS := "res://assets/fondos/"
const RUTA_SPRITES := "res://assets/sprites/"
const RUTA_AUDIO := "res://assets/audio/"
const EXTENSIONES_IMAGEN := ["png", "webp", "jpg"]
const EXTENSIONES_AUDIO := ["ogg", "wav", "mp3"]

var _cache := {}


func _buscar(base: String, extensiones: Array) -> String:
	for ext in extensiones:
		var ruta: String = base + "." + ext
		if ResourceLoader.exists(ruta):
			return ruta
	return ""


func _cargar(base: String, extensiones: Array) -> Resource:
	if _cache.has(base):
		return _cache[base]
	var ruta := _buscar(base, extensiones)
	var recurso: Resource = null
	if ruta != "":
		recurso = load(ruta)
	_cache[base] = recurso
	return recurso


func fondo(nombre: String) -> Texture2D:
	return _cargar(RUTA_FONDOS + nombre, EXTENSIONES_IMAGEN) as Texture2D


func sprite(nombre: String) -> Texture2D:
	return _cargar(RUTA_SPRITES + nombre, EXTENSIONES_IMAGEN) as Texture2D


func audio(nombre: String) -> AudioStream:
	return _cargar(RUTA_AUDIO + nombre, EXTENSIONES_AUDIO) as AudioStream
