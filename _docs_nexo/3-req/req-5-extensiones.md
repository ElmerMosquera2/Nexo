---
tipo: "req"
id: "REQ-5"
version: 0.3
framer: "framer-0"
dominio: "dominio-5"
adr: "adr-2"
descripcion: "Sección de Extensiones para gestionar módulos extensibles y extensiones obligatorias (como Facturación)"
estado: "borrador"
---

# REQ-5: Sección de Extensiones

## Contexto y objetivo

La visión del producto ([VA-1](../1-producto/va.md)) establece que Nexo parte de una base operativa simplificada sobre la cual se aplican unidades o módulos extensibles, bajo un enfoque similar al sistema de extensiones de VS Code o los plugins de Obsidian. Asimismo, `ADR-2` desacopla el núcleo en tres capas para permitir registrar futuros módulos sin alterar la cola de escritura ni la base operativa.

Este requerimiento define la **Sección de Extensiones** como punto central para descubrir, inspeccionar, habilitar y deshabilitar extensiones dentro de la aplicación.

## Alcance

- **Capas afectadas:** Puente Qt/QML (`ExtensionesModel` / gestor de registro de extensiones) y Vistas QML (`ADR-2`).
- **Aislamiento de persistencia (`ADR-1`):** Ninguna extensión puede escribir directamente en `nexo.db`; toda operación de escritura debe encolarse por `ColaOperaciones` y reportar resultados mediante `REQ-3`.
- **Sin eliminación destructiva de datos (`VA-1`):** Desactivar una extensión oculta o suspende su funcionalidad en la sesión sin borrar registros históricos de SQLite.

## Requisitos funcionales

1. **Catálogo y modelo de extensión:**
   - Cada extensión registrada expone metadatos mínimos:
     - `id`: identificador único (ej. `nexo.facturacion`, `nexo.exportar-csv`).
     - `nombre`: nombre visible.
     - `version`: versión semántica (ej. `0.1.0`).
     - `descripcion`: resumen funcional breve.
     - `categoria`: clasificación (ej. `Comercial`, `Reportes`, `Integraciones`, `Productividad`).
     - `autor`: origen o mantenedor (ej. `Nexo Core`, `Comunidad`).
     - `activa`: estado booleano (habilitada / deshabilitada).
     - `esIntegrada`: indica si forma parte de los módulos integrados del núcleo.
     - `obligatoria`: indica si la extensión es obligatoria (activa permanentemente, ej. **Facturación** `nexo.facturacion`).
2. **Navegación y filtros (submenú superior):**
   - **Instaladas:** Lista las extensiones disponibles en el entorno local (incluyendo **Facturación** como extensión obligatoria activa) con su estado, versión y control para activar o desactivar cuando no sea obligatoria.
   - **Activas:** Filtra únicamente las extensiones habilitadas actualmente.
   - **Explorar:** Muestra extensiones/módulos planeados para el ecosistema de Nexo (por ejemplo, *Exportación CSV*), con búsqueda por nombre o descripción.
3. **Gestión segura y retroalimentación:**
   - Activar o desactivar una extensión actualiza su estado inmediatamente, persiste la preferencia y registra un evento informativo en la **Sección de Notificaciones (`REQ-3`)**.
   - Se permite buscar extensiones por nombre, ID o descripción desde un campo de búsqueda en la vista.

## Criterios de aceptación

- La sección **Extensiones** es accesible desde la barra lateral y mediante el atajo `Ctrl+4`.
- Permite listar extensiones con nombre, versión, categoría, descripción y estado (`Activa` / `Desactivada`).
- Permite filtrar entre *Instaladas*, *Activas* y *Explorar*, así como buscar por texto.
- Activar o desactivar una extensión actualiza el estado en tiempo real, persiste entre sesiones y notifica el cambio en `REQ-3` sin banners invasivos ni borrado de datos en SQLite.
