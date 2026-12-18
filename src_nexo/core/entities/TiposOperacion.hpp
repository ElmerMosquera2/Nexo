#pragma once

#include <optional>
#include <string>
#include <variant>
#include <vector>

namespace nexo::core {

enum class TipoOperacion {
    Venta,
    Devolucion,
    Consulta,
    Ingreso,
    Actualizacion,
    Factura,
    Anulacion
};

struct Producto {
    int idTabla = 0;
    std::optional<std::string> idProducto;
    std::string descripcion;
    std::string marca;
    double peso = 0.0;
    double precio = 0.0;
};

struct OperacionBase {
    std::string idOperacion;
    TipoOperacion tipo = TipoOperacion::Venta;
    std::string fecha;
    std::string hora;
};

struct ItemOperacion {
    int idTablaProducto = 0;
    double cantidad = 0.0;
    double precioUnitario = 0.0;
};

struct OperacionVenta {
    OperacionBase base;
    std::vector<ItemOperacion> items;
};

struct OperacionDevolucion {
    OperacionBase base;
    std::string idVentaOrigen;
    std::vector<ItemOperacion> items;
};

struct OperacionConsulta {
    OperacionBase base;
    std::string termino;
    std::vector<ItemOperacion> items;
};

struct OperacionIngreso {
    OperacionBase base;
    Producto producto;
};

struct OperacionActualizacion {
    OperacionBase base;
    Producto producto;
};

struct DetalleItemDocumento {
    int idTablaProducto = 0;
    std::string descripcion;
    double cantidad = 0.0;
    double precioUnitario = 0.0;
};

struct VentaResumen {
    std::string idOperacion;
    std::string fecha;
    std::string hora;
    double total = 0.0;
    std::vector<DetalleItemDocumento> items;
};

struct DocumentoImprimible {
    std::string idOperacion;
    std::string tipo;
    std::string fecha;
    std::string hora;
    std::string idOrigen;
    std::string clienteNombre;
    std::string clienteDocumento;
    std::string clienteContacto;
    std::string notas;
    std::string estilo;
    std::string estado;
    double total = 0.0;
    std::vector<DetalleItemDocumento> items;
};

struct FacturaResumen {
    std::string idOperacion;
    std::string idVentaOrigen;
    std::string clienteNombre;
    std::string clienteDocumento;
    std::string clienteContacto;
    std::string notas;
    std::string estilo;
    double total = 0.0;
    std::string estado; // "Emitida" | "Anulada"
    std::string fecha;
    std::string hora;
};

struct OperacionFactura {
    OperacionBase base;
    std::string idVentaOrigen;
    std::string clienteNombre;
    std::string clienteDocumento;
    std::string clienteContacto;
    std::string notas;
    std::string estilo;
    std::vector<ItemOperacion> items;
};

struct OperacionCompletarFactura {
    OperacionBase base;
    std::string idFactura;
    std::string clienteNombre;
    std::string clienteDocumento;
    std::string clienteContacto;
    std::string notas;
    std::string estilo;
};

struct OperacionAnulacion {
    OperacionBase base;
    std::string idFacturaOrigen;
    std::string motivo;
};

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
    > payload;
};

} // namespace nexo::core
