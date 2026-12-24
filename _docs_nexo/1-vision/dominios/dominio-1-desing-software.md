---
tipo: dominio
id: dominio-1
version: 0.3
descripcion: Sistema visual y especificaciones de diseño (Liquid Glass / QML)
estado: delimitacion
---

# Nexo — Especificaciones de diseño

[ver prototipo](artefactos/nexo-prototipo.html)

Sistema visual de **Nexo — Ventas e Inventario**, basado en el estilo Liquid Glass (reglas de `xenitV1/liquid-glass-skill`, que a su vez resume las Human Interface Guidelines de Apple). Los valores salen del kit `nexo-kit-v3-liquid-glass.html`. Las equivalencias para QML asumen Qt 6.7 o superior.

## 1. Principios

1. **Dos capas.** La capa de contenido (tarjetas, listas, tickets, tablas, formularios) es opaca. La capa funcional (barra lateral, barra superior, menús, paleta de comandos, avisos) lleva vidrio.
2. **Vidrio en pocas superficies.** Máximo 3 o 4 a la vez. Nunca sobre texto largo ni sobre tarjetas.
3. **Un solo elemento con color por barra.** El énfasis va en el fondo del botón, no en el texto ni en el ícono. Excepción: la pestaña o fila seleccionada.
4. **Jerarquía por tamaño, peso y color**, no por cajas ni líneas gruesas.
5. **Todo tiene respaldo.** Sin soporte de desenfoque, con "Reducir transparencia" o con "Reducir movimiento", la interfaz sigue siendo legible y coherente.

## 2. Color

El acento es un único color base. Los estados se derivan de él.

### 2.1 Neutros y superficies

| Token | Claro | Oscuro | Uso |
|---|---|---|---|
| `bg` | `#f2f2f7` | `#1c1c1e` | Fondo de la ventana (gris agrupado) |
| `card` | `#ffffff` | `#2c2c2e` | Tarjetas y listas (superficie elevada) |
| `lab` | `#1c1c1e` | `#ffffff` | Texto principal |
| `lab2` | `#6c6c70` | `#aeaeb2` | Texto secundario |
| `sep` | `rgba(60,60,67,.16)` | `rgba(255,255,255,.16)` | Separadores de 0,5 px |
| `fill` | `rgba(120,120,128,.14)` | `rgba(120,120,128,.32)` | Pistas de controles, botones neutros, chips neutros |
| `solid` | `#f7f7fa` | `#2a2a2d` | Respaldo opaco del vidrio |

El modo oscuro no es una inversión: usa un gris base (`bg`) y uno elevado (`card`), nunca negro puro.

### 2.2 Acento

| Preset | Base |
|---|---|
| Azul (por defecto) | `#007aff` |
| Verde | `#30a46c` |
| Naranja | `#ff9500` |
| Rosa | `#ff2d55` |
| Violeta | `#af52de` |

| Derivado | Regla |
|---|---|
| `accent` claro | Base |
| `accent` oscuro | Base mezclada con 14 % de blanco |
| Fondo de selección | `accent` al 16 % sobre transparente |
| Texto sobre acento | `#ffffff` |

En QML: `Qt.lighter(base, 1.14)` como aproximación visual en oscuro (multiplica luminosidad en lugar de mezclar con blanco puro), y `Qt.alpha(accent, 0.16)` para el fondo de selección.

### 2.3 Estados

| Estado | Fondo | Texto (claro) | Texto (oscuro) |
|---|---|---|---|
| Confirmación / éxito | `rgba(36,138,61,.15)` | `#248a3d` | `#30d158` |
| Advertencia (stock bajo, 5 o menos) | `rgba(255,159,10,.20)` | `#a05a00` | `#ffb340` |
| Error / agotado | `rgba(255,59,48,.16)` | `#c9261c` | `#ff6961` |
| Neutro (en stock) | `fill` | `lab2` | `lab2` |

## 3. Tipografía

- **Familia:** `-apple-system, BlinkMacSystemFont, "SF Pro Text", Inter, "Segoe UI", Roboto, sans-serif`. En QML, `Qt.application.font` más Inter como respaldo (carga con `FontLoader`). No enlazar SF desde un CDN: no está licenciada para eso.
- **Pesos permitidos:** 400, 500, 600. Nada de pesos finos o ligeros.
- **Mayúsculas:** frases con mayúscula inicial. No usar etiquetas en mayúsculas sostenidas con espaciado.
- **Mínimo legible:** 11 px (incluso al ajustar la escala de tamaño de fuente desde Configuración `dominio-4`, que soporta hasta **18 px–20 px** de fuente base accesible con contenedores elásticos que crecen sin truncar opciones).
- **Cifras:** `tabular-nums` en totales, precios y contadores.

