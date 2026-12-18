---
tipo: "dominio"
id: "dominio-5"
version: 0.2
descripcion: "Dominio de Extensiones: arquitectura modular y ciclo de vida de complementos (incluidas extensiones obligatorias) sobre el núcleo de Nexo"
estado: "delimitacion" # activo
---

# Extensiones

## Qué es

Dominio que define cómo Nexo amplía sus capacidades mediante unidades modulares desacopladas sobre la base operativa de Ventas e Inventario (`VA-1`), siguiendo un enfoque inspirado en el sistema de extensiones de VS Code y los plugins de Obsidian.

El núcleo de Nexo se mantiene ligero y estable, mientras que funcionalidades especializadas (como la futura extensión de **Facturación** `dominio-3`, reportes avanzados o integraciones externas) se incorporan como extensiones independientes.

## Principios y restricciones

- **Aislamiento de persistencia (`ADR-1`):** Ninguna extensión puede abrir ni escribir directamente sobre `nexo.db`. Toda operación persistente se encola exclusivamente a través de `ColaOperaciones` mediante comandos registrados.
- **Sin eliminación destructiva (`VA-1`):** Desactivar o retirar una extensión suspende su interfaz y comportamiento en la sesión, pero **nunca** borra tablas ni registros históricos de operaciones.
- **Retroalimentación no invasiva (`REQ-3`):** Los eventos, confirmaciones y errores generados por una extensión se reportan en la **Sección de Notificaciones** indicando el nombre de la extensión o módulo origen.
- **Integración con el sistema visual (`dominio-2` y `dominio-4`):** Toda vista aportada por una extensión debe respetar los tokens de `Theme`, el modo claro/oscuro, el tamaño de fuente configurado (incluyendo accesibilidad a 18 px+) y las preferencias de *Reducir transparencia* y *Reducir movimiento*.

## Modelo de una extensión

Cada extensión declara un manifiesto mínimo con:

- `id`: identificador único en formato `espacio.nombre` (ej. `nexo.paleta-comandos`, `nexo.facturacion`).
- `nombre`: nombre legible para el operador.
- `version`: versión semántica (ej. `0.1.0`).
- `descripcion`: resumen claro de su propósito.
- `categoria`: `Comercial`, `Reportes`, `Integraciones` o `Productividad`.
- `autor`: mantenedor (`Nexo Core`, `Nexo`, terceros).
- `estado`: ciclo de vida actual.

## Ciclo de vida

1. **Obligatoria (Activa permanente):** Extensión integrada de forma obligatoria en la operación comercial (por ejemplo, **Facturación** `nexo.facturacion` `dominio-3`): se instala y activa por defecto y no puede desactivarse.
2. **Propuesta / Próximamente:** Visible únicamente en la pestaña *Explorar* como referencia del ecosistema (por ejemplo, *Exportación CSV*).
3. **Instalada (Desactivada):** Disponible localmente pero sin cargar sus vistas ni atajos en la sesión.
4. **Activa:** Habilitada en la sesión actual; su preferencia persiste entre reinicios y su estado puede alternarse en cualquier momento sin perder datos.

## Qué no cubre "libertades"

- No incluye en esta versión tienda remota, descarga automática de binarios externos ni ejecución de código no verificado de terceros.
