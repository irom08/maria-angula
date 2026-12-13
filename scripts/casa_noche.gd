extends Node3D
# Capítulo 5: la noche. El difunto viene a reclamar sus tripas.
# María atranca la puerta, apaga las velas y se esconde. El difunto la
# encuentra y ella tiene que escapar de él por la casa hasta que amanezca.
# Al final decide si confiesa o se queda callada (eso define el final).

const DURACION_NOCHE = 40.0   # segundos que hay que aguantar hasta el amanecer

@onready var jugador = $Jugador
@onready var dialogo = $Dialogo
@onready var voz = $Voz

# lugares donde María se puede esconder (nombre -> dónde se para el difunto)
var escondites = {
	"armario": Vector3(-5.6, 0, 1.0),
	"barriles": Vector3(4.4, 0, 3.0),
	"cama": Vector3(-4.6, 0, -2.4),
}
# dónde queda María escondida y a qué altura quedan sus ojos
var lugares_escondite = {
	"armario": [Vector3(-7.4, 0, 1.0), 1.1],
	"barriles": [Vector3(7.35, 0, 3.1), 0.7],
	"cama": [Vector3(-5.7, 0, -3.9), 0.3],
}

var cosas = {}
var velas = {}
var fase = "inicio"         # inicio, puerta, velas, esconderse, escondida, persecucion, final
var velas_apagadas = 0
var tiempo_restante = 0.0
var escondite_elegido = ""
var difunto: Node3D
var luna: SpotLight3D
var tiempo = 0.0
var tiempo_latido = 0.0
var tiempo_gemido = 0.0
var velocidad_difunto = 2.9
var ventaja = 0.0           # segundos antes de que el difunto empiece a perseguir
var pasos_difunto: AudioStreamPlayer3D
var tiempo_paso_difunto = 0.0
var vineta: TextureRect     # borde rojo en la pantalla cuando el difunto está cerca


func _ready():
	Piezas.ambiente(self, "interior_noche")
	cosas = Piezas.interior_casa(self, true)
	cosas["luz_fuego"].light_energy = 0.5
	cosas["llamas"].amount = 8
	# luz de luna por la ventana
	luna = SpotLight3D.new()
	luna.light_color = Color("8fa0b0")
	luna.light_energy = 2.0
	luna.spot_range = 12.0
	luna.spot_angle = 30.0
	luna.position = Vector3(2.5, 4.0, -7.0)
	luna.rotation_degrees = Vector3(-50, 0, 0)
	add_child(luna)
	# Alfonso dormido en la cama
	var alfonso = Piezas.persona(self, Piezas.ALFONSO)
	alfonso.position = Vector3(-6.4, 0.85, -2.7)
	alfonso.rotation.x = -PI / 2
	# tres velas encendidas
	velas["vela_mesa"] = Piezas.vela(self, Vector3(1.5, 0.91, 0.5))
	velas["vela_mesita"] = Piezas.vela(self, Vector3(-4.8, 0.6, -5.2))
	velas["vela_barril"] = Piezas.vela(self, Vector3(6.6, 1.1, 3.6))
	Piezas.punto(self, Vector3(1.5, 0, 1.4), "vela_mesa", "Apagar la vela")
	Piezas.punto(self, Vector3(-4.6, 0, -4.4), "vela_mesita", "Apagar la vela")
	Piezas.punto(self, Vector3(5.6, 0, 3.6), "vela_barril", "Apagar la vela")
	Piezas.punto(self, Vector3(-3.5, 0, -5.0), "puerta", "Atrancar la puerta")
	Piezas.punto(self, Vector3(-6.6, 0, 1.0), "armario", "Esconderse en el armario")
	Piezas.punto(self, Vector3(5.4, 0, 2.6), "barriles", "Esconderse detrás de los barriles")
	Piezas.punto(self, Vector3(-5.1, 0, -2.6), "cama", "Esconderse debajo de la cama")
	ocultar_puntos(["vela_mesa", "vela_mesita", "vela_barril", "armario", "barriles", "cama"])

	crear_vineta()
	jugador.teletransportar(Vector3(-4.4, 0, -2.0))
	jugador.mirar_hacia(Vector3(-3.5, 0, -5.7))
	jugador.interactuo.connect(al_interactuar)
	voz.stream = Global.sonido("gemido")
	Global.tocar_musica("tension")
	Global.tocar_ambiente("lluvia", -13.0)  # afuera llueve
	if Global.reintento_noche:
		empezar_reintento()
	else:
		empezar()


