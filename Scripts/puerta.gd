extends Area2D

@export_file("*.tscn") var escena_destino: String
@export var punto_entrada_destino: String = ""

var aviso: Label
var bloqueo: CollisionShape2D = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	aviso = Label.new()
	aviso.text = "Completa tu hoja de vida"
	aviso.z_index = 100
	aviso.add_theme_font_size_override("font_size", 8)
	aviso.hide()
	add_child(aviso)

	var escena := get_tree().current_scene.scene_file_path.get_file()
	if escena == "Recepcion.tscn" and not Global.hoja_vida_completada:
		crear_bloqueo()


func crear_bloqueo() -> void:
	var forma: CollisionShape2D = $CollisionShape2D

	# Pared invisible del tamaño de la puerta.
	var pared := StaticBody2D.new()
	bloqueo = CollisionShape2D.new()
	bloqueo.shape = forma.shape.duplicate()
	bloqueo.transform = forma.transform
	pared.add_child(bloqueo)
	add_child(pared)

	# La zona de detección queda más ancha que la pared para mostrar el aviso.
	var zona: RectangleShape2D = forma.shape.duplicate()
	zona.size += Vector2(12, 0)
	forma.shape = zona


func _process(_delta: float) -> void:
	# Quita la pared apenas se completa la hoja de vida.
	if bloqueo != null and Global.hoja_vida_completada:
		bloqueo.disabled = true


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player" and not body.is_in_group("player"):
		return

	if bloqueo != null and not Global.hoja_vida_completada:
		aviso.global_position = body.global_position + Vector2(-50, -35)
		aviso.show()
		return

	if escena_destino != "":
		get_tree().set_meta("punto_entrada", punto_entrada_destino)
		get_tree().change_scene_to_file(escena_destino)


func _on_body_exited(_body: Node2D) -> void:
	aviso.hide()
