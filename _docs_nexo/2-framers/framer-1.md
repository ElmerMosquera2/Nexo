---
tipo: framer
id: framer-1
version: 0.2
descripcion: Exploración de los flujos operativos de ventas.
estado: exploracion
---

# Ventas

## Panorama operativo

```mermaid
flowchart TD
    A([Ventas]) 
    A --> B[venta]
    A --> C[Consultar]

    B --> D[Componer venta]
    D -->|Cobrar| E[Procesar pago]
    D -->|Cancelar| F[Cancelar venta]
    E --> G[Imprimir/No imprimir] 
    G --> H[Finalizar venta]

    C --> I[Seleccionar venta/devolucion/cambio]
    I --> J{Operación}
    J --> K[imprimir]
    J --> M[Consultar detalle]
    
    A --> L[Cambio o Devolucion]
    L --> N[Buscar venta]
```

## Flujos operativos

### Realizar venta

```plantuml
@startuml

actor Operador
participant Ventas

Operador -> Ventas: Iniciar venta

loop Componer venta

    Operador -> Ventas: Identificar producto

    alt Producto no registrado
        Operador -> Ventas: Registro rápido de producto
    end

    Operador -> Ventas: Agregar producto

    opt Modificar venta
        Operador -> Ventas: Modificar composición
    end

end

alt Cobrar
    Operador -> Ventas: Procesar pago
     
	opt Imprimir comprobante
        Operador -> Ventas: Solicitar impresión
    end

    
    Ventas --> Operador: Venta finalizada
else Cancelar
    Operador -> Ventas: Cancelar venta
end

@enduml
```

### Consultar

Diagrama omitido preliminarmente al tratarse de una consulta estándar de flujo lineal. Pendiente de exploración para validar si existen excepciones, restricciones o reglas de negocio que ameriten su modelado.

### Consultar