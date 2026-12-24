---
tipo: "fragmes"
id: "framer-0"
version: 0.3
descripcion: "Framer global del sistema: flujo inicial, navegación y gestión de operaciones."
estado: "exploracion"
---
## Hito funcional

```mermaid
flowchart TD
    A[Iniciar Nexo] --> B[Espacio de trabajo]

    B --> C[Ventas]
    B --> D[Inventario]
    B --> E[Consulta de registros]
    B --> F[Verificación operativa]
    B --> G[Notificaciones]
    B --> H[Configuración]
    B --> I[Gestión de extensiones]

    J[Extensiones integradas] -.->|Ampliar capacidades| C
    J -.->|Ampliar capacidades| D
    J -.->|Ampliar capacidades| F
    J -.->|Incorporar capacidades| B

    I -->|Gestionar| J
```

## Árbol de decisiones y unidades de trabajo asociadas

- **ADR-1:** Persistencia y control de escritura de operaciones.
    
    - **REQ-1:** Implementación de la persistencia y mecanismo de escritura según ADR-1.
        
- **ADR-2:** Estructura y diseño técnico de la aplicación.
    
    - **REQ-2:** Definición de componentes y estructuras según ADR-2.
        
    - **REQ-3:** Sección de notificaciones no invasiva para confirmaciones y errores de operaciones.

    - **REQ-4:** Sección de configuración (apariencia, accesibilidad, datos del comercio y estado del sistema).

    - **REQ-5:** Sección de extensiones para gestión de módulos y complementos extensibles.
