---
tipo: "vision"
id: "VA-1"
version: 0.3
descripcion: "Software comercial de ventas, inventario y administración operativa con extensiones y personalización como identidad"
naturaleza: "comercial"
estado: "activo"
---

# Nexo

## Qué es

Software comercial de ventas, inventario y administración operativa. Su identidad
se define por tres rasgos: operación rápida en caja, crecimiento mediante
extensiones y personalización visual del operador.

## Qué no es

No es sistema contable, ni de gestión financiera, ni de facturación electrónica
certificada ante entes tributarios.

## Propósito

Iniciar operaciones comerciales en el menor tiempo posible sobre una base
operativa directa (Ventas e Inventario), extensible y personalizable sin
comprometer la integridad de los datos.

## Objetivos específicos

- Operar caja con rapidez: cobro, devuelta y comprobante.
- Crecer por extensiones: módulos obligatorios y opcionales sobre el núcleo.
- Adaptarse al operador y al comercio: apariencia, accesibilidad y datos.
- Mantener trazabilidad de operaciones: sin eliminación, todo es escritura.

## Principios rectores

- **Puesta en marcha simplificada:** la base operativa se mantiene enfocada y directa.
- **Sin eliminación:** toda operación es escritura; anulaciones y actualizaciones incluidas.
- **Extensiones como identidad:** el núcleo crece por módulos, no por parches.
- **Personalización como identidad:** la interfaz se adapta al operador y al comercio.
- **Impresión delegada:** sin controladores propietarios; estilo universal adaptable.
- **Identificadores independientes:** ID de producto ≠ ID de tabla.

## Límites de evolución

El producto puede cambiar en implementación, interfaz, estructura de datos,
módulos y detalles funcionales dentro de estos límites. La visión cambia solo si:

- el producto deja de ser comercial;
- deja de tener Ventas e Inventario como base operativa;
- abandona extensiones o personalización como identidad;
- se decide un cambio de propósito.

## Dominios

- [Ventas e Inventario (`dominio-1`)](./dominios/dominio-1-ventas-e-inventario.md)
- [Sistema visual Liquid Glass (`dominio-2`)](./dominios/dominio-2-design-software.md)
- [Facturación (`dominio-3`)](./dominios/dominio-3-facturacion.md)
- [Configuración (`dominio-4`)](./dominios/dominio-4-configuracion.md)
- [Extensiones (`dominio-5`)](./dominios/dominio-5-extensiones.md)

## Framer

- [Flujo global (`framer-0`)](../2-framers/framer-0.md)