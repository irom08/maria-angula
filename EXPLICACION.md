# Cómo está hecho el juego

Explicación corta de cada parte para que todo el equipo la entienda y la pueda presentar.

## Idea general

No hay modelos 3D ni archivos de audio descargados. Todo el mundo se arma por código con bloques (cajas, cilindros y esferas de colores) y los sonidos se calculan con matemáticas cuando se necesitan. Por eso el juego pesa poco y es 100% original.

Cada capítulo es una escena con tres cosas: el script del nivel, el jugador (`jugador.tscn`) y la caja de diálogo (`dialogo.tscn`).

## Escenas

| Escena | Qué es |
|---|---|
| `inicio.tscn` | Pantalla de título con el botón "Jugar". |
| `intro.tscn` | Cinemática de 10 segundos: el difunto sale de la tumba. |
| `barrio.tscn` | Capítulo 1: la plaza de día y los vecinos. |
| `casa_dia.tscn` | Capítulos 2 y 4: la cocina (el encargo y después la comida). |
| `cementerio.tscn` | Capítulo 3: el cementerio de noche. |
| `casa_noche.tscn` | Capítulo 5: la noche del difunto. |
| `final.tscn` | El final y los créditos. |
| `jugador.tscn` | María en primera persona: colisión, cámara (con la linterna adentro) y sonido de pasos. |
| `dialogo.tscn` | Caja de diálogo, objetivo, avisos y títulos. |

## Scripts

**`global.gd`** (autoload). Guarda lo que se comparte entre escenas: las decisiones (`honestidad`, `dijo_ya_sabia`, `final_elegido`). También hace los fundidos a negro, crea los controles del teclado y genera todos los sonidos y la música. La música es una lista de notas que se tocan una por una, como una pianola. Además tiene el menú de pausa (Esc), los controles del mando, baja la música cuando alguien habla y cronometra la partida (el tiempo sale en la consola y al final del juego; la meta es menos de 12 minutos).

**`piezas.gd`**. Una caja de herramientas con funciones como `casa()`, `arbol()`, `tumba()`, `vela()` o `persona()`. Cada una arma un objeto con bloques de colores. La paleta de colores sale de `referencias/01_paleta.png`. Los personajes tienen hombros y cabeza que giran (`hombro()`), y `dar_vida()` les pone Tweens en bucle: respiran, mecen los brazos, pasan el peso de un pie al otro y miran a los lados. Cuando alguien habla, `gesticular()` le levanta un brazo, y al caminar `balancear_brazos()` mueve los brazos. Los personajes pasan por `estilo_retrato()`: cada pieza lleva un borde oscuro (una copia un poco más grande vista por dentro) y luz suave, para que se parezcan a sus retratos. Las cajas tienen los bordes redondeados (`caja_suave()`): se toma una esfera chiquita y se separan sus mitades hasta que tenga el tamaño de la caja, así nada parece un bloque cortado. Los muebles tienen patas torneadas (cilindros), y la cama tiene colchón y almohadas mullidas. Las casas copian `referencias/06_barrio_dia.png`: `casa()` arma paredes de cal, zócalo de piedra, techo de dos aguas con tejas (`techo_tejas()`), vigas bajo el alero, puerta en arco (`puerta_arco()`), ventanas con rejas y postigos (`ventana()`) y balcón de madera (`balcon()`). La iglesia tiene campanarios con cúpula y una cúpula grande. Las tejas y las piedras son texturas pequeñas (64x64) que se dibujan pixel por pixel con un bucle (`textura_tejas()`, `textura_piedras()`) y se pegan en modo "triplanar", así no hace falta crear coordenadas UV. También pone el cielo, la niebla y la luz de cada escena (`ambiente()`). De noche usa azul petróleo frío con pocas luces ámbar, y tiene `lluvia()` (partículas) y `charcos()` (manchas lisas que brillan con los faroles). `interior_casa()` arma la casa como una fonda vieja: paredes de cal sucia, techo con vigas, mesa con mantel servida para tres, estantes con frascos, ollas colgadas y lámparas de aceite. El difunto tiene el pelo largo tapándole la cara y una mortaja descolorida.

**`jugador.gd`**. El juego es en primera persona: la cámara está a la altura de los ojos de María. El mouse (o la palanca derecha) gira el cuerpo a los lados y la cámara arriba y abajo; WASD camina hacia donde se mira. En los diálogos se suelta el mouse para poder elegir y la cámara se acerca un poco. Cada cuadro busca la cosa más cercana del grupo "interactuable" que esté delante de María y, si se presiona E, avisa al nivel con la señal `interactuo`. La linterna va pegada a la cámara. Al esconderse, la cámara baja. Encima de lo que se puede usar flota una flechita amarilla que gira (`crear_icono()` y `actualizar_icono()`).

