---
tipo: "fragmes"
id: "framer-3"
version: 0.4
padre: "framer-0"
dominio: "dominio-3"
naturaleza: "extension"
obligatoria: true
descripcion: "Framer de la extensión obligatoria de Facturación como unidad de Ventas: emisión posterior sobre ventas realizadas, ticket universal e impresión complementaria vía SO."
estado: "activo"
---

# Framer-3: Extensión de Facturación (unidad de Ventas)

## Hito funcional

**Facturación** se comporta como una **unidad de Ventas** (`dominio-3` / `dominio-5`), accesible desde el menú lateral (`Ctrl+3`) y acoplada al flujo rápido de **Cobrar** en Ventas (`Framer-1`). Trabaja sobre **ventas ya realizadas (`VENTA-N`)**, permitiendo agregar información adicional de facturación **posterior a la venta** sin frenar la caja. A través del **submenú superior** ofrece cuatro vistas enfocadas:

1. **Emitir:** Seleccionar una **venta realizada (`VENTA-N`)**, revisar su detalle de productos/total y agregar información adicional de facturación (cliente, NIT/documento, contacto y notas), con opción de **imprimir realmente** la factura al emitirla.
2. **Facturas:** Visualizar las facturas registradas (`FACTURA-N`, venta origen, cliente, contacto, estilo, fecha, hora, total y estado `Emitida` / `Anulada`) con acciones rápidas para **Completar datos** posteriores a la venta, **Imprimir** (con menú de confirmación) o **Anular**.
3. **Anulación:** Seleccionar o indicar una factura emitida (`FACTURA-N`), ingresar el motivo y registrar la operación de anulación (`ANULACION-N`).
4. **Estilo:** Escoger el estilo de factura a utilizar (inicialmente un único estilo: **Ticket Universal · Clásico Nexo**, compatible con rollo térmico y hoja estándar sin integrar controladores propietarios) con vista previa en vivo usando los datos del comercio (`REQ-4`).

De acuerdo con `VA-1`, **no existe la operación de eliminación**: las facturas nunca se borran; toda emisión y anulación pasa por `ColaOperaciones` (`ADR-1`), queda registrada en el Registro General de Operaciones y se reporta en **Notificaciones (`REQ-3`)**.

### Diagrama de casos de uso (PlantUML)

```plantuml
@startuml
left to right direction
actor Usuario

rectangle "Extensión Facturación (Framer-3)" {
  usecase "Navegar submenú de Facturación" as UC_Submenu
  usecase "Emitir factura" as UC_Emitir
  usecase "Consultar facturas emitidas" as UC_Listar
  usecase "Registrar anulación" as UC_Anular
  usecase "Escoger estilo de factura\n(inicialmente: Clásico Nexo)" as UC_Estilo
}

Usuario --> UC_Submenu
UC_Submenu --> UC_Emitir
UC_Submenu --> UC_Listar
UC_Submenu --> UC_Anular
UC_Submenu --> UC_Estilo
UC_Listar ..> UC_Anular : <<extend>>
@enduml
```

## Decisiones y documentos relacionados

- **Framer padre:** [Framer-0 — Flujo global del sistema](./framer-0.md)
- **Dominio:** [Facturación (Extensión obligatoria)](../1-producto/dominios/facturacion.md)
- **Extensiones:** [Dominio de Extensiones](../1-producto/dominios/extensiones.md) · [REQ-5](../3-req/req-5-extensiones.md)
- **Persistencia y arquitectura:** [ADR-1](../4-adr/adr-1.md) · [ADR-2](../4-adr/adr-2.md)
- **Notificaciones:** [REQ-3](../3-req/req-3-notificaciones.md)
