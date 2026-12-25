---
tipo: framer
id: framer-1
version: 0.1
descripcion: "Exploración de los flujos operativos de ventas."
estado: exploracion
---

# Ventas

## Panorama operativo

```mermaid
flowchart TD
    A([Ventas]) --> B[Realizar venta]
    A --> C[Consultar ventas]

    B --> D[Componer venta]
    D -->|Cobrar| F[Procesar pago]
    D -->|Cancelar| G[Cancelar venta]
    F --> H[Finalizar venta]

    C --> I[Seleccionar venta]
    I --> J{Operación}
    J --> K[Realizar devolución]
    J --> L[Realizar cambio]
    J --> M[Consultar detalle]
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
    Ventas --> Operador: Venta finalizada
else Cancelar
    Operador -> Ventas: Cancelar venta
end

@enduml
```


### Consultar ventas

Diagrama omitido preliminarmente al tratarse de una consulta estándar de flujo lineal. Pendiente de exploración para validar si existen excepciones, restricciones o reglas de negocio que ameriten su modelado.
