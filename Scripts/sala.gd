extends Node2D

@onready var dialogue_panel = $DialogueLayer/DialogueUI/DialoguePanel
@onready var name_label = $DialogueLayer/DialogueUI/DialoguePanel/MarginContainer/VBoxContainer/NameLabel
@onready var dialogue_text = $DialogueLayer/DialogueUI/DialoguePanel/MarginContainer/VBoxContainer/DialogueText
@onready var continue_label = $DialogueLayer/DialogueUI/DialoguePanel/MarginContainer/VBoxContainer/ContinueLabel
@onready var player_state_machine: StateMachine = $Player/StateMachine
@onready var start_interview_dialog: ConfirmationDialog = get_node_or_null("StartInterviewDialog")
@onready var entrevista_ui = get_node_or_null("EntrevistaUI")
@onready var barra_sospecha = get_node_or_null("BarraSospecha")

@export var minijuego_respira_escena: PackedScene

var minijuego_actual: Node = null

var dialogue_active := false
var dialogue_index := 0

var current_npc = null
var dialogue_lines: Array[String] = []

var tecla_a_anterior := false
var tecla_d_anterior := false
var tecla_e_anterior := false

var esperar_soltar_e := false
var opcion_seleccionada := "aceptar"

var preguntas: Array[Dictionary] = [
	{
		"pregunta": "¿Por qué deberíamos contratarte a ti y no a otra persona?",
		"opciones": [
			{"texto": "Creo que deberían contratarme porque necesito una oportunidad laboral y estoy seguro de que puedo aprender rápidamente lo que me pidan. Considero que con el tiempo podría acostumbrarme a las funciones del puesto.",
			"valor": 0,
			"retroalimentacion": "Elegiste esta opción mostrando inicialmente tu interés en el puesto, es importante mencionar las habilidades relevantes, así como la adecuación en objetivos personales y de la organización."},
			{"texto": "Considero que puedo aportar al equipo gracias a mis conocimientos, mi capacidad para adaptarme a diferentes situaciones y mi disposición para aprender. Además, me interesa asumir nuevos retos y contribuir al cumplimiento de los objetivos de la empresa",
			"valor": 2,
			"retroalimentacion": "Elegiste la mejor opción, inicia con una respuesta entusiasta, transformaste la información previa que tenías y le añadiste la perspectiva futura de tus intereses futuros y cómo se alinean con los de la organización."},
			{"texto": "Me considero una persona comprometida, responsable y con facilidad para trabajar con otras personas. Procuro cumplir con mis actividades y mantener una buena disposición frente a las tareas que se me asignan.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, mencionaste características tuyas relacionadas al trabajo en equipo, a la actitud ante tareas y a la responsabilidad, las cuales conociste antes en los datos de la primera misión."},
			{"texto": "Pienso que soy una buena opción porque tengo interés en adquirir experiencia, fortalecer mis habilidades y demostrar que puedo desempeñarme adecuadamente en las responsabilidades del cargo.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, tu respuesta demuestra una buena actitud ante los retos, ten en cuenta el grado de alineamiento de tus objetivos y los de la organización."}
		]
	},
	{
		"pregunta": "Revisando tu hoja de vida, esta menciona que acabas de graduarte y no tienes experiencia laboral previa, ¿Por qué deberíamos contratarte?",
		"opciones": [
			{"texto": "Aunque todavía no cuento con experiencia laboral formal, durante mi formación adquirí conocimientos y desarrollé habilidades que puedo aplicar en este cargo. Tengo iniciativa, disposición para aprender y motivación para asumir responsabilidades y crecer profesionalmente.",
			"valor": 2,
			"retroalimentacion": "¡Elegiste la mejor opción! Reconociste los conocimientos y las habilidades adquiridas durante tu formación, además de demostrar iniciativa y disposición para aprender. Recuerda que la falta de experiencia laboral no impide destacar tu potencial y tus capacidades."},
			{"texto": "Durante mi formación académica tuve la oportunidad de realizar diferentes actividades y trabajos en equipo que me permitieron desarrollar habilidades de comunicación, organización y cumplimiento de responsabilidades.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción. Destacaste habilidades importantes desarrolladas durante tu formación académica, como la comunicación, la organización y el trabajo en equipo. Para mejorar, explica cómo estas competencias pueden contribuir al desempeño del cargo."},
			{"texto": "Considero que mi formación profesional me ha brindado herramientas suficientes para comenzar a desempeñarme en el campo laboral. Además, tengo interés en conocer cómo funcionan los procesos dentro de una organización.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción. Demostraste confianza en los conocimientos adquiridos durante tu formación e interés por aprender sobre el entorno laboral. Podrías fortalecer tu respuesta mencionando habilidades específicas que puedas aportar a la organización."},
			{"texto": "Aunque no tengo experiencia laboral, considero que puedo desempeñarme bien porque aprendí varios conceptos durante la carrera. Espero que las actividades del cargo no sean demasiado diferentes de lo que estudié.",
			"valor": 0,
			"retroalimentacion": "Tu respuesta reconoce los conocimientos adquiridos durante tu formación, pero expresiones como «espero que las actividades del cargo no sean demasiado diferentes» pueden transmitir inseguridad. Procura mostrar mayor confianza en tus capacidades y disposición para afrontar nuevos desafíos."}
		]
		
	},
	{
		"pregunta": "¿Cuál es tu mayor debilidad y qué estás haciendo para mejorarla?",
		"opciones": [
			{"texto": "A veces tengo dificultades para organizar varias actividades cuando debo realizarlas al mismo tiempo. Para mejorar, estoy utilizando listas de tareas y estableciendo prioridades que me permitan cumplir con mis responsabilidades.",
			"valor": 1,
			"retroalimentacion": "Has elegido una buena opción, reconocer tus debilidades es importante, así como explicar acciones que estás haciendo para mejorar."},
			{"texto": "En ocasiones me cuesta expresar mis ideas cuando estoy frente a varias personas. Por eso, estoy intentando participar con mayor frecuencia en reuniones y actividades grupales para fortalecer mi seguridad al comunicarse.",
			"valor": 1,
			"retroalimentacion": " Elegiste una buena opción, aunque reconoces tu debilidad es importante que realices acciones para poder mejorar."},
			{"texto": "Una de mis principales debilidades es que a veces me cuesta delegar responsabilidades porque quiero asegurarme de que todo salga bien. Para mejorar, estoy aprendiendo a confiar en las capacidades de los demás y a distribuir las tareas de manera más equilibrada.",
			"valor": 2,
			"retroalimentacion": "Elegiste la mejor opción, reconoces tu debilidad y propones alternativas activas para mejorar en torno a esto, delegar responsabilidades es una habilidad bastante importante en un contexto organizacional."},
			{"texto": "Considero que soy una persona bastante exigente conmigo misma y me gusta que las cosas salgan bien. Sin embargo, no creo que esto represente una dificultad importante, ya que siempre intento mantener un buen desempeño.",
			"valor": 0,
			"retroalimentacion": "Elegiste una opción que no menciona ninguna debilidad, como es natural todas las personas tenemos fortalezas y oportunidades de mejora, también es importante reconocer momentos de descanso y apoyo."}
		]
	},
	{
		"pregunta": "¿Qué debería una persona contratada para el rol que necesitamos en los primeros tres meses?",
		"opciones": [
			{"texto": "Aprender los procesos y herramientas del equipo, estar dispuesta a recibir retroalimentación y entregar informes de desde el inicio.",
			"valor": 2,
			"retroalimentacion": "Elegiste la mejor opción, combinas aprendizaje, comunicación y un aporte temprano."},
			{"texto": "Enfocarse en cumplir estrictamente las tareas asignadas y observar cómo trabaja el equipo para aprender rápido las tareas asignadas.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, el desarrollo de actividades y tareas es importante dentro de tu nuevo rol como base sólida, siempre se debe complementar con otro tipo de medidas."},
			{"texto": "Entender los objetivos de su rol y construir relaciones de confianza con sus compañeros.",
			"valor": 1,
			"retroalimentacion": "Tu respuesta indica que es importante para ti conocer una perspectiva más amplia de tu rol, valoradas las expectativas de tu rol desde el primer momento."},
			{"texto": "Participar dando ideas sólo cuando es requerido, una persona inexperta no debe encargarse de gestionarlo todo.",
			"valor": 0,
			"retroalimentacion": "Tu respuesta indica una actitud inicial de incertidumbre ante tu rol, es importante que reconozcas procesos de participación, reconocimiento de tu equipo de trabajo y tu involucramiento como elementos importantes de la adaptación."}
		]
	},
	{
		"pregunta": "¿Cuáles consideras que son típicamente las cosas más difíciles al trabajar en equipo siendo un nuevo miembro dentro de una organización?",
		"opciones": [
			{"texto": "Entrar en el grupo de pie, las dinámicas y los códigos de comunicación, manejo de tiempo y de trabajo son relevantes y es importante ponerse al día con estos.",
			"valor": 2,
			"retroalimentacion": "Elegiste la mejor opción, es importante identificar dificultades latentes y proponer alternativas adecuadas para poder afrontarlas desde tus actitudes y aptitudes."},
			{"texto": "Ajustar mis ideas y participaciones a la forma de trabajo del equipo u organización, es importante que sea de forma respetuosa y articulada.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, mostrando flexibilidad y consideración por las dinámicas de trabajo previas de tu grupo."},
			{"texto": "Lograr que el equipo deposite su confianza y algunas tareas para mí, encontrar mi rol y mi espacio.",
			"valor": 1,
			"retroalimentacion": "Tu respuesta muestra que efectivamente es una dificultad real, sin embargo es responsable y deseable que confíes en tus habilidades de comunicación, de organización y de conocimiento técnico para resolver esta dificultad."},
			{"texto": "Preguntar algunas dudas que tenga, es posible que el equipo tenga su forma de hacer las cosas.",
			"valor": 0,
			"retroalimentacion": "Tu respuesta indica una dificultad común, sin embargo es importante abordarla desde el inicio de tu proceso de contratación con directrices más claras de tu rol."}
		]
	}
]

