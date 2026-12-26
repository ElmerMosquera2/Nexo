---
tipo: adr
id: adr-2
version: 0.1
framer: framer-0
descripcion: Modelo declarativo de creación e integración de extensiones
fecha: 2026-12-26
estado: propuesta
---

# ADR-2 — Modelo de creación de extensiones de Nexo

## Contexto

¿Cómo se crea una extensión para Nexo y qué archivos requiere?

¿Qué información debe declarar el autor en el manifiesto de la extensión?

¿Cómo se incorporan nuevas capacidades al espacio de trabajo y a los módulos existentes sin modificar su código?

¿Qué responsabilidades corresponden a Nexo y cuáles al autor de la extensión?

¿Cómo controla Nexo el acceso de las extensiones a los datos, las operaciones y los recursos del sistema?

¿Cómo se valida, activa, desactiva y desinstala una extensión sin interrumpir la operación del POS?

¿Qué criterios permitirán evaluar si el modelo declarativo necesita admitir lógica programable?

## Decisión propuesta

Adoptar un contrato declarativo versionado. El autor describe lo que aporta en un manifiesto JSON. Nexo interpreta la declaración, construye la interfaz y ejecuta acciones predefinidas con parámetros validados.

La primera versión admite únicamente capacidades que Nexo exponga de manera explícita. Evaluaremos la necesidad de ejecutar código externo después de materializar la primera extensión. Incorporar un motor de ejecución requerirá otra decisión arquitectónica.

## Cómo crear una extensión

1. Identificar el punto de integración donde debe aparecer la contribución. Consultar qué contexto ofrece, qué componentes admite y qué operaciones permite.
2. Crear un directorio con un archivo obligatorio llamado `extension.json` en la raíz. Elegir un identificador estable que distinga la extensión de las demás.
3. Declarar la identidad, la versión del contrato y al menos una contribución. Vincular cada acción a una operación del catálogo de Nexo y solicitar únicamente los permisos que necesite.
4. Añadir vistas, preferencias y recursos cuando proceda. Se puede declarar todo en el manifiesto si no se necesitan archivos adicionales.
5. Presentar la extensión a Nexo para su validación. Comprobar en Gestión de extensiones qué aporta, qué permisos solicita y cómo se comporta al activarla y desactivarla.

Ejemplo de organización con directorios opcionales:

```text
mi-extension/
├── extension.json
├── vistas/
├── plantillas/
└── recursos/
```

El nombre del directorio no determina la identidad. Las rutas de recursos son relativas a la raíz de la extensión y deben resolverse dentro de ella.

## Contrato del manifiesto

| Campo | Tipo | Regla |
|---|---|---|
| `id` | Cadena | Obligatorio, único y estable entre versiones. Se recomienda un prefijo propio del autor. |
| `nombre`, `autor`, `descripcion` | Cadenas | Obligatorios. Identifican la extensión ante quien la administra. |
| `version` | Cadena | Obligatoria. Identifica la entrega de la extensión. |
| `compatibilidad.contrato` | Cadena | Obligatoria. Identifica la versión del contrato que Nexo debe reconocer. |
| `contribuciones` | Lista | Obligatoria y no vacía. Cada elemento identifica su tipo y destino. |
| `acciones` | Objeto | Acciones locales con su operación y parámetros. Obligatorio si se referencian acciones. |
| `vistas` | Objeto | Composiciones de componentes declarativos admitidos por Nexo. |
| `configuracion` | Objeto | Preferencias propias, con tipo, valores permitidos y valor inicial. |
| `permisos` | Lista de cadenas | Capacidades solicitadas. Su omisión equivale a no solicitar ninguna. |
| `recursos` | Objeto | Referencias locales a archivos de tipos admitidos por Nexo. |

Los nombres de acciones, vistas, preferencias y recursos pertenecen al ámbito de la extensión. Toda referencia debe resolverse. Nexo rechazará identificadores duplicados, versiones de contrato no admitidas, destinos desconocidos y parámetros incompatibles. El diagnóstico debe indicar la extensión, el campo afectado y la causa.

## Ejemplo completo de manifiesto

Este ejemplo propone cómo expresar la primera extensión de impresión con un único archivo. Los identificadores de destino, operación, permisos y plantilla son ilustrativos. Su disponibilidad se validará al implementar el caso real.

