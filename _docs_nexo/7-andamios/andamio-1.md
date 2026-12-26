---
tipo: andamio
id: andamio-1
descripcion: Sistema visual del tema Liquid Glass
version: 0.1
---

# Sistema visual — Liquid Glass

Guía conceptual de diseño basada en el estilo Liquid Glass (principios inspirados en las Human Interface Guidelines de Apple). Describe el aspecto visual, el material, la tipografía, la forma y el comportamiento de los componentes para que cualquier producto pueda aplicar el sistema sin depender de una tecnología concreta.

[VER PROTOTIPO VISUAL](./artefactos/prototipo-thema.html)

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

### 2.3 Estados

| Estado | Fondo | Texto (claro) | Texto (oscuro) |
|---|---|---|---|
| Confirmación / éxito | `rgba(36,138,61,.15)` | `#248a3d` | `#30d158` |
| Advertencia | `rgba(255,159,10,.20)` | `#a05a00` | `#ffb340` |
| Error | `rgba(255,59,48,.16)` | `#c9261c` | `#ff6961` |
| Neutro | `fill` | `lab2` | `lab2` |

## 3. Tipografía

- **Familia:** `-apple-system, BlinkMacSystemFont, "SF Pro Text", Inter, "Segoe UI", Roboto, sans-serif`. Usar la fuente del sistema como principal y una sans-serif legible como respaldo.
- **Pesos permitidos:** 400, 500, 600. Nada de pesos finos o ligeros.
- **Mayúsculas:** frases con mayúscula inicial. No usar etiquetas en mayúsculas sostenidas con espaciado.
- **Mínimo legible:** 11 px (incluso al ajustar la escala de tamaño de fuente, que puede soportar hasta 18–20 px de fuente base accesible con contenedores elásticos que crecen sin truncar opciones).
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

1. El motor no soporta el desenfoque de fondo o su equivalente.
2. El usuario activa **Reducir transparencia** o ajusta el nivel de transparencia al mínimo.
3. Preferencia del sistema equivalente, donde exista.

## 6. Componentes

### Barra lateral (vidrio)
- Identidad: logo de 28 × 28 (radio 8, fondo acento, inicial blanca) + nombre en 17/600.
- Filas de 10 de radio con ícono de 18 px (trazo 1,7), título 13/500 y subtítulo 11 en `lab2`. **Todas las filas llevan ícono**: si una lo tiene, todas lo tienen.
- Módulos principales arriba y secciones transversales ancladas en la parte inferior, con contador (*badge*) de elementos no leídos.
- Fila activa: fondo de selección (acento al 16 %), ícono en acento. Sin chevrones.
- Hover: `fill`. Presionado: escala 0,97.

### Barra superior (vidrio)
- Izquierda: título del módulo (15/600). Centro: control segmentado. Derecha: acción principal.
- **La acción principal es el único elemento con color:** fondo acento, texto blanco. Deshabilitada (40 % de opacidad) si no aplica.

### Control segmentado
- Pista `fill` en cápsula, padding 2. Segmentos de ancho igual.
- Piloto de color `card` con sombra `0 1px 3px rgba(0,0,0,.2)`, que se desliza entre segmentos. Texto activo `lab` 500, inactivo `lab2`.
- Máximo 7 segmentos.

### Lista agrupada (opaca)
- Contenedor `card`, radio 12. Filas con relleno 9 / 12 / 9 / 14.
- Separador de 0,5 px en `sep`, con sangría de 14 a la izquierda. Sin bordes externos.
- Fila de ítem: nombre (13/500), detalle (12, `lab2`), chip de estado y acciones de fila (botón `+` o cápsulas compactas de acción).

### Tarjeta de resumen / ticket (opaco)
- Tarjeta con título 15/600, líneas de detalle y total (22/600) separado por una línea de 0,5 px.
- Estado vacío con texto guía.
- Cifras tabulares y formato local.

### Botones
| Tipo | Fondo | Texto | Uso |
|---|---|---|---|
| Con color | Acento | Blanco | Una acción principal por barra |
| Neutro | `fill` | `lab` | Acciones secundarias |
| Cristal | Vidrio regular | `lab` | Acciones auxiliares sobre barras de vidrio |
| Acción en fila | `fill` o acento al 16 % | `lab` o `accent` | Acciones compactas en listas |
| Botón "+" | `fill`, círculo de 32 | `lab` | Agregar ítem |

Todos: cápsula, peso 500. Presionado: escala 0,94 y brillo 90 %. Los botones dicen qué hacen y el registro posterior repite el verbo. No se define botón de eliminar: todo se trata como escritura.

### Chips de estado
Cápsula, 12/500, relleno 2 / 9. Confirmado (éxito), Error (error), Advertencia (advertencia), Neutro (neutro).

### Paleta de comandos (vidrio)
- Tarjeta de vidrio de radio 20, ancho 500, centrada a 14 % de la altura.
- Campo de texto sin borde (16 px) y, debajo, un grupo **opaco anidado** con las acciones. Una sola paleta a la vez.
- Fila seleccionada: fondo de selección. Flechas para moverse, Enter para ejecutar, Esc para cerrar.

### Aviso flotante (vidrio, uso puntual)
- Cápsula centrada abajo, 13/500, entra con resorte en 300 ms y se oculta a los 2,4 s.
- Reservado para retroalimentación inmediata de interfaz, no como mecanismo principal de notificaciones.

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
- **Objetivos táctiles:** 32 px como mínimo en escritorio. En pantalla táctil, 44 px.
- **Teclado:** todo es alcanzable. Flechas ← → entre segmentos, Enter y Espacio activan.
- **Lector de pantalla:** nombre y rol accesibles en cada control personalizado.
- **Acciones irreversibles (extensibilidad):** si un módulo o extensión futura introduce una acción destructiva o irreversible, debe usar estilo de error, nunca neutro.

## 9. Lo que este sistema no define

- **Refracción real.** El kit muestra desenfoque, aro y brillo; la curvatura del texto en el borde del vidrio requiere shader o técnica equivalente.
- **Escala de espaciado y radios concéntricos.** El estilo de referencia no publica fórmulas; los valores de arriba son convenciones propias.
- **Curvas y duraciones de movimiento**, ver sección 7.
- **Valores de color del sistema.** Apple indica que pueden cambiar entre versiones; trátalos como anclas, no como dogma.

## 10. Lista de verificación

- [ ] ¿Hay vidrio en alguna tarjeta, lista o ticket? Quitarlo.
- [ ] ¿Más de un elemento con color en alguna barra?
- [ ] ¿Etiquetas en mayúsculas con espaciado? Pasar a frase normal.
- [ ] ¿Separadores de 1 px sólidos donde van de 0,5 px?
- [ ] ¿Algún peso por debajo de 400 o texto menor de 11 px?
- [ ] ¿El contenido pasa por debajo de la barra superior o se corta contra ella?
- [ ] ¿Filas de un mismo grupo en desacuerdo sobre llevar ícono?
- [ ] ¿Todo control tiene estado al presionar y foco visible?
- [ ] ¿Funciona con Reducir transparencia y Reducir movimiento?
- [ ] ¿El modo oscuro distingue base y elevado, sin negro puro?
- [ ] ¿Contraste de 4,5:1 sobre el vidrio en fondos claros y oscuros?
