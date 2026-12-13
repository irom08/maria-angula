extends Node3D
# Capítulo 3: el cementerio de noche.
# María tiene que robar la llave de la caseta sin que el sepulturero la vea,
# abrir la reja de la parte nueva y encontrar la tumba de Don Evaristo.

@onready var jugador = $Jugador
@onready var dialogo = $Dialogo

const ENTRADA = Vector3(0, 0, 19)

var sepulturero: Node3D
var vista_sepulturero: SpotLight3D
var ruta = [Vector3(-7, 0, 11), Vector3(7, 0, 11), Vector3(7, 0, -2.3), Vector3(-7, 0, -2.3)]
var punto_ruta = 0
var velocidad_sepulturero = 1.7
var pausa = 0.0

var tiene_llave = false
var reja_abierta = false
var tiene_tripas = false
var atrapada = false
var ocupado = true
var llave: Node3D
var puerta_reja: Node3D
var cuerpo_reja: StaticBody3D
var tiempo = 0.0
var luna: DirectionalLight3D
var proximo_rayo = 6.0
var lluvia: CPUParticles3D
var veces_atrapada = 0
var tiempo_sin_avanzar = 0.0  # si María se tarda mucho, aparece una pista
var pista_dada = false
var distancia_vista = 6.5
var brujula: Polygon2D      # flecha abajo en la pantalla que apunta al objetivo


func _ready():
	luna = Piezas.ambiente(self, "cementerio")
	Piezas.luna(self, Vector3(30, 35, -70))
	Piezas.montanas(self, -70, Color("16222c"))
	construir_cementerio()
	crear_sepulturero()
	jugador.linterna.visible = true
	jugador.velocidad = 3.0
	jugador.teletransportar(ENTRADA + Vector3(0, 0, 2))
	jugador.interactuo.connect(al_interactuar)
	Global.tocar_musica("noche")
	Global.tocar_ambiente("lluvia", -6.0)
	lluvia = Piezas.lluvia(self)
	crear_brujula()
	empezar()


func empezar():
	jugador.puede_moverse = false
	await Global.esperar(0.6)
	await dialogo.mostrar_titulo("Capítulo 3\nEl cementerio")
	await dialogo.decir([
		["maria", "Ay, Diosito... qué oscuro está esto."],
		["maria", "Don Evaristo está detrás de la reja del fondo. Y la llave, en la caseta del sepulturero, a la derecha."],
		["", "Que no te vea el sepulturero: escóndete detrás de tumbas y mausoleos."],
	])
	dialogo.poner_objetivo("Roba la llave de la caseta del sepulturero")
	jugador.puede_moverse = true
	ocupado = false


func _process(delta):
	tiempo += delta
	if llave and llave.visible:
		llave.rotation.y = tiempo * 2.0
	# de vez en cuando cae un rayo
	proximo_rayo -= delta
	if proximo_rayo <= 0.0:
		relampago()
		proximo_rayo = randf_range(10.0, 18.0)
	lluvia.global_position = jugador.global_position + Vector3(0, 7, 0)
	if not ocupado and not atrapada:
		mover_sepulturero(delta)
		revisar_salida()
		revisar_pista(delta)
	actualizar_brujula()


# ---------------------------------------------------------------
# Brújula: una flecha abajo al centro que apunta hacia el objetivo
# ---------------------------------------------------------------
func crear_brujula():
	var capa = CanvasLayer.new()
	add_child(capa)
	brujula = Polygon2D.new()
	brujula.polygon = PackedVector2Array([Vector2(0, -22), Vector2(14, 14), Vector2(0, 6), Vector2(-14, 14)])
	brujula.color = Color(1.0, 0.83, 0.42, 0.85)
	capa.add_child(brujula)


func lugar_del_objetivo() -> Vector3:
	if not tiene_llave:
		return llave.global_position
	if tiene_tripas:
		return ENTRADA
	var buscado = "reja"
	if reja_abierta:
		buscado = "evaristo"
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if nodo.get_meta("nombre") == buscado:
			return nodo.global_position
	return ENTRADA


func actualizar_brujula():
	brujula.visible = not ocupado and not atrapada
	var pantalla = get_viewport().get_visible_rect().size
	brujula.position = Vector2(pantalla.x / 2.0, pantalla.y - 60)
	# se pasa la dirección al objetivo a "coordenadas de María" para saber si está adelante o a un lado
	var hacia = jugador.to_local(lugar_del_objetivo())
	brujula.rotation = atan2(hacia.x, -hacia.z)


