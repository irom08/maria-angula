extends CanvasLayer
# Caja de diálogo (texto letra por letra y opciones), objetivo en pantalla,
# aviso de "[E] Hablar" y títulos de capítulo.

signal siguiente
signal eligio(indice: int)

var abierto = false
var escribiendo = false
var esperando_opcion = false
var letras = 0.0
var velocidad_texto = 45.0  # letras por segundo
var parpadeo = 0.0

# Nombre y retrato de cada personaje. "" es el narrador.
var personajes = {
	"": {"nombre": "", "retrato": ""},
	"maria": {"nombre": "María Angula", "retrato": "res://assets/sprites/retrato_maria.png"},
	"alfonso": {"nombre": "Alfonso", "retrato": "res://assets/sprites/retrato_alfonso.png"},
	"mercedes": {"nombre": "Doña Mercedes", "retrato": "res://assets/sprites/retrato_mercedes.png"},
	"difunto": {"nombre": "El difunto", "retrato": "res://assets/sprites/retrato_difunto.png"},
	"voz": {"nombre": "???", "retrato": ""},
	"evelyn": {"nombre": "Doña Evelyn", "retrato": "res://assets/sprites/retrato_evelyn.png"},
	"juanito": {"nombre": "Juanito", "retrato": "res://assets/sprites/retrato_juanito.png"},
	"cura": {"nombre": "Padre Anselmo", "retrato": "res://assets/sprites/retrato_cura.png"},
	"sepulturero": {"nombre": "Sepulturero", "retrato": "res://assets/sprites/retrato_sepulturero.png"},
}

@onready var caja = $Caja
@onready var marco = $Caja/Fila/Marco
@onready var retrato = $Caja/Fila/Marco/Retrato
@onready var nombre = $Caja/Fila/Columna/Nombre
@onready var texto = $Caja/Fila/Columna/Texto
@onready var opciones = $Caja/Fila/Columna/Opciones
@onready var flecha = $Caja/Fila/Columna/Flecha
@onready var objetivo = $Objetivo
@onready var objetivo_texto = $Objetivo/Texto
@onready var aviso = $Aviso
@onready var titulo = $Titulo


# --- Barra de mentiras (arriba a la derecha) ---
var panel_mentiras: PanelContainer
var barra_mentiras: ProgressBar
var texto_mentiras: Label
var mentiras_vistas = -1
var texto_estampita: Label


func crear_barra_mentiras():
	panel_mentiras = PanelContainer.new()
	panel_mentiras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.035, 0.043, 0.055, 0.82)
	estilo.border_color = Color("c88743")
	estilo.border_width_right = 4
	estilo.set_content_margin_all(10)
	estilo.corner_radius_top_left = 8
	estilo.corner_radius_bottom_left = 8
	panel_mentiras.add_theme_stylebox_override("panel", estilo)
	add_child(panel_mentiras)
	panel_mentiras.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel_mentiras.offset_left = -250
	panel_mentiras.offset_right = 0
	panel_mentiras.offset_top = 24
	panel_mentiras.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var columna = VBoxContainer.new()
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_mentiras.add_child(columna)
	texto_mentiras = Label.new()
	texto_mentiras.add_theme_color_override("font_color", Color("e8e0cc"))
	texto_mentiras.add_theme_font_size_override("font_size", 18)
	columna.add_child(texto_mentiras)
	barra_mentiras = ProgressBar.new()
	barra_mentiras.max_value = 4
	barra_mentiras.show_percentage = false
	barra_mentiras.custom_minimum_size = Vector2(220, 14)
	barra_mentiras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo = StyleBoxFlat.new()
	fondo.bg_color = Color("34414a")
	fondo.set_corner_radius_all(4)
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = Color("b5524a")
	relleno.set_corner_radius_all(4)
	barra_mentiras.add_theme_stylebox_override("background", fondo)
	barra_mentiras.add_theme_stylebox_override("fill", relleno)
	columna.add_child(barra_mentiras)
	# debajo de la barra: la estampita del padre Anselmo, cuando María la tiene
	texto_estampita = Label.new()
	texto_estampita.text = "+ Estampita de San Roque"
	texto_estampita.add_theme_color_override("font_color", Color("ffc94a"))
	texto_estampita.add_theme_font_size_override("font_size", 16)
	texto_estampita.visible = false
	columna.add_child(texto_estampita)


# Muestra la estampita apenas María la recibe (con un brillo la primera vez)
func revisar_estampita():
	if texto_estampita.visible == Global.tiene_estampita:
		return
	texto_estampita.visible = Global.tiene_estampita
	if Global.tiene_estampita and mentiras_vistas != -1:
		texto_estampita.modulate = Color(2.0, 1.8, 1.2)
		var tween = create_tween()
		tween.tween_property(texto_estampita, "modulate", Color.WHITE, 1.5)


# Pone la barra al día; si María acaba de mentir, la barra se llena despacio y parpadea
func revisar_mentiras():
	if Global.mentiras == mentiras_vistas:
		return
	var primera_vez = mentiras_vistas == -1
	mentiras_vistas = Global.mentiras
	texto_mentiras.text = "Mentiras de María: " + str(mentiras_vistas) + " / 4"
	if primera_vez:
		barra_mentiras.value = mentiras_vistas
		return
	Global.tocar("latido", -8.0)
	Global.efecto_mentira()
	panel_mentiras.modulate = Color(1.8, 0.8, 0.7)
	var tween = create_tween()
	tween.tween_property(barra_mentiras, "value", float(mentiras_vistas), 0.8)
	tween.parallel().tween_property(panel_mentiras, "modulate", Color.WHITE, 1.2)


