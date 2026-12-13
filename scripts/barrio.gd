extends Node3D
# Capítulo 1: mañana en el barrio. Sirve de tutorial: caminar, hablar
# con los vecinos y conocer a Alfonso, que le pide el caldo de tripas.

const BLANCO_TAPIA = Color("e9dcc4")

@onready var jugador = $Jugador
@onready var dialogo = $Dialogo

var vecinos = {}        # nombre -> personaje 3D
var marcadores = {}     # nombre -> rombo amarillo encima de la cabeza
var hablados = []       # con quién ya chismeó (cuentan Evelyn, Juanito y Mercedes)
var encargo_listo = false
var cura_hablado = false
var saliendo = false
var tiempo = 0.0


func _ready():
	Piezas.ambiente(self, "dia")
	Piezas.montanas(self, -70, Color("6b7fa8"))
	construir_plaza()
	crear_vecinos()
	jugador.teletransportar(Vector3(0, 0, 11))
	jugador.interactuo.connect(al_interactuar)
	Global.tocar_musica("dia")
	Global.tocar_ambiente("")
	empezar()


func empezar():
	jugador.puede_moverse = false
	await Global.esperar(0.8)
	await dialogo.mostrar_titulo("Capítulo 1\nMañana en el barrio")
	await dialogo.decir([
		["", "Barrio de San Roque. Aquí todos saben que María Angula es la más chismosa de Quito."],
		["maria", "¡Qué lindo día para enterarse de cosas!"],
		["", "WASD o flechas para caminar, Shift para correr. E para hablar."],
	])
	dialogo.poner_objetivo("Chismea con los vecinos (0/3)")
	jugador.puede_moverse = true


func _process(delta):
	tiempo += delta
	# los rombos giran y flotan
	for nombre in marcadores:
		var m = marcadores[nombre]
		m.rotation.y = tiempo * 2.0
		m.position.y = 2.3 + sin(tiempo * 3.0) * 0.1


