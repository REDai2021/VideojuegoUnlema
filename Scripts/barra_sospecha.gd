extends CanvasLayer

@onready var barra: TextureProgressBar = $Barra


func _ready() -> void:
	barra.min_value = 0
	barra.max_value = 100
	barra.value = 0


func actualizar_nervios(valor: int) -> void:
	barra.value = clampi(valor, 0, 100)
