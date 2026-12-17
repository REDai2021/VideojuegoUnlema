extends Area2D

signal iniciar_conversacion(npc)

@export var nombre_npc: String
@export_multiline var dialogos: Array[String]

@onready var interaction_prompt: Label = $InteractionPrompt

var jugador_cerca: Player = null


func _ready():
	add_to_group("npcs")

	interaction_prompt.text = "[E]"
	interaction_prompt.hide()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	crear_cuerpo()

func _process(_delta):
	interaction_prompt.visible = jugador_cerca != null and puede_hablar()


# La recepcionista solo habla cuando tiene algo nuevo que decir.
func puede_hablar() -> bool:
	if nombre_npc != "Recepcionista":
		return true

	if Global.hoja_vida_completada:
		return not Global.escucho_entrega

	return not Global.hablo_recepcionista


func _on_body_entered(body):
	if body is Player:
		jugador_cerca = body


func _on_body_exited(body):
	if body == jugador_cerca:
		jugador_cerca = null


func _unhandled_input(event):
	if event.is_action_pressed("interact") and jugador_cerca != null and puede_hablar():
		iniciar_conversacion.emit(self)

		if nombre_npc == "Recepcionista" and Global.hoja_vida_completada:
			Global.escucho_entrega = true

		get_viewport().set_input_as_handled()
		
		
func crear_cuerpo() -> void:
	var cuerpo := StaticBody2D.new()
	var colision := CollisionShape2D.new()
	var forma := RectangleShape2D.new()
	forma.size = Vector2(16, 12)
	colision.shape = forma
	colision.position = Vector2(0, 8)  # A la altura de los pies.
	cuerpo.add_child(colision)
	add_child(cuerpo)
