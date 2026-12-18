/**
 * @file TiposOperacion.hpp
 * @brief Entidades de dominio y comandos de operación del núcleo de Nexo (ADR-2).
 */
#pragma once

#include <optional>
#include <string>
#include <variant>
#include <vector>

namespace nexo::core {

/**
 * @enum TipoOperacion
 * @brief Tipos de operación soportados en el registro general de Nexo.
 */
enum class TipoOperacion {
    Venta,          ///< Operación de venta comercial (`VENTA-N`).
    Devolucion,     ///< Operación de devolución asociada a una venta (`DEVOLUCION-N`).
    Consulta,       ///< Operación de consulta registrada de catálogo (`CONSULTA-N`).
    Ingreso,        ///< Operación de ingreso de producto en inventario (`INGRESO-N`).
    Actualizacion,  ///< Operación de actualización de producto en inventario (`ACTUALIZACION-N`).
    Factura,        ///< Operación de emisión de factura comercial (`FACTURA-N`).
    Anulacion       ///< Operación de anulación de factura sin borrado (`ANULACION-N`).
};

/**
 * @struct Producto
 * @brief Entidad de producto en el catálogo de inventario (VA-1).
 */
struct Producto {
    int idTabla = 0;                       ///< Identificador interno autoincrementable en la tabla `productos`.
    std::optional<std::string> idProducto; ///< Código o SKU opcional del producto (ej. nulo en productos a granel).
    std::string descripcion;               ///< Nombre o descripción principal del producto.
    std::string marca;                     ///< Marca comercial del producto.
    double peso = 0.0;                     ///< Peso del producto en kilogramos.
    double precio = 0.0;                   ///< Precio unitario de venta.
};

/**
 * @struct OperacionBase
 * @brief Metadatos comunes registrados en el historial general de operaciones.
 */
struct OperacionBase {
    std::string idOperacion;               ///< Identificador único con prefijo semántico (ej. `VENTA-1`).
    TipoOperacion tipo = TipoOperacion::Venta; ///< Tipo de operación ejecutada.
    std::string fecha;                     ///< Fecha de registro en formato `YYYY-MM-DD`.
    std::string hora;                      ///< Hora de registro en formato `HH:MM:SS`.
};

/**
 * @struct ItemOperacion
 * @brief Línea de producto incluida en una venta, devolución o factura.
 */
struct ItemOperacion {
    int idTablaProducto = 0; ///< Referencia al `id_tabla` del producto.
    double cantidad = 0.0;   ///< Cantidad de unidades o peso involucrado.
    double precioUnitario = 0.0; ///< Precio unitario aplicado al momento de la operación.
};

/**
 * @struct OperacionVenta
 * @brief Comando de registro para una venta comercial.
 */
struct OperacionVenta {
    OperacionBase base;             ///< Metadatos base de la operación.
    std::vector<ItemOperacion> items; ///< Detalle de productos vendidos.
};

/**
 * @struct OperacionDevolucion
 * @brief Comando de registro para una devolución referenciada a una venta origen.
 */
struct OperacionDevolucion {
    OperacionBase base;             ///< Metadatos base de la operación.
    std::string idVentaOrigen;      ///< ID de la venta original (ej. `VENTA-1`).
    std::vector<ItemOperacion> items; ///< Detalle de productos devueltos.
};

/**
 * @struct OperacionConsulta
 * @brief Comando de registro para una consulta de productos.
 */
struct OperacionConsulta {
    OperacionBase base;             ///< Metadatos base de la operación.
    std::string termino;            ///< Término buscado por descripción o ID.
    std::vector<ItemOperacion> items; ///< Productos opcionalmente asociados a la consulta.
};

/**
 * @struct OperacionIngreso
 * @brief Comando de registro para el alta de un nuevo producto en inventario.
 */
struct OperacionIngreso {
    OperacionBase base; ///< Metadatos base de la operación.
    Producto producto;  ///< Datos del producto a ingresar.
};

/**
 * @struct OperacionActualizacion
 * @brief Comando de registro para la actualización de un producto existente.
 */
struct OperacionActualizacion {
    OperacionBase base; ///< Metadatos base de la operación.
    Producto producto;  ///< Nuevos datos del producto (requiere `idTabla` válido).
};

/**
 * @struct DetalleItemDocumento
 * @brief Línea de producto enriquecida con descripción para vistas y comprobantes imprimibles.
 */
struct DetalleItemDocumento {
    int idTablaProducto = 0;     ///< ID interno del producto.
    std::string descripcion;     ///< Descripción legible del producto.
    double cantidad = 0.0;       ///< Cantidad facturada o vendida.
    double precioUnitario = 0.0; ///< Precio unitario aplicado.
};

/**
 * @struct VentaResumen
 * @brief Resumen completo de una venta realizada con su detalle de productos.
 */
struct VentaResumen {
    std::string idOperacion;                ///< ID de la venta (ej. `VENTA-1`).
    std::string fecha;                      ///< Fecha de la venta.
    std::string hora;                       ///< Hora de la venta.
    double total = 0.0;                     ///< Total calculado de la venta.
    std::vector<DetalleItemDocumento> items; ///< Productos incluidos en la venta.
};

/**
 * @struct DocumentoImprimible
 * @brief Estructura unificada con los datos necesarios para imprimir cualquier comprobante o factura.
 */
struct DocumentoImprimible {
    std::string idOperacion;                ///< ID de la operación a imprimir.
    std::string tipo;                       ///< Tipo textual (`Venta`, `Devolucion`, `Factura`, etc.).
    std::string fecha;                      ///< Fecha de registro.
    std::string hora;                       ///< Hora de registro.
    std::string idOrigen;                   ///< Referencia opcional (ej. venta origen de una factura/devolución).
    std::string clienteNombre;              ///< Nombre o razón social del cliente.
    std::string clienteDocumento;           ///< NIT o documento del cliente.
    std::string clienteContacto;            ///< Contacto adicional del cliente.
    std::string notas;                      ///< Notas adicionales de facturación.
    std::string estilo;                     ///< Identificador del estilo de comprobante aplicado.
    std::string estado;                     ///< Estado del documento (`Emitida` / `Anulada`).
    double total = 0.0;                     ///< Total del documento.
    std::vector<DetalleItemDocumento> items; ///< Líneas de detalle del documento.
};

/**
 * @struct FacturaResumen
 * @brief Representación de lectura de una factura registrada en la extensión de Facturación.
 */
struct FacturaResumen {
    std::string idOperacion;      ///< ID de la factura (ej. `FACTURA-1`).
    std::string idVentaOrigen;    ///< ID de la venta realizada sobre la que se emitió.
    std::string clienteNombre;    ///< Nombre o razón social del receptor.
    std::string clienteDocumento; ///< NIT o documento opcional del receptor.
    std::string clienteContacto;  ///< Teléfono, correo o dirección opcional.
    std::string notas;            ///< Notas adicionales posteriores a la venta.
    std::string estilo;           ///< Estilo visual aplicado (ej. `clasico`).
    double total = 0.0;           ///< Importe total facturado.
    std::string estado;           ///< Estado actual (`Emitida` | `Anulada`).
    std::string fecha;            ///< Fecha de emisión.
    std::string hora;             ///< Hora de emisión.
};

/**
 * @struct OperacionFactura
 * @brief Comando de emisión de una factura comercial asociada a una venta.
 */
struct OperacionFactura {
    OperacionBase base;             ///< Metadatos base de la operación.
    std::string idVentaOrigen;      ///< ID de la venta realizada origen.
    std::string clienteNombre;      ///< Nombre o razón social del cliente.
    std::string clienteDocumento;   ///< NIT o documento opcional.
    std::string clienteContacto;    ///< Contacto adicional opcional.
    std::string notas;              ///< Notas adicionales de facturación.
    std::string estilo;             ///< Estilo de factura seleccionado.
    std::vector<ItemOperacion> items; ///< Productos incluidos en la factura.
};

/**
 * @struct OperacionCompletarFactura
 * @brief Comando de escritura para enriquecer datos adicionales de una factura existente posterior a la venta.
 */
struct OperacionCompletarFactura {
    OperacionBase base;           ///< Metadatos base de la operación.
    std::string idFactura;        ///< ID de la factura existente a completar.
    std::string clienteNombre;    ///< Nuevo nombre o razón social del cliente.
    std::string clienteDocumento; ///< Nuevo NIT o documento.
    std::string clienteContacto;  ///< Nuevo dato de contacto.
    std::string notas;            ///< Nuevas notas adicionales.
    std::string estilo;           ///< Estilo de factura aplicado.
};

/**
 * @struct OperacionAnulacion
 * @brief Comando de anulación de una factura emitida sin eliminar registros (VA-1).
 */
struct OperacionAnulacion {
    OperacionBase base;          ///< Metadatos base de la operación.
    std::string idFacturaOrigen; ///< ID de la factura emitida a anular.
    std::string motivo;          ///< Motivo de la anulación.
};

/**
 * @struct ComandoOperacion
 * @brief Contenedor polimórfico por valor (`std::variant`) despachado hacia `ColaOperaciones`.
 */
struct ComandoOperacion {
    std::variant<
        OperacionVenta,
        OperacionDevolucion,
        OperacionConsulta,
        OperacionIngreso,
        OperacionActualizacion,
        OperacionFactura,
        OperacionCompletarFactura,
        OperacionAnulacion
    > payload; ///< Carga útil concreta del comando a persistir.
};

} // namespace nexo::core