var preguntas_2: Array[Dictionary] = [
	{
		"pregunta": "¿Por qué deberíamos contratarte a ti y no a otra persona?",
		"opciones": [
			{"texto": "Creo que deberían contratarme porque necesito una oportunidad laboral y estoy seguro de que puedo aprender rápidamente lo que me pidan. Considero que con el tiempo podría acostumbrarme a las funciones del puesto.",
			"valor": 0,
			"retroalimentacion": "Elegiste esta opción mostrando inicialmente tu interés en el puesto, es importante mencionar las habilidades relevantes, así como la adecuación en objetivos personales y de la organización."},
			{"texto": "Considero que deberían contratarme porque necesito el trabajo y estoy dispuesto a hacer lo que me pidan. No tengo muy claro qué podría aportar a la empresa, pero espero aprender a medida que me indiquen cómo hacer las cosas.",
			"valor": 0,
			"retroalimentacion": "Tu respuesta no permite identificar con claridad qué puedes aportar a la organización. Es importante reconocer tus habilidades y relacionarlas con las necesidades del cargo."},
			{"texto": "Me considero una persona comprometida, responsable y con facilidad para trabajar con otras personas. Procuro cumplir con mis actividades y mantener una buena disposición frente a las tareas que se me asignan.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, mencionaste características tuyas relacionadas al trabajo en equipo, a la actitud ante tareas y a la responsabilidad, las cuales conociste antes en los datos de la primera misión."},
			{"texto": "Pienso que soy una buena opción porque tengo interés en adquirir experiencia, fortalecer mis habilidades y demostrar que puedo desempeñarme adecuadamente en las responsabilidades del cargo.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, tu respuesta demuestra una buena actitud ante los retos, ten en cuenta el grado de alineamiento de tus objetivos y los de la organización."}
		]
	},
	{
		"pregunta": "Revisando tu hoja de vida, esta menciona que acabas de graduarte y no tienes experiencia laboral previa, ¿Por qué deberíamos contratarte?",
		"opciones": [
			{"texto": "Aunque no tengo experiencia laboral, considero que la empresa debería darme la oportunidad de aprender. Por ahora no sabría decir qué habilidades podría aportar al cargo, pero espero que mis compañeros puedan orientarme en las tareas que deba realizar.",
			"valor": 0,
			"retroalimentacion": "Aunque muestras disposición para aprender, es importante que reconozcas los conocimientos y las habilidades que ya has desarrollado y cómo podrías aplicarlos en el puesto."},
			{"texto": "Durante mi formación académica tuve la oportunidad de realizar diferentes actividades y trabajos en equipo que me permitieron desarrollar habilidades de comunicación, organización y cumplimiento de responsabilidades.",
			"valor": 1,
			"retroalimentacion": "Retroalimentación B"},
			{"texto": "Considero que mi formación profesional me ha brindado herramientas suficientes para comenzar a desempeñarme en el campo laboral. Además, tengo interés en conocer cómo funcionan los procesos dentro de una organización.",
			"valor": 1,
			"retroalimentacion": "Retroalimentación C"},
			{"texto": "Aunque no tengo experiencia laboral, considero que puedo desempeñarme bien porque aprendí varios conceptos durante la carrera. Espero que las actividades del cargo no sean demasiado diferentes de lo que estudié.",
			"valor": 0,
			"retroalimentacion": "Retroalimentación D"}
		]
		
	},
	{
		"pregunta": "¿Cuál es tu mayor debilidad y qué estás haciendo para mejorarla?",
		"opciones": [
			{"texto": "A veces tengo dificultades para organizar varias actividades cuando debo realizarlas al mismo tiempo. Para mejorar, estoy utilizando listas de tareas y estableciendo prioridades que me permitan cumplir con mis responsabilidades.",
			"valor": 1,
			"retroalimentacion": "Has elegido una buena opción, reconocer tus debilidades es importante, así como explicar acciones que estás haciendo para mejorar."},
			{"texto": "En ocasiones me cuesta expresar mis ideas cuando estoy frente a varias personas. Por eso, estoy intentando participar con mayor frecuencia en reuniones y actividades grupales para fortalecer mi seguridad al comunicarse.",
			"valor": 1,
			"retroalimentacion": " Elegiste una buena opción, aunque reconoces tu debilidad es importante que realices acciones para poder mejorar."},
			{"texto": "No considero que tenga debilidades importantes que puedan afectar mi desempeño. Generalmente, cuando algo no sale bien, prefiero concentrarme en otras tareas y continuar trabajando.",
			"valor": 0,
			"retroalimentacion": "Reconocer las propias debilidades y tomar medidas para mejorarlas es fundamental para el desarrollo profesional."},
			{"texto": "Considero que soy una persona bastante exigente conmigo misma y me gusta que las cosas salgan bien. Sin embargo, no creo que esto represente una dificultad importante, ya que siempre intento mantener un buen desempeño.",
			"valor": 0,
			"retroalimentacion": "Elegiste una opción que no menciona ninguna debilidad, como es natural todas las personas tenemos fortalezas y oportunidades de mejora, también es importante reconocer momentos de descanso y apoyo."}
		]
	},
	{
		"pregunta": "¿Qué debería una persona contratada para el rol que necesitamos en los primeros tres meses?",
		"opciones": [
			{"texto": "Considero que lo más importante es esperar a que me asignen tareas y seguir las instrucciones que me den. Prefiero no involucrarme demasiado en otros procesos hasta tener suficiente experiencia en la organización.",
			"valor": 0,
			"retroalimentacion": "Es importante asumir una actitud proactiva durante la adaptación al puesto, en lugar de limitarse a esperar instrucciones."},
			{"texto": "Enfocarse en cumplir estrictamente las tareas asignadas y observar cómo trabaja el equipo para aprender rápido las tareas asignadas.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, el desarrollo de actividades y tareas es importante dentro de tu nuevo rol como base sólida, siempre se debe complementar con otro tipo de medidas."},
			{"texto": "Entender los objetivos de su rol y construir relaciones de confianza con sus compañeros.",
			"valor": 1,
			"retroalimentacion": "Tu respuesta indica que es importante para ti conocer una perspectiva más amplia de tu rol, valoradas las expectativas de tu rol desde el primer momento."},
			{"texto": "Participar dando ideas sólo cuando es requerido, una persona inexperta no debe encargarse de gestionarlo todo.",
			"valor": 0,
			"retroalimentacion": "Tu respuesta indica una actitud inicial de incertidumbre ante tu rol, es importante que reconozcas procesos de participación, reconocimiento de tu equipo de trabajo y tu involucramiento como elementos importantes de la adaptación."}
		]
	},
	{
		"pregunta": "¿Cuáles consideras que son típicamente las cosas más difíciles al trabajar en equipo siendo un nuevo miembro dentro de una organización?",
		"opciones": [
			{"texto": "Creo que lo más difícil es acostumbrarme a la forma de trabajar de los demás. Por eso, preferiría concentrarme en mis propias tareas y evitar involucrarme demasiado en las dinámicas del equipo hasta sentirme más seguro.",
			"valor": 0,
			"retroalimentacion": "La colaboración y la comunicación son fundamentales para integrarse a un equipo de trabajo. Concentrarse exclusivamente en las tareas individuales puede dificultar esa adaptación."},
			{"texto": "Ajustar mis ideas y participaciones a la forma de trabajo del equipo u organización, es importante que sea de forma respetuosa y articulada.",
			"valor": 1,
			"retroalimentacion": "Elegiste una buena opción, mostrando flexibilidad y consideración por las dinámicas de trabajo previas de tu grupo."},
			{"texto": "Lograr que el equipo deposite su confianza y algunas tareas para mí, encontrar mi rol y mi espacio.",
			"valor": 1,
			"retroalimentacion": "Tu respuesta muestra que efectivamente es una dificultad real, sin embargo es responsable y deseable que confíes en tus habilidades de comunicación, de organización y de conocimiento técnico para resolver esta dificultad."},
			{"texto": "Preguntar algunas dudas que tenga, es posible que el equipo tenga su forma de hacer las cosas.",
			"valor": 0,
			"retroalimentacion": "Tu respuesta indica una dificultad común, sin embargo es importante abordarla desde el inicio de tu proceso de contratación con directrices más claras de tu rol."}
		]
	}
]

