extends Control
# Final del juego: cuenta qué pasó con María según sus decisiones
# y después pasan los créditos.

const CREDITOS = """MARÍA ANGULA

Juego hecho para el PyWeekend 19
ESPOL - Escuela Superior Politécnica del Litoral


EQUIPO

Silvia Pazmiño
Romny Diaz
Brithany Remache
Adriana Ruiz


LA LEYENDA

\"María Angula\", leyenda tradicional de Quito, Ecuador.
Contada de generación en generación por tradición oral.


RECURSOS

Motor: Godot Engine 4.3 (licencia MIT)
Escenarios, personajes y objetos 3D: hechos con código por el equipo
Música y efectos de sonido: generados con código por el equipo
Retratos de María, Alfonso, Mercedes y el difunto: imágenes generadas con IA (ChatGPT)
Retratos de Doña Evelyn, Juanito, el padre y el sepulturero: imágenes generadas con IA (Canva)
Fuente: Open Sans (incluida en Godot), licencia SIL OFL 1.1

AGRADECIMIENTOS
Daavide Malta Jara: Ayuda con el diseño de niveles

¡Gracias por jugar!"""

@onready var fondo = $Fondo
@onready var texto = $Texto
@onready var creditos = $Creditos
@onready var volver = $Volver

var saltar = false
var camara: Camera3D
var tiempo = 0.0
var proximo_sonido = 6.0


func _ready():
	Global.contando = false
	volver.pressed.connect(al_volver)
	volver.theme = Global.tema_botones()
	creditos.text = CREDITOS
	texto.modulate.a = 0.0
	# velo oscuro encima del fondo 3D para que se lea el texto
	fondo.color = Color(0.035, 0.043, 0.055, 0.45)
	var mundo = Node3D.new()
	add_child(mundo)
	camara = Camera3D.new()
	camara.fov = 50
	mundo.add_child(camara)
	camara.current = true
	if Global.final_elegido == "redencion":
		armar_amanecer(mundo)
		Global.tocar_musica("dia")
		Global.tocar_ambiente("viento", -20.0)
		Global.tocar("campana", -8.0)
		await contar([
			"Al amanecer, María y Alfonso fueron juntos al cementerio.",
			"Devolvieron lo robado a la tumba de Don Evaristo, le prendieron velas nuevas y pidieron perdón.",
			"Esa misma tarde, Doña Mercedes le enseñó a María a cocinar. De verdad.",
			"Desde ese día, María Angula nunca más dijo una mentira...\n...y, dicen, casi nunca un chisme.",
			"FIN\nFinal de la verdad",
		])
	else:
		armar_cuarto_vacio(mundo)
		Global.tocar_musica("noche")
		Global.tocar_ambiente("lluvia", -10.0)
		Global.tocar("campana", -10.0, 0.5)
		await contar([
			"A la mañana siguiente, Alfonso despertó solo.",
			"De María Angula solo quedó su chal blanco, tirado junto a la cama.",
			"Nadie la volvió a ver nunca más.",
			"Dicen que en las noches de Quito, cuando sopla el viento, todavía se escucha una voz:",
			"\"María Angula... devuélveme mis tripas y mi librillo...\"",
			"FIN\nFinal de la leyenda",
		])
	texto.text = "María dijo la verdad " + str(Global.honestidad) + " de 4 veces posibles.\nMintió " + str(Global.mentiras) + " veces."
	if Global.tiempo_partida > 0.0:
		texto.text += "\nTiempo de partida: " + Global.texto_tiempo(Global.tiempo_partida)
	await aparecer(2.5)
	await pasar_creditos()


func _process(delta):
	tiempo += delta
	# la cámara se mueve muy despacio, como en una película
	if Global.final_elegido == "redencion":
		var angulo = 0.5 + tiempo * 0.025
		camara.position = Vector3(sin(angulo) * 7.5, 2.2, 3.0 + cos(angulo) * 7.5)
		camara.look_at(Vector3(0, 0.9, 0))
	else:
		var avance = minf(tiempo / 60.0, 1.0)
		camara.position = Vector3(-0.5 - avance * 1.8, 1.7 - avance * 0.3, 1.8 - avance * 1.5)
		camara.look_at(Vector3(-5.0, 0.4, -3.6))
	# sonidos de fondo de vez en cuando
	proximo_sonido -= delta
	if proximo_sonido <= 0.0:
		if Global.final_elegido == "redencion":
			Global.tocar("campana", -14.0, randf_range(0.9, 1.2))
			proximo_sonido = randf_range(9.0, 14.0)
		else:
			Global.tocar("gemido", -24.0, randf_range(0.6, 0.8))
			proximo_sonido = randf_range(12.0, 18.0)


