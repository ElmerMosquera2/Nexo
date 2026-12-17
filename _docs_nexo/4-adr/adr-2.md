---
tipo: "adr"
id: "adr-2"
version: 0.1
dominio: "dominio-1"
descripcion: "Estructura y diseño del código C++/QML | Arquitectura en 3 capas con composición, modelos Qt y cola de comandos"
fecha: "2026-12-17"
estado: "cerrada"
---
# ADR-2: Estructura y diseño del código (C++ / QML)

## Contexto

¿Cómo organizar los componentes principales y complementarios del sistema en C++ y QML?

¿Cómo establecer responsabilidades claras respetando la cola de escritura definida en ADR-1 y preparando el sistema para módulos extensibles?

¿Qué convenciones de nombres y estructuras de datos dinámicas se adoptarán para mantener consistencia entre el núcleo C++ y la interfaz QML?

## Decisión

```plantuml
@startuml
skinparam classAttributeIconSize 0
skinparam linetype ortho

package "Entidades y Comandos (C++)" {
  enum TipoOperacion {
    Venta
    Devolucion
    Consulta
    Ingreso
    Actualizacion
  }

  struct Producto {
    + idTabla : int
    + idProducto : std::optional<std::string>
    + descripcion : std::string
    + marca : std::string
    + peso : double
    + precio : double
  }

  struct OperacionBase {
    + idOperacion : std::string
    + tipo : TipoOperacion
    + fecha : std::string
    + hora : std::string
  }

  struct ItemOperacion {
    + idTablaProducto : int
    + cantidad : double
    + precioUnitario : double
  }

  struct OperacionVenta {
    + base : OperacionBase
    + items : std::vector<ItemOperacion>
  }

  struct OperacionDevolucion {
    + base : OperacionBase
    + idVentaOrigen : std::string
    + items : std::vector<ItemOperacion>
  }

  struct OperacionConsulta {
    + base : OperacionBase
    + termino : std::string
    + items : std::vector<ItemOperacion>
  }

  struct OperacionIngreso {
    + base : OperacionBase
    + producto : Producto
  }

  struct OperacionActualizacion {
    + base : OperacionBase
    + producto : Producto
  }

  struct ComandoOperacion <<variant>> {
    + payload : std::variant<OperacionVenta, OperacionDevolucion, OperacionConsulta, OperacionIngreso, OperacionActualizacion>
  }

  OperacionVenta *-- OperacionBase
  OperacionVenta *-- ItemOperacion
  OperacionDevolucion *-- OperacionBase
  OperacionDevolucion *-- ItemOperacion
  OperacionConsulta *-- OperacionBase
  OperacionConsulta *-- ItemOperacion
  OperacionIngreso *-- OperacionBase
  OperacionIngreso *-- Producto
  OperacionActualizacion *-- OperacionBase
  OperacionActualizacion *-- Producto
  ComandoOperacion o-- OperacionVenta
  ComandoOperacion o-- OperacionDevolucion
  ComandoOperacion o-- OperacionConsulta
  ComandoOperacion o-- OperacionIngreso
  ComandoOperacion o-- OperacionActualizacion
}

package "Núcleo y Persistencia (C++)" {
  class ColaOperaciones {
    - cola : std::deque<ComandoOperacion>
    - mutex : std::mutex
    - cv : std::condition_variable
    + encolar(cmd : ComandoOperacion) : void
    - procesarSiguiente() : void
  }

  class RegistroOperaciones {
    + generarId(tipo : TipoOperacion) : std::string
    + listarHistorial() : std::vector<OperacionBase>
  }

  class ModuloVentas {
    + buscarProducto(termino : std::string) : std::vector<Producto>
    + registrarVenta(items : std::vector<ItemOperacion>) : void
    + registrarDevolucion(idVenta : std::string, items : std::vector<ItemOperacion>) : void
    + registrarConsulta(termino : std::string) : void
  }

  class ModuloInventario {
    + listarProductos() : std::vector<Producto>
    + ingresarProducto(producto : Producto) : void
    + actualizarProducto(producto : Producto) : void
  }

  ModuloVentas --> ColaOperaciones : encola escrituras
  ModuloInventario --> ColaOperaciones : encola escrituras
  ColaOperaciones --> RegistroOperaciones : asigna ID y registra
}

package "Puente Qt / QML" {
  class ProductosModel <<QAbstractListModel>> {
    - datos : std::vector<Producto>
    - indicePorId : std::unordered_map<int, size_t>
    + recargar(lista : std::vector<Producto>) : void
  }

  class OperacionesModel <<QAbstractListModel>> {
    - datos : std::vector<OperacionBase>
    + recargar(lista : std::vector<OperacionBase>) : void
  }

  class VentasController <<QObject>> {
    + buscar(termino : QString) : void
    + confirmarVenta() : void
    + confirmarDevolucion(idVenta : QString) : void
    --signals--
    + operacionConfirmada(idOperacion : QString)
    + errorOperacion(mensaje : QString)
  }

  class InventarioController <<QObject>> {
    + ingresar(producto : QVariantMap) : void
    + actualizar(producto : QVariantMap) : void
    --signals--
    + inventarioActualizado()
    + errorOperacion(mensaje : QString)
  }

  VentasController --> ModuloVentas
  VentasController --> ProductosModel
  VentasController --> OperacionesModel
  InventarioController --> ModuloInventario
  InventarioController --> ProductosModel
}
@enduml
```


