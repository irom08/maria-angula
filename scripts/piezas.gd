class_name Piezas
extends RefCounted
# Funciones para armar el mundo con bloques de colores (estilo low-poly).
# Todas reciben el nodo "padre" donde se van a poner las piezas.

# Paleta sacada de referencias/01_paleta.png
const CREMA = Color("f5e6c8")
const ARENA = Color("e6b47a")
const TEJA = Color("c97b45")
const MADERA = Color("8f5e3a")
const MADERA_OSCURA = Color("5a3a24")
const VERDE = Color("4f8f5f")
const VERDE_CLARO = Color("7aae6b")
const VERDE_OSCURO = Color("2f6b3f")
const PIEDRA = Color("a6a6a6")
const BLANCO_CASA = Color("efe6d6")
const NOCHE_1 = Color("2b2f5b")
const NOCHE_2 = Color("3e4a7f")
const NOCHE_3 = Color("5869a8")
const LILA = Color("8a7cc8")
const MORADO = Color("4a3b6b")
const LUZ_VELA = Color("ffb35c")
const NEGRO = Color("1e1a1a")
# colores de las casas de referencias/06_barrio_dia.png
const TEJA_ROJA = Color("b8572f")
const PIEDRA_CLARA = Color("d6c7a8")
const ZOCALO = Color("9a8c7a")

# Cómo se ve cada personaje (colores de los turnarounds de referencia)
# (ropa con colores apagados, como en las referencias del pueblo de noche)
const MARIA = {"quien": "maria", "tipo": "mujer", "piel": Color("d99068"), "pelo": Color("2a1d1a"), "ropa": Color("6e2a35"),
	"blusa": Color("e8e0cc"), "chal": Color("e0d4bc"), "franja": Color("c88743"), "peinado": "mono_atras", "arete": true}
const ALFONSO = {"quien": "alfonso", "tipo": "hombre", "traje": "saco", "piel": Color("c98a5e"), "pelo": Color("231a1a"),
	"ropa": Color("2a2628"), "chaleco": Color("1c1a1e"), "camisa": Color("ece8e0"), "pantalon": Color("2a2c3a"),
	"botas": Color("161414"), "bigote": true, "corbata": true, "peinado": "volumen", "ceja": 0.0}
const MERCEDES = {"quien": "mercedes", "tipo": "mujer", "piel": Color("d08a5e"), "pelo": Color("3a2e34"), "ropa": Color("34414a"),
	"blusa": Color("e0d8c8"), "chal": Color("6e4a8a"), "franja": Color("8a6a4a"), "peinado": "mono_arriba", "arete": true,
	"chal_largo": true}
const EVELYN = {"quien": "evelyn", "tipo": "mujer", "piel": Color("c9875a"), "pelo": Color("1d1714"), "ropa": Color("4f5a2e"),
	"blusa": Color("ece6da"), "chal": Color("5a3a28"), "franja": Color("d9a640"), "peinado": "trenzas",
	"sombrero": true, "color_sombrero": Color("4a3020"), "ala": 0.27, "arete": true, "chal_largo": true,
	"cinta": Color("b5423a")}
const JUANITO = {"quien": "juanito", "tipo": "hombre", "traje": "chaleco", "piel": Color("d0905e"), "pelo": Color("2a1d18"),
	"ropa": Color("4a3328"), "pantalon": Color("5a5658"), "camisa": Color("ece6da"), "botas": Color("4a3020"),
	"escala": 0.75, "sombrero": true, "color_sombrero": Color("d8b878"), "cinta_sombrero": Color("a83a32"), "ala": 0.33,
	"peinado": "despeinado", "ceja": -0.1, "manos_bolsillo": true, "vuelta": true}
const CURA = {"quien": "cura", "tipo": "hombre", "traje": "sotana", "piel": Color("d99a6e"), "pelo": Color("b0aca8"),
	"ropa": Color("221e24"), "camisa": Color("221e24"), "botas": Color("141214"), "peinado": "calvo",
	"cuello_blanco": true}
const SEPULTURERO = {"quien": "sepulturero", "tipo": "hombre", "traje": "saco", "piel": Color("a8704a"), "pelo": Color("2e2a2a"),
	"ropa": Color("2e2a2a"), "pantalon": Color("2a2626"), "camisa": Color("6a6058"), "botas": Color("5a3a24"),
	"bufanda": Color("7a4a2e"), "bigote": true, "barba": true, "vuelta": true, "sombrero": true,
	"color_sombrero": Color("262222"), "ala": 0.31, "copa_hundida": true, "ceja": 0.3}
# el difunto: como en su hoja, pálido, flaco, ojeroso, con el pelo revuelto y la mortaja larga
const DIFUNTO = {"quien": "difunto", "tipo": "hombre", "traje": "mortaja", "piel": Color("b8a8b0"), "pelo": Color("1d1a24"),
	"ropa": Color("c8bcc8"), "camisa": Color("d0c4d0"), "botas": Color("8a7a80"), "brillo": 0.2,
	"peinado": "desgrenado", "ojeras": true, "ojos": Color("2a2228"), "ceja": 0.25}

static var materiales = {}


# ---------------------------------------------------------------
# Piezas básicas
# ---------------------------------------------------------------
static var materiales_borde = {}


# Los personajes se ven como sus retratos: sombra en dos tonos y un borde
# oscuro alrededor (una copia un poquito más grande, vista por dentro).
# Las piezas chiquitas de la cara (ojos, nariz, boca) no llevan borde.
static func estilo_retrato(cuerpo: Node3D):
	for hijo in cuerpo.get_children():
		if hijo is MeshInstance3D and hijo.material_override != null:
			var tam = hijo.get_aabb().size * hijo.scale
			if maxf(tam.x, maxf(tam.y, tam.z)) > 0.07:
				hijo.material_override = material_con_borde(hijo.material_override)
		elif not hijo is MeshInstance3D:
			estilo_retrato(hijo)


static func material_con_borde(base: StandardMaterial3D) -> StandardMaterial3D:
	if materiales_borde.has(base):
		return materiales_borde[base]
	var mat = base.duplicate()
	mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	mat.roughness = 1.0
	mat.disable_receive_shadows = true  # sin manchas de sombra en la cara
	var borde = StandardMaterial3D.new()
	borde.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	borde.cull_mode = BaseMaterial3D.CULL_FRONT
	borde.grow = true
	borde.grow_amount = 0.007
	borde.albedo_color = base.albedo_color.darkened(0.75)
	mat.next_pass = borde
	materiales_borde[base] = mat
	return mat


static func material(color: Color, brillo: float = 0.0) -> StandardMaterial3D:
	var clave = color.to_html() + str(brillo)
	if materiales.has(clave):
		return materiales[clave]
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	if brillo > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = brillo
	materiales[clave] = mat
	return mat


# ---------------------------------------------------------------
# Texturas dibujadas con código (pixel por pixel, 64x64)
# ---------------------------------------------------------------
static var texturas = {}


# Tejas: columnas redondeadas (claras al centro) y una sombra en cada fila
static func textura_tejas() -> ImageTexture:
	if texturas.has("tejas"):
		return texturas["tejas"]
	var img = Image.create(64, 64, false, Image.FORMAT_RGB8)
	var tonos = []
	for i in 16:
		tonos.append(randf_range(0.0, 0.14))
	for y in 64:
		for x in 64:
			var canal = sin((x % 16) / 16.0 * PI)
			var teja = floori(x / 16.0) + floori(y / 16.0) * 4
			var color = Color("7a2f1b").lerp(Color("cf6a3c"), 0.2 + canal * 0.8)
			color = color.lightened(tonos[teja])
			if y % 16 < 3:
				color = color.darkened(0.45)
			img.set_pixel(x, y, color)
	img.generate_mipmaps()
	texturas["tejas"] = ImageTexture.create_from_image(img)
	return texturas["tejas"]


# Piedras trabadas en gris; el color lo pone el material
static func textura_piedras() -> ImageTexture:
	if texturas.has("piedras"):
		return texturas["piedras"]
	var img = Image.create(64, 64, false, Image.FORMAT_RGB8)
	var tonos = []
	for i in 20:
		tonos.append(randf_range(0.78, 1.0))
	for y in 64:
		var fila = floori(y / 16.0)
		var corrido = 0
		if fila % 2 == 1:
			corrido = 8  # cada fila va corrida media piedra
		for x in 64:
			var dx = (x + corrido) % 16
			var dy = y % 16
			var piedra = fila * 5 + floori((x + corrido) / 16.0)
			var tono = tonos[piedra]
			if dx < 2 or dy < 2:
				tono = 0.5  # junta
			elif dx < 4 or dy < 4 or dx > 14 or dy > 14:
				tono *= 0.9  # borde gastado
			img.set_pixel(x, y, Color(tono, tono, tono))
	img.generate_mipmaps()
	texturas["piedras"] = ImageTexture.create_from_image(img)
	return texturas["piedras"]


# Material con textura "triplanar": no necesita coordenadas UV, la textura
# se pega sola según la posición. "escala" = repeticiones por metro.
static func material_textura(nombre: String, textura: Texture2D, color: Color, escala: float) -> StandardMaterial3D:
	var clave = nombre + color.to_html() + str(escala)
	if materiales.has(clave):
		return materiales[clave]
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = textura
	mat.albedo_color = color
	mat.roughness = 0.95
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * escala
	materiales[clave] = mat
	return mat


static func material_tejas() -> StandardMaterial3D:
	return material_textura("tejas", textura_tejas(), Color.WHITE, 0.6)


static func material_piedra(color: Color, escala: float = 0.6) -> StandardMaterial3D:
	return material_textura("piedras", textura_piedras(), color, escala)


static func malla(padre: Node3D, forma: Mesh, pos: Vector3, color: Color, brillo: float = 0.0) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	m.mesh = forma
	m.position = pos
	m.material_override = material(color, brillo)
	padre.add_child(m)
	return m


# Todas las cajas tienen los bordes un poquito redondeados para que no se vean
# como bloques. El radio depende del tamaño (las cosas finas casi no se redondean).
static func caja(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, solida: bool = true, brillo: float = 0.0) -> MeshInstance3D:
	var minimo = minf(tam.x, minf(tam.y, tam.z))
	return caja_suave(padre, tam, pos, color, minf(0.06, minimo * 0.3), solida, brillo)


static var cajas_hechas = {}  # para no calcular dos veces la misma forma


# Caja redondeada: se toma una esfera chiquita y se separan sus mitades hasta
# que tenga el tamaño de la caja. Las caras quedan planas y las esquinas redondas.
static func forma_caja_suave(tam: Vector3, radio: float) -> Mesh:
	var clave = str(tam) + str(radio)
	if cajas_hechas.has(clave):
		return cajas_hechas[clave]
	var forma: Mesh
	if radio < 0.004:
		forma = BoxMesh.new()
		forma.size = tam
	else:
		var esfera_base = SphereMesh.new()
		esfera_base.radius = radio
		esfera_base.height = radio * 2.0
		esfera_base.radial_segments = 16
		esfera_base.rings = 8
		var datos = esfera_base.get_mesh_arrays()
		var vertices = datos[Mesh.ARRAY_VERTEX]
		var normales = datos[Mesh.ARRAY_NORMAL]
		var mitad = tam / 2.0 - Vector3.ONE * radio
		for i in vertices.size():
			var n = normales[i]
			vertices[i] += Vector3(lado_de(n.x) * mitad.x, lado_de(n.y) * mitad.y, lado_de(n.z) * mitad.z)
		datos[Mesh.ARRAY_VERTEX] = vertices
		forma = ArrayMesh.new()
		forma.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	cajas_hechas[clave] = forma
	return forma


static func lado_de(valor: float) -> float:
	if absf(valor) < 0.001:
		return 0.0
	return signf(valor)


static func caja_suave(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, radio: float = 0.06, solida: bool = true, brillo: float = 0.0) -> MeshInstance3D:
	var minimo = minf(tam.x, minf(tam.y, tam.z))
	radio = minf(radio, minimo * 0.49)
	var m = malla(padre, forma_caja_suave(tam, radio), pos, color, brillo)
	if solida:
		var figura = BoxShape3D.new()
		figura.size = tam
		agregar_colision(m, figura)
	return m


