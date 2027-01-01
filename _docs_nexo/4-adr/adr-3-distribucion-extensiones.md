---
tipo: adr
id: adr-3
version: 0.1
framer: framer-0
descripcion: Distribución, instalación y actualización de extensiones mediante Nexo Store
fecha: 2026-12-26
estado: propuesta
---

# ADR-3 — Distribución de extensiones de Nexo

## Contexto

El [Dominio 3](../1-vision/dominios/dominio-3.md) establece que Nexo debe poder incorporar capacidades mediante mecanismos de integración definidos por el producto. La extensión de impresión de tickets se distribuye actualmente con la aplicación. Modificar sus plantillas exige recompilar Nexo.

¿Cómo puede un comercio descubrir e instalar extensiones compatibles con su versión de Nexo? ¿Cómo verifica su procedencia y recupera una versión funcional si falla una actualización? ¿Qué ocurre en caja cuando el catálogo está fuera de servicio?

## Decisión propuesta

Incorporar **Nexo Store** como canal oficial de distribución dentro de la aplicación. En la primera versión, Nexo publicará extensiones gratuitas y el operador decidirá cuándo instalarlas y actualizarlas. Cada extensión podrá utilizar únicamente las capacidades que la versión instalada de Nexo ya exponga.

## Arquitectura de distribución

GitHub Actions validará y empaquetará cada versión. Publicará primero el paquete en GitHub Releases y, tras comprobar su disponibilidad, publicará el catálogo firmado en GitHub Pages. Cada versión tendrá una URL propia. Cualquier corrección del paquete requerirá una versión nueva.

```mermaid
flowchart TD
    A[GitHub Actions] --> B[GitHub Releases]
    A --> C[GitHub Pages]
    C --> D[Verificar catálogo y firma]
    D --> E[Nexo Store]
    E --> F[Descargar versión elegida]
    B --> F
    F --> G[Validar paquete y manifiesto]
    G --> H[Instalar localmente]
    H --> I[Solicitar autorización y activar]
```

## Contrato del catálogo

Nexo Store consultará por HTTPS un archivo `catalog.json`. El campo `esquema` identifica el formato del catálogo. Cada entrada describe la versión ofrecida para un identificador estable. El campo `compatibilidad.contrato` indica la versión del contrato de extensiones requerida.

Ejemplo ilustrativo con URL y huella de muestra para impresión de tickets.

```json
{
  "esquema": "1.0",
  "extensiones": [
    {
      "id": "nexo.impresion",
      "nombre": "Impresión de tickets",
      "autor": "Nexo",
      "descripcion": "Imprime la operación seleccionada en el historial.",
      "categoria": "Ventas",
      "version": "1.0.0",
      "compatibilidad": { "contrato": "1.0" },
      "icono": "https://example.org/nexo/impresion/icono.svg",
      "historial": [
        { "version": "1.0.0", "cambios": "Impresión en papel térmico, A5 y A4." }
      ],
      "paquete": {
        "url": "https://example.org/nexo/releases/nexo.impresion-1.0.0.nexo",
        "sha256": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
      }
    }
  ]
}
```

El catálogo permite descubrir y comparar versiones. El manifiesto `extension.json` del paquete declara las contribuciones, acciones, preferencias y permisos que Nexo evaluará antes de activar la extensión. El identificador, la versión y el contrato deben coincidir en ambos archivos.

## Empaquetado

Cada archivo `<id>-<version>.nexo` será un ZIP con un único manifiesto obligatorio en la raíz. El icono, las plantillas y los recursos adicionales son opcionales. Las plantillas también pueden estar incluidas en el manifiesto.

```text
nexo.impresion-1.0.0.nexo
├── extension.json
├── icono.svg
├── plantillas/
└── recursos/
```

## Ciclo de distribución

