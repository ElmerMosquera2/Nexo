---
tipo: "vision"
id: "VA-1"
version: 0.1
descripcion: "Software de ventas y administración hecho con C++ y QML"
naturaleza: "comercial"
estado: "borrador"
---

# Nexo

## Qué es

Software comercial de ventas y administración empresarial desarrollado en C++ y QML.

## Qué no es

No es un sistema contable ni de gestión financiera.

## Cómo funciona

El sistema parte de una base operativa funcional para ventas y gestión de inventario simplificada (tipo CRUD), diseñada para iniciar operaciones en el menor tiempo posible. Sobre esta base de operaciones comerciales se aplican unidades o módulos extensibles, bajo un enfoque similar al sistema de extensiones de VS Code o los plugins de Obsidian.

### Inventario

Se gestiona mediante una tabla de productos con los siguientes campos:

- ID
- Descripción
- Marca
- Peso
- Precio

### Ventas

Permite buscar productos por descripción o por ID a través de un campo de texto.

> **Extensiones futuras:** Capacidades adicionales como **Facturación** se conciben como extensiones sobre la base operativa (no forman parte del núcleo inicial ni están habilitadas para desarrollo aún).

## Reglas generales

- **Identificadores independientes:** El campo ID de producto es distinto al ID del elemento en la tabla, ya que existen productos (como legumbres) cuyo ID de producto es irrelevante.
- **Puesta en marcha simplificada:** Con el fin de iniciar operaciones en el menor tiempo posible, la base de ventas e inventario se implementa de forma simplificada como un CRUD.
- **Sin eliminación:** La operación de eliminación no existe; todo se trata como escritura.