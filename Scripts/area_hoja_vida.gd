extends Area2D

const HOJA := preload("res://MisionHojaVida/HojaDeVida.tscn")
const RECUADRO := preload("res://recuadro_puntos.gd")

@onready var aviso: Label = $Aviso

var jugador_cerca := false
var capa: CanvasLayer = null
var juego: Control = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	aviso.text = "E"
	aviso.z_index = 100
	aviso.global_position = $CollisionShape2D.global_position + Vector2(-4, -12)
	aviso.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body is Player:
		jugador_cerca = true
		aviso.visible = puede_abrir()


func _on_body_exited(body: Node) -> void:
	if body is Player:
		jugador_cerca = false
		aviso.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return

	if capa == null:
		if jugador_cerca and puede_abrir() and not get_tree().paused and not Global.libreta_abierta:
			get_viewport().set_input_as_handled()
			mostrar_datos()
	elif juego.anuncio_final.visible:
		get_viewport().set_input_as_handled()
		cerrar()


# Solo después de hablar con la recepcionista y antes de completarla.
func puede_abrir() -> bool:
	return Global.hablo_recepcionista and not Global.hoja_vida_completada


func mostrar_datos() -> void:
	# La primera vez cierra la libreta y calcula sus puntos.
	var resumen := Libreta.entregar_hoja_de_vida(0, 0)
	resumen["titulo"] = "Puntos extra que obtuviste"
	resumen["solo_libreta"] = true
	resumen["detalle_libreta"] = resumen["detalle_libreta"].filter(
		func(d): return d["valor"] > 0)

	var recuadro = RECUADRO.new()
	add_child(recuadro)
	recuadro.cerrado.connect(abrir)
	recuadro.mostrar(resumen)
	get_tree().paused = true


func abrir() -> void:
	capa = CanvasLayer.new()
	capa.layer = 10
	capa.process_mode = Node.PROCESS_MODE_ALWAYS

	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.85)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)

	juego = HOJA.instantiate()
	if Global.nombre_jugador != "":
		juego.nombre_simulacion = Global.nombre_jugador
	capa.add_child(juego)

	add_child(capa)
	get_tree().paused = true
	juego.anuncio_final.visibility_changed.connect(_al_terminar)

func cerrar() -> void:
	capa.queue_free()
	capa = null
	juego = null
	aviso.hide()
	get_tree().paused = false
	
	
func _al_terminar() -> void:
	if not juego.anuncio_final.visible:
		return

	await get_tree().create_timer(4.0).timeout

	if capa != null:
		cerrar()
