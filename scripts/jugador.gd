extends CharacterBody3D
# María Angula en primera persona: se mueve con WASD/flechas, mira con el
# mouse (o la palanca derecha del mando) y con E interactúa con lo que
# tenga delante.

signal interactuo(nombre: String)

var velocidad = 3.2
var gravedad = 20.0
var puede_moverse = true
var escondida = false
var altura_ojos = 1.55
var sensibilidad = 0.003
var temblor = 0.0
var andar = 0.0
var tiempo_paso = 0.0
var cercano = null
var estaba_libre = false   # para saber cuándo se cerró un diálogo
var dialogo
var mira: ColorRect
var icono: MeshInstance3D   # flechita que flota sobre lo que se puede usar
var fov_extra = 0.0         # la huida del capítulo 5 lo usa para el latido de la cámara

@onready var camara = $Camara
@onready var linterna = $Camara/Linterna
@onready var pasos = $Pasos


func _ready():
	dialogo = get_tree().get_first_node_in_group("dialogo")
	pasos.stream = Global.sonido("paso")
	camara.position.y = altura_ojos
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	crear_mira()
	crear_icono()


# Flecha amarilla que apunta hacia abajo, encima de lo que se puede usar con E
func crear_icono():
	icono = MeshInstance3D.new()
	var forma = CylinderMesh.new()
	forma.top_radius = 0.13
	forma.bottom_radius = 0.0  # punta hacia abajo
	forma.height = 0.26
	forma.radial_segments = 4
	icono.mesh = forma
	icono.material_override = Piezas.material(Color("ffc94a"), 0.5)
	icono.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	icono.top_level = true  # no se mueve con María
	icono.visible = false
	add_child(icono)


func actualizar_icono(delta: float):
	if cercano != null and puede_moverse and not escondida and not dialogo.abierto:
		icono.visible = true
		var altura = 1.95 + sin(Time.get_ticks_msec() * 0.005) * 0.08
		icono.global_position = cercano.global_position + Vector3(0, altura, 0)
		icono.rotation.y += delta * 3.0
	else:
		icono.visible = false


# Puntito en el centro de la pantalla para saber a dónde se mira
func crear_mira():
	var capa = CanvasLayer.new()
	add_child(capa)
	mira = ColorRect.new()
	mira.color = Color(0.91, 0.88, 0.8, 0.7)
	mira.size = Vector2(4, 4)
	mira.set_anchors_preset(Control.PRESET_CENTER)
	mira.position -= Vector2(2, 2)
	mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(mira)


func _exit_tree():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Puede mirar y caminar solo si no hay diálogo ni escena cortada
func puede_mirar() -> bool:
	return not dialogo.abierto and not get_tree().paused


func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravedad * delta

	var entrada = Vector2.ZERO
	if puede_moverse and not escondida and not dialogo.abierto:
		entrada = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	var rapidez = velocidad
	if Input.is_action_pressed("correr"):
		rapidez = velocidad * 1.7
	# adelante es hacia donde mira la cámara
	var direccion = global_transform.basis * Vector3(entrada.x, 0, entrada.y)
	velocity.x = direccion.x * rapidez
	velocity.z = direccion.z * rapidez
	if not escondida:
		move_and_slide()

	if direccion.length() > 0.1:
		animar_paso(delta, rapidez)
	else:
		camara.position.y = lerpf(camara.position.y, altura_ojos, 10.0 * delta)
	buscar_cercano()


func _process(delta):
	# mirar con la palanca derecha o con I J K L
	if puede_mirar():
		var palanca = Input.get_vector("mirar_izquierda", "mirar_derecha", "mirar_arriba", "mirar_abajo")
		girar(palanca.x * 2.5 * delta, palanca.y * 2.0 * delta)

	# en los diálogos se suelta el mouse (para elegir opciones) y la cámara se acerca un poco
	var libre = not puede_mirar()
	if libre and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if estaba_libre and not libre:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	estaba_libre = libre
	mira.visible = not libre
	var fov = 70.0
	if dialogo.abierto:
		fov = 55.0
	camara.fov = lerpf(camara.fov, fov + fov_extra, 3.0 * delta)
	actualizar_icono(delta)

	if temblor > 0.0:
		camara.h_offset = randf_range(-temblor, temblor)
		camara.v_offset = randf_range(-temblor, temblor)
		temblor = move_toward(temblor, 0.0, delta * 0.6)
	else:
		camara.h_offset = 0.0
		camara.v_offset = 0.0


# Gira el cuerpo a los lados y la cámara arriba/abajo
func girar(lado: float, arriba: float):
	rotation.y -= lado
	camara.rotation.x = clampf(camara.rotation.x - arriba, -1.3, 1.3)


# Al caminar la cabeza sube y baja un poquito y suenan los pasos
func animar_paso(delta, rapidez):
	andar += delta * rapidez * 3.0
	camara.position.y = altura_ojos + absf(sin(andar)) * 0.05
	tiempo_paso -= delta
	if tiempo_paso <= 0.0 and is_on_floor():
		pasos.pitch_scale = randf_range(0.85, 1.15)
		pasos.play()
		tiempo_paso = PI / (rapidez * 3.0)


# Busca la cosa o persona más cercana que esté delante de María
func buscar_cercano():
	var adelante = -global_transform.basis.z
	var mejor = null
	var mejor_puntaje = 99.0
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if not nodo.is_visible_in_tree():
			continue
		var dif = nodo.global_position - global_position
		dif.y = 0
		var distancia = dif.length()
		if distancia > 2.4:
			continue
		# si está muy cerca vale aunque no lo mire de frente
		var de_frente = adelante.dot(dif.normalized())
		if distancia > 0.8 and de_frente < 0.45:
			continue
		var puntaje = distancia - de_frente
		if puntaje < mejor_puntaje:
			mejor = nodo
			mejor_puntaje = puntaje
	cercano = mejor
	if cercano != null and puede_moverse and not escondida and not dialogo.abierto:
		dialogo.mostrar_aviso("[E] " + cercano.get_meta("aviso"))
	else:
		dialogo.mostrar_aviso("")


func _unhandled_input(event):
	# (se ignoran saltos muy grandes: pasan cuando el mouse recién se atrapa)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and event.relative.length() < 150:
		girar(event.relative.x * sensibilidad, event.relative.y * sensibilidad)
	# en el navegador hay que hacer clic para atrapar el mouse
	if event is InputEventMouseButton and event.pressed and puede_mirar():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("interactuar") and cercano != null:
		if puede_moverse and not escondida and not dialogo.abierto:
			interactuo.emit(cercano.get_meta("nombre"))


# Gira la cabeza de María hacia un punto (por ejemplo, alguien que le habla)
func mirar_hacia(punto: Vector3):
	var dif = punto - global_position
	if dif.length() > 0.01:
		rotation.y = atan2(-dif.x, -dif.z)
	camara.rotation.x = 0.0


func temblar(fuerza: float):
	temblor = fuerza


# Al esconderse se agacha (la cámara baja)
func esconder(si: bool, altura: float = 0.7):
	escondida = si
	if si:
		altura_ojos = altura
	else:
		altura_ojos = 1.55
	camara.position.y = altura_ojos


# Mueve a María a otro lugar
func teletransportar(punto: Vector3):
	global_position = punto
	velocity = Vector3.ZERO