| Rol | Tamaño | Peso | Notas |
|---|---|---|---|
| Título de página | 26 | 600 | Tracking −0,02 em |
| Título de sección | 20 | 600 | Tracking −0,015 em |
| Identidad (logo + nombre) | 17 | 600 | |
| Título de barra / tarjeta | 15 | 600 | |
| Cuerpo | 13 | 400 | Altura de línea 1,45 |
| Etiqueta de control, fila | 13 | 500 | |
| Total del ticket | 22 | 600 | Cifras tabulares |
| Pie / detalle | 12 | 400 | `lab2` |
| Subtítulo de navegación / contador | 11 | 400 / 600 | `lab2` (600 en badges) |

## 4. Forma y espacio

| Elemento | Radio |
|---|---|
| Ventana | 16 |
| Paleta de comandos | 20 |
| Barra superior flotante | 24 (cápsula, alto 48) |
| Tarjetas y listas agrupadas | 12 |
| Fila de navegación | 10 |
| Botones, chips, badges, control segmentado, aviso | Cápsula (99) |
| Botón "+" | Círculo de 32 |

Medidas del layout:

| Pieza | Valor |
|---|---|
| Barra lateral | 208–220 de ancho, de borde a borde |
| Barra superior | Alto 48, margen 12 arriba y a la derecha, 10 de la barra lateral |
| Contenido | Relleno superior 76 para que pase por debajo de la barra |
| Columna del ticket | 240–250 |
| Separación entre columnas | 14 |
| Ventana mínima | 780 × 540 |

No hay escala de espaciado oficial en el estilo de referencia. Usa múltiplos de 2 y mantén 14 entre columnas y 12 entre barra y borde.

## 5. Material de vidrio

### 5.1 Vidrio regular (casi todo)

| Propiedad | Valor |
|---|---|
| Tinte claro | `rgba(255,255,255,.52)` |
| Tinte oscuro | `rgba(44,44,48,.50)` |
| Desenfoque | 28 px, saturación 180 % |
| Brillo superior | Línea interior de 1 px: `rgba(255,255,255,.6)` claro, `.14` oscuro |
| Sombra | `0 10 30 rgba(0,0,0,.12)` claro, `0 12 34 rgba(0,0,0,.5)` oscuro |

**Aro de luz (1 px):** degradado a 135° con cuatro paradas. Más brillante arriba a la izquierda, tenue en los lados y brillante otra vez abajo a la derecha. Un borde blanco uniforme se lee como pegatina y no como vidrio.

| Parada | Claro | Oscuro |
|---|---|---|
| 0 % | `rgba(255,255,255,.95)` | `rgba(255,255,255,.40)` |
| 32 % a 68 % | `rgba(255,255,255,.12)` | `rgba(255,255,255,.04)` |
| 100 % | `rgba(255,255,255,.70)` | `rgba(255,255,255,.28)` |

### 5.2 Vidrio clear (solo sobre fotos o video)

Muy transparente: tinte `rgba(255,255,255,.10)` y desenfoque de 4 px. Si el fondo es claro, añadir debajo una capa oscura al 35 %.

### 5.3 Fondo ambiental

El vidrio necesita algo que desenfocar. La ventana lleva tres manchas de luz sobre `bg`: acento al 42 % arriba a la izquierda, naranja `rgba(255,159,10,.38)` abajo a la derecha y rosa `rgba(255,45,85,.24)` arriba al centro. Las tarjetas opacas las tapan; se ven en los márgenes y bajo el vidrio.

### 5.4 Respaldos obligatorios

Se activa el fondo `solid` (sin desenfoque) en tres casos:

1. El motor no soporta `backdrop-filter` o su equivalente.
2. El usuario activa **Reducir transparencia** o ajusta el nivel de transparencia al mínimo desde **Configuración (`dominio-4` / `REQ-4`)** (ajuste propio en QML; Qt no lo lee del sistema).
3. Preferencia del sistema equivalente, donde exista.

## 6. Componentes

### Barra lateral (vidrio)
- Identidad: logo de 28 × 28 (radio 8, fondo acento, "N" blanca) + "Nexo" en 17/600.
- Filas de 10 de radio con ícono de 18 px (trazo 1,7), título 13/500 y subtítulo 11 en `lab2`. **Todas las filas llevan ícono**: si una lo tiene, todas lo tienen.
- Módulos principales arriba (**Ventas**, **Inventario**, **Facturación** como extensión obligatoria) y secciones transversales ancladas en la parte inferior: **Notificaciones (REQ-3)** con contador (*badge*) de elementos no leídos, **Extensiones (REQ-5)** y **Configuración (REQ-4)**.
- Fila activa: fondo de selección (acento al 16 %), ícono en acento. Sin chevrones.
- Hover: `fill`. Presionado: escala 0,97.

