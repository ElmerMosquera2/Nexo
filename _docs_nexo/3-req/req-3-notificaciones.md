---
tipo: "req"
id: "REQ-3"
version: 0.1
framer: "framer-0"
adr: "adr-2"
descripcion: "Sección de notificaciones no invasiva para confirmaciones y errores de operaciones"
estado: "borrador"
---

# REQ-3: Sección de Notificaciones

## Contexto y objetivo

Las operaciones de Ventas e Inventario generan confirmaciones de guardado (`COMMIT` desde `ColaOperaciones`) y posibles errores de validación o escritura. Mostrar una alerta o banner invasivo en el área de trabajo tras cada operación interrumpe el ritmo operativo y desplaza el contenido de la pantalla.

Este requerimiento define una **sección de notificaciones** centralizada y no invasiva para consultar dichos eventos sin interrumpir el flujo de trabajo.

## Alcance

- **Capa afectada:** Puente Qt/QML y Vistas QML (`ADR-2`).
- **Sin persistencia en SQLite:** Las notificaciones son retroalimentación efímera de la sesión en memoria; el registro permanente de operaciones sigue correspondiendo exclusivamente a `registro_operaciones` (`ADR-1` y `dominio-1`).

## Requisitos funcionales

1. **Captura centralizada de eventos:**
   - Recibir las señales `operacionConfirmada(idOperacion)` y `errorOperacion(mensaje)` de `VentasController` e `InventarioController` (y futuros módulos extensibles).
   - Registrar cada evento con:
     - `nivel`: confirmación (`Exito`) o error (`Error`).
     - `modulo`: origen del evento (ej. `Ventas`, `Inventario`).
     - `mensaje`: texto descriptivo (incluyendo el ID de operación cuando corresponda).
     - `hora`: marca horaria de recepción.
     - `leida`: indicador booleano de lectura.
2. **Retroalimentación no invasiva:**
   - Al ejecutarse una operación exitosa, **no** se deben mostrar cuadros de diálogo modales ni banners que desplacen el contenido principal.
   - El indicador de la sección de notificaciones debe actualizarse discretamente (por ejemplo, un contador de notificaciones no leídas o insignia visual).
   - Los errores deben registrarse con prioridad visual en la sección de notificaciones (con indicador diferenciado) para que el usuario pueda revisarlos sin bloquear el resto de la aplicación.
3. **Sección de notificaciones en la interfaz:**
   - Accesible desde la navegación principal (menú lateral o barra superior).
   - Lista los eventos de la sesión en orden cronológico inverso (más recientes primero).
   - Permite marcar notificaciones como leídas al abrir la sección y limpiar la vista de sesión (sin afectar ningún registro en SQLite).

## Criterios de aceptación

- Ejecutar una venta, devolución, consulta, ingreso o actualización **no** despliega banners ni alertas invasivas sobre la vista activa.
- Cada operación confirmada o error queda visible en la sección de notificaciones con su hora, módulo y mensaje/ID.
- El indicador de no leídas se incrementa automáticamente al llegar un evento y se reinicia al revisar la sección.
- La eliminación de banners invasivos no impide identificar fallos de validación (ej. descripción vacía o falta de ID de venta origen).
