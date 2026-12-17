---
tipo: "dominio"
id: "dominio-1"
version: 0.1
descripcion: "Módulo de ventas e inventario"
estado: "delimitacion" # activo
---

# Ventas e Inventario

## Reglas y restricciones

- Debe existir un ID de operación autoincrementable con prefijos semánticos en español de una palabra.
- Cada operación en ventas debe tener su propia tabla.
- Cada operación debe guardar los detalles de fecha y hora de forma autónoma.
- Cada operación debe detallar los productos relacionados con su operación.
- La tabla de registro general de operaciones realizadas no guarda detalles; solo almacena el ID de operación, su tipo, fecha y hora.

## Qué es

Dominio que expresa el módulo de ventas e inventario y el registro de sus operaciones.

### Operaciones soportadas

- **Ventas:** venta, devolución y consulta.
- **Inventario:** ingreso y actualización.

### Registro general de operaciones

Tabla de operaciones realizadas que registra únicamente:

- ID de operación
- Tipo de operación
- Fecha
- Hora

## Qué no cubre "libertades"

*Sin especificar en esta versión.*