### Barra superior (vidrio)
- Izquierda: título del módulo (15/600). Centro: control segmentado. Derecha: acción principal.
- **La acción principal es el único elemento con color:** "Cobrar $0", fondo acento, texto blanco. Deshabilitada (40 % de opacidad) si no hay productos; oculta fuera de Ventas › Venta.

### Control segmentado
- Pista `fill` en cápsula, padding 2. Segmentos de ancho igual.
- Piloto de color `card` con sombra `0 1px 3px rgba(0,0,0,.2)`, que se desliza entre segmentos. Texto activo `lab` 500, inactivo `lab2`.
- Máximo 7 segmentos (en Nexo, 2 a 4). Teclado: `Alt+1…4`.

### Lista agrupada (opaca)
- Contenedor `card`, radio 12. Filas con relleno 9 / 12 / 9 / 14.
- Separador de 0,5 px en `sep`, con sangría de 14 a la izquierda. Sin bordes externos.
- Fila de producto: nombre (13/500), detalle "código · precio" (12, `lab2`), chip de stock y acciones de fila (botón `+` o cápsulas compactas de acción).

### Ticket de venta (opaco)
- Tarjeta con título 15/600, líneas "cantidad × producto" y subtotales, y total (22/600) separado por una línea de 0,5 px.
- *Nota de alcance (`VA-1`):* Nexo no es un sistema contable ni de gestión financiera; cualquier línea de impuestos mostrada en maquetas (como IVA 19 %) es únicamente un dato de ejemplo visual y no fija reglas fiscales.
- Estado vacío: "Aún no hay productos. Agrega uno de la lista."
- Moneda: pesos colombianos, formato `es-CO` sin decimales.

### Botones
| Tipo | Fondo | Texto | Uso |
|---|---|---|---|
| Con color | Acento | Blanco | Una acción principal por barra |
| Neutro | `fill` | `lab` | Acciones secundarias |
| Cristal | Vidrio regular | `lab` | Acciones auxiliares sobre barras de vidrio |
| Acción en fila | `fill` o acento al 16 % | `lab` o `accent` | Acciones compactas en listas (ej. `Devolver`, `A venta`, `+1 Ingreso`) |
| Botón "+" | `fill`, círculo de 32 | `lab` | Agregar a la venta |

Todos: cápsula, peso 500. Presionado: escala 0,94 y brillo 90 %. Los botones dicen qué hacen ("Cobrar venta") y el registro posterior repite el verbo ("Venta cobrada"). No se define botón de eliminar en el núcleo (`VA-1`: todo se trata como escritura).

### Chips de stock y estado
Cápsula, 12/500, relleno 2 / 9. Confirmado (éxito), Agotado / Error (error), "Quedan N" (advertencia, 5 o menos), "N en stock" (neutro).

### Paleta de comandos (vidrio)
- Se abre con `Ctrl+K`. Tarjeta de vidrio de radio 20, ancho 500, centrada a 14 % de la altura.
- Campo de texto sin borde (16 px) y, debajo, un grupo **opaco anidado** con las acciones. Una sola paleta a la vez.
- Fila seleccionada: fondo de selección. Flechas para moverse, Enter para ejecutar, Esc para cerrar.

### Sección de Notificaciones (REQ-3) y aviso flotante
- **Sección de Notificaciones (mecanismo principal):** Centraliza confirmaciones y errores de la cola de escritura (`ADR-1`) sin interrumpir al operador con alertas emergentes.
  - **Confirmaciones:** Se acumulan de forma silenciosa incrementando el *badge* de la barra lateral en tono discreto (acento al 18 %).
  - **Errores:** Se registran en la misma sección y cambian el *badge* a estado de error (`rgba(255,59,48,.20)` / texto error) para advertir al usuario sin bloquear su flujo.
  - La vista de Notificaciones usa lista agrupada opaca con filtro segmentado (*Todas* / *Errores*).
- **Aviso flotante (vidrio, uso puntual):** Cápsula centrada abajo, 13/500, entra con resorte en 300 ms y se oculta a los 2,4 s (`role="status"` / `Accessible.AlertMessage`). Reservado para retroalimentación inmediata de interfaz (ej. falta de stock al pulsar `+`), no como reemplazo de `REQ-3`.

## 7. Movimiento

| Uso | Curva | Duración |
|---|---|---|
| Estados presionado y hover | `cubic-bezier(.22, 1, .36, 1)` | 150 ms |
| Piloto del segmentado, aviso | `cubic-bezier(.32, .72, 0, 1)` (resorte) | 300 ms |
| Cambio de tema | Lineal | 200 ms |

Ninguna curva es especificación oficial de Apple; son valores elegidos. El movimiento es breve, cancelable y responde a una acción. Con **Reducir movimiento** se eliminan las transiciones; nunca se anima la entrada o salida de un desenfoque.

## 8. Accesibilidad

