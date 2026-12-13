# María Angula

Juego de rol en 3D hecho en Godot 4.3 para el **PyWeekend 19 (ESPOL)**, basado en la leyenda quiteña de María Angula.

**Jugar en el navegador:** [https://irom08.github.io/maria-angula/]

(Hay que abrirlo en Google Chrome o Microsoft Edge de escritorio.)

## La leyenda (nuestra versión)

Quito, siglo XIX. María Angula es la chismosa más grande del barrio de San Roque. Se acaba de casar con Alfonso, y él le pide para la cena un caldo de tripas con librillo. María nunca ha cocinado nada, pero prefiere morirse antes que admitirlo.

En el mercado no quedan tripas, así que esa noche se mete al cementerio, desentierra a Don Evaristo, el vendedor de velas que enterraron el día anterior, y le saca las tripas para el caldo. Alfonso dice que es el mejor que ha probado en su vida.

A la medianoche, una voz empieza a acercarse a la casa:
*"María Angula, devuélveme mis tripas y mi librillo, que me robaste de mi santa sepultura..."*

María se esconde, pero el difunto la encuentra y ella tiene que escapar de él por toda la casa hasta que amanezca.

Lo que pase después depende de cuántas veces María se haya atrevido a decir la verdad.

## Cómo se juega

| Tecla | Acción |
|---|---|
| WASD o flechas | Caminar |
| Mouse (o I J K L) | Mirar alrededor. En el navegador hay que hacer clic en el juego para atrapar el mouse |
| Shift | Correr |
| E, Espacio o Enter | Hablar, interactuar y pasar los diálogos |
| 1, 2 o clic | Elegir una respuesta |
| Tab (mantener) | Saltar diálogos ya leídos |
| Esc o P | Pausa |
| Mando | Palanca izquierda o cruceta: caminar · palanca derecha: mirar · A: interactuar · B: correr · Start: pausa |

Se juega en primera persona: ves todo con los ojos de María. El juego dura unos 12 minutos y tiene cinco capítulos: el barrio, el encargo, el cementerio, la comida y la noche. Hay dos finales distintos, y una barra arriba a la derecha cuenta las mentiras de María.

## Integrantes

| Nombre | Usuario de GitHub |
|---|---|
| Silvia Pazmiño | [Smelipm](https://github.com/Smelipm) |
| Romny Diaz | [irom08](https://github.com/irom08) |
| Brithany Remache | [Brit-rrq8](https://github.com/Brit-rrq8) |
| Adriana Ruiz | [Adria1228](https://github.com/Adria1228) |

## Qué hay en el repositorio

| Carpeta o archivo | Qué es |
|---|---|
| `project.godot` | El proyecto de Godot (renderer Compatibility, para que funcione en el navegador) |
| `scenes/` | Las escenas: inicio, intro, barrio, casa de día, cementerio, casa de noche, final, jugador y diálogo |
| `scripts/` | Un script por escena, más `global.gd` (autoload) y `piezas.gd` (arma el mundo 3D con código) |
| `assets/sprites/` | Los retratos de los personajes |
| `docs/` | La exportación web del juego (`index.html`, `.wasm`, `.pck`, `.js`) que usa GitHub Pages |
| `referencias/` | Las imágenes de referencia de estilo (no van dentro del juego, salvo los retratos recortados) |
| `export_presets.cfg` | La configuración de exportación Web (Thread Support desactivado) |
| `CREDITOS.md` | El detalle de cada recurso, su autor y su licencia |
| `EXPLICACION.md` | Explicación corta de cada script |

## Cómo abrir el proyecto

1. Instalar Godot 4.3 o superior (edición estándar).
2. En el Project Manager: **Importar**, elegir `project.godot` y **Editar**.
3. Presionar **F5** para jugar.

## Exportación web y GitHub Pages

La versión web ya está exportada en `docs/` con la plantilla Web de Godot y la opción **Thread Support desactivada** (sin esto el juego queda en negro en GitHub Pages). En `docs/` también están `.nojekyll` y `.gdignore`, vacíos.

Para volver a exportar: **Proyecto > Exportar > Web > Exportar proyecto**, que guarda en `docs/index.html`.

Para publicarlo: en GitHub, **Settings > Pages**, elegir la rama `main` y la carpeta `/docs`.

## Créditos y licencias

- Motor: [Godot Engine](https://godotengine.org) 4.3, licencia MIT.
- Escenarios, personajes y objetos 3D: hechos con código por el equipo, con las formas básicas de Godot.
- Música y efectos de sonido: generados con código por el equipo (`scripts/global.gd`).
- Retratos de los personajes: imágenes generadas con IA (ChatGPT para María, Alfonso, Mercedes y el difunto; Canva para Evelyn, Juanito, el padre y el sepulturero).
- Fuente: Open Sans, la fuente que trae Godot por defecto, licencia SIL Open Font License 1.1.
- La leyenda de María Angula es tradición oral de Quito, Ecuador.

El detalle de cada recurso está en [CREDITOS.md](CREDITOS.md).