**`dialogo.gd`**. Arriba a la derecha dibuja la barra de mentiras: cada cuadro revisa `Global.mentiras` y, si subió, la barra se llena despacio y parpadea en rojo. Muestra el texto letra por letra con el retrato de quien habla. `decir()` muestra varias líneas seguidas y `preguntar()` muestra botones y devuelve la opción elegida. `acertijo()` usa `preguntar()` en un bucle: si la respuesta es mala, la quita y vuelve a preguntar. Los niveles los usan con `await` para esperar a que termine la conversación. Cada personaje tiene su "voz": un bip que suena cada tres letras con un tono distinto (Juanito agudo, el sepulturero grave). Mientras alguien habla, la cámara se acerca. Las líneas ya leídas se guardan en `Global.lineas_vistas`: en un reintento salen completas de una vez y, manteniendo Tab, se saltan solas. Cuando `Global.mentiras` sube, llama a `Global.efecto_mentira()` (un trueno lejano y la música baja de tono un momento).

**`inicio.gd`**. Arma el pueblo de noche, mueve la cámara despacito y, al presionar "Jugar", reinicia las decisiones y pasa a la intro.

**`intro.gd`**. Una escena corta para enganchar: rayo, el difunto sube de la tumba con un `Tween`, aparecen las frases en rojo y la cámara tiembla. Termina con "Un día antes..." y pasa al barrio. Con E se salta.

**`barrio.gd`**. Construye la plaza (iglesia, fuente, casas, puesto del mercado) y los vecinos. Cuenta con cuántos vecinos chismeó María. Cuando son tres, aparece Alfonso con el encargo del caldo de tripas. Si María habla con el padre Anselmo, él le da una estampita de San Roque (`Global.tiene_estampita`) que en la noche frena al difunto. Mientras la lleva, debajo de la barra de mentiras aparece "+ Estampita de San Roque" (`revisar_estampita()` en dialogo.gd).

**`casa_dia.gd`**. Usa la variable `Global.etapa`. Con `abrir()` y un `Tween` se abren las puertas de la alacena, se quita el trapo de la canasta y se levanta la tapa de la olla para ver lo que hay adentro. En "encargo", María revisa la cocina y decide si pide ayuda. En "comida", cocina el caldo, llega Alfonso y ella decide si le dice la verdad.

**`cementerio.gd`**. El sepulturero camina por una ruta de cuatro puntos. María lo esquiva para robar la llave. Para saber si la ve, el script revisa la distancia, si María está delante de él y lanza un rayo (`intersect_ray`) para ver si hay una tumba en medio. Con la llave se abre la reja y se busca la tumba correcta. Abajo en la pantalla hay una brújula: una flecha (`Polygon2D`) que apunta al objetivo actual. Para saber hacia dónde girarla, `actualizar_brujula()` pasa la posición del objetivo a las coordenadas de María con `to_local()`. Si María pasa 30 segundos sin avanzar, el objetivo muestra una pista; si la atrapan dos veces, el sepulturero se cansa y camina más lento. Llueve: las gotas son partículas que siguen a María.

**`casa_noche.gd`**. Avanza por fases: atrancar la puerta, apagar tres velas y esconderse antes de que termine la cuenta regresiva. La voz del difunto es un sonido 3D que se acerca cada vez más. Cuando el difunto encuentra el escondite, empieza la huida: `perseguir()` mueve al difunto cada cuadro en línea recta hacia María, cada vez un poco más rápido (al principio como caminar, al final hay que correr). Hay que aguantar 40 segundos hasta que amanezca (`amanecer()`). Mientras más cerca está, la cámara late (cambia el `fov`), los bordes de la pantalla se ponen rojos (una viñeta hecha con un `GradientTexture2D` redondo) y se escuchan sus pasos con un `AudioStreamPlayer3D`. Si María tiene la estampita del padre Anselmo, el difunto va un 10% más lento. Si la alcanza, `atrapada_en_persecucion()` repite solo la huida. Al final, la decisión y `Global.honestidad` deciden el final.

**`final.gd`**. Arma un fondo 3D según el final (el cementerio al amanecer con velas nuevas, o el cuarto vacío con el chal en el suelo y la lluvia), mueve la cámara despacio y pone sonidos de fondo (campanas o un gemido lejano). Cuenta el final elegido frase por frase con fundidos, muestra cuántas veces María dijo la verdad y hace subir los créditos.

## Las decisiones

María puede decir la verdad en cuatro momentos: con Doña Mercedes en el barrio, con Alfonso en el barrio, al pedir ayuda en la cocina y durante la comida. Cada vez suma 1 a `Global.honestidad`; si miente, suma 1 a `Global.mentiras`, que se ve en la barra de arriba.

En la noche, si María confiesa y dijo la verdad al menos una vez, sale el **final de la verdad**. Si se queda callada, o si nunca dijo la verdad (las palabras no le salen), sale el **final de la leyenda**.