1. **Arquitectura en tres capas desacopladas:**
   - **Capa de Presentación (QML):** Vistas declarativas responsables únicamente de renderizar estado y capturar eventos de usuario.
   - **Capa Puente / Adaptadores (Qt `QObject`):** Controladores delgados (`VentasController`, `InventarioController`) y modelos reactivos (`QAbstractListModel`) que traducen acciones de QML y exponen datos en memoria sin alojar lógica de negocio.
   - **Capa de Núcleo y Persistencia (C++ puro):** Módulos de negocio (`ModuloVentas`, `ModuloInventario`), generador/consulta de historial (`RegistroOperaciones`) y el único escritor autorizado (`ColaOperaciones` hacia SQLite).
2. **Modelado de operaciones:** Composición sobre una estructura base (`OperacionBase`) despachada mediante `std::variant` hacia la cola de comandos (`ComandoOperacion`), evitando jerarquías de herencia profundas.
3. **Convención de nombres (estándar Qt/QML con vocabulario de dominio en español):**
   - Tipos, clases y estructuras: `PascalCase` (ej. `ModuloVentas`, `OperacionBase`).
   - Métodos, propiedades y atributos: `camelCase` (ej. `idTabla`, `registrarVenta()`).
   - Constantes y enumeraciones: `PascalCase` con `enum class` (ej. `TipoOperacion::Venta`).
4. **Estructuras de datos dinámicas:**
   - Cola de escritura: `std::deque<ComandoOperacion>` sincronizada con `std::mutex` y `std::condition_variable`.
   - Detalle de productos por operación: `std::vector<ItemOperacion>`.
   - Caché de inventario para modelos QML: `std::vector<Producto>` con índice auxiliar `std::unordered_map<int, size_t>` (`idTabla` → índice).
   - Despacho de operaciones: `std::variant<OperacionVenta, OperacionDevolucion, OperacionConsulta, OperacionIngreso, OperacionActualizacion>`.

## Implicaciones ("buenas" y "malas")

- Aísla por completo la lógica de negocio y las estructuras de datos respecto al ciclo de vida de Qt/QML, facilitando pruebas unitarias en C++ puro.
- Garantiza por diseño que ningún módulo ni vista pueda escribir directamente en SQLite, reforzando ADR-1.
- La convención `PascalCase`/`camelCase` elimina fricciones de nombrado entre C++ y las propiedades reactivas de QML.
- Permite agregar futuros módulos (plugins) registrando nuevos controladores y variantes de comando sin alterar la cola ni la base operativa.
- Exige mantener adaptadores (`Controller` y `Model`) para traducir entre estructuras C++ y tipos compatibles con QML.
- Requiere sincronizar la caché de los `QAbstractListModel` únicamente tras recibir la confirmación de `COMMIT` desde `ColaOperaciones`.

## Alternativas consideradas

- **Lógica de negocio directamente dentro de controladores `QObject`:** Descartada por acoplar el dominio a Qt y dificultar la extensibilidad modular.
- **Jerarquía clásica de herencia para operaciones (`Operacion` virtual):** Descartada por introducir complejidad innecesaria y gestión dinámica de punteros para entidades que son principalmente registros de datos.
- **Convención `snake_case` en C++ mezclada con `camelCase` en QML:** Descartada para evitar inconsistencias visuales y traducciones manuales de nombres en la frontera `Q_PROPERTY`.