static func cilindro(padre: Node3D, radio_arriba: float, radio_abajo: float, alto: float, pos: Vector3, color: Color, solida: bool = false, lados: int = 8) -> MeshInstance3D:
	var forma = CylinderMesh.new()
	forma.top_radius = radio_arriba
	forma.bottom_radius = radio_abajo
	forma.height = alto
	# el doble de lados para que se vea más redondo (los de 4 lados se dejan: rombos y ojos)
	if lados >= 5:
		lados = lados * 2
	forma.radial_segments = lados
	forma.rings = 1
	var m = malla(padre, forma, pos, color)
	if solida:
		var figura = CylinderShape3D.new()
		figura.radius = maxf(radio_arriba, radio_abajo)
		figura.height = alto
		agregar_colision(m, figura)
	return m


static func esfera(padre: Node3D, radio: float, pos: Vector3, color: Color, brillo: float = 0.0, lados: int = 8) -> MeshInstance3D:
	var forma = SphereMesh.new()
	forma.radius = radio
	forma.height = radio * 2.0
	if lados >= 5:
		lados = lados * 2
	forma.radial_segments = lados
	forma.rings = maxi(2, lados / 2)
	return malla(padre, forma, pos, color, brillo)


# Cápsula: cilindro con las puntas redondas (brazos, piernas, mechones)
static func capsula(padre: Node3D, radio: float, alto: float, pos: Vector3, color: Color, brillo: float = 0.0) -> MeshInstance3D:
	var forma = CapsuleMesh.new()
	forma.radius = radio
	forma.height = maxf(alto, radio * 2.0)
	forma.radial_segments = 12
	forma.rings = 4
	return malla(padre, forma, pos, color, brillo)


