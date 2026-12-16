extends CanvasLayer

signal minijuego_finalizado(exito: bool)

@onready var circulo_creciente = $BreathingPanel/CenterContainer/VBoxContainer/ZonaJuego/CirculoCreciente
@onready var progreso_label = $BreathingPanel/CenterContainer/VBoxContainer/ProgresoLabel
@onready var resultado_label = $BreathingPanel/CenterContainer/VBoxContainer/ResultadoLabel

var intentos_totales: int = 3
var intentos_realizados: int = 0
var aciertos: int = 0

var esperando: bool = false
var minijuego_terminado: bool = false


func _ready() -> void:
	circulo_creciente.resultado_intento.connect(_on_resultado_intento)

	resultado_label.hide()

	actualizar_progreso()
	iniciar_intento()


func iniciar_intento() -> void:
	if minijuego_terminado:
		return

	esperando = false
	resultado_label.hide()

	circulo_creciente.iniciar_crecimiento()


func _on_resultado_intento(acierto: bool) -> void:
	if esperando or minijuego_terminado:
		return

	esperando = true
	intentos_realizados += 1

	if acierto:
		aciertos += 1
		resultado_label.text = "¡Acertaste!"
	else:
		resultado_label.text = "¡Fallaste!"

	resultado_label.show()
	actualizar_progreso()

	await get_tree().create_timer(1.0).timeout

	if intentos_realizados < intentos_totales:
		iniciar_intento()
	else:
		finalizar_minijuego()


func actualizar_progreso() -> void:
	progreso_label.text = "Intento %d de %d | Aciertos: %d" % [
		intentos_realizados + 1 if intentos_realizados < intentos_totales else intentos_totales,
		intentos_totales,
		aciertos
	]


func finalizar_minijuego() -> void:
	minijuego_terminado = true

	var exito = aciertos >= 2

	if exito:
		resultado_label.text = "¡Minijuego superado!\nHas conseguido %d aciertos." % aciertos
	else:
		resultado_label.text = "Minijuego no superado.\nHas conseguido %d aciertos." % aciertos

	resultado_label.show()

	print("Intentos realizados: ", intentos_realizados)
	print("Aciertos: ", aciertos)
	print("Resultado: ", "ÉXITO" if exito else "FRACASO")

	minijuego_finalizado.emit(exito)
