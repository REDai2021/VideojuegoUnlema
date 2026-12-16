extends Area2D

const HOJA := preload("res://MisionHojaVida/HojaDeVida.tscn")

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
		aviso.show()


func _on_body_exited(body: Node) -> void:
	if body is Player:
		jugador_cerca = false
		aviso.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return

	print("E presionada. Cerca: ", jugador_cerca, " | Pausa: ", get_tree().paused, " | Libreta: ", Global.libreta_abierta)

	if capa == null:
		if jugador_cerca and not get_tree().paused and not Global.libreta_abierta:
			get_viewport().set_input_as_handled()
			abrir()
			print("Hoja de vida abierta")
	elif juego.anuncio_final.visible:
		get_viewport().set_input_as_handled()
		cerrar()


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


func cerrar() -> void:
	capa.queue_free()
	capa = null
	juego = null
	get_tree().paused = false
