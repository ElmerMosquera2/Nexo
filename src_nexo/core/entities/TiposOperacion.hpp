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
    Actualizacion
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

struct ComandoOperacion {
    std::variant<
        OperacionVenta,
        OperacionDevolucion,
        OperacionConsulta,
        OperacionIngreso,
        OperacionActualizacion
    > payload;
};

} // namespace nexo::core