static func media_esfera(padre: Node3D, radio: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var forma = SphereMesh.new()
	forma.radius = radio
	forma.height = radio
	forma.is_hemisphere = true
	forma.radial_segments = 10
	forma.rings = 4
	return malla(padre, forma, pos, color)


static func techo(padre: Node3D, tam: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	# Prisma triangular: la punta corre a lo largo del eje X
	var forma = PrismMesh.new()
	forma.size = Vector3(tam.z, tam.y, tam.x)
	var m = malla(padre, forma, pos, color)
	m.rotation_degrees.y = 90
	return m


static func agregar_colision(nodo: Node3D, figura: Shape3D):
	var cuerpo = StaticBody3D.new()
	var colision = CollisionShape3D.new()
	colision.shape = figura
	cuerpo.add_child(colision)
	nodo.add_child(cuerpo)


# Pared invisible para que el jugador no se salga del mapa
static func pared_invisible(padre: Node3D, tam: Vector3, pos: Vector3):
	var cuerpo = StaticBody3D.new()
	cuerpo.position = pos
	var colision = CollisionShape3D.new()
	var figura = BoxShape3D.new()
	figura.size = tam
	colision.shape = figura
	cuerpo.add_child(colision)
	padre.add_child(cuerpo)


static func grupo(padre: Node3D, pos: Vector3, giro: float = 0.0) -> Node3D:
	var nodo = Node3D.new()
	nodo.position = pos
	nodo.rotation_degrees.y = giro
	padre.add_child(nodo)
	return nodo


# Marca un nodo para que el jugador pueda interactuar con él presionando E
static func marcar(nodo: Node3D, nombre: String, aviso: String):
	nodo.add_to_group("interactuable")
	nodo.set_meta("nombre", nombre)
	nodo.set_meta("aviso", aviso)


static func punto(padre: Node3D, pos: Vector3, nombre: String, aviso: String) -> Node3D:
	var nodo = grupo(padre, pos)
	marcar(nodo, nombre, aviso)
	return nodo


# Rombo amarillo que flota encima de quien tiene algo que decir
static func marcador(padre: Node3D, altura: float) -> MeshInstance3D:
	var m = esfera(padre, 0.15, Vector3(0, altura, 0), Color("ffd36b"), 1.5, 4)
	m.scale = Vector3(1.0, 1.6, 1.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


# ---------------------------------------------------------------
# Ambiente: cielo, niebla y luz principal
# ---------------------------------------------------------------
static func ambiente(padre: Node3D, tipo: String) -> DirectionalLight3D:
	var env = Environment.new()
	var cielo_mat = ProceduralSkyMaterial.new()
	var cielo = Sky.new()
	cielo.sky_material = cielo_mat
	env.background_mode = Environment.BG_SKY
	env.sky = cielo
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# el brillo (glow) solo afecta a lo que tiene luz propia: velas, faroles, ventanas
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_sky_affect = 0.3
	var sol = DirectionalLight3D.new()
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 40.0

	if tipo == "dia":
		cielo_mat.sky_top_color = Color("5b8fd6")
		cielo_mat.sky_horizon_color = Color("f3c58e")
		cielo_mat.ground_horizon_color = Color("f3c58e")
		cielo_mat.ground_bottom_color = Color("8f5e3a")
		env.ambient_light_color = Color("c9d4f0")
		env.ambient_light_energy = 0.3
		env.fog_light_color = Color("d8dcea")
		env.fog_density = 0.0012  # poquita: con más, las montañas se veían blancas
		sol.light_color = Color("ffe2b0")
		sol.light_energy = 0.55
		sol.rotation_degrees = Vector3(-50, -35, 0)
		# de día el brillo hacía que el cielo claro lavara todo
		env.glow_enabled = false
		env.adjustment_enabled = true
		env.adjustment_contrast = 1.12
		env.adjustment_saturation = 1.15
	elif tipo == "amanecer":
		# para el final de la verdad: sol bajito y cielo durazno
		cielo_mat.sky_top_color = Color("3e5a86")
		cielo_mat.sky_horizon_color = Color("f0b48a")
		cielo_mat.ground_horizon_color = Color("c98a6a")
		cielo_mat.ground_bottom_color = Color("3a3a3a")
		env.ambient_light_color = Color("d9c0a8")
		env.ambient_light_energy = 0.35
		env.fog_light_color = Color("e8b890")
		env.fog_density = 0.012
		sol.light_color = Color("ffc890")
		sol.light_energy = 0.8
		sol.rotation_degrees = Vector3(-14, -150, 0)
	elif tipo == "interior_dia":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("2b1d14")
		env.ambient_light_color = Color("d9c4a8")
		env.ambient_light_energy = 0.3
		env.fog_enabled = false
		sol.light_color = Color("ffd9a0")
		sol.light_energy = 0.35
		sol.rotation_degrees = Vector3(-60, 20, 0)
		sol.shadow_enabled = false  # si no, el techo deja todo a oscuras
	elif tipo == "interior_noche":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("090b0e")
		env.ambient_light_color = Color("4a5a6a")
		env.ambient_light_energy = 0.3
		env.fog_enabled = false
		sol.light_color = Color("8fa0b0")
		sol.light_energy = 0.25
		sol.rotation_degrees = Vector3(-60, 20, 0)
		sol.shadow_enabled = false
	else:
		# "noche" y "cementerio": azul petróleo frío, poco saturado, con lluvia
		cielo_mat.sky_top_color = Color("0b131c")
		cielo_mat.sky_horizon_color = Color("2a3a46")
		cielo_mat.ground_horizon_color = Color("2a3a46")
		cielo_mat.ground_bottom_color = Color("101b27")
		env.ambient_light_color = Color("6a7f8f")
		env.ambient_light_energy = 0.3
		env.fog_light_color = Color("26343f")
		env.fog_density = 0.03
		sol.light_color = Color("a9b8c4")
		sol.light_energy = 0.32
		sol.rotation_degrees = Vector3(-40, 30, 0)
		# un poco menos de color para que se vea frío y húmedo
		env.adjustment_enabled = true
		env.adjustment_saturation = 0.8
		env.adjustment_contrast = 1.1
		if tipo == "cementerio":
			env.fog_density = 0.045
			env.fog_light_color = Color("1f2b35")
			env.ambient_light_energy = 0.22
			sol.light_energy = 0.28

	var mundo = WorldEnvironment.new()
	mundo.environment = env
	padre.add_child(mundo)
	padre.add_child(sol)
	return sol


static func luna(padre: Node3D, pos: Vector3):
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("f5efe2")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.disable_fog = true
	var forma = SphereMesh.new()
	forma.radius = 4.0
	forma.height = 8.0
	var m = MeshInstance3D.new()
	m.mesh = forma
	m.material_override = mat
	m.position = pos
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(m)


static func montanas(padre: Node3D, z: float, color: Color):
	var datos = [[-60, 26, 18], [-25, 34, 24], [10, 30, 20], [45, 38, 26], [80, 28, 20]]
	for d in datos:
		var m = cilindro(padre, 0.0, d[2], d[1], Vector3(d[0], d[1] / 2.0 - 4.0, z), color, false, 6)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---------------------------------------------------------------
# Edificios y decorado
# ---------------------------------------------------------------
# Casa colonial como en referencias/06_barrio_dia.png: paredes de cal, zócalo
# de piedra, techo de teja con alero y vigas, puerta en arco, ventanas con
# rejas y postigos, y balcón de madera si tiene dos pisos.
# "detalle" en falso quita las piezas chiquitas (para casas lejanas).
static func casa(padre: Node3D, pos: Vector3, ancho: float, fondo: float, alto: float, giro: float, noche: bool = false, color_puerta: Color = MADERA, detalle: bool = true) -> Node3D:
	var c = grupo(padre, pos, giro)
	var frente = fondo / 2.0
	caja(c, Vector3(ancho, alto, fondo), Vector3(0, alto / 2.0, 0), BLANCO_CASA)
	var zocalo = caja(c, Vector3(ancho + 0.12, 0.75, fondo + 0.12), Vector3(0, 0.375, 0), ZOCALO, false)
	zocalo.material_override = material_piedra(ZOCALO, 0.5)
	caja(c, Vector3(ancho + 0.2, 0.2, fondo + 0.2), Vector3(0, alto - 0.1, 0), PIEDRA_CLARA, false)  # cornisa
	techo_tejas(c, ancho, fondo, 1.6, alto, BLANCO_CASA)
	if detalle:
		# esquinas de piedra
		for x in [-ancho / 2.0 + 0.22, ancho / 2.0 - 0.22]:
			caja(c, Vector3(0.45, alto - 0.95, 0.1), Vector3(x, (alto + 0.55) / 2.0, frente + 0.03), PIEDRA_CLARA, false)
		# vigas que asoman debajo del alero
		var x_viga = -ancho / 2.0 + 0.45
		while x_viga < ancho / 2.0:
			caja(c, Vector3(0.14, 0.14, 0.7), Vector3(x_viga, alto - 0.3, frente + 0.35), MADERA_OSCURA, false)
			x_viga += 0.9
	puerta_arco(c, Vector3(0, 0, frente), 1.2, minf(2.2, alto - 1.1), color_puerta)
	# de noche solo algunas ventanas siguen encendidas (luz ámbar)
	var vidrio = Color("2e2a36")
	var brillo = 0.0
	if noche:
		if randf() < 0.55:
			vidrio = Color("c88743")
			brillo = 1.2
		else:
			vidrio = Color("10161d")
	var lados = []
	if ancho >= 5.0:
		lados = [-ancho / 2.0 + 1.55, ancho / 2.0 - 1.55]
	for x in lados:
		ventana(c, Vector3(x, 1.95, frente), 1.15, vidrio, brillo, color_puerta, detalle)
	# segundo piso: puertas de balcón y balcón corrido
	if alto >= 6.0:
		for x in lados:
			ventana(c, Vector3(x, alto - 1.75, frente), 1.6, vidrio, brillo, color_puerta, detalle)
		balcon(c, Vector3(0, alto - 2.6, frente), ancho - 1.4, detalle)
	return c


# Techo de dos aguas con tejas. La punta corre a lo largo del eje X.
static func techo_tejas(padre: Node3D, ancho: float, fondo: float, alto_techo: float, y_base: float, color_pared: Color):
	# triángulos de pared en los costados
	techo(padre, Vector3(ancho, alto_techo, fondo), Vector3(0, y_base + alto_techo / 2.0, 0), color_pared)
	var vuelo = 0.7  # cuánto sobresale el alero
	var mitad = fondo / 2.0
	var angulo = atan2(alto_techo, mitad)
	var largo = (mitad + vuelo) / cos(angulo)
	var bajada = largo / 2.0  # el centro del faldón queda a media pendiente
	for lado in [1, -1]:
		var faldon = caja(padre, Vector3(ancho + 0.8, 0.2, largo), Vector3.ZERO, TEJA_ROJA, false)
		faldon.material_override = material_tejas()
		faldon.rotation.x = angulo * lado
		faldon.position = Vector3(0, y_base + alto_techo - bajada * sin(angulo) + 0.12, lado * bajada * cos(angulo))
	# cumbrera: una fila de tejas redondas en la punta
	var cumbre = cilindro(padre, 0.17, 0.17, ancho + 0.9, Vector3(0, y_base + alto_techo + 0.14, 0), TEJA_ROJA.darkened(0.15), false, 6)
	cumbre.rotation_degrees.z = 90


# Arco: un rectángulo con medio círculo arriba. "pos" es el centro de abajo.
static func arco(padre: Node3D, pos: Vector3, ancho: float, alto: float, color: Color, brillo: float = 0.0):
	caja(padre, Vector3(ancho, alto, 0.1), pos + Vector3(0, alto / 2.0, 0), color, false, brillo)
	var medio = cilindro(padre, ancho / 2.0, ancho / 2.0, 0.1, pos + Vector3(0, alto, 0), color, false, 10)
	medio.rotation_degrees.x = 90
	medio.material_override = material(color, brillo)


static func puerta_arco(padre: Node3D, pos: Vector3, ancho: float, alto: float, color: Color):
	arco(padre, pos + Vector3(0, 0, 0.05), ancho + 0.4, alto, PIEDRA_CLARA)  # marco de piedra
	arco(padre, pos + Vector3(0, 0, 0.1), ancho, alto, color)
	# tablones y aldaba
	caja(padre, Vector3(0.05, alto + ancho * 0.4, 0.04), pos + Vector3(0, (alto + ancho * 0.4) / 2.0, 0.16), color.darkened(0.4), false)
	esfera(padre, 0.06, pos + Vector3(ancho * 0.25, alto * 0.5, 0.18), NEGRO)
	caja(padre, Vector3(ancho + 0.8, 0.12, 0.5), pos + Vector3(0, 0.06, 0.25), ZOCALO, false)  # escalón


# Ventana con marco de piedra, rejas y postigos abiertos.
# Las bajitas llevan repisa con macetas; las altas son puertas de balcón.
static func ventana(padre: Node3D, pos: Vector3, alto: float, vidrio: Color, brillo: float, color_postigo: Color, detalle: bool):
	caja(padre, Vector3(1.15, alto + 0.3, 0.1), pos + Vector3(0, 0, 0.04), PIEDRA_CLARA, false)
	caja(padre, Vector3(0.85, alto, 0.1), pos + Vector3(0, 0, 0.08), vidrio, false, brillo)
	var bajita = alto < 1.4
	if bajita:
		caja(padre, Vector3(1.4, 0.12, 0.32), pos + Vector3(0, -alto / 2.0 - 0.15, 0.14), PIEDRA_CLARA, false)
	if not detalle:
		return
	for lado in [-1, 1]:
		var postigo = caja(padre, Vector3(0.42, alto, 0.06), pos + Vector3(lado * 0.82, 0, 0.12), color_postigo, false)
		caja(padre, Vector3(0.3, 0.04, 0.03), pos + Vector3(lado * 0.82, alto * 0.25, 0.16), color_postigo.darkened(0.35), false)
		caja(padre, Vector3(0.3, 0.04, 0.03), pos + Vector3(lado * 0.82, -alto * 0.25, 0.16), color_postigo.darkened(0.35), false)
	for i in 3:
		cilindro(padre, 0.022, 0.022, alto, pos + Vector3(-0.25 + i * 0.25, 0, 0.16), NEGRO, false, 4)
	caja(padre, Vector3(0.85, 0.04, 0.04), pos + Vector3(0, 0, 0.16), NEGRO, false)
	if bajita:
		# maceta con flores en la repisa
		var abajo = pos + Vector3(0, -alto / 2.0 - 0.02, 0.18)
		caja(padre, Vector3(0.8, 0.2, 0.26), abajo, TEJA, false)
		esfera(padre, 0.13, abajo + Vector3(-0.22, 0.17, 0), Color("d9495a"))
		esfera(padre, 0.13, abajo + Vector3(0.22, 0.17, 0), Color("f0c04a"))
		esfera(padre, 0.15, abajo + Vector3(0, 0.19, 0), VERDE)


# Balcón de madera con barrotes, pasamanos y ménsulas debajo
static func balcon(padre: Node3D, pos: Vector3, largo: float, detalle: bool):
	caja(padre, Vector3(largo, 0.14, 0.9), pos + Vector3(0, 0, 0.45), MADERA, false)
	caja(padre, Vector3(largo + 0.1, 0.1, 0.12), pos + Vector3(0, 0.95, 0.88), MADERA_OSCURA, false)
	for lado in [-1, 1]:
		caja(padre, Vector3(0.1, 0.1, 0.9), pos + Vector3(lado * largo / 2.0, 0.95, 0.45), MADERA_OSCURA, false)
		caja(padre, Vector3(0.12, 0.95, 0.12), pos + Vector3(lado * largo / 2.0, 0.5, 0.88), MADERA_OSCURA, false)
	if detalle:
		var x = -largo / 2.0 + 0.3
		while x < largo / 2.0 - 0.1:
			cilindro(padre, 0.035, 0.035, 0.85, pos + Vector3(x, 0.5, 0.88), MADERA_OSCURA, false, 4)
			x += 0.3
		for xm in [-largo / 2.0 + 0.3, 0.0, largo / 2.0 - 0.3]:
			caja(padre, Vector3(0.12, 0.35, 0.6), pos + Vector3(xm, -0.24, 0.3), MADERA_OSCURA, false)
	else:
		caja(padre, Vector3(largo, 0.8, 0.06), pos + Vector3(0, 0.5, 0.88), MADERA_OSCURA, false)


static func iglesia(padre: Node3D, pos: Vector3, noche: bool = false) -> Node3D:
	# Iglesia como la de la referencia: fachada con pilastras y remate curvo,
	# dos campanarios con cúpula y una cúpula grande detrás.
	var ig = grupo(padre, pos)
	var vidrio = Color("2e2a36")
	var brillo = 0.0
	if noche:
		vidrio = LUZ_VELA
		brillo = 1.6
	# nave con techo de teja (la punta va de adelante hacia atrás)
	caja(ig, Vector3(11, 10, 14), Vector3(0, 5, -2), BLANCO_CASA)
	var nave = grupo(ig, Vector3(0, 0, -2), 90)
	techo_tejas(nave, 14, 11, 3.0, 10, BLANCO_CASA)
	# fachada: cuerpo central con cornisas y pilastras
	caja(ig, Vector3(8, 12, 1.2), Vector3(0, 6, 5.4), BLANCO_CASA)
	var zocalo = caja(ig, Vector3(8.2, 1.0, 1.4), Vector3(0, 0.5, 5.4), ZOCALO, false)
	zocalo.material_override = material_piedra(ZOCALO, 0.5)
	for y in [5.4, 11.8]:
		caja(ig, Vector3(8.6, 0.35, 1.6), Vector3(0, y, 5.4), PIEDRA_CLARA, false)
	for x in [-3.6, -1.9, 1.9, 3.6]:
		caja(ig, Vector3(0.5, 11, 0.2), Vector3(x, 6, 6.05), PIEDRA_CLARA, false)
	# remate curvo con ventana redonda y cruz
	var borde = cilindro(ig, 2.9, 2.9, 0.8, Vector3(0, 12, 5.3), PIEDRA_CLARA, false, 12)
	borde.rotation_degrees.x = 90
	var remate = cilindro(ig, 2.6, 2.6, 1.0, Vector3(0, 12, 5.4), BLANCO_CASA, false, 12)
	remate.rotation_degrees.x = 90
	var rosa = cilindro(ig, 0.8, 0.8, 0.1, Vector3(0, 13.1, 5.92), vidrio, false, 10)
	rosa.rotation_degrees.x = 90
	rosa.material_override = material(vidrio, brillo)
	cruz(ig, Vector3(0, 14.9, 5.4), 1.6)
	# puerta grande y tres ventanas en arco
	puerta_arco(ig, Vector3(0, 0, 6.0), 2.4, 3.4, MADERA)
	arco(ig, Vector3(0, 7.0, 6.02), 1.5, 2.2, PIEDRA_CLARA)
	arco(ig, Vector3(0, 7.15, 6.07), 1.1, 2.0, vidrio, brillo)
	for x in [-2.75, 2.75]:
		arco(ig, Vector3(x, 7.4, 6.07), 0.7, 1.5, vidrio, brillo)
		esfera(ig, 0.35, Vector3(x, 3.0, 6.0), PIEDRA_CLARA, 0.0, 4)  # adorno de piedra
	# campanarios
	for x in [-5.5, 5.5]:
		caja(ig, Vector3(3, 13, 3), Vector3(x, 6.5, 4.5), BLANCO_CASA)
		var base = caja(ig, Vector3(3.2, 1.0, 3.2), Vector3(x, 0.5, 4.5), ZOCALO, false)
		base.material_override = material_piedra(ZOCALO, 0.5)
		for y in [5.4, 13.0]:
			caja(ig, Vector3(3.4, 0.35, 3.4), Vector3(x, y, 4.5), PIEDRA_CLARA, false)
		arco(ig, Vector3(x, 8.0, 6.02), 0.8, 1.6, vidrio, brillo)
		# cuerpo de las campanas, con arcos abiertos al frente y al costado
		caja(ig, Vector3(2.4, 3.0, 2.4), Vector3(x, 14.7, 4.5), BLANCO_CASA, false)
		for giro in [0, 90 * signf(x)]:
			var cara = grupo(ig, Vector3(x, 0, 4.5), giro)
			arco(cara, Vector3(0, 13.5, 1.22), 1.1, 1.3, PIEDRA_CLARA)
			arco(cara, Vector3(0, 13.6, 1.26), 0.85, 1.2, Color("241e26"))
			cilindro(cara, 0.15, 0.4, 0.55, Vector3(0, 14.4, 1.2), Color("b08a3a"), false, 8)
		caja(ig, Vector3(2.8, 0.3, 2.8), Vector3(x, 16.3, 4.5), PIEDRA_CLARA, false)
		# cúpula con linterna y cruz
		cilindro(ig, 1.0, 1.05, 0.6, Vector3(x, 16.75, 4.5), BLANCO_CASA, false, 8)
		var cupula = media_esfera(ig, 1.15, Vector3(x, 17.05, 4.5), TEJA_ROJA)
		cupula.material_override = material_tejas()
		cilindro(ig, 0.22, 0.25, 0.6, Vector3(x, 18.4, 4.5), BLANCO_CASA, false, 6)
		cruz(ig, Vector3(x, 18.7, 4.5), 1.1)
	# cúpula grande sobre la nave
	cilindro(ig, 2.3, 2.3, 2.2, Vector3(0, 13.4, -4), BLANCO_CASA, false, 10)
	caja(ig, Vector3(5.0, 0.3, 5.0), Vector3(0, 14.6, -4), PIEDRA_CLARA, false)
	var grande = media_esfera(ig, 2.5, Vector3(0, 14.7, -4), TEJA_ROJA)
	grande.material_override = material_tejas()
	cilindro(ig, 0.4, 0.45, 0.9, Vector3(0, 17.6, -4), BLANCO_CASA, false, 6)
	cruz(ig, Vector3(0, 18.05, -4), 1.2)
	# escalinata
	caja(ig, Vector3(7, 0.3, 1.6), Vector3(0, 0.15, 6.8), PIEDRA)
	caja(ig, Vector3(6, 0.3, 1.0), Vector3(0, 0.45, 6.5), PIEDRA, false)
	return ig


static func cruz(padre: Node3D, pos: Vector3, alto: float):
	caja(padre, Vector3(0.16, alto, 0.16), pos + Vector3(0, alto / 2.0, 0), Color("c9a24a"), false)
	caja(padre, Vector3(alto * 0.5, 0.15, 0.15), pos + Vector3(0, alto * 0.68, 0), Color("c9a24a"), false)


static func arbol(padre: Node3D, pos: Vector3, escala: float = 1.0, color: Color = VERDE) -> Node3D:
	var a = grupo(padre, pos)
	cilindro(a, 0.15 * escala, 0.25 * escala, 2.2 * escala, Vector3(0, 1.1 * escala, 0), MADERA, true, 6)
	esfera(a, 1.3 * escala, Vector3(0, 2.9 * escala, 0), color, 0.0, 7)
	esfera(a, 0.95 * escala, Vector3(0.8 * escala, 2.5 * escala, 0.3 * escala), color.darkened(0.15), 0.0, 6)
	esfera(a, 0.9 * escala, Vector3(-0.7 * escala, 2.6 * escala, -0.4 * escala), color.lightened(0.1), 0.0, 6)
	return a


static func arbol_seco(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:
	var a = grupo(padre, pos, randf_range(0, 360))
	var color = Color("2a2233")
	cilindro(a, 0.12 * escala, 0.3 * escala, 3.5 * escala, Vector3(0, 1.75 * escala, 0), color, true, 5)
	var ramas = [[0.5, 2.8, 40], [-0.5, 2.4, -35], [0.3, 3.3, -25], [-0.3, 3.4, 30]]
	for r in ramas:
		var rama = caja(a, Vector3(0.1, 1.4, 0.1) * escala, Vector3(r[0], r[1], 0) * escala, color, false)
		rama.rotation_degrees.z = r[2]
	return a


static func farol(padre: Node3D, pos: Vector3, encendido: bool) -> Node3D:
	var f = grupo(padre, pos)
	cilindro(f, 0.06, 0.09, 3.0, Vector3(0, 1.5, 0), NEGRO, true, 6)
	caja(f, Vector3(0.4, 0.5, 0.4), Vector3(0, 3.2, 0), NEGRO, false)
	var color = Color("e8d9b0")
	var brillo = 0.0
	if encendido:
		color = LUZ_VELA
		brillo = 3.0
	caja(f, Vector3(0.3, 0.38, 0.3), Vector3(0, 3.2, 0), color, false, brillo)
	if encendido:
		var luz = OmniLight3D.new()
		luz.light_color = LUZ_VELA
		luz.light_energy = 1.6
		luz.omni_range = 7.0
		luz.position = Vector3(0, 3.0, 0)
		f.add_child(luz)
	return f


static func fuente(padre: Node3D, pos: Vector3) -> Node3D:
	var f = grupo(padre, pos)
	cilindro(f, 2.2, 2.3, 0.7, Vector3(0, 0.35, 0), PIEDRA, true, 12)
	cilindro(f, 2.0, 2.0, 0.06, Vector3(0, 0.68, 0), Color("5ba3c9"), false, 12)
	cilindro(f, 0.3, 0.35, 1.6, Vector3(0, 1.3, 0), PIEDRA, false, 8)
	cilindro(f, 1.0, 0.5, 0.35, Vector3(0, 2.1, 0), PIEDRA, false, 10)
	cilindro(f, 0.9, 0.9, 0.04, Vector3(0, 2.26, 0), Color("5ba3c9"), false, 10)
	esfera(f, 0.25, Vector3(0, 2.55, 0), PIEDRA)
	# chorritos de agua
	var agua = CPUParticles3D.new()
	agua.position = Vector3(0, 2.6, 0)
	agua.amount = 30
	agua.lifetime = 0.9
	agua.direction = Vector3(0, 1, 0)
	agua.spread = 35.0
	agua.initial_velocity_min = 1.5
	agua.initial_velocity_max = 2.2
	agua.gravity = Vector3(0, -6, 0)
	agua.scale_amount_min = 0.5
	var gota = SphereMesh.new()
	gota.radius = 0.05
	gota.height = 0.1
	gota.radial_segments = 4
	gota.rings = 2
	gota.material = material(Color("a8d8f0"), 0.4)
	agua.mesh = gota
	f.add_child(agua)
	return f


static func puesto(padre: Node3D, pos: Vector3, giro: float = 0.0) -> Node3D:
	var p = grupo(padre, pos, giro)
	caja(p, Vector3(3.0, 0.9, 1.0), Vector3(0, 0.45, 0.6), MADERA)
	for x in [-1.4, 1.4]:
		for z in [0.15, 1.05]:
			caja(p, Vector3(0.1, 2.4, 0.1), Vector3(x, 1.2, z), MADERA_OSCURA, false)
	# toldo a rayas
	for i in 7:
		var color = Color("c0392b")
		if i % 2 == 1:
			color = CREMA
		var tira = caja(p, Vector3(0.45, 0.08, 1.6), Vector3(-1.35 + i * 0.45, 2.45, 0.6), color, false)
		tira.rotation_degrees.x = -10
	# frutas y canastas
	var frutas = [Color("f0c04a"), Color("d9495a"), Color("7aae6b"), Color("e67e22")]
	for i in 8:
		esfera(p, 0.13, Vector3(-1.1 + i * 0.3, 1.0, 0.45 + (i % 2) * 0.25), frutas[i % 4])
	cilindro(p, 0.3, 0.22, 0.3, Vector3(-1.8, 0.15, 1.3), ARENA)
	cilindro(p, 0.3, 0.22, 0.3, Vector3(1.9, 0.15, 1.2), ARENA)
	return p


static func banca(padre: Node3D, pos: Vector3, giro: float = 0.0):
	var b = grupo(padre, pos, giro)
	caja(b, Vector3(1.8, 0.12, 0.5), Vector3(0, 0.5, 0), MADERA)
	caja(b, Vector3(1.8, 0.5, 0.1), Vector3(0, 0.8, -0.22), MADERA, false)
	caja(b, Vector3(0.1, 0.5, 0.4), Vector3(-0.8, 0.25, 0), MADERA_OSCURA, false)
	caja(b, Vector3(0.1, 0.5, 0.4), Vector3(0.8, 0.25, 0), MADERA_OSCURA, false)


static func carreta(padre: Node3D, pos: Vector3, giro: float = 0.0):
	var c = grupo(padre, pos, giro)
	caja(c, Vector3(1.6, 0.6, 1.0), Vector3(0, 0.8, 0), MADERA)
	for x in [-0.5, 0.5]:
		for z in [-0.55, 0.55]:
			var rueda = cilindro(c, 0.4, 0.4, 0.08, Vector3(x, 0.4, z), MADERA_OSCURA, false, 8)
			rueda.rotation_degrees.x = 90
	caja(c, Vector3(1.4, 0.08, 0.08), Vector3(1.4, 0.6, 0), MADERA_OSCURA, false)


static func vela(padre: Node3D, pos: Vector3) -> Node3D:
	var v = grupo(padre, pos)
	cilindro(v, 0.1, 0.12, 0.04, Vector3(0, 0.02, 0), Color("b08a4a"))
	cilindro(v, 0.04, 0.04, 0.25, Vector3(0, 0.16, 0), CREMA)
	var llama = esfera(v, 0.04, Vector3(0, 0.33, 0), LUZ_VELA, 4.0, 5)
	llama.name = "Llama"
	llama.scale = Vector3(1, 1.8, 1)
	var luz = OmniLight3D.new()
	luz.name = "Luz"
	luz.light_color = LUZ_VELA
	luz.light_energy = 1.2
	luz.omni_range = 4.5
	luz.position = Vector3(0, 0.45, 0)
	v.add_child(luz)
	return v


static func apagar_vela(v: Node3D):
	v.get_node("Llama").visible = false
	v.get_node("Luz").visible = false


# ---------------------------------------------------------------
# Cementerio
# ---------------------------------------------------------------
static func tumba(padre: Node3D, pos: Vector3, giro: float = 0.0, cruz: bool = true) -> Node3D:
	var t = grupo(padre, pos, giro)
	caja(t, Vector3(1.0, 0.25, 2.0), Vector3(0, 0.12, 0.3), Color("6e6a7a"))
	var lapida = caja(t, Vector3(0.9, 1.1, 0.22), Vector3(0, 0.55, -0.7), Color("8d8a9c"))
	lapida.rotation_degrees.x = randf_range(-6, 6)
	if cruz:
		caja(t, Vector3(0.1, 0.45, 0.04), Vector3(0, 0.65, -0.57), Color("5d5a6b"), false)
		caja(t, Vector3(0.3, 0.1, 0.04), Vector3(0, 0.72, -0.57), Color("5d5a6b"), false)
	return t


static func cruz_madera(padre: Node3D, pos: Vector3, giro: float = 0.0):
	var c = grupo(padre, pos, giro)
	var palo = caja(c, Vector3(0.12, 1.3, 0.12), Vector3(0, 0.65, 0), MADERA_OSCURA)
	palo.rotation_degrees.z = randf_range(-8, 8)
	caja(c, Vector3(0.6, 0.1, 0.1), Vector3(0, 0.95, 0), MADERA_OSCURA, false)
	caja(c, Vector3(0.9, 0.15, 1.6), Vector3(0, 0.07, 0.9), Color("3b2f2a"), false)


static func mausoleo(padre: Node3D, pos: Vector3, giro: float = 0.0) -> Node3D:
	var m = grupo(padre, pos, giro)
	caja(m, Vector3(4, 3.5, 4.5), Vector3(0, 1.75, 0), Color("8d8a9c"))
	techo(m, Vector3(4.6, 1.4, 5.0), Vector3(0, 4.2, 0), Color("6e6a7a"))
	caja(m, Vector3(1.4, 2.2, 0.1), Vector3(0, 1.1, 2.27), Color("2a2233"), false)
	for x in [-1.6, 1.6]:
		cilindro(m, 0.22, 0.22, 3.5, Vector3(x, 1.75, 2.4), Color("a6a3b4"), false, 8)
	caja(m, Vector3(0.15, 1.0, 0.15), Vector3(0, 5.3, 2.0), Color("a6a3b4"), false)
	caja(m, Vector3(0.6, 0.15, 0.15), Vector3(0, 5.5, 2.0), Color("a6a3b4"), false)
	caja(m, Vector3(4.6, 0.3, 1.2), Vector3(0, 0.15, 2.8), Color("6e6a7a"))
	return m


# Reja de hierro entre dos puntos (con colisión)
static func reja(padre: Node3D, desde: Vector3, hasta: Vector3, alto: float = 1.8) -> Node3D:
	var r = Node3D.new()
	padre.add_child(r)
	var largo = desde.distance_to(hasta)
	var centro = (desde + hasta) / 2.0
	r.position = centro
	r.rotation.y = atan2(hasta.x - desde.x, hasta.z - desde.z) - PI / 2.0
	var barrotes = int(largo / 0.3)
	for i in barrotes:
		var x = -largo / 2.0 + 0.15 + i * 0.3
		caja(r, Vector3(0.05, alto, 0.05), Vector3(x, alto / 2.0, 0), NEGRO, false)
		esfera(r, 0.06, Vector3(x, alto + 0.03, 0), NEGRO, 0.0, 4)
	caja(r, Vector3(largo, 0.06, 0.06), Vector3(0, alto - 0.25, 0), NEGRO, false)
	caja(r, Vector3(largo, 0.06, 0.06), Vector3(0, 0.3, 0), NEGRO, false)
	var cuerpo = StaticBody3D.new()
	var colision = CollisionShape3D.new()
	var figura = BoxShape3D.new()
	figura.size = Vector3(largo, alto, 0.2)
	colision.shape = figura
	colision.position = Vector3(0, alto / 2.0, 0)
	cuerpo.add_child(colision)
	r.add_child(cuerpo)
	return r


static func pilar(padre: Node3D, pos: Vector3, con_farol: bool = false):
	var p = grupo(padre, pos)
	caja(p, Vector3(0.7, 2.2, 0.7), Vector3(0, 1.1, 0), Color("8d8a9c"))
	caja(p, Vector3(0.85, 0.2, 0.85), Vector3(0, 2.3, 0), Color("6e6a7a"), false)
	if con_farol:
		caja(p, Vector3(0.35, 0.5, 0.35), Vector3(0, 2.65, 0), LUZ_VELA, false, 3.0)
		var luz = OmniLight3D.new()
		luz.light_color = LUZ_VELA
		luz.light_energy = 1.8
		luz.omni_range = 7.0
		luz.position = Vector3(0, 2.7, 0)
		p.add_child(luz)


# Niebla baja hecha con partículas grandes y transparentes
static func niebla(padre: Node3D, pos: Vector3, tam: Vector3, color: Color, cantidad: int = 40):
	var p = CPUParticles3D.new()
	p.position = pos
	p.amount = cantidad
	p.lifetime = 12.0
	p.preprocess = 12.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = tam / 2.0
	p.direction = Vector3(1, 0, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.4
	p.gravity = Vector3.ZERO
	var forma = QuadMesh.new()
	forma.size = Vector2(5, 3)
	# textura redonda que se desvanece hacia los bordes (hecha con un degradado)
	var degradado = Gradient.new()
	degradado.set_color(0, Color(1, 1, 1, 1))
	degradado.set_color(1, Color(1, 1, 1, 0))
	var textura = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 64
	textura.height = 64
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = textura
	mat.albedo_color = Color(color.r, color.g, color.b, 0.18)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	forma.material = mat
	p.mesh = forma
	padre.add_child(p)


# Luciérnagas: puntitos que brillan y flotan
static func luciernagas(padre: Node3D, pos: Vector3, tam: Vector3, cantidad: int = 30):
	var p = CPUParticles3D.new()
	p.position = pos
	p.amount = cantidad
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = tam / 2.0
	p.spread = 180.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.3
	p.gravity = Vector3(0, 0.05, 0)
	var forma = SphereMesh.new()
	forma.radius = 0.04
	forma.height = 0.08
	forma.radial_segments = 4
	forma.rings = 2
	forma.material = material(Color("e8f07a"), 4.0)
	p.mesh = forma
	padre.add_child(p)


# Charcos: manchas oscuras y lisas que brillan con los faroles
static func charcos(padre: Node3D, centro: Vector3, tam: Vector3, cantidad: int = 12):
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("2c3a46")
	mat.roughness = 0.12
	mat.metallic = 0.3
	mat.metallic_specular = 1.0
	for i in cantidad:
		var forma = CylinderMesh.new()
		forma.top_radius = randf_range(0.4, 1.1)
		forma.bottom_radius = forma.top_radius
		forma.height = 0.02
		forma.radial_segments = 10
		var m = MeshInstance3D.new()
		m.mesh = forma
		m.material_override = mat
		m.position = centro + Vector3(randf_range(-tam.x, tam.x) / 2.0, 0.03, randf_range(-tam.z, tam.z) / 2.0)
		m.scale = Vector3(randf_range(1.0, 1.8), 1, randf_range(0.6, 1.0))
		m.rotation.y = randf_range(0, PI)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		padre.add_child(m)


# Lluvia: rayitas que caen alrededor de un punto (se mueve junto con María)
static func lluvia(padre: Node3D, cantidad: int = 350) -> CPUParticles3D:
	var p = CPUParticles3D.new()
	p.amount = cantidad
	p.lifetime = 0.8
	p.preprocess = 1.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(12, 0.5, 12)
	p.direction = Vector3(0.15, -1, 0)
	p.spread = 3.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 15.0
	p.gravity = Vector3.ZERO
	var forma = BoxMesh.new()
	forma.size = Vector3(0.015, 0.45, 0.015)
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.75, 0.8, 1.0, 0.35)
	forma.material = mat
	p.mesh = forma
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(p)
	return p


# ---------------------------------------------------------------
# Personajes hechos con piezas (miran hacia +Z)
# ---------------------------------------------------------------
static func persona(padre: Node3D, datos: Dictionary, con_colision: bool = false) -> Node3D:
	var raiz = Node3D.new()
	padre.add_child(raiz)
	var cuerpo = Node3D.new()
	cuerpo.name = "Cuerpo"
	raiz.add_child(cuerpo)

	var piel = datos.get("piel", Color("d9a37c"))
	var pelo = datos.get("pelo", NEGRO)
	var ropa = datos.get("ropa", MADERA)
	var brillo = datos.get("brillo", 0.0)
	var zapatos = Color("1e1a1a")

	if datos.get("tipo", "mujer") == "hombre":
		vestir_hombre(cuerpo, datos, piel, ropa, zapatos)
	else:
		for x in [-0.09, 0.09]:
			var zapato = esfera(cuerpo, 0.065, Vector3(x, 0.04, 0.06), zapatos)
			zapato.scale = Vector3(0.9, 0.6, 1.4)
		# falda acampanada con dos franjas cerca del borde (como en el turnaround)
		var falda = cilindro(cuerpo, 0.19, 0.34, 0.85, Vector3(0, 0.47, 0), ropa)
		falda.material_override = material(ropa, brillo)
		for y in [0.13, 0.2]:
			var radio = 0.34 - (y - 0.045) / 0.85 * 0.15 + 0.006
			cilindro(cuerpo, radio, radio, 0.025, Vector3(0, y, 0), datos.get("franja", ARENA))
		var torso = capsula(cuerpo, 0.16, 0.5, Vector3(0, 1.08, 0), datos.get("blusa", CREMA), brillo)
		torso.scale = Vector3(1.0, 1.0, 0.75)
		for lado in [-1, 1]:
			var b = hombro(cuerpo, lado, 0.19)
			var brazo = capsula(b, 0.052, 0.52, Vector3(lado * 0.2, 1.0, 0.0), datos.get("blusa", CREMA), brillo)
			brazo.rotation.z = lado * 0.12
			esfera(b, 0.05, Vector3(lado * 0.23, 0.73, 0.02), piel)
		# chal sobre los hombros, amarrado adelante
		# (el rebozo largo de Evelyn y Mercedes baja hasta la cintura y hace punta atrás)
		var color_chal = datos.get("chal", CREMA)
		var chal: MeshInstance3D
		var alto_nudo = 1.1
		if datos.get("chal_largo", false):
			chal = cilindro(cuerpo, 0.1, 0.3, 0.42, Vector3(0, 1.12, 0), color_chal)
			var punta_atras = esfera(cuerpo, 0.16, Vector3(0, 0.98, -0.13), color_chal)
			punta_atras.scale = Vector3(1.3, 1.2, 0.4)
			alto_nudo = 1.0
		else:
			chal = cilindro(cuerpo, 0.1, 0.27, 0.26, Vector3(0, 1.2, 0), color_chal)
		chal.material_override = material(color_chal, brillo)
		chal.scale = Vector3(1.0, 1.0, 0.82)
		if datos.get("nudo", true):
			var nudo = esfera(cuerpo, 0.045, Vector3(0, alto_nudo, 0.2), color_chal)
			nudo.scale = Vector3(1.3, 0.9, 0.7)
			for lado in [-1, 1]:
				var punta = capsula(cuerpo, 0.028, 0.15, Vector3(lado * 0.035, alto_nudo - 0.09, 0.195), color_chal)
				punta.rotation.z = lado * 0.3
				punta.scale = Vector3(1.0, 1.0, 0.6)
	if datos.has("bufanda"):
		# bufanda enrollada al cuello con dos puntas que cuelgan (el sepulturero)
		var bufanda = cilindro(cuerpo, 0.11, 0.135, 0.11, Vector3(0, 1.37, 0.01), datos["bufanda"], false, 12)
		bufanda.scale = Vector3(1.05, 1.0, 0.9)
		for punta_datos in [[-0.06, 0.36, 0.08], [0.05, 0.26, -0.1]]:
			var punta = capsula(cuerpo, 0.04, punta_datos[1], Vector3(punta_datos[0], 1.32 - punta_datos[1] / 2.0, 0.14), datos["bufanda"])
			punta.rotation.z = punta_datos[2]
			punta.scale = Vector3(1.0, 1.0, 0.45)
	if datos.get("cuello_blanco", false):
		cilindro(cuerpo, 0.068, 0.075, 0.04, Vector3(0, 1.37, 0), Color("eeeae0"))

	cabeza(cuerpo, datos, piel, pelo, brillo)
	estilo_retrato(cuerpo)

	var escala = datos.get("escala", 1.0)
	raiz.scale = Vector3.ONE * escala
	raiz.add_to_group("personajes")
	raiz.set_meta("quien", datos.get("quien", ""))
	if raiz.is_inside_tree():
		dar_vida(raiz, cuerpo, datos)
	if con_colision:
		var figura = CylinderShape3D.new()
		figura.radius = 0.35
		figura.height = 1.7
		var cuerpo_fisico = StaticBody3D.new()
		var colision = CollisionShape3D.new()
		colision.shape = figura
		colision.position = Vector3(0, 0.85, 0)
		cuerpo_fisico.add_child(colision)
		raiz.add_child(cuerpo_fisico)
	return raiz


# Hombro que puede girar: lo que se pone adentro (brazo y mano) gira desde
# el hombro. Tiene dos nodos: "Hombro" para moverse quieto y "Paso" para caminar.
static func hombro(cuerpo: Node3D, lado: int, ancho: float) -> Node3D:
	var pivote = Node3D.new()
	pivote.name = "Hombro" + str(lado)
	pivote.position = Vector3(lado * ancho, 1.3, 0)
	cuerpo.add_child(pivote)
	var paso = Node3D.new()
	paso.name = "Paso"
	pivote.add_child(paso)
	var dentro = Node3D.new()
	dentro.position = -pivote.position
	paso.add_child(dentro)
	return dentro


# Movimiento cuando el personaje está parado, para que no parezca estatua:
# respira, mece los brazos, pasa el peso de un pie al otro y mira a los lados.
static func dar_vida(raiz: Node3D, cuerpo: Node3D, datos: Dictionary):
	var lento = randf_range(1.6, 2.2)
	var respira = raiz.create_tween().set_loops()
	respira.tween_property(cuerpo, "scale", Vector3(1.0, 1.015, 1.0), lento).set_trans(Tween.TRANS_SINE)
	respira.tween_property(cuerpo, "scale", Vector3.ONE, lento).set_trans(Tween.TRANS_SINE)

	# brazos: cada uno a su ritmo (con las manos en el bolsillo se mueven menos)
	var cuanto = 1.0
	if datos.get("manos_bolsillo", false):
		cuanto = 0.3
	for lado in [-1, 1]:
		var h = cuerpo.get_node_or_null("Hombro" + str(lado))
		if h == null:
			continue
		var t = raiz.create_tween().set_loops()
		var tiempo = randf_range(1.7, 2.6)
		t.tween_property(h, "rotation", Vector3(0.1 * cuanto, 0, lado * 0.07 * cuanto), tiempo).set_trans(Tween.TRANS_SINE)
		t.tween_property(h, "rotation", Vector3(-0.06 * cuanto, 0, lado * 0.01), tiempo).set_trans(Tween.TRANS_SINE)

	# el peso pasa de un pie al otro
	var peso = raiz.create_tween().set_loops()
	var calma = randf_range(2.6, 3.4)
	peso.tween_property(cuerpo, "rotation:z", 0.025, calma).set_trans(Tween.TRANS_SINE)
	peso.tween_property(cuerpo, "rotation:z", -0.025, calma).set_trans(Tween.TRANS_SINE)

	# la cabeza mira a un lado, al otro y vuelve
	var cabeza = cuerpo.get_node_or_null("Cabeza")
	if cabeza:
		var mira = raiz.create_tween().set_loops()
		mira.tween_interval(randf_range(0.5, 3.0))
		mira.tween_property(cabeza, "rotation", Vector3(0.06, randf_range(0.25, 0.45), 0.06), 0.9).set_trans(Tween.TRANS_SINE)
		mira.tween_interval(randf_range(1.2, 2.5))
		mira.tween_property(cabeza, "rotation", Vector3(-0.04, -randf_range(0.2, 0.4), -0.05), 1.1).set_trans(Tween.TRANS_SINE)
		mira.tween_interval(randf_range(1.0, 2.0))
		mira.tween_property(cabeza, "rotation", Vector3.ZERO, 0.9).set_trans(Tween.TRANS_SINE)
		mira.tween_interval(randf_range(2.0, 4.0))


# Gesto al hablar: levanta un brazo como explicando algo y lo baja
static func gesticular(persona: Node3D):
	var cuerpo = persona.get_node_or_null("Cuerpo")
	if cuerpo == null:
		return
	var lado = [-1, 1].pick_random()
	var paso = cuerpo.get_node_or_null("Hombro" + str(lado) + "/Paso")
	var t = persona.create_tween()
	if paso:
		t.tween_property(paso, "rotation", Vector3(-0.75, 0, -lado * 0.12), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(paso, "rotation", Vector3(-0.5, 0, -lado * 0.05), 0.4).set_trans(Tween.TRANS_SINE)
		t.tween_property(paso, "rotation", Vector3.ZERO, 0.5).set_trans(Tween.TRANS_SINE)



# Brazos que se balancean al caminar (se llama cada cuadro mientras camina)
static func balancear_brazos(persona: Node3D, tiempo: float, fuerza: float = 0.5):
	for lado in [-1, 1]:
		var paso = persona.get_node_or_null("Cuerpo/Hombro" + str(lado) + "/Paso")
		if paso:
			paso.rotation.x = sin(tiempo * 6.0) * fuerza * lado


# Balancea los brazos durante unos segundos (mientras un Tween lo lleva caminando)
static func balancear_durante(persona: Node3D, segundos: float, fuerza: float = 0.45):
	var t = persona.create_tween()
	t.tween_method(func(x): balancear_brazos(persona, x, fuerza), 0.0, segundos, segundos)
	t.tween_callback(func(): balancear_brazos(persona, 0.0, 0.0))


# Ropa de los hombres según su hoja de personaje. "traje" puede ser:
# saco (Alfonso, sepulturero), chaleco (Juanito), sotana (el cura) o mortaja (el difunto)
static func vestir_hombre(cuerpo: Node3D, datos: Dictionary, piel: Color, ropa: Color, zapatos: Color):
	var traje = datos.get("traje", "saco")
	var pantalon = datos.get("pantalon", NEGRO)
	var camisa = datos.get("camisa", Color("e8e0cc"))
	var botas = datos.get("botas", zapatos)
	var brillo = datos.get("brillo", 0.0)

	# piernas y botas (la sotana y la mortaja tapan casi toda la pierna)
	for x in [-0.1, 0.1]:
		if traje == "mortaja":
			var pie = esfera(cuerpo, 0.06, Vector3(x, 0.035, 0.04), botas)
			pie.scale = Vector3(0.95, 0.6, 1.6)
		else:
			caja_suave(cuerpo, Vector3(0.13, 0.13, 0.24), Vector3(x, 0.065, 0.03), botas, 0.05, false)
			if traje != "sotana":
				capsula(cuerpo, 0.08, 0.8, Vector3(x, 0.5, 0), pantalon)
				if datos.get("vuelta", false):
					# basta del pantalón doblada
					cilindro(cuerpo, 0.092, 0.092, 0.06, Vector3(x, 0.19, 0), pantalon.darkened(0.15), false, 10)

	# pecho con la camisa (casi siempre queda tapado y solo se ve adelante)
	var pecho = capsula(cuerpo, 0.17, 0.6, Vector3(0, 1.1, 0), camisa, brillo)
	pecho.scale = Vector3(1.0, 1.0, 0.72)
	var manga = ropa
	match traje:
		"saco":
			# saco abierto: se ve la camisa (y el chaleco) en V con las solapas
			var saco = capsula(cuerpo, 0.205, 0.72, Vector3(0, 1.04, -0.012), ropa)
			saco.scale = Vector3(1.0, 1.0, 0.68)
			var pechera = esfera(cuerpo, 0.1, Vector3(0, 1.2, 0.112), camisa)
			pechera.scale = Vector3(0.72, 1.5, 0.35)
			if datos.has("chaleco"):
				var chaleco = esfera(cuerpo, 0.1, Vector3(0, 1.03, 0.11), datos["chaleco"])
				chaleco.scale = Vector3(0.8, 1.3, 0.35)
				for i in 3:
					esfera(cuerpo, 0.011, Vector3(0, 1.1 - i * 0.06, 0.145), Color("5a5048"))
			for lado in [-1, 1]:
				var solapa = capsula(cuerpo, 0.024, 0.34, Vector3(lado * 0.075, 1.17, 0.132), ropa.darkened(0.25))
				solapa.rotation.z = lado * 0.35
				solapa.scale = Vector3(1.0, 1.0, 0.5)
			if datos.get("corbata", false):
				var corbata = esfera(cuerpo, 0.032, Vector3(0, 1.3, 0.13), NEGRO)
				corbata.scale = Vector3(1.4, 0.8, 0.5)
		"chaleco":
			# camisa blanca con las mangas dobladas y chaleco abierto
			var chaleco = capsula(cuerpo, 0.19, 0.66, Vector3(0, 1.04, -0.005), ropa)
			chaleco.scale = Vector3(1.0, 1.0, 0.74)
			var pechera = esfera(cuerpo, 0.08, Vector3(0, 1.16, 0.122), camisa)
			pechera.scale = Vector3(0.4, 1.8, 0.3)
			for i in 3:
				esfera(cuerpo, 0.013, Vector3(-0.075, 1.19 - i * 0.08, 0.125), Color("c9a46a"))
			manga = camisa
		"sotana":
			# sotana larga hasta los pies, con faja y una fila de botones
			cilindro(cuerpo, 0.19, 0.3, 1.0, Vector3(0, 0.6, 0), ropa, false, 12)
			var torso = capsula(cuerpo, 0.185, 0.62, Vector3(0, 1.1, 0), ropa)
			torso.scale = Vector3(1.0, 1.0, 0.74)
			cilindro(cuerpo, 0.2, 0.2, 0.08, Vector3(0, 0.98, 0), ropa.lightened(0.08), false, 12)
			for i in 11:
				var y = 1.3 - i * 0.11
				var z = 0.14
				if y < 1.0:
					z = 0.3 - (y - 0.1) * 0.11 + 0.004
				esfera(cuerpo, 0.013, Vector3(0, y, z), ropa.lightened(0.15), 0.0, 6)
		"mortaja":
			# la túnica larga y descolorida con la que lo enterraron
			cilindro(cuerpo, 0.19, 0.28, 1.05, Vector3(0, 0.66, 0), camisa, false, 12)
			var torso = capsula(cuerpo, 0.18, 0.6, Vector3(0, 1.1, 0), camisa, brillo)
			torso.scale = Vector3(1.0, 1.0, 0.72)
			var escote = esfera(cuerpo, 0.05, Vector3(0, 1.3, 0.11), piel)
			escote.scale = Vector3(0.8, 1.4, 0.4)
			manga = camisa

	# brazos: Juanito tiene las manos en los bolsillos
	for lado in [-1, 1]:
		var b = hombro(cuerpo, lado, 0.24)
		if datos.get("manos_bolsillo", false):
			var brazo = capsula(b, 0.06, 0.46, Vector3(lado * 0.235, 1.05, 0.02), manga)
			brazo.rotation.z = -lado * 0.15
			cilindro(b, 0.068, 0.068, 0.07, Vector3(lado * 0.215, 0.93, 0.02), manga.darkened(0.08), false, 10)
			esfera(b, 0.05, Vector3(lado * 0.19, 0.83, 0.05), piel)
		else:
			var brazo = capsula(b, 0.062, 0.6, Vector3(lado * 0.255, 1.06, 0), manga)
			brazo.rotation.z = lado * 0.07
			esfera(b, 0.06, Vector3(lado * 0.275, 0.75, 0.01), piel)


# Punto sobre la cara (la cabeza es una esfera): así los ojos, la nariz y
# la boca quedan pegados a la piel y no flotando delante
static func en_cara(x: float, y: float, hundido: float = 0.0) -> Vector3:
	var r = 0.17
	var z = sqrt(maxf(r * r - x * x - y * y, 0.0)) - hundido
	return Vector3(x, 1.52 + y, z)


static func cabeza(cuerpo: Node3D, datos: Dictionary, piel: Color, pelo: Color, brillo: float):
	var peinado = datos.get("peinado", "corto")
	# cuello y cabeza un poquito ovalada
	cilindro(cuerpo, 0.058, 0.065, 0.16, Vector3(0, 1.36, 0), piel)
	# todo lo de la cabeza (cara, pelo, sombrero) va en un nodo que gira desde el cuello
	var cuello = Node3D.new()
	cuello.name = "Cabeza"
	cuello.position = Vector3(0, 1.4, 0)
	cuerpo.add_child(cuello)
	cuerpo = Node3D.new()
	cuerpo.position = Vector3(0, -1.4, 0)
	cuello.add_child(cuerpo)
	var cara = esfera(cuerpo, 0.17, Vector3(0, 1.52, 0), piel, brillo, 12)
	cara.scale = Vector3(0.94, 1.08, 1.0)
	for lado in [-1, 1]:
		var oreja = esfera(cuerpo, 0.035, Vector3(lado * 0.158, 1.51, -0.01), piel.darkened(0.08))
		oreja.scale = Vector3(0.5, 1.0, 0.8)
	if datos.get("arete", false):
		for lado in [-1, 1]:
			esfera(cuerpo, 0.014, Vector3(lado * 0.16, 1.465, 0.0), Color("d9a640"), 0.5)

	# ojos grandes con brillo, como en los retratos
	var iris = datos.get("ojos", Color("3a2418"))
	for lado in [-1, 1]:
		var x = lado * 0.06
		if datos.get("ojeras", false):
			var ojera = esfera(cuerpo, 0.04, en_cara(x, 0.0, 0.028), piel.darkened(0.3))
			ojera.scale = Vector3(1.1, 1.0, 0.4)
		var blanco = esfera(cuerpo, 0.03, en_cara(x, 0.01, 0.02), Color("f2ece0"), 0.35)
		blanco.scale = Vector3(1.15, 0.85, 0.5)
		var ojo = esfera(cuerpo, 0.02, en_cara(x - 0.004, 0.008, 0.006), iris)
		ojo.scale = Vector3(1.0, 1.1, 0.5)
		esfera(cuerpo, 0.006, en_cara(x - 0.01, 0.018, -0.003), Color.WHITE, 1.0, 4)
		# ceja
		var ceja = capsula(cuerpo, 0.009, 0.07, en_cara(x, 0.055, 0.004), pelo)
		ceja.rotation = Vector3(0, -lado * 0.35, PI / 2 + lado * datos.get("ceja", 0.12))
	# nariz y boca
	var nariz = esfera(cuerpo, 0.024, en_cara(0, -0.03, 0.006), piel.lightened(0.04))
	nariz.scale = Vector3(0.8, 1.1, 1.0)
	var boca = capsula(cuerpo, 0.007, 0.05, en_cara(0, -0.075, 0.001), Color("8a3a32"))
	boca.rotation.z = PI / 2
	boca.scale = Vector3(1.0, 1.0, 0.8)
	if datos.get("bigote", false):
		for lado in [-1, 1]:
			var bigote = esfera(cuerpo, 0.038, en_cara(lado * 0.03, -0.052, 0.012), pelo)
			bigote.scale = Vector3(1.2, 0.45, 0.6)
			bigote.rotation.z = lado * 0.3
	if datos.get("barba", false):
		var sombra_barba = esfera(cuerpo, 0.15, Vector3(0, 1.45, 0.02), piel.darkened(0.2), 0.0, 12)
		sombra_barba.scale = Vector3(0.95, 0.55, 1.0)

	# pelo: casquete inclinado hacia atrás para dejar la frente libre
	if peinado != "calvo":
		var casco = media_esfera(cuerpo, 0.182, Vector3(0, 1.535, -0.012), pelo)
		casco.scale = Vector3(0.97, 1.12, 1.02)
		casco.rotation.x = -0.32
		var nuca = esfera(cuerpo, 0.165, Vector3(0, 1.51, -0.05), pelo, 0.0, 10)
		nuca.scale = Vector3(0.98, 1.08, 1.0)
	match peinado:
		"mono_atras":
			esfera(cuerpo, 0.085, Vector3(0.02, 1.5, -0.2), pelo)
			esfera(cuerpo, 0.06, Vector3(0.06, 1.58, -0.18), pelo)
		"mono_arriba":
			esfera(cuerpo, 0.09, Vector3(0, 1.72, -0.06), pelo)
		"volumen":
			# peinado hacia atrás con copete y patillas
			var copete = esfera(cuerpo, 0.12, Vector3(0.015, 1.655, 0.0), pelo)
			copete.scale = Vector3(1.3, 0.75, 1.35)
			copete.rotation = Vector3(-0.2, 0, -0.12)
			for lado in [-1, 1]:
				var patilla = capsula(cuerpo, 0.02, 0.08, Vector3(lado * 0.146, 1.5, 0.035), pelo)
				patilla.scale = Vector3(0.6, 1.0, 0.6)
		"trenzas":
			# dos trenzas que caen por delante de los hombros, con cinta roja
			for lado in [-1, 1]:
				var arriba = Vector3(lado * 0.135, 1.44, -0.03)
				var abajo = Vector3(lado * 0.12, 1.0, 0.17)
				for i in 7:
					var p = arriba.lerp(abajo, i / 6.0)
					var trenza = esfera(cuerpo, 0.04 - i * 0.003, p, pelo)
					trenza.scale = Vector3(1.0, 1.3, 1.0)
				var cinta = esfera(cuerpo, 0.035, abajo + Vector3(0, 0.05, 0.0), datos.get("cinta", Color("b5524a")))
				cinta.scale = Vector3(1.2, 0.8, 1.0)
		"despeinado":
			for i in 7:
				var mechon = esfera(cuerpo, 0.05, Vector3(-0.12 + i * 0.04, 1.665 - absf(i - 3) * 0.012, 0.06 - absf(i - 3) * 0.03), pelo)
				mechon.scale = Vector3(0.8, 0.7, 1.2)
		"desgrenado":
			# pelo revuelto y sin peinar (el difunto)
			for i in 9:
				var a = PI / 2 + 0.2 + i * 0.3
				var mechon = capsula(cuerpo, 0.035, 0.2 + (i % 3) * 0.05, Vector3(sin(a) * 0.16, 1.48, cos(a) * 0.16 - 0.05), pelo)
				mechon.rotation = Vector3(-cos(a) * 0.3, 0, sin(a) * 0.35)
			var copete = esfera(cuerpo, 0.11, Vector3(0.03, 1.66, 0.04), pelo)
			copete.scale = Vector3(1.4, 0.5, 1.3)
			copete.rotation.z = 0.25
		"calvo":
			for lado in [-1, 1]:
				var lado_pelo = esfera(cuerpo, 0.075, Vector3(lado * 0.14, 1.5, -0.05), pelo)
				lado_pelo.scale = Vector3(0.6, 0.9, 1.3)
			var atras = esfera(cuerpo, 0.12, Vector3(0, 1.47, -0.1), pelo)
			atras.scale = Vector3(1.2, 0.8, 0.7)
	if datos.get("sombrero", false):
		var color = datos.get("color_sombrero", Color("6b5a3a"))
		var ala = datos.get("ala", 0.3)
		cilindro(cuerpo, ala, ala, 0.022, Vector3(0, 1.655, 0), color, false, 16)
		var copa = cilindro(cuerpo, 0.145, 0.17, 0.17, Vector3(0, 1.75, 0), color, false, 12)
		if datos.get("copa_hundida", false):
			# sombrero de paño con la copa apretada adelante
			copa.scale = Vector3(1.0, 1.0, 0.85)
			var hundido = esfera(cuerpo, 0.08, Vector3(0, 1.84, 0.0), color.darkened(0.2))
			hundido.scale = Vector3(1.2, 0.25, 0.8)
		cilindro(cuerpo, 0.172, 0.172, 0.035, Vector3(0, 1.684, 0), datos.get("cinta_sombrero", color.darkened(0.4)), false, 12)


# Gira a un personaje para que mire hacia un punto
static func mirar(nodo: Node3D, objetivo: Vector3):
	var dif = objetivo - nodo.global_position
	if dif.length() > 0.01:
		nodo.rotation.y = atan2(dif.x, dif.z)


# ---------------------------------------------------------------
# Interior de la casa de María (se usa de día y de noche)
# ---------------------------------------------------------------
static func interior_casa(padre: Node3D, noche: bool) -> Dictionary:
	# Colores de la lámina de espacios (fonda vieja): cal sucia, madera oscura y ámbar
	var cosas = {}
	var pared = Color("b8ae9b")
	var madera = Color("39291f")
	var mueble = Color("5a4030")
	if noche:
		pared = Color("8c8676")
	# piso de tablones
	caja(padre, Vector3(16, 0.4, 12), Vector3(0, -0.2, 0), Color("3f3026"))
	for x in range(-7, 8, 2):
		caja(padre, Vector3(0.06, 0.02, 12), Vector3(x + 0.5, 0.01, 0), Color("2a1f18"), false)
	# cuatro paredes con zócalo oscuro
	caja(padre, Vector3(16, 4.5, 0.4), Vector3(0, 2.25, -6), pared)
	caja(padre, Vector3(16, 4.5, 0.4), Vector3(0, 2.25, 6), pared)
	caja(padre, Vector3(0.4, 4.5, 12), Vector3(-8, 2.25, 0), pared)
	caja(padre, Vector3(0.4, 4.5, 12), Vector3(8, 2.25, 0), pared)
	caja(padre, Vector3(16, 0.9, 0.05), Vector3(0, 0.45, -5.78), Color("6e6656"), false)
	caja(padre, Vector3(16, 0.9, 0.05), Vector3(0, 0.45, 5.78), Color("6e6656"), false)
	caja(padre, Vector3(0.05, 0.9, 12), Vector3(-7.78, 0.45, 0), Color("6e6656"), false)
	caja(padre, Vector3(0.05, 0.9, 12), Vector3(7.78, 0.45, 0), Color("6e6656"), false)
	# manchas de humedad en la cal
	for m in [Vector3(-6.0, 3.6, -5.77), Vector3(5.0, 3.9, 5.77), Vector3(-7.77, 3.2, 3.5)]:
		var mancha = caja(padre, Vector3(1.4, 0.9, 0.02), m, Color("8a8070"), false)
		if m.x < -7.5:
			mancha.rotation_degrees.y = 90
	# techo con vigas de madera
	caja(padre, Vector3(16, 0.2, 12), Vector3(0, 4.6, 0), Color("2a1f18"), false)
	for x in range(-7, 8, 2):
		caja(padre, Vector3(0.25, 0.3, 12), Vector3(x, 4.35, 0), madera, false)
	caja(padre, Vector3(16, 0.3, 0.3), Vector3(0, 4.2, -5.7), madera, false)
	# puerta de entrada (pared del fondo, a la izquierda)
	caja(padre, Vector3(1.8, 3.0, 0.1), Vector3(-3.5, 1.5, -5.75), madera, false)
	var puerta = caja(padre, Vector3(1.5, 2.8, 0.12), Vector3(-3.5, 1.4, -5.7), Color("3d4a3f"), false)
	cosas["puerta"] = puerta
	# ventanas (una al fondo y otra adelante)
	var vidrio = Color("c9b78f")
	if noche:
		vidrio = Color("34414a")
	for z in [-5.75, 5.75]:
		caja(padre, Vector3(1.8, 1.6, 0.1), Vector3(2.5, 2.4, z), madera, false)
		caja(padre, Vector3(1.4, 1.2, 0.1), Vector3(2.5, 2.4, z * 0.995), vidrio, false, 0.6)
		caja(padre, Vector3(0.06, 1.2, 0.12), Vector3(2.5, 2.4, z * 0.99), madera, false)
	# estantes con frascos (pared de adelante y pared derecha)
	for estante in [[Vector3(-1.5, 2.0, 5.6), 0], [Vector3(7.6, 2.1, -1.0), 90]]:
		var e = grupo(padre, estante[0], estante[1])
		for fila in 2:
			caja(e, Vector3(2.4, 0.06, 0.35), Vector3(0, fila * 0.6, 0), madera, false)
			for i in 5:
				var tono = [Color("7a6a3a"), Color("4f5a3e"), Color("8a5a3a"), Color("b8ae9b")][(i + fila) % 4]
				cilindro(e, 0.09, 0.1, 0.26 + (i % 2) * 0.1, Vector3(-0.9 + i * 0.45, fila * 0.6 + 0.17, 0), tono)
	# lámparas de aceite (de noche están apagadas)
	cosas["lamparas"] = []
	for lugar in [Vector3(1.5, 3.1, 0.5), Vector3(-5.5, 2.6, 5.5)]:
		cilindro(padre, 0.01, 0.01, 4.4 - lugar.y, lugar + Vector3(0, (4.4 - lugar.y) / 2.0, 0), madera)
		cilindro(padre, 0.12, 0.16, 0.08, lugar, Color("3a3030"))
		var brillo_vidrio = 2.0
		if noche:
			brillo_vidrio = 0.0
		var globo = esfera(padre, 0.13, lugar + Vector3(0, 0.14, 0), Color("c88743"), brillo_vidrio)
		globo.scale = Vector3(1, 1.3, 1)
		if not noche:
			var luz = OmniLight3D.new()
			luz.light_color = Color("c88743")
			luz.light_energy = 1.1
			luz.omni_range = 6.0
			luz.position = lugar + Vector3(0, 0.1, 0)
			padre.add_child(luz)
			cosas["lamparas"].append(luz)
	# fogón de ladrillo con fuego
	var fogon = grupo(padre, Vector3(5.8, 0, -4.6))
	caja(fogon, Vector3(2.6, 1.0, 1.6), Vector3(0, 0.5, 0), Color("c9b49a"))
	caja(fogon, Vector3(1.6, 0.6, 0.2), Vector3(0, 0.5, 0.75), Color("2a1d14"), false)
	caja(fogon, Vector3(1.6, 3.4, 1.0), Vector3(0, 2.7, -0.3), Color("c9b49a"), false)
	cilindro(fogon, 0.42, 0.32, 0.5, Vector3(0, 1.25, 0.1), Color("3a3030"))
	cosas["fogon"] = fogon
	# tapa de la olla (se levanta) y el caldo de adentro (aparece al cocinar)
	var caldo = cilindro(fogon, 0.38, 0.38, 0.02, Vector3(0, 1.44, 0.1), Color("9a6a3a"))
	caldo.visible = false
	cosas["caldo"] = caldo
	var tapa = grupo(fogon, Vector3(0, 1.52, 0.1))
	cilindro(tapa, 0.44, 0.44, 0.04, Vector3.ZERO, Color("2a2424"))
	esfera(tapa, 0.05, Vector3(0, 0.05, 0), Color("4a4040"))
	cosas["tapa_olla"] = tapa
	var vapor = CPUParticles3D.new()
	vapor.position = Vector3(5.8, 1.55, -4.5)
	vapor.emitting = false
	vapor.amount = 16
	vapor.lifetime = 1.6
	vapor.direction = Vector3(0, 1, 0)
	vapor.spread = 15.0
	vapor.initial_velocity_min = 0.3
	vapor.initial_velocity_max = 0.5
	vapor.gravity = Vector3(0, 0.1, 0)
	vapor.scale_amount_min = 1.0
	vapor.scale_amount_max = 2.0
	var nube = SphereMesh.new()
	nube.radius = 0.08
	nube.height = 0.16
	nube.radial_segments = 6
	nube.rings = 3
	var mat_vapor = StandardMaterial3D.new()
	mat_vapor.albedo_color = Color(0.9, 0.9, 0.88, 0.25)
	mat_vapor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_vapor.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nube.material = mat_vapor
	vapor.mesh = nube
	padre.add_child(vapor)
	cosas["vapor"] = vapor
	var fuego = OmniLight3D.new()
	fuego.light_color = Color("ff9a40")
	fuego.light_energy = 1.5
	fuego.omni_range = 7.0
	fuego.position = Vector3(5.8, 1.0, -3.6)
	padre.add_child(fuego)
	cosas["luz_fuego"] = fuego
	var llamas = CPUParticles3D.new()
	llamas.position = Vector3(5.8, 0.35, -3.85)
	llamas.amount = 24
	llamas.lifetime = 0.7
	llamas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	llamas.emission_box_extents = Vector3(0.5, 0.05, 0.1)
	llamas.direction = Vector3(0, 1, 0)
	llamas.spread = 10.0
	llamas.initial_velocity_min = 0.4
	llamas.initial_velocity_max = 0.8
	llamas.gravity = Vector3(0, 0.5, 0)
	llamas.scale_amount_min = 0.6
	llamas.scale_amount_max = 1.2
	var chispa = SphereMesh.new()
	chispa.radius = 0.08
	chispa.height = 0.16
	chispa.radial_segments = 4
	chispa.rings = 2
	chispa.material = material(Color("ff8a2a"), 3.0)
	llamas.mesh = chispa
	padre.add_child(llamas)
	cosas["llamas"] = llamas
	# mesa con bancas
	caja_suave(padre, Vector3(2.6, 0.12, 1.3), Vector3(1.5, 0.85, 0.5), mueble, 0.05)
	# patas torneadas: más gruesas arriba, con un anillo en el medio
	for x in [0.4, 2.6]:
		for z in [0.0, 1.0]:
			cilindro(padre, 0.065, 0.045, 0.8, Vector3(x, 0.4, z), madera, false, 8)
			esfera(padre, 0.07, Vector3(x, 0.55, z), madera, 0.0, 8)
	# mantel y la mesa servida para tres
	caja(padre, Vector3(2.0, 0.02, 1.4), Vector3(1.5, 0.92, 0.5), Color("d8cdb4"), false)
	caja(padre, Vector3(2.0, 0.3, 0.02), Vector3(1.5, 0.78, 1.21), Color("d8cdb4"), false)
	caja(padre, Vector3(2.0, 0.3, 0.02), Vector3(1.5, 0.78, -0.21), Color("d8cdb4"), false)
	for plato in [Vector3(0.75, 0.94, 0.5), Vector3(2.25, 0.94, 0.5), Vector3(1.5, 0.94, 1.0)]:
		cilindro(padre, 0.2, 0.15, 0.03, plato, Color("e6dcc8"), false, 12)
		caja(padre, Vector3(0.02, 0.01, 0.2), plato + Vector3(0.26, 0, 0), Color("8a8a8a"), false)
	var cuerpo_mesa = StaticBody3D.new()
	var col = CollisionShape3D.new()
	var figura = BoxShape3D.new()
	figura.size = Vector3(2.6, 1.0, 1.3)
	col.shape = figura
	col.position = Vector3(1.5, 0.5, 0.5)
	cuerpo_mesa.add_child(col)
	padre.add_child(cuerpo_mesa)
	# bancas con sus patas
	for z in [-0.6, 1.6]:
		caja_suave(padre, Vector3(2.4, 0.1, 0.4), Vector3(1.5, 0.45, z), mueble, 0.045, false)
		for x in [0.5, 2.5]:
			cilindro(padre, 0.04, 0.035, 0.42, Vector3(x, 0.2, z), madera, false, 8)
	# alacena con ollas de barro
	# (es un mueble hueco con dos puertas que se abren y adentro están los ingredientes)
	var alacena = grupo(padre, Vector3(0.0, 0, -5.4))
	pared_invisible(alacena, Vector3(2.2, 2.2, 0.7), Vector3(0, 1.1, 0))
	caja(alacena, Vector3(2.2, 2.2, 0.06), Vector3(0, 1.1, -0.32), Color("8a7a62"), false)
	for x in [-1.07, 1.07]:
		caja(alacena, Vector3(0.06, 2.2, 0.7), Vector3(x, 1.1, 0), mueble, false)
	caja(alacena, Vector3(2.2, 0.06, 0.7), Vector3(0, 0.03, 0), mueble, false)
	caja(alacena, Vector3(2.4, 0.1, 0.8), Vector3(0, 2.22, 0), madera, false)
	for y in [0.7, 1.4]:
		caja(alacena, Vector3(2.08, 0.05, 0.62), Vector3(0, y, 0), madera, false)
	# repisa de abajo: sal, ajos, comino y maní
	cilindro(alacena, 0.13, 0.13, 0.3, Vector3(-0.7, 0.88, 0), Color("e8e4dc"))
	cilindro(alacena, 0.14, 0.14, 0.05, Vector3(-0.7, 1.05, 0), Color("6a5040"))
	for i in 3:
		var ajo = esfera(alacena, 0.085, Vector3(-0.38 + i * 0.1, 0.79, 0.05 - (i % 2) * 0.08), Color("ece4d4"))
		ajo.scale = Vector3(1.0, 0.85, 1.0)
	cilindro(alacena, 0.12, 0.12, 0.28, Vector3(0.1, 0.87, -0.05), Color("8a5a2a"))
	cilindro(alacena, 0.2, 0.13, 0.1, Vector3(0.6, 0.78, 0), Color("c9a46a"))
	for i in 6:
		esfera(alacena, 0.045, Vector3(0.5 + (i % 3) * 0.08, 0.85, -0.05 + (i / 3) * 0.08), Color("b07a4a"))
	# repisa del medio: ollas de barro y la receta
	for i in 3:
		cilindro(alacena, 0.17, 0.13, 0.28, Vector3(-0.7 + i * 0.4, 1.57, -0.05), Color("8a5a3a"))
	var receta = caja(alacena, Vector3(0.34, 0.26, 0.01), Vector3(0.6, 1.56, -0.2), Color("e6dcc8"), false)
	receta.rotation.x = -0.25
	# lucecita adentro para que se vean los ingredientes al abrir
	var luz_adentro = OmniLight3D.new()
	luz_adentro.light_color = Color("ffd9a0")
	luz_adentro.light_energy = 1.2
	luz_adentro.omni_range = 1.8
	luz_adentro.position = Vector3(0, 1.2, 0.3)
	alacena.add_child(luz_adentro)
	# encima del mueble, un canasto
	cilindro(alacena, 0.25, 0.2, 0.25, Vector3(0.5, 2.4, 0), Color("8a6a40"))
	# puertas con bisagras a los lados
	var puertas = []
	for lado in [-1, 1]:
		var bisagra = grupo(alacena, Vector3(lado * 1.1, 0, 0.37))
		caja(bisagra, Vector3(1.08, 2.1, 0.05), Vector3(-lado * 0.54, 1.1, 0), mueble, false)
		caja(bisagra, Vector3(0.8, 0.8, 0.02), Vector3(-lado * 0.54, 1.55, 0.03), mueble.lightened(0.08), false)
		caja(bisagra, Vector3(0.8, 0.7, 0.02), Vector3(-lado * 0.54, 0.6, 0.03), mueble.lightened(0.08), false)
		esfera(bisagra, 0.04, Vector3(-lado * 0.98, 1.1, 0.05), Color("c88743"))
		puertas.append(bisagra)
	cosas["alacena"] = alacena
	cosas["puertas_alacena"] = puertas
	# canasta con papas, cebollas y culantro, tapada con un trapo
	var canasta = grupo(padre, Vector3(3.6, 0, -4.8))
	cilindro(canasta, 0.4, 0.3, 0.45, Vector3(0, 0.22, 0), Color("8a6a40"), true)
	for i in 5:
		esfera(canasta, 0.1, Vector3(-0.2 + i * 0.1, 0.45, (i % 2) * 0.12 - 0.06), Color("a8905a"))
	esfera(canasta, 0.09, Vector3(0.15, 0.5, 0.15), Color("8a4a6a"))
	esfera(canasta, 0.09, Vector3(-0.15, 0.5, 0.15), Color("8a4a6a"))
	for i in 4:
		esfera(canasta, 0.06, Vector3(0.05 + i * 0.04, 0.56, -0.15), Color("4f7a3e"))
	var trapo = caja(canasta, Vector3(0.78, 0.03, 0.78), Vector3(0, 0.52, 0), Color("c8b8a0"), false)
	trapo.rotation.y = 0.3
	cosas["canasta"] = canasta
	cosas["trapo"] = trapo
	# barriles
	cilindro(padre, 0.45, 0.45, 1.1, Vector3(6.6, 0.55, 3.6), mueble, true, 10)
	cilindro(padre, 0.45, 0.45, 1.1, Vector3(6.6, 0.55, 2.6), mueble, true, 10)
	for z in [3.6, 2.6]:
		for y in [0.25, 0.85]:
			cilindro(padre, 0.46, 0.46, 0.05, Vector3(6.6, y, z), Color("2a2a2a"), false, 10)
	cosas["barriles"] = Vector3(5.8, 0, 3.1)
	# cama con almohadas (dormitorio a la izquierda)
	# cama: armazón de madera, colchón mullido, cobija que cae por los lados
	caja_suave(padre, Vector3(2.2, 0.45, 3.0), Vector3(-6.4, 0.37, -3.9), madera, 0.06)
	for x in [-7.42, -5.38]:
		for z in [-2.48, -5.32]:
			cilindro(padre, 0.07, 0.06, 0.6, Vector3(x, 0.3, z), madera, false, 8)
	caja_suave(padre, Vector3(2.0, 0.25, 2.8), Vector3(-6.4, 0.72, -3.9), Color("b8ae9b"), 0.11, false)
	caja_suave(padre, Vector3(2.08, 0.12, 1.75), Vector3(-6.4, 0.82, -3.3), Color("642a28"), 0.06, false)
	caja_suave(padre, Vector3(2.1, 0.03, 0.12), Vector3(-6.4, 0.88, -4.15), Color("7a3632"), 0.015, false)
	for x in [-6.9, -5.9]:
		var almohada = caja_suave(padre, Vector3(0.7, 0.18, 0.45), Vector3(x, 0.92, -5.0), Color("d8cdb4"), 0.09, false)
		almohada.rotation.x = -0.15
	# cabecera con postes redondos y un travesaño arriba
	caja_suave(padre, Vector3(2.0, 1.1, 0.1), Vector3(-6.4, 0.85, -5.4), madera, 0.04, false)
	for x in [-7.45, -5.35]:
		cilindro(padre, 0.07, 0.07, 1.5, Vector3(x, 0.75, -5.4), madera, false, 8)
		esfera(padre, 0.09, Vector3(x, 1.55, -5.4), madera, 0.0, 8)
	var travesano = cilindro(padre, 0.05, 0.05, 2.1, Vector3(-6.4, 1.42, -5.4), madera, false, 8)
	travesano.rotation.z = PI / 2
	cosas["cama"] = Vector3(-6.4, 0, -3.9)
	# mesita de noche
	caja_suave(padre, Vector3(0.6, 0.6, 0.6), Vector3(-4.8, 0.3, -5.2), mueble, 0.05)
	caja_suave(padre, Vector3(0.48, 0.18, 0.02), Vector3(-4.8, 0.42, -4.9), mueble.lightened(0.08), 0.01, false)
	esfera(padre, 0.03, Vector3(-4.8, 0.42, -4.88), Color("c88743"))
	# armario
	var armario = grupo(padre, Vector3(-7.4, 0, 1.0))
	caja_suave(armario, Vector3(0.9, 2.9, 1.8), Vector3(0, 1.45, 0), mueble, 0.06)
	# cornisa arriba, dos puertas con tableros y perillas
	caja_suave(armario, Vector3(1.0, 0.14, 1.95), Vector3(0, 2.95, 0), madera, 0.05, false)
	caja(armario, Vector3(0.05, 2.6, 0.05), Vector3(0.46, 1.5, 0), madera, false)
	for z in [-0.45, 0.45]:
		caja_suave(armario, Vector3(0.03, 1.1, 0.65), Vector3(0.46, 2.0, z), mueble.lightened(0.08), 0.015, false)
		caja_suave(armario, Vector3(0.03, 1.0, 0.65), Vector3(0.46, 0.75, z), mueble.lightened(0.08), 0.015, false)
		esfera(armario, 0.035, Vector3(0.48, 1.45, z * 0.15), Color("c88743"))
	cosas["armario"] = armario
	# alfombra gastada y ollas colgadas
	caja(padre, Vector3(3.0, 0.02, 2.0), Vector3(-4.0, 0.03, 0.8), Color("642a28"), false)
	caja(padre, Vector3(2.6, 0.03, 1.6), Vector3(-4.0, 0.04, 0.8), Color("7a5a3a"), false)
	for i in 3:
		cilindro(padre, 0.22, 0.18, 0.3, Vector3(-1.0 + i * 0.6, 2.9, -5.65), Color("5a4a40"))
	# ollas colgadas de la viga, encima del fogón
	for i in 3:
		var x = 5.0 + i * 0.7
		cilindro(padre, 0.01, 0.01, 0.8, Vector3(x, 3.95, -3.2), madera)
		cilindro(padre, 0.2 - i * 0.03, 0.16 - i * 0.03, 0.25, Vector3(x, 3.45, -3.2), Color("4a3a32"))
	return cosas