var pregunta_actual: int = 0
var puntuacion_total: int = 0
var respuestas_poco_satisfactorias: int = 0

# Sistema de nervios del jugador.
var nervios: int = 0

# Impide volver a ofrecer el minijuego hasta que los nervios
# bajen de 60 puntos.
var minijuego_bloqueado: bool = false

var reintento_respira_pendiente: bool = false

# Indica si el jugador ya aprobó la entrevista.
var entrevista_aprobada: bool = false

# Identifica cuándo se está mostrando el diálogo del resultado.
var dialogo_resultado_entrevista: bool = false

func actualizar_nervios(puntuacion: int) -> void:

	if puntuacion == 2:
		nervios += 10

	elif puntuacion == 1:
		nervios += 30

	elif puntuacion == 0:
		nervios += 50

	# Evitar que los nervios superen los 100 puntos.
	nervios = clampi(nervios, 0, 100)
	
	# Si el jugador había fracasado, permitir un nuevo intento.
	if reintento_respira_pendiente:
		minijuego_bloqueado = false
		reintento_respira_pendiente = false

	# Si los nervios bajan de 60, se desbloquea el minijuego.
	if nervios < 60:
		minijuego_bloqueado = false
		
	# Mostrar el botón cuando los nervios lleguen a 60.
	var minijuego_disponible = nervios >= 60 and not minijuego_bloqueado

	entrevista_ui.actualizar_boton_respirar(minijuego_disponible)

	print("Nivel de nervios: ", nervios, "/100")
	
	if barra_sospecha != null:
		barra_sospecha.actualizar_nervios(nervios)

