extends Node3D
# Capítulos 2 y 4: la cocina de María.
# - Etapa "encargo": no hay tripas en ninguna parte y María toma una decisión.
# - Etapa "comida": vuelve del cementerio, cocina el caldo y Alfonso lo come.

@onready var jugador = $Jugador
@onready var dialogo = $Dialogo

var cosas = {}
var revisados = []      # lugares de la cocina que ya revisó
var paso_comida = 0     # 0: poner tripas, 1: avivar fuego, 2: esperar a Alfonso
var saliendo = false
var tiempo = 0.0


func _ready():
	Piezas.ambiente(self, "interior_dia")
	cosas = Piezas.interior_casa(self, false)
	# luz que entra por la ventana
	var sol = SpotLight3D.new()
	sol.light_color = Color("ffe2b0")
	sol.light_energy = 3.0
	sol.spot_range = 12.0
	sol.spot_angle = 35.0
	sol.position = Vector3(2.5, 4.0, -7.0)
	sol.rotation_degrees = Vector3(-50, 0, 0)
	add_child(sol)
	Piezas.punto(self, Vector3(0.0, 0, -4.6), "alacena", "Revisar la alacena")
	Piezas.punto(self, Vector3(3.6, 0, -4.0), "canasta", "Revisar la canasta")
	Piezas.punto(self, Vector3(5.8, 0, -3.4), "olla", "Revisar la olla")
	jugador.teletransportar(Vector3(-3.5, 0, -4.2))
	jugador.mirar_hacia(Vector3(1.5, 0, 0.5))
	jugador.interactuo.connect(al_interactuar)
	Global.tocar_ambiente("fuego", -16.0)
	if Global.etapa == "encargo":
		Global.tocar_musica("dia")
		empezar_encargo()
	else:
		Global.tocar_musica("noche")
		empezar_comida()


func _process(delta):
	tiempo += delta
	# el fuego titila
	cosas["luz_fuego"].light_energy = 1.4 + sin(tiempo * 13.0) * 0.15 + randf() * 0.2


func al_interactuar(nombre: String):
	jugador.puede_moverse = false
	if Global.etapa == "encargo":
		await revisar_cocina(nombre)
	else:
		await cocinar(nombre)
	jugador.puede_moverse = not saliendo


# ---------------------------------------------------------------
# Capítulo 2: el encargo
# ---------------------------------------------------------------
func empezar_encargo():
	jugador.puede_moverse = false
	await Global.esperar(0.6)
	await dialogo.mostrar_titulo("Capítulo 2\nEl encargo")
	await dialogo.decir([
		["maria", "Caldo de tripas con librillo... ¿Cómo será eso? ¿Las tripas se pelan? ¿Se hierven? ¿Se fríen?"],
		["maria", "Bueno, primero hay que tener tripas. A ver qué hay en la cocina."],
	])
	dialogo.poner_objetivo("Busca ingredientes en la cocina (0/3)")
	jugador.puede_moverse = true


func revisar_cocina(nombre: String):
	if nombre in revisados:
		await dialogo.decir([["maria", "Ya revisé aquí. No va a aparecer nada por arte de magia."]])
		return
	await abrir(nombre)
	match nombre:
		"alacena":
			await dialogo.decir([
				["maria", "Sal, ajo, comino y un poquito de maní. Ni una tripa."],
				["", "Entre los frascos hay un papel doblado: la receta del caldo, con la letra de la suegra de María."],
				["maria", "\"Tripas y librillo bien frescos, lavados con limón...\" Frescos. Claro. ¿Y de dónde los saco?"],
			])
		"canasta":
			await dialogo.decir([["maria", "Papas, cebolla y culantro. ¿Y las tripas? Nada."]])
		"olla":
			await dialogo.decir([["maria", "La olla está vacía. Igualito que mi cabeza: sin ninguna idea."]])
	revisados.append(nombre)
	dialogo.poner_objetivo("Busca ingredientes en la cocina (" + str(revisados.size()) + "/3)")
	if revisados.size() == 3:
		await tomar_decision()


