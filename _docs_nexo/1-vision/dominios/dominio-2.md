---
tipo: dominio
id: dominio-2
version: 0.2
descripcion: Delimita la configuración visual y estructural del espacio de trabajo.
estado: delimitacion
---

## Reglas y restricciones

### Modelo de configuración

- La configuración se organiza en tres ámbitos independientes: tema, layout y espacio de trabajo.

- El producto debe disponer de una configuración predeterminada y permitir su restauración.

- La personalización se realiza sobre las propiedades y componentes dispuestos por el producto, sin requerir modificaciones de su código fuente.

- La configuración no modifica las reglas de funcionamiento del negocio.


### Tema

La personalización visual comprende:

- Colores, acentos y estados visuales.

- Familias, tamaños y pesos tipográficos.

- Formas, radios y espaciado.

- Materiales, transparencias y sombras.

- Efectos visuales y movimiento.


Los componentes visuales deben adaptarse al tema activo mediante propiedades visuales compartidas.

### Layout

La personalización estructural comprende:

- Posición y distribución de componentes.

- Dimensiones y proporciones.

- Visibilidad de componentes.

- Organización de paneles y áreas de trabajo.


La reorganización debe preservar el acceso a las capacidades necesarias para realizar las operaciones disponibles.

### Espacio de trabajo

La configuración funcional del espacio de trabajo comprende:

- Organización de los módulos disponibles.

- Disposición de accesos y herramientas.

- Incorporación de capacidades proporcionadas por extensiones.

- Selección de los componentes que conforman cada espacio de operación.


La organización del espacio de trabajo no modifica la disponibilidad funcional ni los permisos de operación establecidos por el sistema.

## Qué es

Delimita el modelo mediante el cual puede personalizarse la interfaz del producto:

- **Tema:** determina cómo se representan los componentes.

- **Layout:** determina cómo se distribuyen los componentes.

- **Espacio de trabajo:** determina qué capacidades y componentes conforman el entorno de operación.


La materialización de estos ámbitos puede realizarse progresivamente.

## Qué no cubre

No determina estilos visuales, tecnologías, formatos de configuración, mecanismos de composición ni herramientas de edición.

Tampoco establece las propiedades configurables de cada componente particular. Estas se delimitan durante su materialización.