# ---------------------------------------------------------------
# Construcción de la plaza
# ---------------------------------------------------------------
func construir_plaza():
	# plaza empedrada, con un círculo de piedra más clara alrededor de la pileta
	var suelo = Piezas.caja(self, Vector3(80, 1, 80), Vector3(0, -0.5, 0), Color("a89a86"))
	suelo.material_override = Piezas.material_piedra(Color("b0a08a"), 0.7)
	var circulo = Piezas.cilindro(self, 9.0, 9.0, 0.04, Vector3(0, 0.02, 0), Color("c4b8a4"), false, 16)
	circulo.material_override = Piezas.material_piedra(Color("cbbfa9"), 0.9)
	Piezas.fuente(self, Vector3(0, 0, 0))
	Piezas.iglesia(self, Vector3(0, 0, -21))
	# casas de la izquierda (miran a la derecha) y de la derecha (miran a la izquierda)
	Piezas.casa(self, Vector3(-17, 0, -8), 8, 7, 6.5, 90)
	Piezas.casa(self, Vector3(-17, 0, 6), 8, 7, 4.2, 90, false, Color("3f7a4f"))  # casa de María
	Piezas.casa(self, Vector3(17, 0, -8), 8, 7, 4.5, -90)
	Piezas.casa(self, Vector3(17, 0, 6), 9, 7, 6.5, -90)
	Piezas.casa(self, Vector3(-12, 0, -19), 7, 6, 4.5, 0)
	Piezas.casa(self, Vector3(12, 0, -19), 7, 6, 4.5, 0)
	# tapias entre casas, con su fila de tejas arriba
	for pos in [Vector3(-14, 0, -1), Vector3(14, 0, -1), Vector3(-14, 0, 13), Vector3(14, 0, 13)]:
		Piezas.caja(self, Vector3(1, 2.2, 6), pos + Vector3(0, 1.1, 0), BLANCO_TAPIA)
		var tejas = Piezas.caja(self, Vector3(1.4, 0.25, 6.2), pos + Vector3(0, 2.3, 0), Piezas.TEJA_ROJA, false)
		tejas.material_override = Piezas.material_tejas()
	# muro bajo con flores al frente
	Piezas.caja(self, Vector3(28, 0.8, 0.8), Vector3(0, 0.4, 16), Color("b9a58a"))
	for x in range(-13, 14, 2):
		Piezas.esfera(self, 0.3, Vector3(x, 0.95, 16), Piezas.VERDE)
		Piezas.esfera(self, 0.12, Vector3(x + 0.2, 1.2, 16.1), Color("d9495a"))
	# jardineras, árboles y bancas
	for pos in [Vector3(-9, 0, 11), Vector3(9, 0, 11), Vector3(-9, 0, -12), Vector3(9, 0, -12)]:
		Piezas.caja(self, Vector3(3.2, 0.3, 3.2), pos + Vector3(0, 0.15, 0), Piezas.VERDE_CLARO, false)
		Piezas.arbol(self, pos, 1.2)
	Piezas.banca(self, Vector3(-5, 0, 6), 30)
	Piezas.banca(self, Vector3(5, 0, -6), 200)
	Piezas.banca(self, Vector3(-5, 0, -6), 160)
	Piezas.puesto(self, Vector3(8, 0, 4.6))
	Piezas.carreta(self, Vector3(11.5, 0, 8), -30)
	for pos in [Vector3(-12, 0, 0), Vector3(12, 0, 0), Vector3(-6, 0, -14), Vector3(6, 0, -14)]:
		Piezas.farol(self, pos, false)
	# palomas alrededor de la fuente
	for i in 6:
		var angulo = i * 1.1
		var paloma = Piezas.grupo(self, Vector3(cos(angulo) * 3.2, 0, sin(angulo) * 3.2), randf_range(0, 360))
		Piezas.esfera(paloma, 0.12, Vector3(0, 0.12, 0), Color("8a8a9a"))
		Piezas.esfera(paloma, 0.07, Vector3(0, 0.24, 0.08), Color("6a6a7a"))
	# paredes invisibles en los bordes
	Piezas.pared_invisible(self, Vector3(1, 4, 40), Vector3(-13.6, 2, 0))
	Piezas.pared_invisible(self, Vector3(1, 4, 40), Vector3(13.6, 2, 0))
	Piezas.pared_invisible(self, Vector3(30, 4, 1), Vector3(0, 2, -16))
	Piezas.pared_invisible(self, Vector3(30, 4, 1), Vector3(0, 2, 15.6))
	# puerta de la casa de María
	Piezas.punto(self, Vector3(-13.0, 0, 6), "puerta", "Entrar a tu casa")


func crear_vecinos():
	agregar_vecino("evelyn", Piezas.EVELYN, Vector3(8, 0, 4.3), "Hablar con Doña Evelyn", true)
	agregar_vecino("juanito", Piezas.JUANITO, Vector3(-3.2, 0, 3.0), "Hablar con Juanito", true)
	agregar_vecino("mercedes", Piezas.MERCEDES, Vector3(-11.5, 0, -6.5), "Hablar con Doña Mercedes", true)
	agregar_vecino("cura", Piezas.CURA, Vector3(1.5, 0, -14.2), "Hablar con el Padre Anselmo", false)
	agregar_vecino("alfonso", Piezas.ALFONSO, Vector3(-11.2, 0, 8.2), "Hablar con Alfonso", false)
	vecinos["evelyn"].rotation.y = 0
	vecinos["juanito"].rotation.y = 0.6
	vecinos["mercedes"].rotation.y = PI / 2
	vecinos["alfonso"].rotation.y = PI / 2


func agregar_vecino(nombre: String, datos: Dictionary, pos: Vector3, aviso: String, con_marcador: bool):
	var vecino = Piezas.persona(self, datos, true)
	vecino.position = pos
	Piezas.marcar(vecino, nombre, aviso)
	vecinos[nombre] = vecino
	if con_marcador:
		marcadores[nombre] = Piezas.marcador(vecino, 2.3)


func quitar_marcador(nombre: String):
	if marcadores.has(nombre):
		marcadores[nombre].queue_free()
		marcadores.erase(nombre)


