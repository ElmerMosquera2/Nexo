---
tipo: "dominio"
id: "dominio-3"
version: 0.1
descripcion: "Extensión de facturación comercial (emisión, consulta y anulación como operaciones de escritura)"
naturaleza: "extension"
estado: "propuesta" # no desarrollable aún
---

# Facturación (Extensión — no desarrollable aún)

> **Estado:** Este dominio corresponde a una **extensión futura** sobre el núcleo de Nexo (`REQ-5`). No forma parte del núcleo operativo ni debe exponerse como desarrollable todavía.

## Reglas y restricciones

- Debe existir un ID de operación autoincrementable con prefijos semánticos en español de una palabra (`FACTURA-N`, `ANULACION-N`).
- Cada operación de facturación debe tener su propia tabla autónoma (`facturas`, `factura_items`, `anulaciones`).
- Cada operación debe guardar los detalles de fecha y hora de forma autónoma.
- Cada factura debe detallar los productos relacionados y su vinculación opcional a una venta origen (`VENTA-N`), así como los datos del receptor/cliente.
- **Sin eliminación (`VA-1`):** Una factura emitida nunca se elimina ni se sobrescribe destructivamente; su revocación se realiza exclusivamente mediante una operación de escritura de **anulación** referenciada a la factura origen.
- Toda escritura pasa obligatoriamente por `ColaOperaciones` (`ADR-1`) y registra su entrada resumida (ID de operación, tipo, fecha y hora) en `registro_operaciones` (`dominio-1`).

## Qué es

Dominio que expresa la emisión, consulta y anulación operativa de facturas comerciales dentro de Nexo, complementando el módulo de Ventas e Inventario (`dominio-1`).

### Operaciones soportadas

- **Facturación:** emisión de factura y anulación de factura.
- **Consulta visual:** listado y detalle de facturas emitidas (con estado `Emitida` o `Anulada`).

### Datos mínimos de una factura

- ID de operación (`FACTURA-N`)
- ID de venta origen (opcional, ej. `VENTA-1`)
- Datos del cliente / receptor (nombre o razón social, documento/NIT opcional)
- Detalle de productos (`ItemOperacion`: producto, cantidad, precio unitario)
- Subtotal / total calculado
- Estado (`Emitida` | `Anulada`)
- Fecha y hora

### Datos mínimos de una anulación

- ID de operación (`ANULACION-N`)
- ID de factura origen (`FACTURA-N`)
- Motivo de la anulación
- Fecha y hora

## Qué no cubre "libertades"

- No cubre contabilidad, libro mayor, declaraciones fiscales ni facturación electrónica certificada ante autoridades tributarias (DIAN u otros entes); estas capacidades podrán incorporarse en el futuro como módulos extensibles (`VA-1` / `REQ-5`).
