---
tipo: vision
id: VA-1
version: 0.4
descripcion: Sistema de punto de venta extensible.
naturaleza: comercial.
estado: activo
---

# Nexo

## Qué es

Nexo es un software de punto de venta (POS) dirigido a establecimientos comerciales que necesitan registrar sus operaciones de venta, gestionar la información que interviene en ellas y adaptar el sistema a las particularidades de su negocio.

El producto proporciona una base funcional común sobre la cual pueden incorporarse, ampliarse o adaptarse capacidades mediante extensiones. Su propósito actual es consolidar una solución de punto de venta que permita operar el negocio, consultar los resultados de su actividad comercial e intervenir sobre la información que requiere atención.

## Qué no es

Nexo no es un sistema de gestión empresarial integral. Su alcance se circunscribe a las operaciones propias del punto de venta y a las capacidades que contribuyen directamente a su funcionamiento.

La gestión integral de las relaciones con clientes (CRM) y la planificación de recursos empresariales (ERP) quedan fuera de su propósito vigente. Una vez consolidado el POS, podrá evaluarse la ampliación de la visión o el aprovechamiento de su base tecnológica para desarrollar otro producto.

La posibilidad de extender el software no implica que cualquier funcionalidad forme parte del alcance actual.

## Principios rectores

### Extensión funcional

El producto se construye sobre una base funcional extensible. La incorporación y adaptación de capacidades puede realizarse mediante extensiones que operan sobre dicha base y se ajustan a los principios que rigen el sistema.

### La operación se expresa mediante registros

Los hechos y cambios de la actividad comercial se representan mediante registros en la base de datos del POS. Una venta, una devolución o la retirada de un producto del catálogo constituyen acciones que deben quedar reflejadas en la información del negocio.

### Separación entre operación y administración

La eliminación física de registros pertenece al ámbito administrativo y no constituye una operación comercial. El operador no puede purgar registros del sistema en el ejercicio de sus funciones.

Cuando un elemento deja de participar en la actividad comercial o una operación pierde vigencia, su exclusión del flujo operativo se representa mediante información que permita distinguirla de los elementos y operaciones vigentes, sin eliminar su registro.

### Continuidad de la operación y regularización de la información

La operación puede dar lugar a registros con información provisionalmente incompleta cuando exigir todos sus datos interrumpa el flujo comercial. Por ejemplo, un producto puede registrarse durante una venta utilizando únicamente su descripción y precio.

Esta condición es transitoria. El sistema debe permitir identificar los registros pendientes de completar y facilitar su corrección desde la operación del negocio. La información mínima necesaria para continuar una operación no sustituye la información requerida para considerar completo un registro.