# Cuenta los chismes y avisa cuando ya puede volver con Alfonso
func contar_chisme(nombre: String):
	if nombre in hablados:
		return
	hablados.append(nombre)
	quitar_marcador(nombre)
	if hablados.size() < 3:
		dialogo.poner_objetivo("Chismea con los vecinos (" + str(hablados.size()) + "/3)")
	else:
		dialogo.poner_objetivo("Vuelve a casa: Alfonso te espera en la puerta")
		marcadores["alfonso"] = Piezas.marcador(vecinos["alfonso"], 2.3)


# ---------------------------------------------------------------
# Conversaciones
# ---------------------------------------------------------------
func al_interactuar(nombre: String):
	jugador.puede_moverse = false
	if vecinos.has(nombre):
		Piezas.mirar(vecinos[nombre], jugador.global_position)
		jugador.mirar_hacia(vecinos[nombre].global_position)
	match nombre:
		"evelyn":
			await hablar_evelyn()
		"juanito":
			await hablar_juanito()
		"mercedes":
			await hablar_mercedes()
		"cura":
			await hablar_cura()
		"alfonso":
			await hablar_alfonso()
		"puerta":
			await entrar_a_casa()
	jugador.puede_moverse = not saliendo


func hablar_evelyn():
	if "evelyn" in hablados:
		await dialogo.decir([["evelyn", "Anda, mija, que me espantas a los clientes. ¿Una naranjilla? ¿No? Entonces chao."]])
		return
	await dialogo.decir([
		["evelyn", "¿Quieres el chisme del día, María? Primero adivina, que chisme gratis no hay."],
	])
	await dialogo.acertijo("evelyn", "\"Blanca por dentro, verde por fuera. Si quieres que te lo diga, espera.\"", [
		"El aguacate.",
		"La naranjilla.",
		"La pera.",
	], "La pera.")
	await dialogo.decir([
		["evelyn", "¡La pera! Ya ves que esa cabecita sí sirve para algo más que el chisme."],
		["evelyn", "¡La hija del boticario se casa con un músico, ve!"],
		["maria", "¡Arrarray! Ya mismo le cuento a todo el barrio."],
		["evelyn", "Esa lengua te va a meter en un lío, mija. Y oye: hoy no hay tripas en el mercado, el cura se llevó todas."],
		["maria", "¿Tripas? ¿Y para qué querría yo tripas? Je, je..."],
	])
	contar_chisme("evelyn")


func hablar_juanito():
	if "juanito" in hablados:
		await dialogo.decir([["juanito", "¡Ya le conté todo, niña María! Si quiere más secretos, son dos monedas."]])
		return
	await dialogo.decir([
		["juanito", "¡Niña María! Le cambio un secreto por una adivinanza. Si la saca, se lo cuento gratis."],
	])
	await dialogo.acertijo("juanito", "\"Tengo cabeza y no soy persona, tengo dientes y no muerdo. En la cocina siempre me encuentras.\"", [
		"El peine.",
		"El ajo.",
		"El cuchillo.",
	], "El ajo.")
	await dialogo.decir([
		["juanito", "¡El ajo! Uy, para no saber cocinar, de ajos sí sabe."],
		["maria", "¿Quién dijo que no sé cocinar? ¡Cuente el secreto!"],
		["juanito", "Ayer enterraron a Don Evaristo, el de las velas, detrás de la reja del cementerio. La llave la tiene el sepulturero en su caseta."],
		["juanito", "Y dicen que los muertos regresan a buscar lo que les quitan, ¿ah?"],
		["maria", "Cuentos de viejas, Juanito."],
	])
	contar_chisme("juanito")


func hablar_mercedes():
	if "mercedes" in hablados:
		await dialogo.decir([["mercedes", "Que te vaya bien, mija. Saludos a Alfonso."]])
		return
	await dialogo.decir([
		["mercedes", "¡Felicidades por el matrimonio, mija! Ahora te toca cocinar."],
		["mercedes", "El locro es fácil: papas, cebolla, achiote, leche y un buen queso."],
	])
	var eleccion = await dialogo.preguntar("maria", "(María nunca ha cocinado nada en su vida...)", [
		"Gracias, Doña Mercedes. La verdad es que no sabía.",
		"¡Uy, eso ya lo sabía! ¿Quién no sabe eso?",
	])
	if eleccion == 0:
		Global.honestidad += 1
		await dialogo.decir([
			["mercedes", "Así me gusta. Cuando no sepas algo, ven y pregúntame nomás."],
		])
	else:
		Global.dijo_ya_sabia = true
		Global.mentiras += 1
		await dialogo.decir([
			["mercedes", "Ah... bueno, si ya sabías..."],
			["maria", "(Nadie tiene por qué saber que no sé ni hervir agua.)"],
		])
	contar_chisme("mercedes")