# Si María lleva rato sin avanzar, el objetivo se vuelve más claro
func revisar_pista(delta):
	tiempo_sin_avanzar += delta
	if pista_dada or tiempo_sin_avanzar < 30.0:
		return
	pista_dada = true
	if not tiene_llave:
		dialogo.poner_objetivo("Pista: la llave brilla junto a la caseta de madera, a la derecha (al lado del farol)")
	elif not reja_abierta:
		dialogo.poner_objetivo("Pista: la reja está al final del camino de piedra, al fondo")
	elif not tiene_tripas:
		dialogo.poner_objetivo("Pista: la tumba nueva tiene flores y una vela encendida")
	else:
		dialogo.poner_objetivo("Pista: la salida es por donde entraste, abajo")


# Cada vez que María avanza se reinicia el reloj de pistas
func avanzo():
	tiempo_sin_avanzar = 0.0
	pista_dada = false


# La luna brilla fuerte un instante, suena el trueno y tiembla la cámara
func relampago():
	luna.light_energy = 4.0
	var tween = create_tween()
	tween.tween_property(luna, "light_energy", 0.3, 0.6)
	Global.tocar("trueno", -4.0, randf_range(0.8, 1.1))
	jugador.temblar(0.06)


# ---------------------------------------------------------------
# Construcción
# ---------------------------------------------------------------
func construir_cementerio():
	Piezas.caja(self, Vector3(80, 1, 80), Vector3(0, -0.5, 0), Color("26313a"))
	# camino de piedra mojada con charcos
	Piezas.caja(self, Vector3(2.4, 0.04, 30), Vector3(0, 0.02, 5), Color("34414a"), false)
	Piezas.caja(self, Vector3(20, 0.04, 2.0), Vector3(0, 0.02, 4), Color("34414a"), false)
	Piezas.charcos(self, Vector3(0, 0, 5), Vector3(3, 0, 26), 10)
	Piezas.charcos(self, Vector3(0, 0, 4), Vector3(18, 0, 2), 5)
	# muro de reja alrededor, con la entrada abierta al sur
	reja_con_pilares(Vector3(-18, 0, 18), Vector3(-2, 0, 18))
	reja_con_pilares(Vector3(2, 0, 18), Vector3(18, 0, 18))
	reja_con_pilares(Vector3(-18, 0, -18), Vector3(18, 0, -18))
	reja_con_pilares(Vector3(-18, 0, -18), Vector3(-18, 0, 18))
	reja_con_pilares(Vector3(18, 0, -18), Vector3(18, 0, 18))
	Piezas.pilar(self, Vector3(-2.3, 0, 18), true)
	Piezas.pilar(self, Vector3(2.3, 0, 18), true)
	# filas de tumbas a los dos lados del camino
	for z in [14, 9, 4.5]:
		for x in [-14, -11, -8, -5]:
			if x == -5 and z == 9:
				continue  # ahí está un mausoleo
			if randf() < 0.75:
				Piezas.tumba(self, Vector3(x, 0, z + randf_range(-0.3, 0.3)), randf_range(-8, 8))
			else:
				Piezas.cruz_madera(self, Vector3(x, 0, z), randf_range(-10, 10))
		for x in [5, 8, 11]:
			if z == 14 and x > 5:
				continue  # ahí está otro mausoleo
			Piezas.tumba(self, Vector3(x, 0, z + randf_range(-0.3, 0.3)), randf_range(-8, 8))
	for x in [-14, -11, 4, 7]:
		Piezas.tumba(self, Vector3(x, 0, -1), randf_range(-8, 8))
	Piezas.mausoleo(self, Vector3(-9, 0, -6), 0)
	Piezas.mausoleo(self, Vector3(9, 0, 15), 180)
	Piezas.mausoleo(self, Vector3(-3.8, 0, 9), 90)
	for pos in [Vector3(-16, 0, 11), Vector3(15, 0, -14), Vector3(-15, 0, -12), Vector3(4, 0, 0.5), Vector3(-6, 0, 16)]:
		Piezas.arbol_seco(self, pos, randf_range(1.0, 1.4))
	construir_caseta()
	construir_parte_nueva()
	# niebla baja y luciérnagas
	Piezas.niebla(self, Vector3(0, 0.6, 0), Vector3(36, 0.6, 36), Color("8a98a0"), 40)
	Piezas.luciernagas(self, Vector3(0, 1.2, 0), Vector3(30, 2, 30), 30)
	# afuera solo se puede volver a entrar
	Piezas.pared_invisible(self, Vector3(6, 4, 1), Vector3(0, 2, 22.5))
	Piezas.pared_invisible(self, Vector3(1, 4, 5), Vector3(-3, 2, 20.5))
	Piezas.pared_invisible(self, Vector3(1, 4, 5), Vector3(3, 2, 20.5))
	Piezas.caja(self, Vector3(14, 0.04, 6), Vector3(0, 0.02, 21), Color("3a3f58"), false)