func _ready() -> void:
	dialogue_panel.hide()
	
	if start_interview_dialog != null:
		start_interview_dialog.confirmed.connect(_on_start_interview_confirmed)
		start_interview_dialog.canceled.connect(_on_start_interview_canceled)
		
	if entrevista_ui != null:
		entrevista_ui.respuesta_confirmada.connect(_on_respuesta_confirmada)
		entrevista_ui.continuar_solicitado.connect(_on_continuar_entrevista)
		entrevista_ui.iniciar_minijuego_respiracion.connect(_on_iniciar_minijuego_respiracion)

	# Buscar todos los NPC de esta escena y conectar sus señales.
	var npcs = get_tree().get_nodes_in_group("npcs")

	for npc in npcs:
		if not npc.iniciar_conversacion.is_connected(_on_npc_iniciar_conversacion):
			npc.iniciar_conversacion.connect(_on_npc_iniciar_conversacion)

	# Ubicar al jugador en el punto de entrada correspondiente.
	if get_tree().has_meta("punto_entrada"):
		var nombre_punto: String = get_tree().get_meta("punto_entrada")
		get_tree().remove_meta("punto_entrada")

		var marcador = find_child(nombre_punto, true, false)

		if marcador and has_node("Player"):
			$Player.global_position = marcador.global_position
		
		#if entrevista_ui != null:
			#entrevista_ui.respuesta_confirmada.connect(_on_respuesta_confirmada)