```json
{
  "id": "nexo.impresion",
  "nombre": "Impresión de tickets",
  "autor": "Nexo",
  "descripcion": "Permite imprimir el ticket de la operación seleccionada.",
  "version": "1.0.0",
  "compatibilidad": {
    "contrato": "1.0"
  },
  "contribuciones": [
    {
      "tipo": "boton",
      "destino": "ventas.ticket.acciones",
      "texto": "Imprimir",
      "accion": "imprimir"
    }
  ],
  "acciones": {
    "imprimir": {
      "operacion": "impresion.imprimir",
      "parametros": {
        "ticket": { "contexto": "ticket" },
        "formato": { "preferencia": "formato" },
        "plantilla": "ticket"
      }
    }
  },
  "configuracion": {
    "formato": {
      "tipo": "selector",
      "etiqueta": "Formato de impresión",
      "opciones": ["A4", "Media A4", "Térmica 58 mm", "Térmica 80 mm"],
      "inicial": "A4"
    }
  },
  "permisos": ["ticket.leer", "negocio.leer", "impresora.usar"]
}
```

Al pulsar Imprimir, Nexo resuelve el ticket del contexto actual y el formato guardado para la extensión. La plantilla del ejemplo es una referencia del catálogo de Nexo. Los objetos con `contexto` o `preferencia` son referencias a valores, sin evaluación de expresiones. El autor no necesita conocer nombres de tablas ni componentes internos de Ventas.

## Integración y responsabilidades

Cada punto de integración define un identificador público, los tipos de contribución admitidos y el contexto disponible. El módulo anfitrión expone el punto y sigue funcionando cuando no hay contribuciones activas. Nexo ampliará el catálogo según necesidades comprobadas en el espacio de trabajo, Ventas, Inventario y Configuración.

- **Autor.** Declara contribuciones, acciones, preferencias y recursos compatibles. No puede crear operaciones del núcleo mediante la sola inclusión de sus nombres en el manifiesto.
- **Nexo.** Valida las declaraciones, aplica el tema, la escala y la distribución del [dominio 2](../1-vision/dominios/dominio-2.md), y conserva las preferencias por identificador de extensión.
- **Acceso.** Solicitar un permiso no lo concede. Antes de ejecutar una acción, Nexo comprueba la habilitación de la extensión, el contexto, los permisos concedidos y las autorizaciones del operador. Si falta algún requisito, bloquea la acción e informa la causa.
- **Persistencia.** Las extensiones no acceden directamente a SQLite. Toda escritura comercial pasa por las operaciones del POS y la cola de escritura de la [ADR-1](adr-1.md).
- **Recursos.** Nexo interpreta únicamente formatos declarativos admitidos. No carga código ejecutable, scripts incrustados ni componentes internos referenciados por la extensión.

## Ciclo de vida

1. **Descubrimiento.** Localizar el manifiesto y leer su identidad sin activar capacidades.
2. **Validación.** Comprobar estructura, referencias, parámetros y recursos.
3. **Compatibilidad y permisos.** Verificar la versión del contrato y las capacidades solicitadas. Mostrar los requisitos pendientes.
4. **Registro.** Preparar el conjunto completo de contribuciones sin exponerlo todavía al operador.
5. **Activación.** Habilitar las contribuciones autorizadas en sus destinos.
6. **Desactivación.** Retirar las contribuciones e impedir nuevas invocaciones. Conservar las preferencias para una reactivación.
7. **Desinstalación.** Desactivar y retirar la extensión del registro sin eliminar operaciones comerciales.

Si una extensión falla durante la validación o activación, Nexo debe impedir que queden contribuciones parciales y mantener operativos el POS y las demás extensiones.

## Alternativas e implicaciones

| Alternativa | Evaluación |
|---|---|
| Contrato declarativo | Facilita la inspección previa y la coherencia visual. Las capacidades que falten en el catálogo exigirán trabajo en Nexo. |
| Modelo híbrido con lógica programable | Permitiría implementar comportamientos propios. Introduciría decisiones sobre ejecución, aislamiento, permisos y compatibilidad antes de conocer sus requisitos reales. |
| Integración directa en cada módulo | Simplifica un caso aislado, pero vincula la evolución del módulo a cada extensión concreta. |

## Primera validación y evolución

La primera implementación será la extensión de impresión. Deberá comprobarse que el botón aparece y desaparece al activar y desactivar la extensión, que recibe la operación correcta, que persiste el formato elegido y que admite plantillas propias. Se ensayarán una venta y una devolución del mismo ticket para evitar confundir sus importes. También se probarán permisos denegados, recursos ausentes e impresora no disponible sin alterar la operación registrada.

Se documentarán las limitaciones observadas, distinguiendo las que pueden resolverse con una operación reutilizable de aquellas que requieran lógica del autor. Esa evidencia fundamentará una futura evaluación del modelo híbrido.

Quedan pendientes el catálogo definitivo, el empaquetado, la distribución, las actualizaciones, las dependencias entre extensiones y cualquier decisión sobre lenguajes, motores o aislamiento de código externo.
