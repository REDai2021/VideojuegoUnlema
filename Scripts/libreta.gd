extends Node

signal item_agregado(item: ItemInfo)
signal libreta_llena
signal libreta_cambio
signal mision_1_completada

const PUNTOS_MISION_1 := ["carteles", "folletos", "noticias"]

var max_espacios := 3      # misión 1: la libreta tiene 3 espacios (según el documento de mecánicas)
var limite_activo := true
var items: Array[ItemInfo] = []

var puntos_visitados: Array[String] = []
var mision_1_cerrada := false
var bonus_hoja_de_vida := 0

func tiene(id: String) -> bool:
	for it in items:
		if it.id == id:
			return true
	return false

func agregar(item: ItemInfo) -> bool:
	if tiene(item.id):
		return false
	if limite_activo and items.size() >= max_espacios:
		libreta_llena.emit()
		return false
	items.append(item)
	item_agregado.emit(item)
	libreta_cambio.emit()
	return true

func quitar(id: String) -> bool:
	if mision_1_cerrada:
		return false
	for i in items.size():
		if items[i].id == id:
			items.remove_at(i)
			libreta_cambio.emit()
			return true
	return false

func items_de_tipo(tipos: Array) -> Array[ItemInfo]:
	var r: Array[ItemInfo] = []
	for it in items:
		if it.tipo in tipos:
			r.append(it)
	return r

func registrar_visita(punto: String) -> void:
	if punto != "" and punto not in puntos_visitados:
		puntos_visitados.append(punto)

func mision_1_lista() -> bool:
	for p in PUNTOS_MISION_1:
		if p not in puntos_visitados:
			return false
	return true

# --- Puntaje (se revisa al ENTREGAR la hoja de vida; explorar es opcional) ---

const PUNTOS_MAX_LIBRETA := 6        # 3 espacios x 2 puntos cada uno
const TIPOS_DATO := ["cartel", "folleto", "noticia"]

func puntaje_libreta() -> int:
	var total := 0
	for it in items_de_tipo(TIPOS_DATO):
		total += it.valor
	return total

# Se llama cuando la hoja de vida se entrega. Revisa lo guardado en la libreta,
# la bloquea (ya no se puede editar) y devuelve todo lo que necesita el recuadro.
func entregar_hoja_de_vida(puntos_cv: int, max_cv: int) -> Dictionary:
	var detalle: Array = []
	for it in items_de_tipo(TIPOS_DATO):
		detalle.append({"titulo": it.titulo, "valor": it.valor})
	var puntos_libreta := puntaje_libreta()

	if puntos_libreta >= 6:
		bonus_hoja_de_vida = 2
	elif puntos_libreta >= 3:
		bonus_hoja_de_vida = 1
	else:
		bonus_hoja_de_vida = 0

	limite_activo = false
	mision_1_cerrada = true
	libreta_cambio.emit()
	mision_1_completada.emit()

	var total := puntos_libreta + puntos_cv
	var maximo := PUNTOS_MAX_LIBRETA + max_cv
	var proporcion := float(total) / float(maxi(maximo, 1))
	var mensaje := "Puntaje bajo: la próxima vez reúne más información y elige las opciones más acordes al perfil."
	if proporcion >= 0.8:
		mensaje = "¡Excelente! Llegaste preparado y tu hoja de vida es muy sólida."
	elif proporcion >= 0.5:
		mensaje = "Buena base, pero puedes reforzar la información y los resultados."

	return {
		"detalle_libreta": detalle,
		"puntos_libreta": puntos_libreta,
		"max_libreta": PUNTOS_MAX_LIBRETA,
		"puntos_cv": puntos_cv,
		"max_cv": max_cv,
		"total": total,
		"maximo": maximo,
		"mensaje": mensaje,
	}
