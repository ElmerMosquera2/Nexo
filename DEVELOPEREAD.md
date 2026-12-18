# Nexo — Guía para Desarrolladores

Guía técnica de arquitectura, compilación, pruebas y convenciones para contribuir en **Nexo**.

## Stack y requisitos

- **Lenguaje:** C++20
- **UI:** Qt 6.10+ (`Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickEffects`, `Qt6::Shapes`, `Qt6::PrintSupport`, `Qt6::Test`)
- **Persistencia:** SQLite 3 (`libsqlite3`)
- **Build:** CMake 3.16+ y Ninja

## Arquitectura (3 capas desacopladas — `ADR-1` y `ADR-2`)

```text
src_nexo/
├── core/        # Núcleo C++ puro sin dependencias de Qt
│   ├── entities/       # TiposOperacion.hpp (entidades y std::variant de comandos)
│   ├── persistence/    # Declaraciones mínimas de SQLite 3
│   ├── ColaOperaciones.*     # Único escritor autorizado (hilo dedicado, WAL + FULL + FK)
│   ├── RegistroOperaciones.* # Secuencias con prefijo semántico e historial general
│   ├── ModuloVentas.*        # Búsqueda, ventas, devoluciones, consultas y documentos imprimibles
│   ├── ModuloInventario.*    # Catálogo, ingresos y actualizaciones
│   └── ModuloFacturacion.*   # Emisión sobre ventas, completado posterior y anulaciones
├── bridge/      # Adaptadores Qt (QObject / QAbstractListModel)
│   ├── ProductosModel.*
│   ├── OperacionesModel.*
│   ├── FacturasModel.*
│   ├── NotificacionesModel.* # REQ-3 en memoria (sin SQLite)
│   ├── ExtensionesModel.*    # REQ-5 catálogo y estados de extensiones
│   ├── VentasController.*
│   ├── InventarioController.*
│   ├── FacturacionController.*
│   ├── ConfiguracionController.* # QSettings (tema, acento, escalaFuente, transparencia, comercio)
│   └── ImpresionController.*     # Ticket Universal vía QPrinter / QTextDocument (sin drivers propietarios)
├── qml/         # Sistema visual Liquid Glass (desing-software.md) y vistas declarativas
├── tests/       # Pruebas unitarias (test_core y test_bridge)
├── Main.qml
├── main.cpp
└── CMakeLists.txt
```

### Reglas de arquitectura clave

1. **Escritura única (`ADR-1`):** Ningún módulo, controlador ni extensión escribe directamente en `nexo.db`. Toda escritura pasa por `ColaOperaciones` en transacciones serializadas con `PRAGMA journal_mode = WAL`, `PRAGMA synchronous = FULL` y `PRAGMA foreign_keys = ON`.
2. **Sin eliminación (`VA-1`):** No existen operaciones `DELETE` sobre datos operativos; todo se modela como escritura (ej. `ANULACION-N` para facturas).
3. **Retroalimentación no invasiva (`REQ-3`):** Confirmaciones y errores se enrutan a `NotificacionesModel` en memoria sin banners que desplacen el contenido.
4. **Impresión complementaria:** `ImpresionController` delega en el spooler del sistema operativo (`QPrinter`), sin acoplar comandos propietarios de modelos de impresora.
5. **Tipografía reactiva:** Usar siempre los tokens `Theme.fs11…Theme.fs26` (propiedades reactivas) y contenedores elásticos basados en `implicitHeight` / `implicitWidth` para garantizar legibilidad hasta `18 px–21 px`.

## Compilación y ejecución

Desde la raíz del repositorio:

```bash
# Configurar y compilar
cmake -S src_nexo -B build -G Ninja
cmake --build build

# Ejecutar la aplicación
./build/appnexo
```

## Pruebas unitarias y verificación

```bash
# Ejecutar suite completa (test_core y test_bridge)
ctest --test-dir build --output-on-failure

# Prueba rápida de carga QML en entorno sin servidor gráfico
QT_QPA_PLATFORM=offscreen timeout 2s ./build/appnexo
```

## Documentación técnica y versionado

Toda la documentación viva se mantiene en `_docs_nexo/`:

- **ADRs:** [`_docs_nexo/4-adr/adr-1.md`](_docs_nexo/4-adr/adr-1.md) (persistencia) y [`_docs_nexo/4-adr/adr-2.md`](_docs_nexo/4-adr/adr-2.md) (arquitectura C++/QML).
- **Framers:** [`_docs_nexo/2-framers/`](_docs_nexo/2-framers/) (`framer-0` a `framer-3`).
- **Requisitos:** [`_docs_nexo/3-req/`](_docs_nexo/3-req/) (`REQ-3`, `REQ-4`, `REQ-5`).
- **Sistema visual:** [`desing-software.md`](dominio-2-desing-software.md).
- **Regla de versionado:** Cada modificación posterior a un commit en archivos de documentación debe incrementar el campo `version` en su encabezado YAML.
- **Doxygen:** Los encabezados de `src_nexo/core/`, `src_nexo/bridge/` y `src_nexo/main.cpp` están anotados con etiquetas Doxygen (`@file`, `@class`, `@brief`, `@param`, `@return`).

## Automatización (GitHub Actions)

La carpeta [`.github/workflows/`](.github/workflows/) está preparada para alojar los futuros flujos de CI/CD (compilación con Qt 6, ejecución de `ctest` en modo `offscreen` y empaquetado de releases).