# Abre la alacena, destapa la canasta o levanta la tapa de la olla
func abrir(nombre: String):
	var tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	match nombre:
		"alacena":
			Global.tocar("puerta", -12.0, 1.3)
			var puertas = cosas["puertas_alacena"]
			tween.tween_property(puertas[0], "rotation:y", -1.9, 0.8)
			tween.tween_property(puertas[1], "rotation:y", 1.9, 0.8)
		"canasta":
			Global.tocar("paso", -10.0, 1.6)
			tween.tween_property(cosas["trapo"], "position", Vector3(0.55, 0.05, 0.3), 0.6)
			tween.tween_property(cosas["trapo"], "rotation:z", -1.4, 0.6)
		"olla":
			Global.tocar("campana", -22.0, 2.5)
			tween.tween_property(cosas["tapa_olla"], "position", Vector3(0.55, 1.2, 0.5), 0.6)
			tween.tween_property(cosas["tapa_olla"], "rotation:z", -1.2, 0.6)
		_:
			tween.kill()
			return
	await tween.finished


func tomar_decision():
	dialogo.poner_objetivo("")
	await dialogo.decir([["maria", "No hay tripas en ninguna parte y Alfonso llega en la noche..."]])
	var eleccion = await dialogo.preguntar("maria", "¿Qué hago?", [
		"Ir donde Doña Mercedes y admitir que no sé cocinar.",
		"Nadie tiene que enterarse. Ya se me ocurrirá algo.",
	])
	if eleccion == 0:
		Global.pidio_ayuda = true
		Global.honestidad += 1
		await visita_de_mercedes()
	else:
		Global.mentiras += 1
		await dialogo.decir([["maria", "María Angula siempre encuentra una solución. Siempre."]])
	await la_idea()


func visita_de_mercedes():
	await Global.oscurecer(0.5)
	var mercedes = Piezas.persona(self, Piezas.MERCEDES)
	mercedes.position = Vector3(-3.5, 0, -4.6)
	jugador.teletransportar(Vector3(-3.5, 0, -2.8))
	jugador.mirar_hacia(mercedes.position)
	Piezas.mirar(mercedes, jugador.global_position)
	await Global.aclarar(0.5)
	if Global.dijo_ya_sabia:
		await dialogo.decir([
			["mercedes", "¿Tú, pidiéndome ayuda? ¿No que ya sabías todo, mija?"],
			["maria", "Doña Mercedes... la verdad es que no sé cocinar. Nunca he sabido."],
			["mercedes", "Hmm. Bueno, por lo menos ahora lo dices."],
		])
	else:
		await dialogo.decir([
			["mercedes", "Ay, mija, qué bueno que viniste a preguntar."],
			["maria", "Doña Mercedes, Alfonso quiere caldo de tripas y yo no tengo idea de cómo se hace."],
		])
	await dialogo.decir([
		["mercedes", "Mira: hoy no hay tripas en todo Quito. El cura se llevó todas para la fiesta del santo."],
		["mercedes", "Dile la verdad a tu marido. No se va a morir por una noche sin caldo. Mañana te enseño yo misma."],
		["maria", "Gracias, Doña Mercedes..."],
	])
	await Global.oscurecer(0.4)
	mercedes.queue_free()
	await Global.aclarar(0.4)
	await dialogo.decir([
		["maria", "(Decirle la verdad... ¿y que Alfonso se ría de mí?)"],
		["maria", "(¿Que todo el barrio sepa que María Angula no sabe ni hervir agua? ¡Jamás!)"],
	])


func la_idea():
	Global.tocar_musica("tension")
	if Global.pidio_ayuda:
		await dialogo.decir([["", "María le había dicho la verdad a Doña Mercedes... pero no a la persona que importaba."]])
	await dialogo.decir([
		["maria", "...Un momento. Juanito dijo que ayer enterraron a Don Evaristo, el de las velas."],
		["maria", "Él ya no va a necesitar sus tripas, ¿verdad?"],
		["", "Una idea horrible se le metió en la cabeza... y no quiso salir."],
		["", "Cuando cayó la noche, María Angula tomó un cuchillo, una linterna y una canasta, y salió rumbo al cementerio."],
	])
	saliendo = true
	Global.tocar("puerta", -8.0)
	Global.cambiar_escena("res://scenes/cementerio.tscn")


# ---------------------------------------------------------------
# Capítulo 4: la comida
# ---------------------------------------------------------------
func empezar_comida():
	jugador.puede_moverse = false
	# ya es de noche: la luz de la ventana es azul y hay velas en la mesa
	for nodo in get_children():
		if nodo is SpotLight3D:
			nodo.light_color = Color("8a95d9")
			nodo.light_energy = 1.2
	Piezas.vela(self, Vector3(1.5, 0.91, 0.5))
	await Global.esperar(0.6)
	await dialogo.mostrar_titulo("Capítulo 4\nLa comida")
	await dialogo.decir([
		["", "María volvió a casa con el corazón en la boca y un paquete envuelto en hojas de achira."],
		["maria", "Nadie me vio. Nadie me vio. Ahora a cocinar, rápido, que Alfonso ya mismo llega."],
	])
	dialogo.poner_objetivo("Pon las tripas en la olla")
	jugador.puede_moverse = true


