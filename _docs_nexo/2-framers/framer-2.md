---
tipo: framer
id: framer-2
version: 0.1
descripcion: Operaciones de inventario.
estado: exploracion
---

```mermaid
flowchart TD
    A([Inventario]) --> B[Registrar producto]
    A --> C[Consultar productos]

    B --> E[Componer registro]
    E -->|registrar| G[Finalizar registro]
    E -->|cancelar| H[Cancelar registro]

    C --> I[Seleccionar producto]
    I --> J{Operación}
    J --> K[Modificar producto]
    J --> L[Desactivar producto]
    J --> M[Consultar detalle]
    J --> D

    D --> N{Operación}
    N --> O[Registrar entrada]
    N --> P[Registrar salida]
    N --> Q[Ajustar existencias]
```