func hablar_cura():
	if cura_hablado:
		await dialogo.decir([["cura", "Acuérdate, hija: la mentira, cuanto más grande, menos se ve venir el castigo."]])
		return
	cura_hablado = true
	await dialogo.decir([
		["cura", "¿Vienes a confesarte, hija?"],
		["maria", "¿Yo? Si no tengo pecados, padre. Bueno... uno que otro chisme."],
		["cura", "Entonces te dejo un acertijo para que lo pienses camino a casa."],
	])
	await dialogo.acertijo("cura", "\"Cuanto más grande es, menos se ve.\"", [
		"La niebla.",
		"La mentira.",
		"La oscuridad.",
	], "La oscuridad.")
	await dialogo.decir([
		["cura", "La oscuridad, hija. Pero la mentira se le parece: cuanto más crece, menos ve uno el hoyo en el que se está metiendo."],
		["cura", "La mentira tiene patas cortas. Pero sus consecuencias son muy largas."],
		["cura", "Toma, hija: una estampita de San Roque. Dicen que frena a las almas en pena."],
		["maria", "Ay, padre, qué cosas dice... pero bueno, gracias."],
		["", "(María guardó la estampita de San Roque en el chal.)"],
	])
	Global.tiene_estampita = true


func hablar_alfonso():
	if hablados.size() < 3:
		await dialogo.decir([["alfonso", "¡María! Anda, saluda a los vecinos, que yo te espero aquí."]])
		return
	if encargo_listo:
		await dialogo.decir([["alfonso", "¡Nos vemos en la noche, mi María!"]])
		return
	quitar_marcador("alfonso")
	await dialogo.decir([
		["alfonso", "¡Ahí estás, mi María! Oye, hoy voy a llegar con un hambre de lobo."],
		["alfonso", "Quiero que me prepares un caldo de tripas con librillo, como el que hacía mi mamá."],
		["maria", "¿Caldo de... tripas?"],
		["alfonso", "¿Qué pasa? ¿No sabes hacerlo?"],
	])
	var eleccion = await dialogo.preguntar("", "(Alfonso la mira, esperando una respuesta.)", [
		"Para serte sincera... nunca lo he hecho.",
		"¡Claro que sé! Es mi especialidad.",
	])
	if eleccion == 0:
		Global.honestidad += 1
		await dialogo.decir([
			["alfonso", "¡Jaja! No importa, mija. Pregúntale a Doña Mercedes, que ella sabe de todo."],
			["maria", "(Pero si no me sale, todo el barrio se va a burlar de mí...)"],
		])
	else:
		Global.mentiras += 1
		await dialogo.decir([
			["alfonso", "¡Esa es mi María! Ya me estoy saboreando."],
			["maria", "(Ay, Diosito. ¿Y ahora qué hago?)"],
		])
	await dialogo.decir([["alfonso", "Me voy a trabajar. ¡Nos vemos en la noche!"]])
	encargo_listo = true
	# Alfonso se va caminando por la calle
	var alfonso = vecinos["alfonso"]
	alfonso.remove_from_group("interactuable")
	Piezas.mirar(alfonso, Vector3(-11.2, 0, 20))
	var tween = create_tween()
	tween.tween_property(alfonso, "position", Vector3(-11.2, 0, 15), 3.0)
	Piezas.balancear_durante(alfonso, 3.0)
	tween.tween_callback(alfonso.hide)
	dialogo.poner_objetivo("Entra a tu casa (la puerta verde)")


func entrar_a_casa():
	if not encargo_listo:
		await dialogo.decir([["maria", "Todavía es temprano. Mejor salgo a ver qué se cuenta por ahí."]])
		return
	saliendo = true
	Global.tocar("puerta", -8.0)
	Global.etapa = "encargo"
	Global.cambiar_escena("res://scenes/casa_dia.tscn")
