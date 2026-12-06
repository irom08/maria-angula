# Créditos y recursos

Todo lo que usa el juego, de dónde viene y con qué licencia.

## Equipo

- Silvia Pazmiño
- Romny Diaz
- Brithany Remache
- Adriana Ruiz

Hecho para el PyWeekend 19, ESPOL (Escuela Superior Politécnica del Litoral).

## La leyenda

"María Angula" es una leyenda tradicional de Quito, Ecuador, que se ha contado de generación en generación por tradición oral. La historia del juego es una adaptación libre del equipo.

## Recursos

| Recurso | Autor | Origen | Licencia |
|---|---|---|---|
| Motor Godot Engine 4.3 | Juan Linietsky, Ariel Manzur y colaboradores | https://godotengine.org | MIT |
| Escenarios, casas, iglesia, cementerio, muebles y personajes 3D | Equipo del juego | Hechos con código en `scripts/piezas.gd` usando las formas básicas de Godot (cajas, cilindros, esferas) | Propio |
| Música (pasillo del día, notas de la noche) | Equipo del juego | Generada con código en `scripts/global.gd` (cuerda pulsada Karplus-Strong) | Propio |
| Efectos de sonido (pasos, viento, puerta, latido, campana, fuego, voz del difunto) | Equipo del juego | Generados con código en `scripts/global.gd` | Propio |
| Partículas (niebla, luciérnagas, fuego, agua) | Equipo del juego | `CPUParticles3D` configuradas por código | Propio |
| Retratos: `assets/sprites/retrato_maria.png`, `retrato_alfonso.png`, `retrato_mercedes.png`, `retrato_difunto.png` | Imagen generada con IA (ChatGPT) | Recortes de las imágenes de `referencias/` | Generada con IA a pedido del equipo |
| Retratos: `retrato_evelyn.png`, `retrato_juanito.png`, `retrato_cura.png`, `retrato_sepulturero.png` | Imagen generada con IA (Canva) | Recortes de `referencias/06` a `09_*_turnaround.png` | Generada con IA a pedido del equipo |
| Fuente Open Sans SemiBold | Steve Matteson | Incluida en Godot como fuente por defecto | SIL Open Font License 1.1 |
| Icono del juego (`icon.svg`) | Equipo del juego | Dibujado a mano en SVG | Propio |

## Imágenes de referencia

Las imágenes de la carpeta `referencias/` (paleta, personajes, escenarios, props, caja de diálogo y pantalla de inicio) se generaron con IA (ChatGPT) y se usaron como guía de estilo. No van dentro del juego exportado, salvo los retratos recortados que se listan arriba. Las hojas `06` a `09_*_turnaround.png` (Evelyn, Juanito, el cura y el sepulturero) se generaron con IA en Canva.