# Final de la verdad: amanece en el cementerio, la tumba con velas nuevas
# y María y Alfonso de pie frente a ella
func armar_amanecer(mundo: Node3D):
	Piezas.ambiente(mundo, "amanecer")
	Piezas.montanas(mundo, -60, Color("6b6a8a"))
	Piezas.caja(mundo, Vector3(60, 1, 60), Vector3(0, -0.5, 0), Color("6e7a5a"))
	Piezas.caja(mundo, Vector3(2.4, 0.04, 20), Vector3(0, 0.02, 6), Color("8a8070"), false)
	var tierra = Piezas.esfera(mundo, 1.0, Vector3(0, 0, -1.2), Color("5a4030"), 0.0, 8)
	tierra.scale = Vector3(0.9, 0.3, 1.5)
	Piezas.cruz_madera(mundo, Vector3(0, 0, -3.0), 0)
	for i in 7:
		var x = -1.2 + i * 0.4
		Piezas.vela(mundo, Vector3(x, 0, 0.6 + (i % 2) * 0.25))
	for i in 9:
		var flor = Color("f0e0c0")
		if i % 3 == 0:
			flor = Color("d9495a")
		Piezas.esfera(mundo, 0.09, Vector3(randf_range(-0.8, 0.8), 0.3, randf_range(-2.0, -0.4)), flor, 0.2, 5)
	for pos in [Vector3(-4, 0, -2), Vector3(4, 0, -2.5), Vector3(-5, 0, 3), Vector3(5, 0, 2.5), Vector3(-3, 0, -7), Vector3(3, 0, -7)]:
		Piezas.tumba(mundo, pos, randf_range(-8, 8))
	Piezas.arbol(mundo, Vector3(-7, 0, -5), 1.4, Color("6a8a5a"))
	Piezas.arbol(mundo, Vector3(8, 0, -8), 1.2, Color("5a7a4a"))
	Piezas.reja(mundo, Vector3(-12, 0, -11), Vector3(12, 0, -11))
	Piezas.niebla(mundo, Vector3(0, 0.3, -2), Vector3(18, 0.4, 14), Color("e8d0b8"), 20)
	var maria = Piezas.persona(mundo, Piezas.MARIA)
	maria.position = Vector3(-0.45, 0, 2.0)
	maria.rotation.y = PI
	var alfonso = Piezas.persona(mundo, Piezas.ALFONSO)
	alfonso.position = Vector3(0.5, 0, 2.2)
	alfonso.rotation.y = PI


# Final de la leyenda: el cuarto vacío, la cama deshecha, el chal en el suelo
# y la puerta abierta a la lluvia
func armar_cuarto_vacio(mundo: Node3D):
	Piezas.ambiente(mundo, "interior_noche")
	var cosas = Piezas.interior_casa(mundo, true)
	cosas["puerta"].visible = false
	cosas["luz_fuego"].light_energy = 0.15
	cosas["llamas"].emitting = false
	# luz de luna que entra por la puerta abierta
	var luna = SpotLight3D.new()
	luna.light_color = Color("8fa0b0")
	luna.light_energy = 6.0
	luna.spot_range = 12.0
	luna.spot_angle = 35.0
	luna.position = Vector3(-3.5, 3.0, -7.0)
	luna.rotation_degrees = Vector3(-35, 0, 0)
	mundo.add_child(luna)
	# el chal blanco de María tirado junto a la cama
	var chal = Piezas.esfera(mundo, 0.5, Vector3(-4.9, 0.03, -3.2), Color("e8e0cc"), 0.15, 8)
	chal.scale = Vector3(1.0, 0.08, 0.7)
	chal.rotation.y = 0.5
	var punta = Piezas.esfera(mundo, 0.3, Vector3(-4.4, 0.03, -2.7), Color("e8e0cc"), 0.15, 8)
	punta.scale = Vector3(1.0, 0.07, 0.5)
	# vela apagada en la mesita
	var vela = Piezas.vela(mundo, Vector3(-4.8, 0.6, -5.2))
	Piezas.apagar_vela(vela)
	# un poquito de luz fría sobre la cama vacía
	var frio = OmniLight3D.new()
	frio.light_color = Color("77858c")
	frio.light_energy = 1.2
	frio.omni_range = 4.0
	frio.position = Vector3(-5.2, 2.0, -3.0)
	mundo.add_child(frio)
	fondo.color.a = 0.25
	# la lluvia cae solo afuera: se ve por la puerta abierta, no dentro del cuarto
	var lluvia = Piezas.lluvia(mundo, 90)
	lluvia.emission_box_extents = Vector3(2.5, 0.3, 1.2)
	lluvia.position = Vector3(-3.5, 4.5, -7.6)


func _input(event):
	if event.is_action_pressed("interactuar"):
		saltar = true


# Muestra cada frase con un fundido
func contar(frases: Array):
	for frase in frases:
		texto.text = frase
		await aparecer(3.2)


func aparecer(espera: float):
	saltar = false
	var tween = create_tween()
	tween.tween_property(texto, "modulate:a", 1.0, 1.0)
	await tween.finished
	var t = 0.0
	while t < espera and not saltar:
		t += get_process_delta_time()
		await get_tree().process_frame
	tween = create_tween()
	tween.tween_property(texto, "modulate:a", 0.0, 0.8)
	await tween.finished


func pasar_creditos():
	volver.visible = true
	volver.grab_focus()
	var alto = creditos.get_minimum_size().y
	creditos.position.y = size.y
	var tween = create_tween()
	# suben hasta que la última línea queda abajo de la pantalla
	tween.tween_property(creditos, "position:y", minf(size.y / 2.0 - alto / 2.0, size.y - alto - 110.0), 22.0)


func al_volver():
	Global.tocar_musica("")
	Global.tocar_ambiente("")
	Global.cambiar_escena("res://scenes/inicio.tscn")