func _process(delta):
	tiempo += delta
	cosas["luz_fuego"].light_energy = 0.45 + randf() * 0.15
	if fase == "esconderse":
		tiempo_restante -= delta
		dialogo.poner_objetivo_sin_brillo("¡Escóndete! (armario, barriles o debajo de la cama)  " + str(ceili(tiempo_restante)))
		# el corazón late más rápido
		tiempo_latido -= delta
		if tiempo_latido <= 0.0:
			Global.tocar("latido", -4.0)
			tiempo_latido = 0.8
		if tiempo_restante <= 0.0:
			fase = "final"
			atrapada_sin_esconderse()
	elif fase == "persecucion":
		perseguir(delta)


# ---------------------------------------------------------------
# Ayudas
# ---------------------------------------------------------------
# Viñeta roja: un degradado redondo, transparente al centro y rojo en los bordes
func crear_vineta():
	var degradado = Gradient.new()
	degradado.set_color(0, Color(0.5, 0, 0, 0))
	degradado.set_color(1, Color(0.55, 0.02, 0.02, 0.85))
	degradado.add_point(0.55, Color(0.5, 0, 0, 0))
	var textura = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 1.0)
	var capa = CanvasLayer.new()
	add_child(capa)
	vineta = TextureRect.new()
	vineta.texture = textura
	vineta.set_anchors_preset(Control.PRESET_FULL_RECT)
	vineta.stretch_mode = TextureRect.STRETCH_SCALE
	vineta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vineta.modulate.a = 0.0
	capa.add_child(vineta)


func ocultar_puntos(nombres: Array):
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if nodo.get_meta("nombre") in nombres:
			nodo.visible = false


func mostrar_puntos(nombres: Array):
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if nodo.get_meta("nombre") in nombres:
			nodo.visible = true


# La voz del difunto: suena el gemido, tiembla la cámara y aparece el texto
func hablar_difunto(texto: String, distancia_z: float):
	voz.position.z = distancia_z
	voz.play()
	jugador.temblar(0.12)
	await dialogo.decir([["voz", texto]])


# ---------------------------------------------------------------
# Primera parte: despertar, atrancar la puerta y apagar las velas
# ---------------------------------------------------------------
func empezar():
	jugador.puede_moverse = false
	await Global.esperar(0.8)
	await dialogo.mostrar_titulo("Capítulo 5\nLa noche")
	await dialogo.decir([["", "Esa noche llovía sin parar. A las doce en punto, María se despertó de golpe."]])
	# tres golpes en la puerta
	for i in 3:
		Global.tocar("paso", 4.0, 0.5)
		jugador.temblar(0.05)
		await Global.esperar(0.7)
	await dialogo.decir([["", "Tres golpes en la puerta. Nadie toca a esta hora."]])
	await hablar_difunto("María Angulaaa... devuélveme mis tripas y mi librillo... que me robaste de mi santa sepultura...", -25)
	await dialogo.decir([
		["maria", "¡Alfonso! ¡Alfonso, despierta!"],
		["", "Alfonso roncaba como un tronco. No había forma de despertarlo."],
		["maria", "Es un sueño... es un sueño... ¡No! ¡Hay que atrancar la puerta!"],
	])
	fase = "puerta"
	dialogo.poner_objetivo("Atranca la puerta")
	jugador.puede_moverse = true


func empezar_reintento():
	jugador.puede_moverse = false
	velas_apagadas = 3
	for nombre in velas:
		Piezas.apagar_vela(velas[nombre])
	ocultar_puntos(["puerta"])
	await Global.esperar(0.5)
	await hablar_difunto("María Angula... ya estoy junto a tu puerta...", -8)
	empezar_a_esconderse()


func al_interactuar(nombre: String):
	jugador.puede_moverse = false
	if nombre == "puerta" and fase == "puerta":
		await atrancar_puerta()
	elif nombre.begins_with("vela") and fase == "velas":
		await apagar(nombre)
	elif nombre in escondites and fase == "esconderse":
		esconderse(nombre)
		return
	if fase != "escondida" and fase != "final":
		jugador.puede_moverse = true