func _on_npc_iniciar_conversacion(npc) -> void:
	if dialogue_active:
		return

	if npc.nombre_npc == "Recepcionista":
		if Global.hoja_vida_completada:
			dialogue_lines = [
				"Hemos recibido tu hoja de vida. ¡Felicidades! Has completado el primer paso para comenzar a trabajar en Vertex Solutions.",
				"Para continuar con tu proceso de selección, por favor, dirígete a la oficina.",
				"Allí podrás realizar la entrevista laboral. ¡Muchos éxitos!"
			]
		elif Global.hablo_recepcionista:
			return  # Ya dio las instrucciones y falta la hoja de vida.
		else:
			dialogue_lines = npc.dialogos.duplicate()
			Global.hablo_recepcionista = true
	else:
		dialogue_lines = npc.dialogos.duplicate()

	if dialogue_lines.is_empty():
		return

	current_npc = npc
	dialogue_index = 0
	dialogue_active = true

	player_state_machine.change_to("Interactuar")

	name_label.text = npc.nombre_npc
	continue_label.text = "Presiona E para continuar"

	dialogue_panel.show()
	mostrar_dialogo()


func mostrar_dialogo() -> void:
	dialogue_text.text = dialogue_lines[dialogue_index]


func avanzar_dialogo() -> void:
	dialogue_index += 1

	if dialogue_index < dialogue_lines.size():
		mostrar_dialogo()
	else:
		finalizar_dialogo()