func reja_con_pilares(desde: Vector3, hasta: Vector3):
	Piezas.reja(self, desde, hasta)
	Piezas.pilar(self, desde)
	Piezas.pilar(self, hasta)


func construir_caseta():
	var caseta = Piezas.casa(self, Vector3(14.5, 0, 4), 4, 4, 3, -90, true, Piezas.MADERA_OSCURA)
	caseta.scale = Vector3(0.9, 0.9, 0.9)
	Piezas.farol(self, Vector3(12.0, 0, 6.2), true)
	# la llave cuelga de un clavo junto a la puerta
	llave = Piezas.grupo(self, Vector3(12.4, 1.3, 2.6))
	Piezas.esfera(llave, 0.1, Vector3(0, 0.15, 0), Color("f0c04a"), 2.0, 6)
	Piezas.caja(llave, Vector3(0.05, 0.3, 0.05), Vector3(0, -0.05, 0), Color("f0c04a"), false, 2.0)
	Piezas.caja(llave, Vector3(0.12, 0.05, 0.05), Vector3(0.05, -0.15, 0), Color("f0c04a"), false, 2.0)
	Piezas.marcar(llave, "llave", "Tomar la llave")
	# pala y tierra junto a la caseta
	var pala = Piezas.caja(self, Vector3(0.08, 1.4, 0.08), Vector3(12.5, 0.7, 1.4), Piezas.MADERA, false)
	pala.rotation_degrees.z = 15


func construir_parte_nueva():
	# reja interna con una puerta cerrada con candado
	Piezas.reja(self, Vector3(-10, 0, -9), Vector3(-1.2, 0, -9))
	Piezas.reja(self, Vector3(1.2, 0, -9), Vector3(10, 0, -9))
	Piezas.reja(self, Vector3(-10, 0, -9), Vector3(-10, 0, -18))
	Piezas.reja(self, Vector3(10, 0, -9), Vector3(10, 0, -18))
	Piezas.pilar(self, Vector3(-1.5, 0, -9), true)
	Piezas.pilar(self, Vector3(1.5, 0, -9), true)
	puerta_reja = Piezas.reja(self, Vector3(-1.2, 0, -9), Vector3(1.2, 0, -9), 2.0)
	cuerpo_reja = puerta_reja.get_child(puerta_reja.get_child_count() - 1)
	Piezas.caja(self, Vector3(0.2, 0.25, 0.1), Vector3(0, 1.0, -8.9), Color("c9a46a"), false, 0.5)
	Piezas.punto(self, Vector3(0, 0, -8.6), "reja", "Revisar la reja")
	# tres tumbas: solo una es la de Don Evaristo
	Piezas.tumba(self, Vector3(-5, 0, -13.5), 0)
	Piezas.punto(self, Vector3(-5, 0, -12.0), "rosa", "Leer la lápida")
	Piezas.tumba(self, Vector3(5, 0, -13.5), 0)
	Piezas.punto(self, Vector3(5, 0, -12.0), "ignacio", "Leer la lápida")
	# tumba nueva: montón de tierra fresca y cruz de madera con flores
	var tierra = Piezas.esfera(self, 1.0, Vector3(0, 0, -14), Color("4a3428"), 0.0, 8)
	tierra.scale = Vector3(0.9, 0.35, 1.5)
	Piezas.cruz_madera(self, Vector3(0, 0, -15.8), 0)
	for i in 5:
		Piezas.esfera(self, 0.1, Vector3(-0.4 + i * 0.2, 0.35, -12.8), Color("f0f0f0"), 0.3, 5)
	Piezas.vela(self, Vector3(0.9, 0, -12.6))
	Piezas.punto(self, Vector3(0, 0, -12.3), "evaristo", "Leer la cruz")
	Piezas.arbol_seco(self, Vector3(-8, 0, -16), 1.3)
	Piezas.arbol_seco(self, Vector3(8, 0, -16), 1.1)


