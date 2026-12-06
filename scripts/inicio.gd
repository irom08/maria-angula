extends Node3D
# Pantalla de inicio: Quito de noche, María de espaldas mirando la ciudad
# y el botón "Jugar" (el clic también desbloquea el audio en el navegador).

var tiempo = 0.0
var empezando = false

@onready var camara = $Camara
@onready var boton = $Interfaz/Jugar


func _ready():
	Piezas.ambiente(self, "noche")
	Piezas.luna(self, Vector3(38, 30, -80))
	Piezas.montanas(self, -75, Color("16222c"))
	construir_ciudad()
	# María de espaldas, en una lomita de piedra mojada
	var maria = Piezas.persona(self, Piezas.MARIA)
	maria.position = Vector3(-1.6, 0, 0)
	maria.rotation.y = PI + 0.3
	Piezas.caja(self, Vector3(8, 1, 6), Vector3(-1, -0.5, 0), Color("34414a"))
	Piezas.charcos(self, Vector3(-1.5, 0, -1.5), Vector3(4, 0, 2), 3)
	Piezas.arbol(self, Vector3(-4.5, 0, -1.5), 1.1, Color("2a3a36"))
	var lluvia = Piezas.lluvia(self)
	lluvia.position = Vector3(0, 7, -4)
	boton.pressed.connect(al_jugar)
	boton.grab_focus()
	Global.tocar_musica("noche")
	Global.tocar_ambiente("lluvia", -10.0)


func construir_ciudad():
	var suelo = Color("1f2a33")
	Piezas.caja(self, Vector3(120, 1, 80), Vector3(0, -4.5, -40), suelo)
	Piezas.charcos(self, Vector3(0, -4, -20), Vector3(40, 0, 10), 14)
	Piezas.iglesia(self, Vector3(10, -4, -38), true)
	# casas desordenadas por la ladera
	var datos = [[-16, -14, 0], [-8, -16, 10], [0, -14, -8], [8, -15, 5], [16, -13, -10],
		[-22, -24, 5], [-12, -26, -5], [-2, -25, 12], [22, -25, 0], [30, -20, -15],
		[-28, -34, 0], [-18, -38, 8], [-6, -36, -6], [26, -36, 4], [36, -32, -8],
		[-34, -46, 3], [-22, -50, -4], [-8, -48, 6], [24, -50, -3], [38, -46, 6]]
	for d in datos:
		var alto = 4.0
		if randf() < 0.3:
			alto = 6.5
		# las casas lejanas van sin piezas chiquitas (no se notan y pesan menos)
		var cerca = d[1] > -30
		Piezas.casa(self, Vector3(d[0], -4, d[1]), randf_range(6, 9), 6, alto, d[2], true, Piezas.MADERA, cerca)
	for i in 10:
		Piezas.arbol(self, Vector3(randf_range(-35, 35), -4, randf_range(-50, -12)), randf_range(0.9, 1.4), Color("22302c"))
	for x in [-12, 2, 18]:
		Piezas.farol(self, Vector3(x, -4, -20), true)


func _process(delta):
	tiempo += delta
	# la cámara se mece despacio
	camara.position = Vector3(0.4 + sin(tiempo * 0.2) * 0.6, 2.1 + sin(tiempo * 0.3) * 0.1, 4.2)
	camara.look_at(Vector3(2.0 + sin(tiempo * 0.2) * 2.0, -1.0, -30))


func al_jugar():
	if empezando:
		return
	empezando = true
	Global.reiniciar()
	Global.tocar("campana", -6.0)
	Global.cambiar_escena("res://scenes/intro.tscn")
