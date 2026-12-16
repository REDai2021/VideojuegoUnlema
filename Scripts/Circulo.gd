
extends Control

signal resultado_intento(acierto: bool)

@export var radio: float = 15.0
@export var color: Color = Color.WHITE
@export var grosor: float = 4.0

@export var velocidad_crecimiento: float = 60.0
@export var creciendo: bool = false

@export var radio_objetivo: float = 75.0
@export var tolerancia: float = 9.0

var radio_inicial: float


func _ready() -> void:
	radio_inicial = radio



func _process(delta: float) -> void:
	if not creciendo:
		return

	radio += velocidad_crecimiento * delta

	# Si alcanza el límite máximo, el intento se considera fallido.
	if radio >= radio_objetivo + tolerancia:
		radio = radio_objetivo + tolerancia
		queue_redraw()
		evaluar_intento(false)
		return

	queue_redraw()

	# Si el jugador presiona espacio, evaluamos su precisión.
	if Input.is_action_just_pressed("intentar"):
		var acierto = absf(radio - radio_objetivo) <= tolerancia
		evaluar_intento(acierto)


func evaluar_intento(acierto: bool) -> void:
	if not creciendo:
		return

	creciendo = false

	resultado_intento.emit(acierto)

	print("¡Acertaste!" if acierto else "¡Fallaste!")


func iniciar_crecimiento() -> void:
	radio = radio_inicial
	creciendo = true
	queue_redraw()


func detener_crecimiento() -> void:
	creciendo = false


func _draw() -> void:
	var centro = size / 2.0

	draw_arc(
		centro,
		radio,
		0.0,
		TAU,
		64,
		color,
		grosor,
		true
	)