func atrancar_puerta():
	Global.tocar("puerta", -10.0, 1.4)
	ocultar_puntos(["puerta"])
	await dialogo.decir([["", "María puso la tranca en la puerta con las manos temblando."]])
	await hablar_difunto("María Angula... ya estoy en el patio de tu casa...", -16)
	await dialogo.decir([["maria", "Si apago las velas, a lo mejor no me encuentra..."]])
	fase = "velas"
	mostrar_puntos(["vela_mesa", "vela_mesita", "vela_barril"])
	dialogo.poner_objetivo("Apaga las velas (0/3)")


func apagar(nombre: String):
	Piezas.apagar_vela(velas[nombre])
	ocultar_puntos([nombre])
	velas_apagadas += 1
	dialogo.poner_objetivo("Apaga las velas (" + str(velas_apagadas) + "/3)")
	if velas_apagadas == 1:
		await hablar_difunto("María Angula... ya estoy subiendo las gradas...", -12)
	elif velas_apagadas == 2:
		await hablar_difunto("María Angula... ya estoy junto a tu puerta...", -8)
	else:
		Global.tocar("latido", 0.0)
		jugador.temblar(0.2)
		await hablar_difunto("Las trancas no sirven contra los muertos, María Angula...", -6)
		empezar_a_esconderse()


func empezar_a_esconderse():
	fase = "esconderse"
	tiempo_restante = 10.0
	mostrar_puntos(["armario", "barriles", "cama"])
	jugador.puede_moverse = true


# ---------------------------------------------------------------
# Segunda parte: escondida mientras el difunto la busca
# ---------------------------------------------------------------
func esconderse(nombre: String):
	fase = "escondida"
	escondite_elegido = nombre
	ocultar_puntos(["armario", "barriles", "cama"])
	dialogo.poner_objetivo("No hagas ruido...")
	jugador.teletransportar(lugares_escondite[nombre][0])
	jugador.mirar_hacia(Vector3(0, 0, -1))
	jugador.esconder(true, lugares_escondite[nombre][1])
	busqueda_del_difunto()


func crear_difunto():
	Global.tocar("puerta", 0.0, 0.7)
	jugador.temblar(0.25)
	cosas["puerta"].visible = false
	difunto = Piezas.persona(self, Piezas.DIFUNTO)
	difunto.scale = Vector3(0.85, 1.2, 0.85)  # alto y flaco, da más miedo
	difunto.position = Vector3(-3.5, 0, -5.4)
	var luz = OmniLight3D.new()
	luz.light_color = Color("b0b4d9")
	luz.light_energy = 1.2
	luz.omni_range = 3.5
	luz.position = Vector3(0, 1.2, 0)
	difunto.add_child(luz)
	voz.position = difunto.position + Vector3(0, 1.5, 0)
	# pasos graves que se escuchan desde donde está el difunto
	pasos_difunto = AudioStreamPlayer3D.new()
	pasos_difunto.stream = Global.sonido("paso")
	pasos_difunto.unit_size = 3.0
	pasos_difunto.max_db = 6.0
	difunto.add_child(pasos_difunto)


func caminar_difunto(destino: Vector3, segundos: float):
	Piezas.mirar(difunto, destino)
	var tween = create_tween()
	tween.tween_property(difunto, "position", destino, segundos)
	tween.parallel().tween_property(voz, "position", destino + Vector3(0, 1.5, 0), segundos)
	# el muerto camina arrastrando los pies y casi sin mover los brazos
	Piezas.balancear_durante(difunto, segundos, 0.2)
	await tween.finished


func busqueda_del_difunto():
	await Global.esperar(1.5)
	crear_difunto()
	await Global.esperar(1.0)
	await hablar_difunto("María Angula... sé que estás aquí...", difunto.position.z)
	await caminar_difunto(Vector3(1.5, 0, -1.6), 3.0)
	await hablar_difunto("Huele a caldo... a MI caldo... Hasta me pusiste un plato en tu mesa, María Angula...", difunto.position.z)
	await dialogo.decir([["maria", "(El tercer plato... era para él.)"]])
	await caminar_difunto(Vector3(4.0, 0, -2.4), 2.0)
	await caminar_difunto(Vector3(0.0, 0, 2.5), 2.5)
	Global.tocar("latido", 0.0)
	await caminar_difunto(escondites[escondite_elegido], 2.5)
	Piezas.mirar(difunto, jugador.global_position)
	await hablar_difunto("Aquí estás... María Angula... devuélveme mis tripas...", difunto.position.z)
	await dialogo.decir([
		["", "María salió de su escondite y echó a correr."],
		["", "¡Huye del difunto hasta que amanezca! Corre con Shift y no te quedes en las esquinas."],
	])
	if Global.tiene_estampita:
		await dialogo.decir([["", "(La estampita de San Roque se calentó en el chal. El difunto se mueve un poco más lento.)"]])
	salir_del_escondite()
	empezar_persecucion()


