---
tipo: "req"
id: "REQ-4"
version: 0.3
framer: "framer-0"
dominio: "dominio-4"
adr: "adr-2"
descripcion: "Sección de Configuración (unidad de identidad): tamaño de fuente accesible (18 px+), transparencia, apariencia, comercio y sistema"
estado: "borrador"
---

# REQ-4: Sección de Configuración

## Contexto y objetivo

Nexo incorpora ajustes visuales y de accesibilidad definidos en `dominio-2` ([Especificaciones de diseño](dominio-2-desing-software.md)) —tema claro/oscuro/sistema, presets de color de acento, **Reducir transparencia** y **Reducir movimiento**—, además de parámetros generales del comercio y diagnóstico básico de la base de datos SQLite (`ADR-1`).

Este requerimiento define una **Sección de Configuración** dedicada, accesible desde la navegación lateral (`Ctrl+,`), que centraliza todas las preferencias del usuario y del entorno operativo.

## Alcance

- **Capas afectadas:** Puente Qt/QML (`ConfiguracionController` / preferencias locales) y Vistas QML (`ADR-2`).
- **Separación de persistencia:**
  - Preferencias locales de interfaz (tema, acento, reducir transparencia, reducir movimiento, estado de barra lateral) se persisten localmente fuera del esquema operativo (ej. `QSettings`).
  - Datos del comercio para encabezados de facturación (nombre/razón social, NIT/documento, dirección, teléfono, pie de factura) se gestionan de forma persistente sin permitir escrituras directas fuera de la arquitectura definida en `ADR-1`.

## Requisitos funcionales

1. **Navegación y organización por pestañas (submenú superior):**
   - **Apariencia:** Selector de tema (*Sistema* / *Claro* / *Oscuro*), selector de los 5 presets de color de acento (*Azul*, *Verde*, *Naranja*, *Rosa*, *Violeta*), control para **cambiar el tamaño de la fuente** (escala tipográfica global), control para **aumentar o reducir la transparencia** del material Liquid Glass, e interruptores visibles para **Reducir transparencia** (opaco total) y **Reducir movimiento**.
   - **Comercio:** Formulario para configurar los datos del establecimiento que acompañan las facturas (razón social, NIT/identificación, dirección, teléfono y nota al pie).
   - **Sistema:** Vista informativa de solo lectura con la ruta activa del archivo único `nexo.db`, confirmación de modo seguro SQLite (`WAL`, `synchronous = FULL`, `foreign_keys = ON`) y versión de la aplicación.
2. **Aplicación inmediata y retroalimentación no invasiva:**
   - Los cambios de apariencia y accesibilidad se aplican en tiempo real a toda la interfaz.
   - Guardar cambios de datos del comercio reporta el resultado (confirmación o error de validación) en la **Sección de Notificaciones (`REQ-3`)** sin alertas invasivas.
3. **Respeto a `VA-1`:**
   - No se incluyen acciones destructivas de borrado o reinicio de la base de datos operativa.

## Criterios de aceptación

- La sección **Configuración** es accesible desde la barra lateral y mediante el atajo `Ctrl+,`.
- Activar **Reducir transparencia** o **Reducir movimiento** desde Configuración actualiza la interfaz al instante y persiste entre sesiones.
- El ajuste de tamaño de fuente alcanza al menos una fuente base de **18 px** (y hasta 20 px) con preset accesible, y todos los contenedores (barra lateral, barra superior, segmentado, filas y botones) se redimensionan dinámicamente sin recortar texto ni opciones.
- Los 5 colores de acento y los 3 modos de tema funcionan y persisten entre reinicios.
- La pestaña **Comercio** guarda y recarga los datos del establecimiento, validando campos obligatorios y notificando por `REQ-3`.
- La pestaña **Sistema** muestra la ruta real de `nexo.db` y el estado de seguridad definido en `ADR-1`.
