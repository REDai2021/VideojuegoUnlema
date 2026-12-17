extends CharacterBody2D
class_name Player
@onready var spawn = get_parent().get_node("spawn")
@onready var anim = $AnimatedSprite2D

# Posición
var posicion_inicio: Vector2
var posicion_anterior: Vector2

# Movimiento
@export var speed := 150.0
var celda := 32
var se_mueve := false

# Dirección
var direccion_actual := Vector2.ZERO
var direccion_str := "abajo"

# Control
var bloqueado := false
var skin: String = ""

func _ready():
	posicion_inicio = spawn.global_position
	aplicar_apariencia_desde_global()
	actualizar_animacion()

func aplicar_apariencia_desde_global() -> void:
	print("Skin asignado a Player: ", skin)
	match Global.personaje_elegido:
		"creative":
			print("entró a creative")
			skin = "2"
		"strategist":
			print("entro a strategist")
			skin = "1"
	print("Skin asignado a Player: ", skin)

func actualizar_animacion():
	var nombre := ""
	if se_mueve:
		nombre = skin + "_caminar_" + direccion_str
	else:
		nombre = skin + "_quieto_" + direccion_str
	if anim.animation != nombre:
		anim.play(nombre)
		


func finalizar():
	se_mueve = false
	actualizar_animacion()
	