func finalizar_dialogo() -> void:
	dialogue_active = false
	dialogue_panel.hide()

	# Si acaba de terminar el diálogo con el resultado
	# de la entrevista, simplemente devolver el movimiento.
	if dialogo_resultado_entrevista:
		dialogo_resultado_entrevista = false

		player_state_machine.change_to(
			player_state_machine.default_state.name
		)

		current_npc = null
		return

	# Comprobar si el diálogo pertenece al entrevistador.
	if start_interview_dialog != null and current_npc != null and current_npc.nombre_npc == "Entrevistador":

		# Si ya aprobó, no volver a ofrecer la entrevista.
		if entrevista_aprobada:
			player_state_machine.change_to(
				player_state_machine.default_state.name
			)

			current_npc = null
			return

		start_interview_dialog.title = "Entrevista laboral"
		start_interview_dialog.dialog_text = "¿Desea comenzar la entrevista?"
		start_interview_dialog.ok_button_text = "Aceptar"
		start_interview_dialog.cancel_button_text = "Rechazar"

		opcion_seleccionada = "aceptar"
		esperar_soltar_e = true

		start_interview_dialog.popup_centered()
		start_interview_dialog.get_ok_button().grab_focus()
		return

	# Si no es el entrevistador, finalizar normalmente.
	player_state_machine.change_to(
		player_state_machine.default_state.name
	)

	current_npc = null