# ---------------------------------------------------------------
# El sepulturero
# ---------------------------------------------------------------
func crear_sepulturero():
	sepulturero = Piezas.persona(self, Piezas.SEPULTURERO)
	sepulturero.position = ruta[0]
	# farol en la mano y luz que muestra hacia dónde mira
	var farol = Piezas.caja(sepulturero, Vector3(0.18, 0.25, 0.18), Vector3(0.35, 0.8, 0.15), Piezas.LUZ_VELA, false, 3.0)
	farol.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var luz = OmniLight3D.new()
	luz.light_color = Piezas.LUZ_VELA
	luz.light_energy = 1.5
	luz.omni_range = 4.0
	luz.position = Vector3(0.35, 1.0, 0.3)
	sepulturero.add_child(luz)
	vista_sepulturero = SpotLight3D.new()
	vista_sepulturero.light_color = Color("ffd36b")
	vista_sepulturero.light_energy = 2.0
	vista_sepulturero.spot_range = 7.0
	vista_sepulturero.spot_angle = 30.0
	vista_sepulturero.position = Vector3(0, 1.4, 0.3)
	vista_sepulturero.rotation = Vector3(-0.25, PI, 0)
	sepulturero.add_child(vista_sepulturero)


func mover_sepulturero(delta):
	if pausa > 0.0:
		# se queda mirando a los lados en cada esquina
		pausa -= delta
		sepulturero.rotation.y += sin(tiempo * 2.0) * delta
	else:
		var destino = ruta[punto_ruta]
		var dif = destino - sepulturero.position
		dif.y = 0
		if dif.length() < 0.2:
			punto_ruta = (punto_ruta + 1) % ruta.size()
			pausa = 1.5
		else:
			var direccion = dif.normalized()
			sepulturero.position += direccion * velocidad_sepulturero * delta
			sepulturero.rotation.y = lerp_angle(sepulturero.rotation.y, atan2(direccion.x, direccion.z), 5.0 * delta)
			var cuerpo = sepulturero.get_node("Cuerpo")
			cuerpo.position.y = absf(sin(tiempo * 6.0)) * 0.05
			Piezas.balancear_brazos(sepulturero, tiempo)
	if puede_ver_a_maria():
		atrapar()


# Mira si María está cerca y delante del sepulturero, sin nada en medio
func puede_ver_a_maria() -> bool:
	var hacia_maria = jugador.global_position - sepulturero.position
	hacia_maria.y = 0
	var distancia = hacia_maria.length()
	if distancia > distancia_vista:
		return false
	var frente = Vector3(sin(sepulturero.rotation.y), 0, cos(sepulturero.rotation.y))
	var de_frente = frente.dot(hacia_maria.normalized()) > 0.55
	if distancia > 1.6 and not de_frente:
		return false
	# rayo para ver si hay una tumba o pared en medio
	var espacio = get_world_3d().direct_space_state
	var consulta = PhysicsRayQueryParameters3D.create(sepulturero.position + Vector3(0, 1.2, 0), jugador.global_position + Vector3(0, 0.6, 0))
	consulta.exclude = [jugador.get_rid()]
	var choque = espacio.intersect_ray(consulta)
	return choque.is_empty()


func atrapar():
	atrapada = true
	jugador.puede_moverse = false
	Piezas.mirar(sepulturero, jugador.global_position)
	jugador.mirar_hacia(sepulturero.position)
	jugador.temblar(0.1)
	await dialogo.decir([
		["sepulturero", "¡¿Quién anda ahí?! ¡Fuera de mi cementerio, ladrón!"],
		["maria", "(¡Me vio! Tengo que salir corriendo y volver a intentarlo...)"],
	])
	await Global.oscurecer(0.3)
	jugador.teletransportar(ENTRADA)
	jugador.mirar_hacia(Vector3(0, 0, 0))
	sepulturero.position = ruta[0]
	punto_ruta = 1
	pausa = 0.0
	# si la atrapan seguido, el sepulturero se cansa: camina más lento y ve menos
	veces_atrapada += 1
	if veces_atrapada >= 2:
		velocidad_sepulturero = 1.2
		distancia_vista = 5.0
	await Global.aclarar(0.3)
	if veces_atrapada == 2:
		await dialogo.decir([["", "El sepulturero bosteza. Parece cansado... ahora camina más despacio."]])
	atrapada = false
	jugador.puede_moverse = true


