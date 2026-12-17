---
tipo: "fragmes"
id: "framer-0"
version: 0.1
descripcion: "Framer global del sistema: flujo inicial, navegación y gestión de operaciones."
estado: "exploracion"
---

## Hito funcional

Al iniciar la aplicación se carga el **módulo de Ventas** como pantalla principal (*home*). El menú principal ofrece dos opciones: **Ventas** e **Inventario**. Cada submódulo gestiona sus propias operaciones relacionadas.

> **Nota de exploración futura (usabilidad):** Se prevé incorporar un mecanismo para deducir o seleccionar rápidamente la operación a partir de un estado por defecto, explorando comandos tipo Vim para modos visual e inserción.

### Diagrama de casos de uso (PlantUML)

```plantuml
@startuml
left to right direction
actor Usuario

rectangle "Nexo" {
  usecase "Iniciar aplicación (Home: Ventas)" as UC_Inicio
  usecase "Navegar por menú (Ventas / Inventario)" as UC_Menu

  package "Módulo Ventas" {
    usecase "Buscar producto (descripción o ID)" as UC_Buscar
    usecase "Registrar venta" as UC_Venta
    usecase "Registrar devolución" as UC_Devolucion
    usecase "Realizar consulta" as UC_Consulta
  }

  package "Módulo Inventario" {
    usecase "Registrar ingreso" as UC_Ingreso
    usecase "Registrar actualización" as UC_Actualizacion
  }
}

Usuario --> UC_Inicio
Usuario --> UC_Menu

UC_Menu --> UC_Buscar
UC_Menu --> UC_Venta
UC_Menu --> UC_Devolucion
UC_Menu --> UC_Consulta
UC_Menu --> UC_Ingreso
UC_Menu --> UC_Actualizacion
@enduml

```

### Diagrama de secuencia (PlantUML)

```plantuml
@startuml
actor Usuario
participant "Aplicación (Home)" as App
participant "Módulo Ventas" as Ventas
participant "Módulo Inventario" as Inventario
participant "Registro General\nde Operaciones" as RegGen

Usuario -> App : Inicia aplicación
App -> Ventas : Carga como pantalla principal (Home)

alt Operación en Ventas
  Usuario -> Ventas : Busca producto (descripción o ID)
  Usuario -> Ventas : Ejecuta operación (venta / devolución / consulta)
  Ventas -> Ventas : Registra en tabla de la operación\n(ID con prefijo, fecha, hora, productos)
  Ventas -> RegGen : Registra entrada\n(ID operación, tipo, fecha, hora)
else Cambio a Inventario desde menú
  Usuario -> App : Selecciona "Inventario" en el menú
  App -> Inventario : Abre submódulo de Inventario
  Usuario -> Inventario : Ejecuta operación (ingreso / actualización)
  Inventario -> RegGen : Registra entrada\n(ID operación, tipo, fecha, hora)
end
@enduml

```

## Árbol de decisiones y unidades de trabajo asociadas

- **ADR-1:** Persistencia y control de escritura de operaciones (SQLite en archivo único con cola de escritura).
  - Decidir el formato de los archivos *(resuelto: SQLite en modo seguro con WAL, `synchronous = FULL` y `foreign_keys = ON`)*.
  - Decidir la cantidad de archivos *(resuelto: 1 archivo único)*.
  - Definir el mecanismo de escritura *(resuelto: sistema de cola de escritura; prohibida la escritura directa)*.
  - Definir cómo se relacionarán los datos almacenados (tablas por operación de ventas, tabla de inventario y tabla de registro general de operaciones).
  - REQ-1: *Por definir.*
- **ADR-2:** Estructura y diseño del código C++/QML (arquitectura en 3 capas con composición, modelos Qt y cola de comandos).
  - Definir los componentes principales y complementarios *(resuelto: Núcleo C++, Puente Qt/QML y Vistas QML)*.
  - Establecer sus atributos, operaciones y relaciones *(resuelto: UML de clases y estructuras)*.
  - Seleccionar las estructuras de datos dinámicas *(resuelto: `std::deque`, `std::vector`, `std::unordered_map`, `std::variant`)*.
  - Definir las responsabilidades de cada componente *(resuelto: separación estricta sin escritura directa a SQLite)*.
  - REQ-2: Crear las definiciones de estructuras y clases en C++ según el UML de ADR-2.