# ---------------------------------------------------------------
# Tercera parte: escapar del difunto hasta que salga el sol
# ---------------------------------------------------------------
func salir_del_escondite():
	jugador.esconder(false)
	# María sale por el lado contrario al difunto, hacia el centro del cuarto
	var salida = escondites[escondite_elegido].lerp(Vector3(0, 0, 0.5), 0.9)
	jugador.teletransportar(salida)
	jugador.mirar_hacia(Vector3(0, 0, 0.5))
	difunto.position = escondites[escondite_elegido]


func empezar_persecucion():
	fase = "persecucion"
	tiempo_restante = DURACION_NOCHE
	velocidad_difunto = 2.9
	tiempo_gemido = 1.0
	ventaja = 2.0
	jugador.puede_moverse = true


func perseguir(delta: float):
	tiempo_restante -= delta
	dialogo.poner_objetivo_sin_brillo("¡Huye del difunto! Amanece en " + str(ceili(tiempo_restante)))
	# al principio el difunto tarda un poco en arrancar, para que María se aleje
	if ventaja > 0.0:
		ventaja -= delta
		return
	# camina directo hacia María, cada vez un poco más rápido
	# (al principio como caminar, al final hay que correr)
	velocidad_difunto = lerpf(2.9, 3.9, 1.0 - tiempo_restante / DURACION_NOCHE)
	if Global.tiene_estampita:
		velocidad_difunto *= 0.9  # la estampita del padre Anselmo lo frena un poco
	var hacia_maria = jugador.global_position - difunto.position
	hacia_maria.y = 0
	var distancia = hacia_maria.length()
	if distancia > 0.1:
		difunto.position += hacia_maria.normalized() * velocidad_difunto * delta
	difunto.position.x = clampf(difunto.position.x, -7.4, 7.4)
	difunto.position.z = clampf(difunto.position.z, -5.4, 5.4)
	Piezas.mirar(difunto, jugador.global_position)
	Piezas.balancear_brazos(difunto, tiempo, 0.6)
	voz.position = difunto.position + Vector3(0, 1.5, 0)
	# el gemido y el corazón se escuchan más seguido cuando está cerca
	tiempo_gemido -= delta
	if tiempo_gemido <= 0.0:
		voz.play()
		tiempo_gemido = randf_range(3.0, 5.0)
	tiempo_latido -= delta
	if tiempo_latido <= 0.0:
		Global.tocar("latido", -4.0)
		tiempo_latido = clampf(distancia / 6.0, 0.35, 1.0)
	# pasos del difunto, arrastrados y graves
	tiempo_paso_difunto -= delta
	if tiempo_paso_difunto <= 0.0:
		pasos_difunto.pitch_scale = randf_range(0.4, 0.6)
		pasos_difunto.play()
		tiempo_paso_difunto = 0.45
	# cuanto más cerca, más late la cámara y más roja se pone la pantalla
	var miedo = clampf(1.0 - distancia / 7.0, 0.0, 1.0)
	jugador.fov_extra = sin(tiempo * 8.0) * miedo * 3.0
	vineta.modulate.a = miedo
	if distancia < 0.9:
		fase = "final"
		calmar_pantalla()
		atrapada_en_persecucion()
	elif tiempo_restante <= 0.0:
		fase = "final"
		calmar_pantalla()
		amanecer()


func calmar_pantalla():
	jugador.fov_extra = 0.0
	var tween = create_tween()
	tween.tween_property(vineta, "modulate:a", 0.0, 1.0)


