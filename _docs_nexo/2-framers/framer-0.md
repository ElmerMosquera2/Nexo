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

-  Persistencia y control de escritura de operaciones.
- Estructura y diseño técnico de la aplicación.


