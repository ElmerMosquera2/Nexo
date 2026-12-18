---
tipo: "dominio"
id: "dominio-4"
version: 0.1
descripcion: "Dominio de Configuración: personalización como unidad de identidad de Nexo"
estado: "delimitacion" # activo
---

# Configuración

## Qué es

**Configuración** es una unidad de identidad dentro de Nexo. La personalización —cómo se ve, cómo se lee y cómo se adapta el entorno al operador y al comercio— forma parte esencial de la identidad del producto, no es un anexo secundario.

Aunque en sus primeras versiones el conjunto de controles sea conciso, este dominio está diseñado para crecer progresivamente hasta cubrir la personalización integral de la experiencia de uso y del entorno comercial.

## Principios del dominio

- **Identidad personalizable:** Cada operador y comercio debe poder ajustar el aspecto y la legibilidad de Nexo a su entorno de trabajo.
- **Aplicación inmediata y reversible:** Los ajustes visuales y de accesibilidad se reflejan en tiempo real sin reiniciar la aplicación.
- **Separación de persistencia (`ADR-1`):** Las preferencias de personalización se almacenan de forma persistente y aislada del registro operativo de SQLite; no existen acciones destructivas sobre el historial comercial (`VA-1`).
- **Evolución incremental:** El dominio arranca con controles esenciales de lectura, material y entorno, y se expandirá con perfiles, atajos personalizados y preferencias por extensión (`REQ-5`).

## Capacidades iniciales

1. **Legibilidad y tipografía:**
   - Ajuste gradual del **tamaño de la fuente** (escala tipográfica global respetando el mínimo legible de `11 px` de `dominio-2`).
2. **Material y transparencia:**
   - Control para **aumentar o reducir la transparencia** del material Liquid Glass de forma gradual.
   - Respaldo de accesibilidad para **Reducir transparencia** (superficies sólidas `solid`) y **Reducir movimiento**.
3. **Tema e identidad visual:**
   - Modo de tema (*Sistema* / *Claro* / *Oscuro*) y selección del color de acento base.
4. **Identidad del comercio y entorno:**
   - Datos generales del establecimiento (razón social, NIT/documento, dirección, teléfono, nota al pie) y diagnóstico de solo lectura de la base de datos (`nexo.db` y estado `ADR-1`).

## Qué no cubre "libertades"

- No gestiona cuentas multiusuario, sincronización en la nube ni parámetros contables/fiscales en esta versión.
