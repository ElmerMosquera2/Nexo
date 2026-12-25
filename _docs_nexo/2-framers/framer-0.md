---
tipo: "framer"
id: "framer-0"
version: 0.4
descripcion: "Framer global del sistema: flujo inicial, navegación y gestión de operaciones."
estado: "exploracion"
---
## Hito funcional

```mermaid
flowchart TD
    A[Iniciar Nexo] --> B[Espacio de trabajo]

    subgraph Módulos principales
        direction TB
        B --> C[Ventas]
        B --> D[Inventario]
        B --> E[Consulta de registros]
        B --> F[Verificación operativa]
        B --> G[Notificaciones]
        B --> H[Configuración]
        B --> I[Gestión de extensiones]
    end

    subgraph Extensiones
        direction TB
        J[Extensiones integradas]
    end

    I -->|Gestionar| J
    J -.->|Ampliar capacidades| C
    J -.->|Ampliar capacidades| D
    J -.->|Ampliar capacidades| F
    J -.->|Incorporar capacidades| B
```

## Árbol de decisiones y unidades de trabajo asociadas
