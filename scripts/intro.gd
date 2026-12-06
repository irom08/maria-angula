extends Node3D
# Intro corta (unos 10 segundos): el difunto sale de su tumba a medianoche
# y llama a María. Después salta a "Un día antes..." y empieza el juego.

@onready var camara = $Camara
@onready var texto = $Interfaz/Texto
@onready var flash = $Interfaz/Flash

var difunto: Node3D
var luna: DirectionalLight3D
var tiempo = 0.0
var temblor = 0.0
var terminado = false


func _ready():
	luna = Piezas.ambiente(self, "cementerio")
	Piezas.luna(self, Vector3(18, 22, -60))
	Piezas.caja(self, Vector3(40, 1, 40), Vector3(0, -0.5, 0), Color("26313a"))
	Piezas.charcos(self, Vector3(0, 0, 2), Vector3(12, 0, 8), 8)
	var lluvia = Piezas.lluvia(self)
	lluvia.position = Vector3(0, 7, 0)
	# la tumba recién cavada con su cruz y velas
	var tierra = Piezas.esfera(self, 1.0, Vector3(0, 0, 0), Color("4a3428"), 0.0, 8)
	tierra.scale = Vector3(1.2, 0.3, 1.8)
	Piezas.cruz_madera(self, Vector3(0, 0, -2.0), 0)
	Piezas.vela(self, Vector3(-1.0, 0, 1.6))
	Piezas.vela(self, Vector3(1.1, 0, 1.4))
	for x in [-4.5, 4.5]:
		Piezas.tumba(self, Vector3(x, 0, -1.5), randf_range(-10, 10))
	Piezas.mausoleo(self, Vector3(-7, 0, -8), 20)
	Piezas.arbol_seco(self, Vector3(5, 0, -6), 1.5)
	Piezas.arbol_seco(self, Vector3(-3, 0, -9), 1.2)
	Piezas.reja(self, Vector3(-12, 0, -12), Vector3(12, 0, -12))
	Piezas.niebla(self, Vector3(0, 0.5, 0), Vector3(20, 0.5, 20), Color("8a98a0"), 25)
	# el difunto empieza bajo tierra
	difunto = Piezas.persona(self, Piezas.DIFUNTO)
	difunto.scale = Vector3(0.85, 1.2, 0.85)  # alto y flaco, da más miedo
	difunto.position = Vector3(0, -1.9, 0.2)
	var luz = OmniLight3D.new()
	luz.light_color = Color("b0b4d9")
	luz.light_energy = 1.5
	luz.omni_range = 4.0
	luz.position = Vector3(0, 1.3, 0.6)
	difunto.add_child(luz)
	texto.modulate.a = 0.0
	texto.label_settings.font_color = Color("f5e6c8")
	Global.tocar_musica("tension")
	Global.tocar_ambiente("lluvia", -6.0)
	cinematica()


func _process(delta):
	tiempo += delta
	# la cámara se acerca despacito a la tumba
	var avance = minf(tiempo / 9.0, 1.0)
	camara.position = Vector3(0.6, 2.6 - avance * 0.9, 9.0 - avance * 4.5)
	camara.look_at(difunto.position + Vector3(0, 1.4, 0))
	if temblor > 0.0:
		camara.h_offset = randf_range(-temblor, temblor)
		camara.v_offset = randf_range(-temblor, temblor)
		temblor = move_toward(temblor, 0.0, delta * 0.5)


func _input(event):
	var saltar = event.is_action_pressed("interactuar")
	if event is InputEventMouseButton and event.pressed:
		saltar = true
	if saltar:
		ir_al_juego()


func cinematica():
	await mostrar_texto("Quito, 1863. Medianoche.", 1.8)
	if terminado:
		return
	relampago()
	# el difunto sale de la tierra
	var tween = create_tween()
	tween.tween_property(difunto, "position:y", 0.0, 2.5).set_ease(Tween.EASE_OUT)
	Global.tocar("gemido", -4.0, 0.8)
	await Global.esperar(1.5)
	if terminado:
		return
	texto.label_settings.font_color = Color("e05a6a")
	temblor = 0.15
	await mostrar_texto("María Angula...", 1.4)
	if terminado:
		return
	relampago()
	temblor = 0.3
	Global.tocar("gemido", 0.0, 0.65)
	await mostrar_texto("...devuélveme mis tripas.", 1.6)
	if terminado:
		return
	# corte a negro
	flash.color = Color(0, 0, 0, 1)
	Global.tocar("trueno", 0.0, 0.8)
	texto.label_settings.font_color = Color("f5e6c8")
	texto.text = "Un día antes..."
	texto.modulate.a = 1.0
	await Global.esperar(1.6)
	ir_al_juego()


func mostrar_texto(contenido: String, espera: float):
	texto.text = contenido
	var tween = create_tween()
	tween.tween_property(texto, "modulate:a", 1.0, 0.3)
	tween.tween_interval(espera)
	tween.tween_property(texto, "modulate:a", 0.0, 0.3)
	await tween.finished


# Destello blanco, la luna brilla fuerte un instante y suena el trueno
func relampago():
	Global.tocar("trueno", -2.0)
	flash.color.a = 0.8
	luna.light_energy = 3.0
	var tween = create_tween()
	tween.tween_property(flash, "color:a", 0.0, 0.35)
	tween.parallel().tween_property(luna, "light_energy", 0.3, 0.5)


func ir_al_juego():
	if terminado:
		return
	terminado = true
	Global.cambiar_escena("res://scenes/barrio.tscn")