# ---------------------------------------------------------------
# Interacciones
# ---------------------------------------------------------------
func al_interactuar(nombre: String):
	ocupado = true
	jugador.puede_moverse = false
	match nombre:
		"llave":
			llave.visible = false
			tiene_llave = true
			avanzo()
			Global.tocar("campana", -20.0, 2.0)
			await dialogo.decir([
				["maria", "¡Las tengo! ...Un momento, son tres llaves: una de hierro, una de bronce y una de hueso."],
				["", "Colgado del llavero hay un papelito con la letra torcida del sepulturero:"],
				["", "\"La reja de los muertos solo la abre lo que también estuvo muerto.\""],
				["maria", "Ahora, a la reja del fondo. Despacito..."],
			])
			dialogo.poner_objetivo("Abre la reja de la parte nueva (al fondo)")
		"reja":
			await abrir_reja()
		"rosa":
			await dialogo.decir([["", "\"Aquí descansa Doña Rosa Andrade, 1801 - 1859.\" La tierra está dura y cubierta de musgo."]])
		"ignacio":
			await dialogo.decir([["", "\"Don Ignacio Pérez, 1790 - 1850. Buen padre y mal jugador de naipes.\" Es una tumba muy vieja."]])
		"evaristo":
			await tumba_de_evaristo()
	ocupado = false
	if not atrapada:
		jugador.puede_moverse = true


func abrir_reja():
	if reja_abierta:
		return
	if not tiene_llave:
		await dialogo.decir([["maria", "Tiene un candado. Necesito la llave de la caseta del sepulturero."]])
		return
	# acertijo del llavero: la de hueso
	await dialogo.acertijo("maria", "(\"Solo la abre lo que también estuvo muerto...\" ¿Cuál llave pruebo?)", [
		"La llave de hierro.",
		"La llave de bronce.",
		"La llave de hueso.",
	], "La llave de hueso.", "(No entra. El candado cruje... ojalá nadie lo haya oído.)")
	Global.tocar("puerta", -4.0)
	reja_abierta = true
	avanzo()
	cuerpo_reja.queue_free()
	var tween = create_tween()
	tween.tween_property(puerta_reja, "position:x", 2.3, 1.0)
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if nodo.get_meta("nombre") == "reja":
			nodo.remove_from_group("interactuable")
	await dialogo.decir([["maria", "Se abrió... Ahora tengo que encontrar la tumba de Don Evaristo."]])
	dialogo.poner_objetivo("Encuentra la tumba de Don Evaristo Cevallos")


func tumba_de_evaristo():
	if tiene_tripas:
		await dialogo.decir([["maria", "Perdóneme, Don Evaristo... Perdóneme."]])
		return
	await dialogo.decir([
		["", "\"Evaristo Cevallos, 1812 - 1863. Vendedor de velas. Que en paz descanse.\""],
		["", "La tierra todavía está blanda. Las flores, frescas."],
	])
	var eleccion = await dialogo.preguntar("maria", "(Es aquí. Todavía puedo darme la vuelta e irme...)", [
		"Cavar.",
		"Pensarlo otra vez...",
	])
	if eleccion == 1:
		await dialogo.decir([
			["maria", "(Si vuelvo con las manos vacías, Alfonso va a saber que no sé cocinar. Todo el barrio se va a enterar.)"],
			["maria", "(No. Ya llegué hasta aquí.)"],
		])
	await Global.oscurecer(1.0)
	Global.tocar_ambiente("")
	for i in 6:
		Global.tocar("paso", -2.0, 0.5)
		await Global.esperar(0.45)
	await dialogo.decir([
		["", "María cavó con las manos hasta encontrar el cajón."],
		["", "Cerró los ojos, sacó el cuchillo... e hizo lo impensable."],
		["", "Se llevó las tripas y el librillo del difunto, envueltos en hojas de achira."],
	])
	await Global.aclarar(1.0)
	Global.tocar_ambiente("lluvia", -6.0)
	Global.tocar("gemido", -18.0, 0.7)
	jugador.temblar(0.12)
	tiene_tripas = true
	avanzo()
	await dialogo.decir([
		["maria", "¿Qué... qué fue eso? Solo el viento. Solo el viento."],
	])
	dialogo.poner_objetivo("Sal del cementerio sin que te vea el sepulturero")


func revisar_salida():
	if tiene_tripas and jugador.global_position.z > 19.0:
		ocupado = true
		jugador.puede_moverse = false
		Global.etapa = "comida"
		Global.cambiar_escena("res://scenes/casa_dia.tscn")
