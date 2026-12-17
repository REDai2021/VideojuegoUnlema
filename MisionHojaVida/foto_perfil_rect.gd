extends TextureRect

func _ready() -> void:
	call_deferred("actualizar_foto")

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
		actualizar_foto()

func actualizar_foto() -> void:
	texture = Global.obtener_foto_perfil()