func _input(event: InputEvent) -> void:
	if not dialogue_active:
		return
	var clic: bool = event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and current_npc != null and current_npc.nombre_npc == "Recepcionista"

	if event.is_action_pressed("interact") or clic:
		avanzar_dialogo()
		get_viewport().set_input_as_handled()

func _on_start_interview_confirmed() -> void:
	print("El jugador aceptó comenzar la entrevista.")

	pregunta_actual = 0
	puntuacion_total = 0
	respuestas_poco_satisfactorias = 0
	nervios = 0
	reintento_respira_pendiente = false
	
	if barra_sospecha != null:
		barra_sospecha.actualizar_nervios(nervios)
	
	minijuego_bloqueado = false
	
	# Reiniciar el sistema de nervios.
	nervios = 0
	minijuego_bloqueado = false

	if entrevista_ui != null:
		entrevista_ui.reiniciar_puntuacion()
		entrevista_ui.actualizar_boton_respirar(false)
		mostrar_pregunta_actual()

	current_npc = null

func _on_start_interview_canceled() -> void:
	print("El jugador rechazó comenzar la entrevista.")

	player_state_machine.change_to(
		player_state_machine.default_state.name
	)

	current_npc = null

func _process(_delta: float) -> void:
	if start_interview_dialog == null or not start_interview_dialog.visible:
		tecla_a_anterior = false
		tecla_d_anterior = false
		tecla_e_anterior = false
		return

	var tecla_a = Input.is_physical_key_pressed(KEY_A)
	var tecla_d = Input.is_physical_key_pressed(KEY_D)
	var tecla_e = Input.is_physical_key_pressed(KEY_E)

	# Evitar que la E que terminó el diálogo
	# confirme inmediatamente la entrevista.
	if esperar_soltar_e:
		if not tecla_e:
			esperar_soltar_e = false

		tecla_a_anterior = tecla_a
		tecla_d_anterior = tecla_d
		tecla_e_anterior = tecla_e
		return

	# A: seleccionar Aceptar.
	if tecla_a and not tecla_a_anterior:
		opcion_seleccionada = "aceptar"
		start_interview_dialog.get_ok_button().grab_focus()
		print("Seleccionando: Aceptar")

	# D: seleccionar Rechazar.
	if tecla_d and not tecla_d_anterior:
		opcion_seleccionada = "rechazar"
		start_interview_dialog.get_cancel_button().grab_focus()
		print("Seleccionando: Rechazar")

	# E: ejecutar la opción seleccionada.
	if tecla_e and not tecla_e_anterior:
		print("Confirmando selección: ", opcion_seleccionada)

		start_interview_dialog.hide()

		if opcion_seleccionada == "aceptar":
			_on_start_interview_confirmed()
		else:
			_on_start_interview_canceled()

	tecla_a_anterior = tecla_a
	tecla_d_anterior = tecla_d
	tecla_e_anterior = tecla_e

func _on_respuesta_confirmada(
	puntuacion: int,
	indice_opcion: int,
	retroalimentacion: String
) -> void:

	puntuacion_total += puntuacion
	
	actualizar_nervios(puntuacion)

	if puntuacion < 2:
		respuestas_poco_satisfactorias += 1

	entrevista_ui.actualizar_puntuacion(
		puntuacion_total,
		puntuacion
	)

	entrevista_ui.mostrar_retroalimentacion(retroalimentacion)

	print("Puntuación obtenida: ", puntuacion)
	print("Puntuación acumulada: ", puntuacion_total, "/10")
	print("Respuestas poco satisfactorias: ", respuestas_poco_satisfactorias)


