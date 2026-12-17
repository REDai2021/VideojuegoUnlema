extends CanvasLayer
# Recuadro de resultados que aparece al ENTREGAR la hoja de vida.
# Uso:  var r := RecuadroPuntos.new(); add_child(r); r.mostrar(resumen)
# "resumen" es el diccionario que devuelve Libreta.entregar_hoja_de_vida().

signal cerrado

const FONDO := Color("#163331")
const BORDE := Color("#6EC6B8")
const TEXTO := Color("#F2F7F5")
const SUAVE := Color("#A8F0E2")

var _cerrando := false


func mostrar(r: Dictionary) -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Oscurece lo de atrás y evita clics en la escena mientras el recuadro está abierto
	var oscuro := ColorRect.new()
	oscuro.color = Color(0, 0, 0, 0.6)
	oscuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	oscuro.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(oscuro)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 0)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = FONDO
	estilo.border_color = BORDE
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	panel.add_child(caja)

	caja.add_child(_titulo(str(r.get("titulo", "Hoja de vida entregada")), 14, SUAVE))
	caja.add_child(HSeparator.new())

	# --- Información reunida en la libreta ---
	caja.add_child(_titulo("Información que reuniste", 11, SUAVE, HORIZONTAL_ALIGNMENT_LEFT))
	var detalle: Array = r.get("detalle_libreta", [])
	if detalle.is_empty():
		caja.add_child(_titulo("No tienes datos que den puntos", 10, Color(TEXTO, 0.6), HORIZONTAL_ALIGNMENT_LEFT))
	for d in detalle:
		var v := int(d["valor"])
		caja.add_child(_fila(str(d["titulo"]), "+%d" % v if v > 0 else "0", 10, TEXTO))
	caja.add_child(_fila("Subtotal libreta", "%d / %d" % [r["puntos_libreta"], r["max_libreta"]], 11, SUAVE))
	if r.get("solo_libreta", false):
		caja.add_child(_boton_continuar())
		return

	caja.add_child(HSeparator.new())

	# --- Hoja de vida ---
	caja.add_child(_fila("Hoja de vida", "%d / %d" % [r["puntos_cv"], r["max_cv"]], 11, SUAVE))
	caja.add_child(HSeparator.new())

	# --- Total ---
	caja.add_child(_fila("TOTAL", "%d / %d" % [r["total"], r["maximo"]], 14, Color.WHITE))

	var mensaje := Label.new()
	mensaje.text = str(r.get("mensaje", ""))
	mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mensaje.custom_minimum_size = Vector2(300, 0)
	mensaje.add_theme_font_size_override("font_size", 10)
	mensaje.add_theme_color_override("font_color", TEXTO)
	caja.add_child(mensaje)

	caja.add_child(_boton_continuar())


func _boton_continuar() -> Button:
	var boton := Button.new()
	boton.text = "Continuar  (E)"
	boton.focus_mode = Control.FOCUS_NONE
	boton.add_theme_font_size_override("font_size", 11)
	boton.pressed.connect(_cerrar)
	return boton


func _titulo(texto: String, tam: int, color: Color, alineacion := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alineacion
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l


func _fila(izq: String, der: String, tam: int, color: Color) -> HBoxContainer:
	var fila := HBoxContainer.new()
	var a := Label.new()
	a.text = izq
	a.clip_text = true
	a.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a.add_theme_font_size_override("font_size", tam)
	a.add_theme_color_override("font_color", color)
	var b := Label.new()
	b.text = der
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", color)
	fila.add_child(a)
	fila.add_child(b)
	return fila


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		_cerrar()


func _cerrar() -> void:
	if _cerrando:
		return
	_cerrando = true
	cerrado.emit()
	queue_free()