- **Contraste:** 4,5:1 para texto hasta 17 px y 3:1 para texto grande o en negrita. Verifica el texto sobre vidrio con fondos claros y oscuros: el tinte debe sostenerlo.
- **Foco visible:** anillo de 2 px en acento, separado 2 px, en toda fila, pestaña y botón.
- **Objetivos táctiles:** 32 px como mínimo en escritorio (el botón "+" está en ese límite). En pantalla táctil, 44 px.
- **Teclado:** todo es alcanzable. Flechas ← → entre segmentos, Enter y Espacio activan.
- **Lector de pantalla:** `Accessible.name` y `Accessible.role` en cada control personalizado.
- **Acciones irreversibles (extensibilidad):** En el núcleo de Nexo no existe eliminación (`VA-1`). Si un módulo o extensión futura introduce una acción destructiva o irreversible, debe usar estilo de error, nunca neutro.

## 9. Atajos de teclado

| Atajo | Acción |
|---|---|
| `Ctrl+1` / `Ctrl+2` / `Ctrl+3` | Ir a Ventas, Inventario o Facturación |
| `Ctrl+4` | Ir a Notificaciones (REQ-3) |
| `Ctrl+5` | Ir a Extensiones (REQ-5) |
| `Ctrl+,` | Ir a Configuración (REQ-4) |
| `Alt+1…4` | Cambiar de pestaña en el módulo activo |
| `Ctrl+K` | Abrir la paleta de comandos |
| `Ctrl+B` | Contraer o expandir la barra lateral (QML) |

## 10. Equivalencias para QML

| Diseño | Implementación |
|---|---|
| Tokens de color | Propiedades del `ApplicationWindow` o un `pragma Singleton` (`Theme.qml`), con `Behavior` de 200 ms |
| Acento derivado | `Qt.darker`, `Qt.lighter` (aprox.), `Qt.alpha`, `Qt.tint` |
| Desenfoque del fondo | `ShaderEffectSource` del contenido + `MultiEffect` (`blurEnabled`, `blurMax: 48`, `saturation`), con máscara redondeada |
| Aro de luz | `Shape` con `strokeGradient: LinearGradient` de 4 paradas |
| Brillo superior | `Rectangle` de 1 px con degradado en el borde superior |
| Sombra | `MultiEffect { shadowEnabled: true }`; úsala solo en elementos de vidrio |
| Separador de 0,5 px | `Rectangle { height: 1 / Screen.devicePixelRatio }` |
| Reducir transparencia | Propiedad `transparencia` propia y un ajuste visible en la app |
| Radio por esquina | `topLeftRadius` y similares (Qt 6.7+) |
| Piloto del segmentado | `Behavior on x` con `SpringAnimation` |
| Contenido bajo la barra | La barra va encima del `Flickable`; el contenido lleva `topMargin` de 76 |
| Refracción real | `ShaderEffect` con GLSL compilado con `qsb` (trabajo alto; opcional) |

**Rendimiento:** cada superficie de vidrio captura el contenido a una textura. Limítalas a la barra lateral, la barra superior y los menús emergentes, y desactiva `live` en los menús cuando estén cerrados.

## 11. Lo que este sistema no define

- **Refracción real.** El kit muestra desenfoque, aro y brillo; la curvatura del texto en el borde del vidrio requiere `refraction.js` en la web o un shader en QML.
- **Escala de espaciado y radios concéntricos.** El estilo de referencia no publica fórmulas; los valores de arriba son convenciones propias.
- **Curvas y duraciones de movimiento**, ver sección 7.
- **Valores de color del sistema.** Apple indica que pueden cambiar entre versiones; trátalos como anclas, no como dogma.

## 12. Lista de verificación

- [ ] ¿Hay vidrio en alguna tarjeta, lista o ticket? Quitarlo.
- [ ] ¿Más de un elemento con color en alguna barra?
- [ ] ¿Etiquetas en mayúsculas con espaciado? Pasar a frase normal.
- [ ] ¿Separadores de 1 px sólidos donde van de 0,5 px?
- [ ] ¿Algún peso por debajo de 400 o texto menor de 11 px?
- [ ] ¿El contenido pasa por debajo de la barra superior o se corta contra ella?
- [ ] ¿Filas de un mismo grupo en desacuerdo sobre llevar ícono?
- [ ] ¿Las confirmaciones de cola van a Notificaciones (`REQ-3`) sin bloquear con alertas emergentes y los errores destacan el contador?
- [ ] ¿Todo control tiene estado al presionar y foco visible?
- [ ] ¿Funciona con Reducir transparencia y Reducir movimiento?
- [ ] ¿El modo oscuro distingue base y elevado, sin negro puro?
- [ ] ¿Contraste de 4,5:1 sobre el vidrio en fondos claros y oscuros?