# Si la alcanza, se repite solo la huida (no todo el capítulo)
func atrapada_en_persecucion():
	jugador.puede_moverse = false
	dialogo.poner_objetivo("")
	Global.tocar("gemido", 4.0, 0.7)
	jugador.temblar(0.35)
	jugador.mirar_hacia(difunto.position)
	await dialogo.decir([
		["difunto", "¡Te tengo, María Angula!"],
		["", "Unas manos heladas le agarraron el chal... (Inténtalo otra vez: corre con Shift y rodea la mesa.)"],
	])
	await Global.oscurecer(0.3)
	jugador.teletransportar(Vector3(4.5, 0, 0.5))
	jugador.mirar_hacia(Vector3(0, 0, 0.5))
	difunto.position = Vector3(-6.0, 0, -4.0)
	await Global.aclarar(0.3)
	empezar_persecucion()


func amanecer():
	jugador.puede_moverse = false
	dialogo.poner_objetivo("")
	Global.tocar("campana", -4.0)
	# la luz de la ventana se vuelve dorada: ya es de día
	var tween = create_tween()
	tween.tween_property(luna, "light_color", Color("ffc890"), 2.0)
	tween.parallel().tween_property(luna, "light_energy", 5.0, 2.0)
	tween.parallel().tween_property(luna, "spot_angle", 45.0, 2.0)
	jugador.mirar_hacia(difunto.position)
	await dialogo.decir([
		["", "Las campanas de San Roque dieron las seis. Por la ventana entró la primera luz del día."],
		["difunto", "La luz... ya amanece..."],
		["", "El difunto se quedó quieto, mirándola. Ya no podía correr, pero tampoco se iba."],
	])
	await decision_final()


func decision_final():
	fase = "final"
	dialogo.poner_objetivo("")
	var eleccion = await dialogo.preguntar("maria", "(El difunto la mira bajo la luz del amanecer. Puede escuchar los latidos de su corazón.)", [
		"Salir y confesar: \"Yo te las robé. Perdóname.\"",
		"Quedarse callada y no moverse.",
	])
	if eleccion == 0 and Global.honestidad >= 1:
		await final_redencion()
	elif eleccion == 0:
		await dialogo.decir([
			["", "María abrió la boca para confesar... pero las palabras no le salieron."],
			["", "Toda una vida de mentiras le había secado la voz."],
		])
		await final_leyenda()
	else:
		await dialogo.decir([["", "María se tapó la boca con las dos manos y no se movió."]])
		await final_leyenda()


func final_redencion():
	jugador.mirar_hacia(difunto.position)
	Piezas.mirar(difunto, jugador.global_position)
	await dialogo.decir([
		["maria", "Yo... yo te las robé. Perdóname."],
		["maria", "Lo hice por orgullo. Por no admitir que no sabía cocinar. Por no decir la verdad ni una sola vez."],
		["difunto", "..."],
		["difunto", "Por fin una verdad, María Angula."],
		["difunto", "Mañana devolverás lo que tomaste a mi santa sepultura. Y nunca más volverás a mentir."],
	])
	Global.final_elegido = "redencion"
	Global.tocar_ambiente("")
	Global.cambiar_escena("res://scenes/final.tscn")


func final_leyenda():
	Global.tocar("gemido", 4.0, 0.6)
	jugador.temblar(0.4)
	await dialogo.decir([["difunto", "¡¡MARÍA ANGULA, DEVUÉLVEME MIS TRIPAS!!"]])
	Global.final_elegido = "leyenda"
	Global.tocar_ambiente("")
	Global.tocar_musica("")
	await Global.oscurecer(0.15)
	Global.cambiar_escena("res://scenes/final.tscn")


# Si no se escondió a tiempo, el difunto la encuentra y se vuelve a intentar
func atrapada_sin_esconderse():
	jugador.puede_moverse = false
	dialogo.poner_objetivo("")
	crear_difunto()
	jugador.mirar_hacia(difunto.position)
	await caminar_difunto(jugador.global_position + Vector3(0, 0, -1.0), 2.0)
	await hablar_difunto("Te encontré, María Angula...", difunto.position.z)
	await dialogo.decir([["", "El miedo la dejó quieta en medio del cuarto... (Inténtalo otra vez: escóndete más rápido. Mantén Tab para saltar lo que ya leíste.)"]])
	Global.reintento_noche = true
	Global.cambiar_escena("res://scenes/casa_noche.tscn", 0.35)
