---
tipo: "dominio"
id: "dominio-3"
version: 0.5
descripcion: "Dominio de la extensión obligatoria de Facturación comercial como unidad de Ventas (toda venta queda ligada a su factura se imprima o no el ticket)"
naturaleza: "extension"
obligatoria: true
estado: "activo"
---

# Facturación (Extensión obligatoria · Unidad de Ventas)

> **Naturaleza:** **Facturación** pertenece al ecosistema de extensiones de Nexo (`dominio-5` / `REQ-5`), se incorpora de forma **obligatoria** y se comporta como una **unidad de Ventas**: trabaja directamente sobre una **venta realizada (`VENTA-N`)**, permitiendo agregar o completar información adicional de facturación **posterior a la venta** para mantener el flujo de cobro rápido y sin fricción.

## Reglas y restricciones

- Debe existir un ID de operación autoincrementable con prefijos semánticos en español de una palabra (`FACTURA-N`, `ANULACION-N`).
- Cada operación de facturación debe tener su propia tabla autónoma (`facturas`, `factura_items`, `anulaciones`).
- Cada operación debe guardar los detalles de fecha y hora de forma autónoma.
- Cada factura debe detallar los productos relacionados, su vinculación opcional a una venta origen (`VENTA-N`), los datos del receptor/cliente y el **estilo de factura** aplicado.
- **Sin eliminación (`VA-1`):** Una factura emitida nunca se elimina ni se sobrescribe destructivamente; su revocación se realiza exclusivamente mediante una operación de escritura de **anulación** referenciada a la factura origen.
- Toda escritura pasa obligatoriamente por `ColaOperaciones` (`ADR-1`) y registra su entrada resumida (ID de operación, tipo, fecha y hora) en `registro_operaciones` (`dominio-1`).

## Qué es

Dominio de la extensión obligatoria que expresa la emisión, consulta, anulación y personalización del estilo de facturas comerciales dentro de Nexo, integrándose con el flujo de **Cobrar** en Ventas (`Framer-1`).

### Operaciones soportadas

- **Emisión obligatoria ligada a la venta (`FACTURA-N`):** Toda venta confirmada (`VENTA-N`) genera y queda obligatoriamente ligada a su factura (`FACTURA-N`), **se imprima o no el ticket**. La casilla de impresión en caja únicamente controla si el ticket se envía a la impresora o se omite; los datos adicionales del cliente pueden completarse posteriormente desde Facturación.
- **Consulta visual:** Listado de facturas emitidas con estado (`Emitida` | `Anulada`), cliente, venta origen, estilo, total, fecha y hora.
- **Anulación de factura (`ANULACION-N`):** Registro de anulación con motivo referenciado a una factura emitida (cambia su estado a `Anulada` sin eliminarla).
- **Selección de estilo de factura:** Permite escoger el estilo visual del comprobante; inicialmente cuenta con un único estilo (**Ticket Universal · Clásico Nexo**), diseñado para adaptarse tanto a rollo térmico de 80 mm como a impresoras estándar.
- **Soporte de impresoras complementario:** Nexo no integra controladores ni protocolos propietarios de modelos específicos de impresora; delega la impresión al servicio del sistema operativo para mantener compatibilidad universal (impresoras térmicas de punto de venta o convencionales).

### Datos mínimos y adicionales de una factura

- ID de operación (`FACTURA-N`)
- ID de venta realizada (`VENTA-N`) sobre la que opera
- Datos adicionales del cliente / receptor (agregables posterior a la venta): nombre o razón social, documento/NIT, contacto (teléfono/correo/dirección) y notas de facturación
- Estilo de factura aplicado (ej. `clasico` — **Clásico Nexo**)
- Detalle de productos (`ItemOperacion`: producto, cantidad, precio unitario) heredados de la venta
- Total calculado
- Estado (`Emitida` | `Anulada`)
- Fecha y hora

### Datos mínimos de una anulación

- ID de operación (`ANULACION-N`)
- ID de factura origen (`FACTURA-N`)
- Motivo de la anulación
- Fecha y hora

## Qué no cubre "libertades"

- No cubre contabilidad, libro mayor, declaraciones fiscales ni facturación electrónica certificada ante autoridades tributarias (DIAN u otros entes); estas capacidades podrán incorporarse en el futuro como extensiones adicionales (`VA-1` / `dominio-5`).