1. **Publicación.** Validar el manifiesto y los recursos, generar el paquete, calcular su huella y publicar la versión y el catálogo.
2. **Descubrimiento.** Mostrar la versión disponible, los cambios y la compatibilidad. Explicar qué requisito impide instalar una extensión incompatible.
3. **Descarga y verificación.** Descargar en un área temporal y comprobar el paquete. Cancelar o fallar en este punto deja intacta la instalación vigente.
4. **Instalación.** Guardar la versión validada en su propio directorio. Una instalación nueva queda desactivada hasta recibir autorización.
5. **Activación.** Mostrar los permisos y su finalidad. Tras la autorización, registrar todas las contribuciones en conjunto. Desactivar retira las contribuciones y conserva las preferencias.
6. **Actualización manual.** Comparar versiones semánticas y presentar los cambios. Si se amplían los permisos, solicitar consentimiento antes de sustituir la versión anterior. Si el operador lo rechaza, mantener la versión vigente.
7. **Recuperación.** Conservar la última versión funcional y sus preferencias hasta confirmar el cambio. Si la activación falla o se interrumpe, restaurar el estado previo sin dejar contribuciones parciales. Una extensión desactivada seguirá desactivada tras actualizarse.
8. **Desinstalación.** Desactivar, revocar permisos y retirar los paquetes locales y su registro. Conservar las operaciones comerciales.

## Seguridad y confianza

Nexo verificará la firma separada `catalog.json.sig` sobre los bytes del catálogo mediante una clave pública incluida en la aplicación. La clave privada quedará restringida al proceso de publicación. Si la firma o el esquema son inválidos, se conservará el último catálogo válido.

Antes de extraer el ZIP, Nexo comparará su SHA-256 con la huella del catálogo verificado. Rechazará rutas absolutas, recorridos fuera del directorio de destino, enlaces y entradas duplicadas. Limitará la cantidad de archivos y el tamaño descomprimido, también durante la extracción.

Solo se admitirán recursos declarativos reconocidos. Se rechazarán scripts, bibliotecas ejecutables y componentes QML externos. Nexo comprobará los permisos al ejecutar cada acción y mediará todo acceso a datos comerciales.

## Persistencia y funcionamiento sin conexión

En el directorio de datos de la aplicación, `store/` conservará el último catálogo válido y su firma, y `extensiones/<id>/<version>/` contendrá cada paquete instalado. Nexo guardará en QSettings la versión seleccionada, el estado, las preferencias y los permisos por identificador.

El inicio de Nexo y la operación de caja utilizarán el registro local sin esperar a la red. Sin conexión se podrán gestionar las extensiones instaladas y consultar el catálogo en caché. Si aún no existe una copia, la tienda indicará que necesita conexión para mostrar el catálogo. La descarga de nuevas versiones quedará pendiente de una acción del operador.

## Alternativas e implicaciones

| Alternativa | Evaluación |
|---|---|
| Distribución integrada | Se conserva para capacidades incluidas con Nexo. Vincula sus cambios al lanzamiento de la aplicación. |
| Importación manual | Facilitaría instalaciones en equipos aislados. Se pospone hasta definir cómo verificar paquetes fuera del catálogo. |
| Catálogo estático firmado | Opción propuesta. Permite publicar sin operar un servidor propio y exige coordinar paquetes, catálogo y firma. |
| API propia | Permitiría gestionar cuentas y licencias. Añade infraestructura innecesaria para la oferta gratuita inicial. |
| Publicación de terceros | Ampliaría la oferta. Requiere procesos de revisión, identificación de autores y retirada de versiones. |

## Primera validación y evolución

Usar `nexo.impresion` para comprobar que una versión descargada puede sustituir las plantillas integradas sin recompilar Nexo ni duplicar el botón de impresión. Conservar el formato elegido y la autorización existente si los permisos siguen siendo los mismos.

Validar la impresión tras reiniciar sin conexión, el rechazo de un paquete alterado, la recuperación tras interrumpir una actualización y la desinstalación sin pérdida del historial de ventas. Si existe una copia integrada, dejarla desactivada al retirar la descargada.

Quedan para decisiones posteriores la publicación de terceros, los pagos y licencias, las dependencias entre extensiones y la ejecución de código externo.
