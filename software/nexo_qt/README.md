# Nexo · Qt

Se necesita CMake, Qt 6.10 o posterior con Quick, Quick Controls, Quick Effects, Sql y PrintSupport, y el controlador QSQLITE. Desde este directorio, en Linux con un generador de configuración única, ejecuta

```sh
cmake -S . -B build/local
cmake --build build/local --parallel 4
ctest --test-dir build/local --output-on-failure
./build/local/appnexo
```

## Primera operación

1. En Ventas, usa Registro rápido e indica descripción y precio. El alta se guarda inmediatamente y agrega una unidad al ticket.
2. Ajusta la cantidad con los botones del ticket. Al cobrar, confirma el efectivo recibido. Cancelar una venta conserva el alta del producto y registra la cancelación sin mover existencias.
3. En Inventario, selecciona el producto y usa Ajustar existencias para indicar el saldo físico actual. Cada producto recibe un ID interno automático. El código de barras es opcional y debe ser único si se indica. Puedes añadirlo o quitarlo con Modificar. Las entradas y salidas expresan cantidades relativas.
4. En Ventas, abre Consultar y selecciona la venta. Gestionar permite devolver una unidad o sustituirla por otra. Confirma la diferencia indicada al intercambiar el efectivo. La lista muestra el total original y el detalle muestra el neto.

## Datos y límites

El precio se expresa en pesos colombianos enteros. Las ventas y los cambios pueden dejar saldos negativos. La salida manual exige saldo suficiente. Desactivar retira un producto de la venta y conserva el código y su historial.

El archivo operativo es `nexo.sqlite` en `QStandardPaths::AppDataLocation`. En Linux la ubicación predeterminada es `~/.local/share/Nexo/Nexo/`. SQLite puede mantener archivos auxiliares WAL y SHM durante la operación. Cierra la aplicación antes de copiar la base. Las preferencias se guardan con QSettings. El ticket sin confirmar reside en memoria.

## Organización

- `Main.qml` compone el espacio de trabajo y contiene el menú y las preferencias compartidas.
- `ui/` contiene los controles comunes. `ventas/`, `inventario/` y `espacio/` contienen las vistas. CMake agrupa los componentes en un módulo QML con nombres únicos.
- `pos/Store.cpp` mantiene la conexión y encola las operaciones en el hilo de Qt. `pos/Inventory.cpp` y `pos/Sales.cpp` aplican los cambios de cada dominio dentro de la transacción.
- `tests/check.cpp` ejercita la interfaz y los datos con una base temporal. En Linux se pueden guardar capturas de las seis pantallas ejecutando `QT_QPA_PLATFORM=offscreen ./build/local/check_pos /tmp/nexo-`.

## Impresión de tickets

En Gestión de extensiones elige el formato y pulsa **Autorizar y activar** para permitir la lectura del ticket y el uso de la impresora. En Ventas → Consultar abre una venta, devolución o cambio y pulsa **Imprimir**. Selecciona una impresora compatible en el diálogo del sistema. Desactivar la extensión oculta el botón y conserva el formato.

- Térmica de 58 y 80 mm usa líneas compactas y una longitud calculada según el contenido. El controlador debe admitir tamaños personalizados.
- Media A4 usa papel A5 vertical (148 × 210 mm). A4 usa la hoja completa (210 × 297 mm). Ambos formatos muestran una tabla.

El manifiesto integrado en `extensiones/impresion/extension.json` declara el botón, la acción, los permisos y las cuatro plantillas. Cada plantilla indica el papel, el margen en milímetros, la fuente en puntos y la distribución del detalle. Los cambios al recurso requieren recompilar. Esta primera implementación valida el contrato específico de impresión. La autorización se guarda con QSettings para el usuario del sistema.

La prueba `check_pos` utiliza una base temporal. Si recibe un prefijo para capturas también guarda ejemplos PDF de los cuatro formatos para ventas, devoluciones y cambios.