func cocinar(nombre: String):
	if nombre != "olla":
		await dialogo.decir([["maria", "No hay tiempo para eso. ¡El caldo!"]])
		return
	if paso_comida == 0:
		await abrir("olla")
		cosas["caldo"].visible = true
		await dialogo.decir([
			["", "María lavó las tripas con agua y limón, las picó con papas y maní, y las echó a la olla."],
			["maria", "No se ve tan difícil. Ahora hay que avivar el fuego."],
		])
		paso_comida = 1
		dialogo.poner_objetivo("Aviva el fuego (presiona E en la olla otra vez)")
	elif paso_comida == 1:
		cosas["llamas"].amount = 48
		cosas["vapor"].emitting = true
		cosas["luz_fuego"].omni_range = 9.0
		Global.tocar("latido", -10.0)
		await dialogo.decir([
			["", "El caldo empezó a hervir. Olía... sorprendentemente bien."],
			["maria", "¡Mírenme! ¡María Angula, la mejor cocinera de Quito!"],
		])
		paso_comida = 2
		dialogo.poner_objetivo("")
		await llega_alfonso()


func llega_alfonso():
	Global.tocar("puerta", -6.0)
	var alfonso = Piezas.persona(self, Piezas.ALFONSO)
	alfonso.position = Vector3(-3.5, 0, -4.8)
	await Global.esperar(0.6)
	var tween = create_tween()
	tween.tween_property(alfonso, "position", Vector3(1.5, 0, -0.9), 2.0)
	Piezas.balancear_durante(alfonso, 2.0)
	Piezas.mirar(alfonso, Vector3(1.5, 0, -0.9))
	await tween.finished
	alfonso.rotation.y = 0
	jugador.teletransportar(Vector3(3.5, 0, 0.4))
	jugador.mirar_hacia(alfonso.position)
	await dialogo.decir([
		["alfonso", "¡Mmm, desde la calle se siente el olor! A ver, a ver..."],
		["", "Alfonso se sentó a la mesa y se tomó el primer plato sin respirar."],
		["alfonso", "¡Mujer! ¡Este es el mejor caldo de tripas que he probado en mi vida! ¡Mejor que el de mi mamá!"],
		["alfonso", "¿Dónde compraste unas tripas tan frescas, si hoy no había en ningún lado?"],
	])
	# un ventarrón apaga la vela y se escucha algo a lo lejos
	Global.tocar("gemido", -26.0, 0.8)
	jugador.temblar(0.08)
	await dialogo.decir([
		["", "Un viento helado entró por la ventana. A lo lejos, un perro empezó a aullar."],
		["alfonso", "¿Y ese tercer plato, mujer? ¿Esperamos a alguien?"],
		["maria", "(¿Tres platos? Yo solo puse dos... ¿o no?)"],
	])
	var eleccion = await dialogo.preguntar("maria", "(Alfonso la mira, esperando una respuesta.)", [
		"Decirle la verdad: \"Las saqué del cementerio...\"",
		"Sonreír: \"Es un secreto de cocinera.\"",
	])
	if eleccion == 0:
		Global.honestidad += 1
		await dialogo.decir([
			["maria", "Alfonso... no sé cocinar. Y las tripas... las saqué de la tumba de Don Evaristo."],
			["alfonso", "¿¡QUÉ!? María... ¿qué hiciste?"],
			["", "Alfonso se puso blanco como la cal. No dijo nada más en toda la noche."],
			["alfonso", "Mañana, apenas amanezca, vamos al cementerio a pedir perdón. Ahora... a dormir, y que Dios nos ampare."],
		])
	else:
		Global.mentiras += 1
		await dialogo.decir([
			["alfonso", "¡Jaja! Está bien, está bien, cada cocinera tiene sus secretos."],
			["alfonso", "Me voy a dormir con la barriga llena. ¡Qué suerte tengo de tener una mujer como tú!"],
			["maria", "(Nadie se va a enterar nunca. Nunca.)"],
		])
	saliendo = true
	Global.cambiar_escena("res://scenes/casa_noche.tscn")
