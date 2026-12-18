---
tipo: "fragmes"
id: "framer-3"
version: 0.1
padre: "framer-0"
dominio: "dominio-3"
naturaleza: "extension"
descripcion: "Framer conceptual de la extensión de Facturación (no desarrollable aún)."
estado: "propuesta" # no desarrollable aún
---

# Framer-3: Extensión de Facturación (no desarrollable aún)

> **Estado:** **Facturación** se concibe como una **extensión** (`REQ-5`) y **no debe exponerse como desarrollable aún** ni integrarse en el menú lateral del núcleo. Este documento sirve únicamente como referencia conceptual para cuando se habilite el desarrollo de extensiones.

## Hito funcional

Cuando esté habilitada a través del sistema de extensiones, **Facturación** organizará sus operaciones mediante un **submenú superior** con tres vistas enfocadas:

1. **Emitir:** Generar una nueva factura indicando los datos del cliente (nombre/razón social y documento opcional), vinculándola opcionalmente a una venta origen (`VENTA-N`) y conformando el detalle de productos.
2. **Facturas:** Visualizar las facturas registradas (ID `FACTURA-N`, cliente, venta origen, fecha, hora, total y estado `Emitida` / `Anulada`) con acceso directo para consultar detalle o iniciar una anulación.
3. **Anulación:** Seleccionar o indicar una factura emitida (`FACTURA-N`), ingresar el motivo y registrar la operación de anulación (`ANULACION-N`).

De acuerdo con las reglas generales del producto ([VA-1](../1-producto/va.md)), **no existe la operación de eliminación**: las facturas no se borran; cualquier corrección o revocación se registra como una nueva operación de escritura (`ANULACION-N`) con fecha y hora propias, dejando constancia en el Registro General de Operaciones y notificando el resultado en la **Sección de Notificaciones (`REQ-3`)** sin alertas invasivas.

### Diagrama de casos de uso (PlantUML)

```plantuml
@startuml
left to right direction
actor Usuario

rectangle "Módulo Facturación (Framer-3)" {
  usecase "Navegar submenú de Facturación" as UC_Submenu
  usecase "Seleccionar venta origen\n(opcional)" as UC_VentaOrigen
  usecase "Conformar detalle y cliente" as UC_Detalle
  usecase "Emitir factura" as UC_Emitir
  usecase "Consultar facturas emitidas" as UC_Listar
  usecase "Registrar anulación\n(asociada a factura origen)" as UC_Anular
}

Usuario --> UC_Submenu
UC_Submenu --> UC_Emitir
UC_Submenu --> UC_Listar
UC_Submenu --> UC_Anular

UC_Emitir ..> UC_Detalle : <<include>>
UC_Emitir ..> UC_VentaOrigen : <<extend>>
UC_Listar ..> UC_Anular : <<extend>>
@enduml
```

### Diagrama de secuencia (PlantUML)

```plantuml
@startuml
actor Usuario
participant "Módulo de Facturación" as Fact
participant "Registro General\nde Operaciones" as RegGen
participant "Sección de\nNotificaciones" as Notif

alt Emitir Factura
  Usuario -> Fact : Ingresa cliente, venta origen (opcional) y detalle
  Fact -> Fact : Encola y registra factura\n(FACTURA-N, fecha, hora, cliente, items)
  Fact -> RegGen : Registra entrada\n(FACTURA-N, Factura, fecha, hora)
  Fact -> Notif : Registra confirmación o error
else Consultar Facturas
  Usuario -> Fact : Abre listado de facturas
  Fact --> Usuario : Muestra facturas (ID, cliente, estado, total, fecha, hora)
else Registrar Anulación
  Usuario -> Fact : Indica factura origen y motivo
  Fact -> Fact : Encola anulación y marca factura como Anulada\n(ANULACION-N, factura origen, motivo, fecha, hora)
  Fact -> RegGen : Registra entrada\n(ANULACION-N, Anulacion, fecha, hora)
  Fact -> Notif : Registra confirmación o error
end
@enduml
```

## Decisiones y documentos relacionados

- **Framer padre:** [Framer-0 — Flujo global del sistema](./framer-0.md)
- **Visión del producto:** [VA-1 — Nexo](../1-producto/va.md)
- **Dominio:** [Facturación](../1-producto/dominios/facturacion.md)
- **Persistencia y escritura:** [ADR-1](../4-adr/adr-1.md)
- **Arquitectura técnica:** [ADR-2](../4-adr/adr-2.md)
- **Notificaciones:** [REQ-3 — Sección de Notificaciones](../3-req/req-3-notificaciones.md)
