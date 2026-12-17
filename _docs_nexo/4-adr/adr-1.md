---
tipo: "adr"
id: "adr-1"
version: 0.1
dominio: "dominio-1"
descripcion: "Persistencia y control de escritura de operaciones | SQLite en archivo único con cola de escritura"
fecha: "2026-12-17"
estado: "cerrada"
---

# ADR-1: Persistencia y control de escritura de operaciones

## Contexto

¿Cuál es el mecanismo de almacenamiento permanente para las operaciones de ventas e inventario?

¿Cómo garantizar la integridad de los datos y evitar conflictos de escritura en el archivo?

¿Cuántos archivos se utilizarán para operar el sistema?

## Decisión

1. Motor y formato: SQLite configurado en su modo más seguro posible.
2. Cantidad de archivos: 1 archivo único de base de datos.
3. Configuración de seguridad recomendada en SQLite:
   - `PRAGMA journal_mode = WAL;`
   - `PRAGMA synchronous = FULL;`
   - `PRAGMA foreign_keys = ON;`
4. Control de escritura: Todas las operaciones pasan por un sistema de cola de escritura; bajo ninguna circunstancia se permite escritura directa al archivo desde los módulos.

## Implicaciones ("buenas" y "malas")

- Centraliza todas las tablas (inventario, operaciones de ventas y registro general) en un único archivo portable.
- Elimina conflictos de bloqueo concurrente (`SQLITE_BUSY`) al serializar las escrituras mediante una cola.
- Alta integridad ante cierres inesperados o cortes de energía al usar WAL y sincronización completa.
- Encaja con la regla general de que no existe eliminación y todo se trata como escritura.
- Introduce una capa adicional (la cola) que debe gestionar la confirmación de guardado antes de dar por cerrada una operación en la interfaz.
- El rendimiento de escritura queda acotado a la velocidad de procesamiento secuencial de la cola y la sincronización estricta a disco.

## Alternativas consideradas

- **Escritura directa a SQLite desde cada módulo:** Descartada por riesgo de bloqueos, corrupción ante accesos simultáneos y acoplamiento entre los módulos y la base de datos.
- **Múltiples archivos planos (CSV/TOML/JSON) como almacenamiento operativo:** Descartada para la operación diaria por carecer de transacciones atómicas nativas y control de integridad referencial.