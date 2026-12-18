---
tipo: "dominio"
id: "dominio-4"
version: 0.2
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

1. **Legibilidad y tipografía (accesibilidad visual):**
   - Ajuste gradual del **tamaño de la fuente base** desde `11 px` hasta al menos `18 px–20 px` (tomando **18 px** —referencia Arial 18— como preset accesible de primer nivel para operadores con dificultad visual).
   - **Contenedores adaptativos:** Al aumentar la fuente, la barra lateral, barra superior, pestañas segmentadas, filas, botones y campos deben crecer dinámicamente con el texto para que ninguna opción quede cortada ni oculta.
2. **Material y transparencia:**
   - Control para **aumentar o reducir la transparencia** del material Liquid Glass de forma gradual.
   - Respaldo de accesibilidad para **Reducir transparencia** (superficies sólidas `solid`) y **Reducir movimiento**.
3. **Tema e identidad visual:**
   - Modo de tema (*Sistema* / *Claro* / *Oscuro*) y selección del color de acento base.
4. **Identidad del comercio y entorno:**
   - Datos generales del establecimiento (razón social, NIT/documento, dirección, teléfono, nota al pie) y diagnóstico de solo lectura de la base de datos (`nexo.db` y estado `ADR-1`).

## Qué no cubre "libertades"

- No gestiona cuentas multiusuario, sincronización en la nube ni parámetros contables/fiscales en esta versión.