func _ready():
	crear_barra_mentiras()
	revisar_mentiras()
	caja.visible = false
	objetivo.visible = false
	aviso.text = ""
	titulo.text = ""
	titulo.modulate.a = 0.0


func _process(delta):
	revisar_mentiras()
	revisar_estampita()
	if escribiendo:
		letras += velocidad_texto * delta
		texto.visible_characters = int(letras)
		if letras >= texto.get_total_character_count():
			terminar_de_escribir()
	parpadeo += delta
	flecha.visible = abierto and not escribiendo and not esperando_opcion and int(parpadeo * 2.0) % 2 == 0


func _input(event):
	if not abierto:
		return
	if esperando_opcion:
		# también se puede elegir con las teclas 1, 2 y 3
		if event is InputEventKey and event.pressed and not event.echo:
			var numero = event.keycode - KEY_1
			if numero >= 0 and numero < opciones.get_child_count():
				get_viewport().set_input_as_handled()
				eligio.emit(numero)
		return
	var avanzar = event.is_action_pressed("interactuar")
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		avanzar = true
	if avanzar:
		get_viewport().set_input_as_handled()
		if escribiendo:
			terminar_de_escribir()
		else:
			siguiente.emit()


# Muestra varias líneas seguidas. Cada línea es ["quien", "texto"].
# Las líneas ya leídas (por ejemplo en un reintento) salen completas de una,
# y manteniendo Tab presionado se saltan solas.
func decir(lineas: Array):
	abierto = true
	caja.visible = true
	aviso.text = ""
	for linea in lineas:
		var clave = linea[0] + linea[1]
		var ya_leida = Global.lineas_vistas.has(clave)
		Global.lineas_vistas[clave] = true
		mostrar_linea(linea[0], linea[1])
		if ya_leida:
			terminar_de_escribir()
			if Input.is_key_pressed(KEY_TAB):
				await get_tree().create_timer(0.08).timeout
				continue
		await siguiente
	caja.visible = false
	abierto = false


# Hace una pregunta y devuelve el número de la opción elegida (0, 1, 2...)
func preguntar(quien: String, pregunta: String, lista: Array) -> int:
	abierto = true
	caja.visible = true
	aviso.text = ""
	mostrar_linea(quien, pregunta)
	while escribiendo:
		await get_tree().process_frame
	esperando_opcion = true
	for i in lista.size():
		var boton = Button.new()
		boton.text = str(i + 1) + ". " + lista[i]
		boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		boton.pressed.connect(func(): eligio.emit(i))
		opciones.add_child(boton)
	opciones.get_child(0).grab_focus()
	var indice = await eligio
	for boton in opciones.get_children():
		boton.queue_free()
	esperando_opcion = false
	caja.visible = false
	abierto = false
	return indice


# Acertijo: pregunta hasta que se acierte. Cada respuesta mala se quita
# de la lista para que nadie se quede atascado. Devuelve cuántos intentos tomó.
func acertijo(quien: String, pregunta: String, lista: Array, correcta: String, fallo: String = "No, no es eso. Piénsalo otra vez.") -> int:
	var quedan = lista.duplicate()
	var intentos = 0
	while true:
		intentos += 1
		var eleccion = await preguntar(quien, pregunta, quedan)
		if quedan[eleccion] == correcta:
			return intentos
		Global.tocar("cuerda", -12.0, 0.6)
		await decir([[quien, fallo]])
		quedan.remove_at(eleccion)
	return intentos


func mostrar_linea(quien: String, contenido: String):
	var datos = personajes.get(quien, personajes[""])
	nombre.text = datos["nombre"] + ":"
	nombre.visible = datos["nombre"] != ""
	if datos["retrato"] != "":
		retrato.texture = load(datos["retrato"])
		marco.visible = true
	else:
		marco.visible = false
	# el narrador habla en gris, el difunto en rojo y los demás en marfil
	if quien == "":
		texto.add_theme_color_override("font_color", Color("9a9488"))
	elif quien == "difunto" or quien == "voz":
		texto.add_theme_color_override("font_color", Color("c25a50"))
	else:
		texto.add_theme_color_override("font_color", Color("e8e0cc"))
	texto.text = contenido
	texto.visible_characters = 0
	# el que habla mueve un brazo, como explicando
	for persona in get_tree().get_nodes_in_group("personajes"):
		if quien != "" and persona.get_meta("quien", "") == quien and persona.visible:
			Piezas.gesticular(persona)
	letras = 0.0
	escribiendo = true


func terminar_de_escribir():
	escribiendo = false
	texto.visible_characters = -1


func poner_objetivo(contenido: String):
	objetivo.visible = contenido != ""
	objetivo_texto.text = contenido
	objetivo.modulate = Color(1.6, 1.4, 1.0)
	var tween = create_tween()
	tween.tween_property(objetivo, "modulate", Color.WHITE, 0.8)


# Igual que poner_objetivo, pero sin destello (para la cuenta regresiva)
func poner_objetivo_sin_brillo(contenido: String):
	objetivo.visible = contenido != ""
	objetivo_texto.text = contenido


func mostrar_aviso(contenido: String):
	if aviso.text != contenido:
		aviso.text = contenido


# Título grande que aparece y desaparece (inicio de cada capítulo)
func mostrar_titulo(contenido: String):
	titulo.text = contenido
	var tween = create_tween()
	tween.tween_property(titulo, "modulate:a", 1.0, 1.0)
	tween.tween_interval(2.0)
	tween.tween_property(titulo, "modulate:a", 0.0, 1.0)
	await tween.finished
