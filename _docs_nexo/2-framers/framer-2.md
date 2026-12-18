---
tipo: "fragmes"
id: "framer-2"
version: 0.2
padre: "framer-0"
dominio: "dominio-1"
descripcion: "Framer del módulo de Inventario: catálogo, ingreso y actualización de productos."
estado: "exploracion"
---

# Framer-2: Módulo de Inventario

## Hito funcional

El **módulo de Inventario** se accede desde el menú lateral y organiza sus operaciones mediante un **submenú superior** con tres vistas enfocadas:

1. **Catálogo:** Visualización de los productos registrados (identificador de tabla, ID de producto opcional, descripción, marca, peso y precio) con acceso directo para actualizar cualquier registro.
2. **Ingreso:** Registro de nuevos productos, admitiendo productos cuyo ID de producto no aplica (por ejemplo, legumbres o venta a granel según [VA-1](va.md)).
3. **Actualización:** Selección de un producto existente y registro de sus nuevos datos.

De acuerdo con las reglas generales del producto ([VA-1](va.md)), **no existe la operación de eliminación**: toda gestión de inventario se trata como una operación de escritura con ID autoincrementable con prefijo semántico en español, fecha y hora propias, dejando constancia en el Registro General de Operaciones y notificando el resultado en la **Sección de Notificaciones** sin alertas invasivas.

### Diagrama de casos de uso (PlantUML)

```plantuml
@startuml
left to right direction
actor Usuario

rectangle "Módulo Inventario (Framer-2)" {
  usecase "Navegar submenú de Inventario" as UC_Submenu
  usecase "Visualizar catálogo de productos" as UC_Catalogo
  usecase "Registrar ingreso de producto" as UC_Ingreso
  usecase "Seleccionar producto existente" as UC_Seleccionar
  usecase "Registrar actualización de producto" as UC_Actualizacion
}

Usuario --> UC_Submenu
UC_Submenu --> UC_Catalogo
UC_Submenu --> UC_Ingreso
UC_Submenu --> UC_Actualizacion

UC_Actualizacion ..> UC_Seleccionar : <<include>>
UC_Catalogo ..> UC_Seleccionar : <<extend>>
@enduml
```

### Diagrama de secuencia (PlantUML)

```plantuml
@startuml
actor Usuario
participant "Módulo de Inventario" as Inv
participant "Registro General\nde Operaciones" as RegGen
participant "Sección de\nNotificaciones" as Notif

Usuario -> Inv : Accede al catálogo de productos
Inv --> Usuario : Muestra productos registrados

alt Registrar Ingreso
  Usuario -> Inv : Ingresa datos del producto\n(ID producto opcional, descripción, marca, peso, precio)
  Inv -> Inv : Registra nuevo producto y operación de ingreso\n(ID con prefijo, fecha, hora)
  Inv -> RegGen : Registra entrada\n(ID operación, Ingreso, fecha, hora)
  Inv -> Notif : Registra confirmación o error
else Registrar Actualización
  Usuario -> Inv : Selecciona producto y modifica sus datos
  Inv -> Inv : Actualiza producto y registra operación de actualización\n(ID con prefijo, fecha, hora)
  Inv -> RegGen : Registra entrada\n(ID operación, Actualización, fecha, hora)
  Inv -> Notif : Registra confirmación o error
end
@enduml
```

## Decisiones y documentos relacionados

- **Framer padre:** [Framer-0 — Flujo global del sistema](./framer-0.md)
- **Visión del producto:** [VA-1 — Nexo](va.md)
- **Dominio:** [Ventas e Inventario](../1-producto/dominios/ventas-e-invetario.md)
- **Persistencia y escritura:** [ADR-1](../4-adr/adr-1.md)
- **Arquitectura técnica:** [ADR-2](../4-adr/adr-2.md)
- **Notificaciones:** [REQ-3 — Sección de Notificaciones](../3-req/req-3-notificaciones.md)