func mostrar_pregunta_actual() -> void:
	var pregunta: Dictionary

	if nervios >= 80:
		pregunta = preguntas_2[pregunta_actual].duplicate(true)
	else:
		pregunta = preguntas[pregunta_actual].duplicate(true)

	entrevista_ui.mostrar_pregunta(
		pregunta,
		pregunta_actual + 1,
		preguntas.size()
	)


func _on_continuar_entrevista() -> void:

	pregunta_actual += 1

	if pregunta_actual < preguntas.size():
		mostrar_pregunta_actual()

	else:
		finalizar_entrevista()

func finalizar_entrevista() -> void:
	print("Entrevista finalizada.")
	print("Puntuación final: ", puntuacion_total, "/10")

	entrevista_ui.cerrar_entrevista()

	var mensajes_resultado: Array[String] = []

	if puntuacion_total >= 7:

		# El jugador aprobó la entrevista.
		entrevista_aprobada = true

		mensajes_resultado = [
			"¡Excelente trabajo! Has demostrado tener las habilidades y la actitud que buscamos."
		]

	else:

		# El jugador no aprobó la entrevista.
		mensajes_resultado = [
			"Lo lamentamos, pero creemos que todavía no cumples con el perfil que buscamos para este puesto.",
			"Te recomendamos seguir fortaleciendo tus habilidades y prepararte mejor para futuras oportunidades.",
			"¡Inténtalo de nuevo!"
		]

	# Mostrar el resultado mediante el sistema de diálogos existente.
	dialogo_resultado_entrevista = true
	dialogue_lines = mensajes_resultado
	dialogue_index = 0
	dialogue_active = true

	name_label.text = "Entrevistador"
	continue_label.text = "Presiona E para continuar"

	player_state_machine.change_to("Interactuar")

	dialogue_panel.show()
	mostrar_dialogo()


func _on_iniciar_minijuego_respiracion() -> void:

	# Evitar iniciar varias instancias simultáneamente.
	if minijuego_actual != null:
		return

	# Bloquear temporalmente nuevas oportunidades.
	minijuego_bloqueado = true

	entrevista_ui.actualizar_boton_respirar(false)

	# Ocultar la interfaz de la entrevista.
	entrevista_ui.hide()

	# Crear e iniciar el minijuego.
	minijuego_actual = minijuego_respira_escena.instantiate()

	add_child(minijuego_actual)

	# Conectar la señal que informa el resultado.
	minijuego_actual.minijuego_finalizado.connect(
		_on_minijuego_finalizado
	)

	print("Iniciando minijuego de respiración.")

func _on_minijuego_finalizado(exito: bool) -> void:

	print("Minijuego finalizado.")

	if exito:
		nervios = maxi(0, nervios - 40)
		
		if barra_sospecha != null:
			barra_sospecha.actualizar_nervios(nervios)

		print("¡Minijuego superado!")
		print("Los nervios disminuyeron en 40 puntos.")

	else:
		print("Minijuego no superado.")
		print("Los nervios permanecen iguales.")
		
		reintento_respira_pendiente = true

	# Si los nervios bajan de 60, se desbloquea nuevamente.
	if nervios < 60:
		minijuego_bloqueado = false

	print("Nivel actual de nervios: ", nervios, "/100")

	# Eliminar la instancia del minijuego.
	minijuego_actual.queue_free()
	minijuego_actual = null

	# Recuperar la interfaz de entrevista.
	entrevista_ui.show()

	# Actualizar la disponibilidad del botón.
	var disponible = nervios >= 60 and not minijuego_bloqueado

	entrevista_ui.actualizar_boton_respirar(disponible)
