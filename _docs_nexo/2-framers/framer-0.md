---
tipo: "fragmes"
id: "framer-0"
version: 0.3
descripcion: "Framer global del sistema: flujo inicial, navegación y gestión de operaciones."
estado: "exploracion"
---
## Hito funcional

Al iniciar la aplicación se carga el módulo de **Ventas** como pantalla principal (*home*). La navegación se organiza mediante un menú lateral con los módulos operativos principales (**Ventas**, **Inventario** y la extensión obligatoria de **Facturación**), secciones transversales en la parte inferior (**Notificaciones**, **Extensiones** y **Configuración**) y un submenú superior contextual con las operaciones o vistas propias de cada sección.

Para mantener un flujo operativo continuo, el sistema incorpora una **Sección de Notificaciones (REQ-3)** que centraliza confirmaciones y errores de las operaciones sin interrumpir al usuario con alertas invasivas tras cada acción.

> **Nota de exploración futura (usabilidad):** Se prevé incorporar un mecanismo para deducir o seleccionar rápidamente la operación a partir de un estado por defecto, explorando comandos tipo Vim para modos visual e inserción.

### Framers por sección

- **Framer-1 — Módulo de Ventas:** Casos de uso y secuencia funcional de ventas, devoluciones, consultas e historial.
- **Framer-2 — Módulo de Inventario:** Casos de uso y secuencia funcional de catálogo, ingresos y actualizaciones.
- **Framer-3 — Extensión de Facturación *(obligatoria)*:** Casos de uso y secuencia funcional de emisión, listado, anulación y selección de estilo de factura (`dominio-3`).

### Secciones transversales

- **Sección de Notificaciones (`REQ-3`):**
  - **Propósito:** Evitar alertas emergentes o mensajes invasivos después de cada operación ejecutada en Ventas o Inventario.
  - **Funcionamiento:** Las **confirmaciones** se acumulan de forma silenciosa con un indicador discreto; los **errores** destacan visualmente el indicador en el menú lateral para advertir al operador sin bloquear su flujo de trabajo.
- **Sección de Configuración (`REQ-4`):**
  - **Propósito:** Centralizar apariencia y accesibilidad (tema, color de acento, *Reducir transparencia*, *Reducir movimiento*), datos generales del comercio e información de la base de datos SQLite.
- **Sección de Extensiones (`REQ-5`):**
  - **Propósito:** Descubrir, inspeccionar y activar/desactivar módulos y complementos extensibles sobre el núcleo de Nexo (como la futura extensión de Facturación) sin comprometer la integridad de `ADR-1`.

### Diagrama de flujo general (PlantUML)

```plantuml
@startuml
start
:Iniciar aplicación Nexo;
:Cargar pantalla principal (Home: Ventas);

repeat
  :Seleccionar sección en menú lateral;
  if (Ventas) then
    :Operar en Módulo de Ventas\n[Framer-1];
    if (¿Operación registrable?\nVenta | Devolución | Consulta) then (Sí)
      :Encolar operación y anotar en Registro General;
      :Enviar confirmación o error a Notificaciones;
    else (No: Historial)
      :Consultar vista de Historial;
    endif
  elseif (Inventario) then
    :Operar en Módulo de Inventario\n[Framer-2];
    if (¿Operación registrable?\nIngreso | Actualización) then (Sí)
      :Encolar operación y anotar en Registro General;
      :Enviar confirmación o error a Notificaciones;
    else (No: Catálogo)
      :Consultar vista de Catálogo;
    endif
  elseif (Notificaciones) then
    :Revisar Sección de Notificaciones\n[REQ-3];
  elseif (Extensiones) then
    :Gestionar Extensiones\n[REQ-5];
  elseif (Configuración) then
    :Ajustar Configuración\n[REQ-4];
  endif
repeat while (¿Continuar operando?) is (Sí)

stop
@enduml

```

## Árbol de decisiones y unidades de trabajo asociadas

- **ADR-1:** Persistencia y control de escritura de operaciones.
    
    - **REQ-1:** Implementación de la persistencia y mecanismo de escritura según ADR-1.
        
- **ADR-2:** Estructura y diseño técnico de la aplicación.
    
    - **REQ-2:** Definición de componentes y estructuras según ADR-2.
        
    - **REQ-3:** Sección de notificaciones no invasiva para confirmaciones y errores de operaciones.

    - **REQ-4:** Sección de configuración (apariencia, accesibilidad, datos del comercio y estado del sistema).

    - **REQ-5:** Sección de extensiones para gestión de módulos y complementos extensibles.
