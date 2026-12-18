---
tipo: "fragmes"
id: "framer-1"
version: 0.5
padre: "framer-0"
dominio: "dominio-1"
descripcion: "Framer del módulo de Ventas: cobro con devuelta, factura obligatoria por venta, impresión real en venta/devolución/historial y retroalimentación."
estado: "exploracion"
---

# Framer-1: Módulo de Ventas

## Hito funcional

El **módulo de Ventas** es la pantalla principal (*home*) de Nexo. A través del **submenú superior** ofrece cuatro operaciones y vistas enfocadas:

1. **Venta:**
   - **Búsqueda y selección de productos:** Buscar por descripción o ID y conformar el detalle del ticket.
   - **Cobrar:** Al pulsar **Cobrar** se abre un panel de cobro que pregunta **cuánto se recibió**, calcula automáticamente **cuánto hay de devuelta** y ofrece la casilla **"Imprimir factura"** **marcada por defecto** (permitiendo desmarcarla para omitir la impresión). Al confirmar el pago, **siempre** se registra la venta (`VENTA-N`) obligatoriamente ligada a su factura (`FACTURA-N`) —se imprima o no el ticket—; si la casilla está marcada, además **imprime realmente** el comprobante.
   - **Registro:** Al confirmar el cobro se encola y registra la venta en `ColaOperaciones` y en el Registro General de Operaciones.
2. **Devolución:** Indicar la venta de origen, seleccionar los productos devueltos, confirmar la devolución e **imprimir realmente** el comprobante de devolución (con opción de omitir marcada por defecto).
3. **Consulta:** Buscar productos por descripción o ID y registrar la consulta realizada.
4. **Historial:** Revisar el Registro General de Operaciones (ID de operación, tipo, fecha y hora) con un botón **"Imprimir"** por operación que abre un **menú de confirmación** antes de enviar el comprobante a la impresora.

Cada operación comercial conserva su propio registro autónomo con ID autoincrementable con prefijo semántico en español, fecha, hora y detalle de productos relacionados, además de dejar constancia en el Registro General de Operaciones. El resultado (confirmación o error) se reporta en la **Sección de Notificaciones (`REQ-3`)** sin alertas invasivas.

### Diagrama de casos de uso (PlantUML)

```plantuml
@startuml
left to right direction
actor Usuario

rectangle "Módulo Ventas (Framer-1)" {
  usecase "Navegar submenú de Ventas" as UC_Submenu
  usecase "Buscar producto\n(descripción o ID)" as UC_Buscar
  usecase "Conformar detalle de productos" as UC_Detalle
  usecase "Cobrar venta\n(monto recibido y devuelta)" as UC_Venta
  usecase "Crear / imprimir factura\n(marcado por defecto, omitible)" as UC_Factura
  usecase "Registrar devolución\n(asociada a venta origen)" as UC_Devolucion
  usecase "Registrar consulta" as UC_Consulta
  usecase "Consultar historial\n(Registro General)" as UC_Historial
}

Usuario --> UC_Submenu
UC_Submenu --> UC_Buscar
UC_Submenu --> UC_Venta
UC_Submenu --> UC_Devolucion
UC_Submenu --> UC_Consulta
UC_Submenu --> UC_Historial

UC_Venta ..> UC_Detalle : <<include>>
UC_Venta ..> UC_Factura : <<extend>>
UC_Devolucion ..> UC_Detalle : <<include>>
UC_Consulta ..> UC_Buscar : <<include>>
@enduml
```

### Diagrama de secuencia (PlantUML)

```plantuml
@startuml
actor Usuario
participant "Módulo de Ventas" as Ventas
participant "Catálogo de Productos" as Catalogo
participant "Registro General\nde Operaciones" as RegGen
participant "Sección de\nNotificaciones" as Notif

Usuario -> Ventas : Busca producto (descripción o ID)
Ventas -> Catalogo : Solicita coincidencias
Catalogo --> Ventas : Lista de productos
Ventas --> Usuario : Muestra productos disponibles

alt Cobrar Venta
  Usuario -> Ventas : Selecciona productos y pulsa "Cobrar"
  Ventas --> Usuario : Muestra panel de cobro\n(total, monto recibido, devuelta e "Imprimir factura" marcado por defecto)
  Usuario -> Ventas : Ingresa monto recibido, decide si imprime u omite factura y confirma
  Ventas -> Ventas : Registra venta\n(ID con prefijo, fecha, hora, productos)
  Ventas -> RegGen : Registra entrada\n(ID operación, Venta, fecha, hora)
  Ventas -> Notif : Registra confirmación o error
else Registrar Devolución
  Usuario -> Ventas : Indica ID venta origen, detalle y confirma
  Ventas -> Ventas : Registra devolución\n(ID con prefijo, venta origen, fecha, hora, productos)
  Ventas -> RegGen : Registra entrada\n(ID operación, Devolución, fecha, hora)
  Ventas -> Notif : Registra confirmación o error
else Registrar Consulta
  Usuario -> Ventas : Confirma registro de consulta
  Ventas -> Ventas : Registra consulta\n(ID con prefijo, término, fecha, hora)
  Ventas -> RegGen : Registra entrada\n(ID operación, Consulta, fecha, hora)
  Ventas -> Notif : Registra confirmación o error
else Consultar Historial
  Usuario -> Ventas : Abre historial
  Ventas -> RegGen : Solicita operaciones realizadas
  RegGen --> Ventas : Lista (ID, tipo, fecha, hora)
  Ventas --> Usuario : Muestra Registro General
end
@enduml
```

## Decisiones y documentos relacionados

- **Framer padre:** [Framer-0 — Flujo global del sistema](./framer-0.md)
- **Dominio:** [Ventas e Inventario](dominio-1-ventas-e-invetario.md)
- **Persistencia y escritura:** [ADR-1](../4-adr/adr-1.md)
- **Arquitectura técnica:** [ADR-2](../4-adr/adr-2.md)
- **Notificaciones:** [REQ-3 — Sección de Notificaciones](../3-req/req-3-notificaciones.md)
