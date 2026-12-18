---
tipo: "vision"
id: "VA-1"
version: 0.2
descripcion: "Software comercial de ventas, inventario y administración operativa con extensiones y personalización como identidad"
naturaleza: "comercial"
estado: "activo"
---

# Nexo

## Qué es

Software comercial de ventas, inventario y administración operativa desarrollado en C++ y QML, diseñado para operar con rapidez en caja, crecer mediante extensiones y adaptarse visualmente a cada operador y comercio.

## Qué no es

No es un sistema contable, de gestión financiera ni de facturación electrónica certificada ante entes tributarios.

## Cómo funciona

El sistema parte de una base operativa funcional para **Ventas** e **Inventario**, diseñada para iniciar operaciones en el menor tiempo posible. Sobre esta base se integran unidades o módulos extensibles —bajo un enfoque similar al sistema de extensiones de VS Code o los plugins de Obsidian— junto con secciones transversales de **Notificaciones**, **Extensiones** y **Configuración**.

### Inventario

Se gestiona mediante un catálogo de productos con los siguientes campos:

- ID de tabla (interno autoincrementable)
- ID de producto (opcional)
- Descripción
- Marca
- Peso
- Precio

### Ventas

Permite buscar productos por descripción o por ID, conformar el ticket y **cobrar** rápidamente preguntando el monto recibido, calculando la devuelta e imprimiendo el comprobante (opción marcada por defecto y omitible). Incluye además **devoluciones** (con impresión de comprobante), **consultas** e **historial general** con reimpresión sujeta a confirmación.

### Facturación (extensión obligatoria · unidad de Ventas)

Se integra de forma obligatoria como extensión del ecosistema de Nexo y opera como una **unidad de Ventas** sobre ventas ya realizadas. Permite agregar o completar información adicional de facturación **posterior a la venta** (cliente, NIT/documento, contacto y notas) para no frenar la atención en caja, elegir el **estilo de ticket/factura** (inicialmente **Ticket Universal**) y registrar **anulaciones** sin eliminar registros.

### Configuración (unidad de identidad) y Extensiones

- **Configuración (`dominio-4`):** La personalización forma parte de la identidad de Nexo. Permite ajustar el **tamaño de fuente** (incluyendo modo accesible de **18 px+** con contenedores adaptativos), aumentar o reducir la **transparencia**, elegir tema claro/oscuro, color de acento y los datos del comercio.
- **Extensiones (`dominio-5`):** Permite gestionar módulos obligatorios y opcionales sobre el núcleo sin comprometer la integridad de los datos.
- **Notificaciones (`REQ-3`):** Centraliza confirmaciones y errores de las operaciones de forma no invasiva.

## Reglas generales

- **Identificadores independientes:** El campo ID de producto es distinto al ID del elemento en la tabla, ya que existen productos (como legumbres o venta a granel) cuyo ID de producto es irrelevante.
- **Puesta en marcha simplificada:** Con el fin de iniciar operaciones en el menor tiempo posible, la base de ventas e inventario se mantiene enfocada y directa.
- **Sin eliminación:** La operación de eliminación no existe; todo se trata como escritura (incluyendo anulaciones de facturas y actualizaciones de inventario).
- **Impresión complementaria y universal:** Nexo no integra controladores ni protocolos propietarios de impresoras específicas; delega la impresión al sistema operativo con un estilo de **Ticket Universal** adaptable a rollo térmico de 80 mm e impresoras estándar.
- **Personalización y accesibilidad:** La interfaz adapta dinámicamente sus contenedores al tamaño de fuente y respalda modos de opacidad sólida y movimiento reducido.

## Dominios relacionados

- [Ventas e Inventario (`dominio-1`)](./dominios/dominio-1-ventas-e-invetario.md)
- [Sistema visual Liquid Glass (`dominio-2`)](./dominios/dominio-2-desing-software.md)
- [Facturación — Extensión obligatoria (`dominio-3`)](./dominios/dominio-3-facturacion.md)
- [Configuración — Unidad de identidad (`dominio-4`)](./dominios/dominio-4-configuracion.md)
- [Extensiones (`dominio-5`)](./dominios/dominio-5-extensiones.md)
- [Flujo global (`Framer-0`)](../2-framers/framer-0.md)
